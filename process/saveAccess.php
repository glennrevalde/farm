<?php
// process/saveAccess.php
if (session_status() === PHP_SESSION_NONE) session_start();
require_once '../config/Connection.php';
require_once __DIR__ . '/../security/checkAccess.php';
requireAccess(['manage_accounts']);
require_once '../config/PageList.php';

// --- AUDIT LOG CONTEXT ---
$user_id = !empty($_SESSION['user']['USER_ID']) ? $_SESSION['user']['USER_ID'] : 1; // Default to 1 (System)
$admin_name = $_SESSION['user']['FULL_NAME'] ?? 'System';
$ip_address = $_SERVER['REMOTE_ADDR'] ?? 'Unknown';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    // $user_id stays the admin performing the action (audit log); the edited account is $target_user_id
    $target_user_id = (int)($_POST['user_id'] ?? 0);
    $role_id = filter_var($_POST['role_id'] ?? null, FILTER_VALIDATE_INT, ['options' => ['min_range' => 1, 'max_range' => 4]]); // Value from the Role dropdown

    // NEW: Capture Location ID from the Location dropdown. Convert empty string to NULL.
    $location_id = !empty($_POST['location_id']) ? $_POST['location_id'] : null;

    $posted_perms = is_array($_POST['perms'] ?? null) ? $_POST['perms'] : [];

    // Validation errors go back to the access page (this endpoint is a normal form POST)
    $fail = function ($msg) use ($target_user_id) {
        $back = '../views/manage_access.php' . ($target_user_id > 0 ? '?user_id=' . $target_user_id : '');
        echo "<script>alert(" . json_encode($msg, JSON_HEX_TAG) . "); window.location.href = " . json_encode($back, JSON_HEX_TAG) . ";</script>";
        exit();
    };

    // Get all possible column names from config file (only these columns are ever written)
    $all_columns = [];
    foreach ($permission_map as $category => $pages) {
        foreach ($pages as $col => $label) {
            if (preg_match('/^[a-zA-Z0-9_]+$/', $col)) {
                $all_columns[] = $col;
            }
        }
    }
    // Only columns this farm's database actually has (older farms get new ones via tools/migrate.php)
    $all_columns = array_values(array_intersect($all_columns, tenant_permission_columns($conn)));

    if ($target_user_id <= 0) {
        $fail('Please select a user first.');
    }
    if ($role_id === false) {
        $fail('Invalid role selected.');
    }

    try {
        // Account being edited
        $targetStmt = $conn->prepare("SELECT USER_TYPE, LOCATION_ID FROM users WHERE USER_ID = ?");
        $targetStmt->execute([$target_user_id]);
        $target_row = $targetStmt->fetch(PDO::FETCH_ASSOC);
        if (!$target_row) {
            $fail('The selected user was not found.');
        }
        $target_role = (int)$target_row['USER_TYPE'];
        $target_location = $target_row['LOCATION_ID'] === null ? null : (int)$target_row['LOCATION_ID'];

        // Admin performing the action (current value from the database, not the cached session)
        $actorStmt = $conn->prepare("SELECT USER_TYPE FROM users WHERE USER_ID = ?");
        $actorStmt->execute([(int)$user_id]);
        $actor_role = (int)$actorStmt->fetchColumn();

        // Location: empty (none), 1000 (all locations) or an existing location
        if ($location_id !== null) {
            $location_id = (string)$location_id;
            if (!ctype_digit($location_id)) {
                $fail('Invalid location selected.');
            }
            $location_id = (int)$location_id;
            if ($location_id !== 1000) {
                $locStmt = $conn->prepare("SELECT COUNT(*) FROM locations WHERE LOCATION_ID = ?");
                $locStmt->execute([$location_id]);
                if (!(int)$locStmt->fetchColumn()) {
                    $fail('Invalid location selected.');
                }
            }
        }

        // Privilege guards
        if ($actor_role !== 4 && ($role_id === 4 || $target_role === 4)) {
            $fail('Only a Super Admin can assign the Super Admin role or change the access of a Super Admin.');
        }
        $is_self = ($target_user_id === (int)$user_id);
        if ($is_self && $role_id > $target_role) {
            $fail('You cannot raise your own role.');
        }
        if ($is_self && $actor_role !== 4 && $location_id !== $target_location) {
            $fail('You cannot change your own location assignment.');
        }

        // Permissions the selected role may not hold (same rules as the checkboxes locked on the page)
        $locked = [];
        if (in_array($role_id, [1, 2], true)) {
            $locked = array_merge($locked, $restricted_for_basic_roles ?? []);
        }
        if ($role_id !== 4) {
            $locked = array_merge($locked, $restricted_for_non_superadmin ?? []);
        }

        $new_perms = [];
        foreach ($all_columns as $col) {
            $new_perms[$col] = (isset($posted_perms[$col]) && !in_array($col, $locked, true)) ? 1 : 0;
        }

        // A user (other than a Super Admin, who already has every permission) cannot grant themselves permissions
        if ($is_self && $actor_role !== 4) {
            $curStmt = $conn->prepare("SELECT * FROM access_control WHERE user_id = ?");
            $curStmt->execute([$target_user_id]);
            $current_perms = $curStmt->fetch(PDO::FETCH_ASSOC) ?: [];
            foreach ($new_perms as $col => $val) {
                if ($val === 1 && empty($current_perms[$col])) {
                    $fail('You cannot grant yourself new permissions.');
                }
            }
        }

        $conn->beginTransaction();

        // ---------------------------------------------------------
        // 1. UPDATE USER ROLE & LOCATION IN `users` TABLE
        // ---------------------------------------------------------
        // UPDATED: Now sets both USER_TYPE and LOCATION_ID
        $userStmt = $conn->prepare("UPDATE users SET USER_TYPE = ?, LOCATION_ID = ? WHERE USER_ID = ?");
        $userStmt->execute([$role_id, $location_id, $target_user_id]);

        // ---------------------------------------------------------
        // 2. UPDATE PERMISSIONS IN `access_control` TABLE
        // ---------------------------------------------------------

        // Build SQL parts
        $columns_sql = implode(", ", $all_columns);
        $placeholders = implode(", ", array_fill(0, count($all_columns), "?"));
        
        // ON DUPLICATE KEY UPDATE string
        $update_parts = [];
        foreach ($all_columns as $col) {
            $update_parts[] = "$col = VALUES($col)";
        }
        $update_sql = implode(", ", $update_parts);

        // Values Array (Start with user_id)
        $values = [$target_user_id];

        // 1 if checked, 0 if not
        foreach ($all_columns as $col) {
            $values[] = $new_perms[$col];
        }

        // Execute Access Control Update
        $sql = "INSERT INTO access_control (user_id, created_at, $columns_sql) 
                VALUES (?, NOW(), $placeholders) 
                ON DUPLICATE KEY UPDATE $update_sql";

        $stmt = $conn->prepare($sql);
        $stmt->execute($values);

        // ---------------------------------------------------------
        // 3. LOG AUDIT
        // ---------------------------------------------------------
        $role_names = [1 => 'New User', 2 => 'Farm User', 3 => 'Admin', 4 => 'Super Admin'];
        $role_name = $role_names[$role_id] ?? 'Unknown Role';
        $location_text = $location_id ? "Location ID $location_id" : "Global Location";

        $audit_action = "ACCESS_UPDATE";
        $audit_details = "Updated User ID $target_user_id: Role set to $role_name ($role_id), Assigned to $location_text & permissions saved.";

        $logStmt = $conn->prepare("INSERT INTO audit_logs (USER_ID, USERNAME, ACTION_TYPE, TABLE_NAME, ACTION_DETAILS, IP_ADDRESS)
                                   VALUES (?, ?, ?, 'ACCESS_CONTROL', ?, ?)");
        $logStmt->execute([$user_id, $admin_name, $audit_action, $audit_details, $ip_address]);

        $conn->commit();

        header("Location: ../views/manage_access.php?user_id=$target_user_id&success=1");
        exit();

    } catch (Exception $e) {
        if ($conn->inTransaction()) $conn->rollBack();
        die("Error saving permissions: " . $e->getMessage());
    }
}
?>