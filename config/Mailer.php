<?php
// config/Mailer.php
// Sends e-mail through the SMTP account configured in config/.env (MAIL_* keys).

require_once __DIR__ . '/RetrieveEnvironment.php';
require_once __DIR__ . '/../vendor/autoload.php';

use PHPMailer\PHPMailer\PHPMailer;

if (!function_exists('send_app_mail')) {
    /**
     * @throws RuntimeException when mail is not configured or sending fails
     */
    function send_app_mail(string $toEmail, string $toName, string $subject, string $html): void
    {
        $user = (string)env_value('MAIL_USERNAME', '');
        $pass = (string)env_value('MAIL_PASSWORD', '');
        if ($user === '' || $pass === '') {
            throw new RuntimeException('Outgoing mail is not configured (MAIL_USERNAME / MAIL_PASSWORD in config/.env).');
        }

        $mail = new PHPMailer(true);
        try {
            $mail->isSMTP();
            $mail->Host       = env_value('MAIL_HOST', 'smtp.gmail.com');
            $mail->SMTPAuth   = true;
            $mail->Username   = $user;
            $mail->Password   = $pass;
            $enc = strtolower((string)env_value('MAIL_ENCRYPTION', 'tls'));
            $mail->SMTPSecure = $enc === 'ssl' ? PHPMailer::ENCRYPTION_SMTPS : PHPMailer::ENCRYPTION_STARTTLS;
            $mail->Port       = (int)env_value('MAIL_PORT', $enc === 'ssl' ? 465 : 587);
            $mail->CharSet    = 'UTF-8';

            $mail->setFrom(env_value('MAIL_FROM_ADDRESS', $user) ?: $user, env_value('MAIL_FROM_NAME', 'GATZ SmartFarm'));
            $mail->addAddress($toEmail, $toName);
            $mail->isHTML(true);
            $mail->Subject = $subject;
            $mail->Body    = $html;
            $mail->AltBody = trim(html_entity_decode(strip_tags($html)));
            $mail->send();
        } catch (Throwable $e) {
            throw new RuntimeException('Mailer error: ' . ($mail->ErrorInfo ?: $e->getMessage()), 0, $e);
        }
    }
}
