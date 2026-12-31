<?php
// security/checkRole.php
// Minimum farm role check (USER_TYPE: 1 New User, 2 Employee, 3 Admin, 4 Super Admin).
// Used by pages in views/ and endpoints in process/, so redirects use absolute paths
// (a relative 'unauthorized.php' pointed to a missing process/unauthorized.php).

function checkRole($allowedRoles) {
    $base = function_exists('app_base_path') ? app_base_path() : '/FarmSystem/';

    if (!isset($_SESSION['user'])) {
        $target = $base . 'globalxadminzportal/login.php';
    } elseif ((int)$_SESSION['user']['USER_TYPE'] < (int)$allowedRoles) {
        $target = $base . ((int)$_SESSION['user']['USER_TYPE'] === 1 ? 'views/new_user.php' : 'views/unauthorized.php');
    } else {
        return;
    }

    if (function_exists('app_is_json_request') && app_is_json_request()) {
        if (!headers_sent()) {
            http_response_code(403);
            header('Content-Type: application/json');
        }
        echo json_encode(['success' => false, 'status' => 'error', 'message' => 'You do not have permission to do this.']);
        exit();
    }
    echo '<script>window.location.href=' . json_encode($target) . '</script>';
    exit();
}
