<?php
// security/checkAccess.php
//
// Permission checks for the farm app. Permissions are the columns of the farm's
// access_control table (labels in config/PageList.php). USER_TYPE 4 (farm Super Admin)
// always passes.
//
//   checkAccess('key')            pages: shows "access denied" and returns to the dashboard
//   hasAccess('key')              returns 1/0, never stops the request
//   requireAccess(['a','b'])      endpoints: JSON 403 for AJAX, alert + redirect for forms
//   requireFarmMember()           read-only lookups shared by many pages (any activated farm user)
//   requireSuperAdmin()           endpoints/pages reserved for farm Super Admins (USER_TYPE 4)

if (!function_exists('checkAccess')) {

    function access_current_user(): array
    {
        if (session_status() === PHP_SESSION_NONE) {
            session_start();
        }
        return [
            (int)($_SESSION['user']['USER_ID'] ?? 0),
            (int)($_SESSION['user']['USER_TYPE'] ?? 0),
        ];
    }

    /** Raw permission lookup. Returns true/false; unknown permission keys are treated as "no access". */
    function access_lookup(string $column_name): bool
    {
        global $conn;
        [$user_id, $role_id] = access_current_user();

        if ($user_id === 0) {
            return false;
        }
        if ($role_id === 4) {
            return true;
        }
        if (!preg_match('/^[a-zA-Z0-9_]+$/', $column_name) || !($conn instanceof PDO)) {
            return false;
        }

        static $cache = [];
        $key = $user_id . ':' . $column_name;
        if (array_key_exists($key, $cache)) {
            return $cache[$key];
        }
        try {
            $stmt = $conn->prepare("SELECT `$column_name` FROM access_control WHERE user_id = ?");
            $stmt->execute([$user_id]);
            $cache[$key] = (bool)$stmt->fetchColumn();
        } catch (PDOException $e) {
            // Column missing in this farm's database (run tools/migrate.php) → deny, but log it
            error_log("[FarmSystem] permission '$column_name' is not available in this farm database: " . $e->getMessage());
            $cache[$key] = false;
        }
        return $cache[$key];
    }

    function access_denied(string $message): void
    {
        while (ob_get_level() > 0) {
            @ob_end_clean();
        }
        $wantsJson = function_exists('app_is_json_request') ? app_is_json_request()
            : (stripos($_SERVER['HTTP_ACCEPT'] ?? '', 'text/html') === false);
        if ($wantsJson) {
            if (!headers_sent()) {
                http_response_code(403);
                header('Content-Type: application/json');
            }
            echo json_encode(['success' => false, 'status' => 'error', 'message' => $message]);
            exit;
        }
        $msg = json_encode($message);
        echo "<script>alert($msg); window.location.href = '../views/admin_dashboard.php';</script>";
        exit;
    }

    /** Page guard: stops the page when the permission is missing. */
    function checkAccess($column_name)
    {
        if (!access_lookup((string)$column_name)) {
            access_denied('ACCESS DENIED: You do not have permission to access this module.');
        }
        return true;
    }

    /** Returns 1 when the current user has the permission, 0 otherwise. */
    function hasAccess($column_name)
    {
        return access_lookup((string)$column_name) ? 1 : 0;
    }

    /** Endpoint guard: passes when the user has ANY of the given permissions. */
    function requireAccess($columns): void
    {
        foreach ((array)$columns as $c) {
            if (access_lookup((string)$c)) {
                return;
            }
        }
        access_denied('You do not have permission to perform this action.');
    }

    /** Any activated farm user (not a "New User" waiting for permissions). For read-only lookups. */
    function requireFarmMember(): void
    {
        [$user_id, $role_id] = access_current_user();
        if ($user_id === 0 || $role_id < 2) {
            access_denied('Your account has no permissions in this farm yet.');
        }
    }

    /** Reserved for farm Super Admins (USER_TYPE 4). */
    function requireSuperAdmin(): void
    {
        [, $role_id] = access_current_user();
        if ($role_id !== 4) {
            access_denied('Only a farm Super Admin can perform this action.');
        }
    }
}
