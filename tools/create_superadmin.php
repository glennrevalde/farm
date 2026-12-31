<?php
/**
 * tools/create_superadmin.php — creates (or re-enables) a platform super admin account.
 *
 *   php tools/create_superadmin.php "Full Name" email@example.com "StrongPassword"
 *
 * Use it after importing database/sadmin_farms_clean.sql, or if you are locked out.
 */
if (PHP_SAPI !== 'cli') {
    http_response_code(404);
    exit;
}
require_once __DIR__ . '/../config/Database.php';

if ($argc < 4) {
    fwrite(STDERR, "Usage: php tools/create_superadmin.php \"Full Name\" email@example.com \"Password\"\n");
    exit(1);
}
[$_, $name, $email, $password] = $argv;
if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    fwrite(STDERR, "Invalid e-mail address.\n");
    exit(1);
}
if (strlen($password) < 8) {
    fwrite(STDERR, "Password must be at least 8 characters.\n");
    exit(1);
}

$db   = central_db();
$hash = password_hash($password, PASSWORD_DEFAULT);
$row  = $db->prepare("SELECT user_id FROM users WHERE email = ?");
$row->execute([$email]);
$id = $row->fetchColumn();

if ($id) {
    $db->prepare("UPDATE users SET full_name = ?, password = ?, role = 'superadmin', status = 1, is_global = 1 WHERE user_id = ?")
       ->execute([$name, $hash, $id]);
    echo "Updated user #$id as platform super admin.\n";
} else {
    $db->prepare("INSERT INTO users (full_name, email, password, role, status, is_owner, is_global) VALUES (?, ?, ?, 'superadmin', 1, 0, 1)")
       ->execute([$name, $email, $hash]);
    echo "Created platform super admin #" . $db->lastInsertId() . ".\n";
}
