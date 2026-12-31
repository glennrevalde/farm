<?php
// globalxadminzportal/forgotPassword.php
// Step 1 of the password reset: e-mails a 6-digit code valid for 15 minutes.
ini_set('display_errors', '0');
header('Content-Type: application/json');

require_once __DIR__ . '/../config/SadminConnection.php';
require_once __DIR__ . '/../config/Mailer.php';

$data  = json_decode(file_get_contents('php://input'), true);
$email = trim(is_array($data) ? ($data['email'] ?? '') : '');

if ($email === '' || !filter_var($email, FILTER_VALIDATE_EMAIL)) {
    echo json_encode(['success' => false, 'message' => 'Please enter a valid email address.']);
    exit;
}

$generic = ['success' => true, 'message' => 'If your email is registered, a reset code has been sent.'];

try {
    $stmt = $conn->prepare("SELECT user_id, full_name, status FROM users WHERE email = ? LIMIT 1");
    $stmt->execute([$email]);
    $user = $stmt->fetch(PDO::FETCH_ASSOC);

    // Do not reveal whether the address exists
    if (!$user || (int)$user['status'] === -1) {
        echo json_encode($generic);
        exit;
    }

    $otp     = str_pad((string)random_int(0, 999999), 6, '0', STR_PAD_LEFT);
    $expires = date('Y-m-d H:i:s', time() + 15 * 60);

    $conn->prepare("UPDATE users SET reset_token = ?, reset_expires = ? WHERE user_id = ?")
         ->execute([password_hash($otp, PASSWORD_DEFAULT), $expires, $user['user_id']]);
    try {
        $conn->prepare("UPDATE users SET reset_attempts = 0 WHERE user_id = ?")->execute([$user['user_id']]);
    } catch (PDOException $e) { /* column added by tools/migrate.php; optional */ }

    $name = htmlspecialchars($user['full_name'], ENT_QUOTES, 'UTF-8');
    send_app_mail($email, $user['full_name'], 'GATZ SmartFarm - Password Reset Code', "
        <div style='font-family: Arial, sans-serif; max-width: 500px; margin: 0 auto; padding: 20px; border: 1px solid #ddd; border-radius: 8px;'>
            <h2 style='color: #059669;'>Password Reset Request</h2>
            <p>Hello {$name},</p>
            <p>We received a request to reset your GATZ SmartFarm password. Use the code below to proceed.</p>
            <div style='text-align: center; margin: 30px 0;'>
                <span style='font-size: 24px; font-weight: bold; background: #f3f4f6; padding: 10px 20px; border-radius: 6px; letter-spacing: 5px; color: #000;'>{$otp}</span>
            </div>
            <p style='color: #6b7280; font-size: 12px;'>This code will expire in 15 minutes. If you did not request this, please ignore this email.</p>
        </div>
    ");

    echo json_encode(['success' => true, 'message' => 'Reset code sent successfully to your email.']);

} catch (RuntimeException $e) {
    error_log('[FarmSystem] forgotPassword: ' . $e->getMessage());
    echo json_encode(['success' => false, 'message' => 'The reset code could not be sent. Please try again later or contact your administrator.']);
} catch (Throwable $e) {
    error_log('[FarmSystem] forgotPassword: ' . $e->getMessage());
    echo json_encode(['success' => false, 'message' => 'A system error occurred. Please try again.']);
}
