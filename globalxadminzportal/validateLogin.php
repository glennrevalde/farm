<?php
// globalxadminzportal/validateLogin.php
//
// Central sign-in (AJAX, JSON). Verifies the account in sadmin_farms.users and decides
// where the user goes next:
//   - platform super admin (is_global = 1)            → farm_page.php
//   - farm owners / superadmins, or users with 0 or 2+ farms → my_farms.php (farm picker)
//   - users with exactly one farm                     → straight into that farm

session_start();
ini_set('display_errors', '0');
header('Content-Type: application/json');

require_once __DIR__ . '/../config/SadminConnection.php';
require_once __DIR__ . '/../config/FarmConnection.php';

set_exception_handler(function ($e) {
    error_log('[FarmSystem] validateLogin: ' . $e->getMessage());
    echo json_encode(['success' => false, 'message' => 'Sign-in failed because of a server error. Please try again.']);
    exit;
});

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    echo json_encode(['success' => false, 'message' => 'Invalid request method.']);
    exit;
}

// Accepts JSON or regular form posts
$data = json_decode(file_get_contents('php://input'), true);
if (!is_array($data)) {
    $data = $_POST;
}

$email    = trim($data['email'] ?? '');
$password = (string)($data['password'] ?? '');

if ($email === '' || $password === '') {
    echo json_encode(['success' => false, 'message' => 'Email and password are required.']);
    exit;
}

$stmt = $conn->prepare("
    SELECT user_id, full_name, email, password, role, status, phone_no, is_global, is_owner
    FROM   users
    WHERE  email = ?
    LIMIT  1
");
$stmt->execute([$email]);
$user = $stmt->fetch(PDO::FETCH_ASSOC);

if (!$user || !password_verify($password, $user['password'])) {
    echo json_encode(['success' => false, 'message' => 'Invalid email or password.']);
    exit;
}
if ((int)$user['status'] === 0) {
    echo json_encode(['success' => false, 'message' => 'Your account is pending approval.']);
    exit;
}
if ((int)$user['status'] !== 1) {
    echo json_encode(['success' => false, 'message' => 'Account disabled. Contact your administrator.']);
    exit;
}

// Upgrade old password hashes transparently
if (password_needs_rehash($user['password'], PASSWORD_DEFAULT)) {
    $conn->prepare("UPDATE users SET password = ? WHERE user_id = ?")
         ->execute([password_hash($password, PASSWORD_DEFAULT), $user['user_id']]);
}

$uid   = (int)$user['user_id'];
$farms = user_active_farms($conn, $uid);

// Fresh session for the new login (drops anything left from a previous user/farm)
$_SESSION = [];
if (session_status() === PHP_SESSION_ACTIVE) {
    session_regenerate_id(true);
}

$_SESSION['user_id']    = $uid;
$_SESSION['full_name']  = $user['full_name'];
$_SESSION['email']      = $user['email'];
$_SESSION['role']       = $user['role'];
$_SESSION['status']     = (int)$user['status'];
$_SESSION['is_global']  = (int)$user['is_global'];
$_SESSION['is_owner']   = (int)$user['is_owner'];
$_SESSION['phone_no']   = $user['phone_no'];
$_SESSION['farm_ids']   = array_map('intval', array_column($farms, 'farm_id'));
$_SESSION['farm_count'] = count($farms);

$redirect = 'my_farms.php';

if ((int)$user['is_global'] === 1) {
    $redirect = 'farm_page.php';
} elseif (count($farms) === 1 && (int)$user['is_owner'] !== 1 && $user['role'] !== 'superadmin') {
    // Exactly one farm: open it directly
    $r = activateFarmSession($conn, $uid, (int)$farms[0]['farm_id']);
    if ($r['ok']) {
        $redirect = $r['redirect'];
    } else {
        // Keep the portal login; the farm picker shows why the farm could not be opened
        $_SESSION['portal_notice'] = $r['message'];
        $redirect = 'my_farms.php';
    }
}

echo json_encode([
    'success'  => true,
    'message'  => 'Login successful.',
    'role'     => $user['role'],
    'redirect' => $redirect,
]);
