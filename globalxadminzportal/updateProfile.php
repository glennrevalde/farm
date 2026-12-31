<?php
// globalxadminzportal/updateProfile.php
ini_set('display_errors', '0');
header('Content-Type: application/json');

session_start();
require_once __DIR__ . '/../config/SadminConnection.php';
require_once __DIR__ . '/../config/FarmConnection.php';
portal_refresh_session($conn); // signs out disabled accounts, refreshes role flags
require_once '../config/SadminConnection.php';
require_once '../config/FarmConnection.php';

// Security check
if (!isset($_SESSION['user_id'])) {
    echo json_encode(['success' => false, 'message' => 'Unauthorized access.']);
    exit;
}

$user_id = $_SESSION['user_id'];
$data = json_decode(file_get_contents('php://input'), true);
$action = $data['action'] ?? '';

// ────────────────────────────────────────────────────────
// ACTION 1: UPDATE PERSONAL INFO
// ────────────────────────────────────────────────────────
if ($action === 'update_info') {
    $full_name = trim($data['full_name'] ?? '');
    $email = trim($data['email'] ?? '');

    if (empty($full_name) || empty($email)) {
        echo json_encode(['success' => false, 'message' => 'Name and email are required.']);
        exit;
    }

    if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
        echo json_encode(['success' => false, 'message' => 'Invalid email format.']);
        exit;
    }

    try {
        // Check if the new email is already taken by a different user
        $check = $conn->prepare("SELECT user_id FROM users WHERE email = ? AND user_id != ?");
        $check->execute([$email, $user_id]);
        if ($check->fetch()) {
            echo json_encode(['success' => false, 'message' => 'This email is already in use by another account.']);
            exit;
        }

        $cur = $conn->prepare("SELECT email FROM users WHERE user_id = ?");
        $cur->execute([$user_id]);
        $old_email = (string)$cur->fetchColumn();

        // Farm accounts are linked by e-mail: keep every farm database in step so the
        // user does not lose access to their farms after changing the address.
        $farmWarnings = [];
        $farms = $conn->prepare("SELECT farm_id FROM assigned_farms WHERE user_id = ?");
        $farms->execute([$user_id]);
        foreach ($farms->fetchAll(PDO::FETCH_COLUMN) as $fid) {
            try {
                $fp = getFarmConnection((int)$fid);
                if (strcasecmp($old_email, $email) !== 0) {
                    $dup = $fp->prepare("SELECT 1 FROM users WHERE EMAIL = ? AND EMAIL <> ?");
                    $dup->execute([$email, $old_email]);
                    if ($dup->fetch()) {
                        echo json_encode(['success' => false, 'message' => 'This email is already used by another account in one of your farms.']);
                        exit;
                    }
                }
                $fp->prepare("UPDATE users SET EMAIL = ?, FULL_NAME = ? WHERE EMAIL = ?")->execute([$email, $full_name, $old_email]);
            } catch (RuntimeException $fe) {
                $farmWarnings[] = (int)$fid; // inactive/unreachable farm: synced on next sign-in
                error_log('[FarmSystem] profile sync skipped for farm #' . $fid . ': ' . $fe->getMessage());
            }
        }

        $stmt = $conn->prepare("UPDATE users SET full_name = ?, email = ? WHERE user_id = ?");
        $stmt->execute([$full_name, $email, $user_id]);

        $_SESSION['full_name'] = $full_name;
        $_SESSION['email']     = $email;
        if (!empty($_SESSION['user']) && strcasecmp($_SESSION['user']['EMAIL'] ?? '', $old_email) === 0) {
            $_SESSION['user']['EMAIL']     = $email;
            $_SESSION['user']['FULL_NAME'] = $full_name;
        }

        echo json_encode(['success' => true, 'message' => 'Profile information updated successfully.']);
    } catch (Exception $e) {
        error_log('[FarmSystem] updateProfile: ' . $e->getMessage());
        echo json_encode(['success' => false, 'message' => 'A database error occurred.']);
    }
    exit;
}

// ────────────────────────────────────────────────────────
// ACTION 2: CHANGE PASSWORD
// ────────────────────────────────────────────────────────
if ($action === 'update_password') {
    $current_password = $data['current_password'] ?? '';
    $new_password = $data['new_password'] ?? '';

    if (empty($current_password) || empty($new_password)) {
        echo json_encode(['success' => false, 'message' => 'Both current and new passwords are required.']);
        exit;
    }

    if (strlen($new_password) < 8) {
        echo json_encode(['success' => false, 'message' => 'New password must be at least 8 characters.']);
        exit;
    }

    try {
        // 1. Fetch the user's current hashed password from the database
        $stmt = $conn->prepare("SELECT password FROM users WHERE user_id = ?");
        $stmt->execute([$user_id]);
        $user = $stmt->fetch(PDO::FETCH_ASSOC);

        if (!$user) {
            echo json_encode(['success' => false, 'message' => 'User not found.']);
            exit;
        }

        // 2. Verify that the "Current Password" they typed actually matches the database
        if (!password_verify($current_password, $user['password'])) {
            echo json_encode(['success' => false, 'message' => 'Incorrect current password.']);
            exit;
        }

        // 3. Hash the new password and update the database
        $new_hashed = password_hash($new_password, PASSWORD_DEFAULT);
        
        $update = $conn->prepare("UPDATE users SET password = ? WHERE user_id = ?");
        $update->execute([$new_hashed, $user_id]);

        echo json_encode(['success' => true, 'message' => 'Password changed successfully!']);
    } catch (Exception $e) {
        echo json_encode(['success' => false, 'message' => 'A database error occurred.']);
    }
    exit;
}

echo json_encode(['success' => false, 'message' => 'Invalid action request.']);
?>