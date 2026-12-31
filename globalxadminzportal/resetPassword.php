<?php
// globalxadminzportal/resetPassword.php
// Step 2 of the password reset: checks the e-mailed code and sets the new password.
ini_set('display_errors', '0');
header('Content-Type: application/json');

require_once __DIR__ . '/../config/SadminConnection.php';

const RESET_MAX_ATTEMPTS = 5;

$data = json_decode(file_get_contents('php://input'), true);
if (!is_array($data)) $data = [];

$email    = trim($data['email'] ?? '');
$otp      = trim($data['otp'] ?? '');
$password = (string)($data['password'] ?? '');

if ($email === '' || $otp === '' || $password === '') {
    echo json_encode(['success' => false, 'message' => 'All fields are required.']);
    exit;
}
if (strlen($password) < 8) {
    echo json_encode(['success' => false, 'message' => 'Password must be at least 8 characters long.']);
    exit;
}

try {
    $stmt = $conn->prepare("SELECT * FROM users WHERE email = ? LIMIT 1");
    $stmt->execute([$email]);
    $user = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$user || empty($user['reset_token'])) {
        echo json_encode(['success' => false, 'message' => 'Invalid or expired reset code.']);
        exit;
    }

    $hasAttempts = array_key_exists('reset_attempts', $user);
    if ($hasAttempts && (int)$user['reset_attempts'] >= RESET_MAX_ATTEMPTS) {
        $conn->prepare("UPDATE users SET reset_token = NULL, reset_expires = NULL WHERE user_id = ?")->execute([$user['user_id']]);
        echo json_encode(['success' => false, 'message' => 'Too many wrong codes. Please request a new one.']);
        exit;
    }

    if (strtotime((string)$user['reset_expires']) < time()) {
        echo json_encode(['success' => false, 'message' => 'Reset code has expired. Please request a new one.']);
        exit;
    }

    // Codes are stored hashed; plain 6-digit codes from older versions are still accepted
    $token = (string)$user['reset_token'];
    $valid = (strlen($token) > 20) ? password_verify($otp, $token) : hash_equals($token, $otp);
    if (!$valid) {
        if ($hasAttempts) {
            $conn->prepare("UPDATE users SET reset_attempts = reset_attempts + 1 WHERE user_id = ?")->execute([$user['user_id']]);
        }
        echo json_encode(['success' => false, 'message' => 'Invalid reset code.']);
        exit;
    }

    $conn->prepare("UPDATE users SET password = ?, reset_token = NULL, reset_expires = NULL WHERE user_id = ?")
         ->execute([password_hash($password, PASSWORD_DEFAULT), $user['user_id']]);
    if ($hasAttempts) {
        $conn->prepare("UPDATE users SET reset_attempts = 0 WHERE user_id = ?")->execute([$user['user_id']]);
    }

    echo json_encode(['success' => true, 'message' => 'Password has been reset successfully. You can now log in.']);

} catch (Throwable $e) {
    error_log('[FarmSystem] resetPassword: ' . $e->getMessage());
    echo json_encode(['success' => false, 'message' => 'A system error occurred.']);
}
