<?php
// globalxadminzportal/saveClientFarm.php
//
// Creates a new farm (company):
//   1. a new MySQL database built from database/tenant_schema.sql
//   2. a dedicated MySQL account for that database (recorded in database_connections)
//   3. the owner's account inside the farm database with full permissions
//   4. the farm, connection and owner assignment rows in the central database
// Everything is rolled back if a step fails.
//
// GET  ?action=check_db&db_name=x  → {available: bool}
// POST {farm_name, db_name, owner_email, owner_phone} (JSON)

ini_set('display_errors', '0');
header('Content-Type: application/json');

session_start();
require_once __DIR__ . '/../config/SadminConnection.php';
require_once __DIR__ . '/../config/FarmConnection.php';
portal_refresh_session($conn); // signs out disabled accounts, refreshes role flags
require_once __DIR__ . '/checkAuth.php';
requireGlobalAdmin();

require_once __DIR__ . '/../config/SqlRunner.php';
require_once __DIR__ . '/../config/FarmMigrator.php';

$master = master_db_credentials();

function db_name_available(PDO $conn, string $db_name): bool
{
    $stmt = $conn->prepare("SELECT SCHEMA_NAME FROM INFORMATION_SCHEMA.SCHEMATA WHERE SCHEMA_NAME = ?");
    $stmt->execute([$db_name]);
    if ($stmt->fetch()) {
        return false;
    }
    $stmt2 = $conn->prepare("SELECT db_key FROM database_connections WHERE db_name = ? LIMIT 1");
    $stmt2->execute([$db_name]);
    return !$stmt2->fetch();
}

// ============================================================================
// ACTION 1: LIVE DATABASE NAME AVAILABILITY CHECK (GET)
// ============================================================================
if ($_SERVER['REQUEST_METHOD'] === 'GET' && ($_GET['action'] ?? '') === 'check_db') {
    $db_name = trim($_GET['db_name'] ?? '');
    if (!preg_match('/^[a-z0-9_]{3,64}$/', $db_name)) {
        echo json_encode(['available' => false]);
        exit;
    }
    try {
        echo json_encode(['available' => db_name_available($conn, $db_name)]);
    } catch (Exception $e) {
        echo json_encode(['available' => false]);
    }
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    echo json_encode(['success' => false, 'message' => 'Invalid request method.']);
    exit;
}

// ============================================================================
// ACTION 2: PROVISION NEW FARM & ASSIGN EXISTING OWNER (POST)
// ============================================================================
$data = json_decode(file_get_contents('php://input'), true);
if (!is_array($data)) {
    echo json_encode(['success' => false, 'message' => 'Invalid JSON payload.']);
    exit;
}

$farm_name   = trim($data['farm_name']   ?? '');
$db_name     = trim($data['db_name']     ?? '');
$owner_email = trim($data['owner_email'] ?? '');
$owner_phone = trim($data['owner_phone'] ?? '');

if ($farm_name === '' || $db_name === '' || $owner_email === '') {
    echo json_encode(['success' => false, 'message' => 'Farm Name, Database Name, and Owner Email are required.']);
    exit;
}
if (!preg_match('/^[a-z0-9_]{3,64}$/', $db_name)) {
    echo json_encode(['success' => false, 'message' => 'Invalid database name format.']);
    exit;
}
if (in_array($db_name, ['mysql', 'information_schema', 'performance_schema', 'sys', 'phpmyadmin', 'test', env_value('DB_NAME', 'sadmin_farms')], true)) {
    echo json_encode(['success' => false, 'message' => 'That database name is reserved.']);
    exit;
}

$schemaFile = __DIR__ . '/../database/tenant_schema.sql';
if (!is_readable($schemaFile)) {
    echo json_encode(['success' => false, 'message' => 'database/tenant_schema.sql is missing on the server.']);
    exit;
}

$db_created   = false;
$user_created = false;
$db_user      = null;
$user_host    = preg_replace('/[^A-Za-z0-9_.%:-]/', '', (string)env_value('TENANT_DB_USER_HOST', 'localhost')) ?: 'localhost';

try {
    if (!db_name_available($conn, $db_name)) {
        throw new Exception("Database '$db_name' is already taken.");
    }

    // Owner must already be registered and approved
    $checkEmail = $conn->prepare("SELECT user_id, full_name, email, password, phone_no, role, status FROM users WHERE email = ? LIMIT 1");
    $checkEmail->execute([$owner_email]);
    $owner = $checkEmail->fetch(PDO::FETCH_ASSOC);
    if (!$owner) {
        throw new Exception("User not found. Please ensure the client is registered in the central system before creating a farm for them.");
    }
    if ((int)$owner['status'] !== 1) {
        throw new Exception("This user's account is not yet active. Approve their registration first via the Verification page.");
    }
    if ($owner_phone !== '' && empty($owner['phone_no'])) {
        $owner['phone_no'] = $owner_phone;
    }
    $owner_user_id = (int)$owner['user_id'];

    // Unique, human-friendly invite code (e.g. FP-3A9F1C)
    $codeCheck = $conn->prepare("SELECT 1 FROM farms WHERE farm_code = ?");
    do {
        $farm_code = 'FP-' . strtoupper(bin2hex(random_bytes(3)));
        $codeCheck->execute([$farm_code]);
    } while ($codeCheck->fetch());

    // MySQL 5.5 limits user names to 16 characters: 12 + '_' + 3
    $db_key  = 'farm_' . bin2hex(random_bytes(6));
    $db_user = substr($db_name, 0, 12) . '_' . random_int(100, 999);
    $db_pass = bin2hex(random_bytes(8));

    // ── Database + dedicated account ──────────────────────────────────────────
    $conn->exec("CREATE DATABASE `$db_name` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci");
    $db_created = true;

    $conn->exec("CREATE USER '$db_user'@'$user_host' IDENTIFIED BY '$db_pass'");
    $user_created = true;
    $conn->exec("GRANT ALL PRIVILEGES ON `$db_name`.* TO '$db_user'@'$user_host'");
    $conn->exec("FLUSH PRIVILEGES");

    // ── Schema + owner account inside the farm database ──────────────────────
    try {
        $tenant = db_connect($master['host'], $master['port'], $db_name, $master['user'], $master['pass']);
        run_sql_script($tenant, file_get_contents($schemaFile));
        ensureTenantUser($tenant, $owner, 4, true, true);
        // the accounting books of the new farm carry the farm's name (Accounting > Company Information)
        $tenant->prepare("INSERT INTO settings (setting_key, setting_value) VALUES ('company_name', ?)
                          ON DUPLICATE KEY UPDATE setting_value = VALUES(setting_value)")->execute([mb_substr($farm_name, 0, 150)]);
        $tenant = null;
    } catch (PDOException $e) {
        error_log('[FarmSystem] farm schema creation failed: ' . $e->getMessage());
        throw new Exception("Creating the farm database failed: " . $e->getMessage());
    }

    // ── Central records ───────────────────────────────────────────────────────
    $conn->beginTransaction();

    $conn->prepare("UPDATE users SET is_owner = 1 WHERE user_id = ?")->execute([$owner_user_id]);

    $conn->prepare("INSERT INTO farms (farm_name, owner_id, farm_status, farm_code, db_key) VALUES (?, ?, 1, ?, ?)")
         ->execute([$farm_name, $owner_user_id, $farm_code, $db_key]);
    $farm_id = (int)$conn->lastInsertId();

    $conn->prepare("INSERT INTO database_connections (db_key, db_name, db_host, db_user, db_pass, db_port) VALUES (?, ?, ?, ?, ?, ?)")
         ->execute([$db_key, $db_name, $master['host'], $db_user, $db_pass, (int)$master['port']]);
    // a farm made from the current database/tenant_schema.sql is already at the latest version (tools/migrate.php)
    try {
        $conn->prepare("UPDATE database_connections SET schema_version = ?, schema_updated_at = NOW() WHERE db_key = ?")
             ->execute([FarmMigrator::VERSION, $db_key]);
    } catch (PDOException $e) {
        // the central database has not been updated yet (tools/migrate.php adds these columns)
    }

    $conn->prepare("INSERT INTO assigned_farms (user_id, farm_id) VALUES (?, ?)")->execute([$owner_user_id, $farm_id]);

    $conn->commit();

    echo json_encode([
        'success'   => true,
        'message'   => 'Farm database provisioned successfully.',
        'farm_code' => $farm_code,
        'db_name'   => $db_name,
        'farm_id'   => $farm_id,
    ]);

} catch (Exception $e) {
    if ($conn->inTransaction()) {
        $conn->rollBack();
    }
    // Undo DDL (MySQL 5.5 has no DROP USER IF EXISTS)
    if ($user_created && $db_user) {
        try { $conn->exec("DROP USER '$db_user'@'$user_host'"); } catch (Exception $ce) { error_log('[FarmSystem] cleanup user: ' . $ce->getMessage()); }
        try { $conn->exec("FLUSH PRIVILEGES"); } catch (Exception $ce) {}
    }
    if ($db_created) {
        try { $conn->exec("DROP DATABASE IF EXISTS `$db_name`"); } catch (Exception $ce) { error_log('[FarmSystem] cleanup db: ' . $ce->getMessage()); }
    }
    echo json_encode(['success' => false, 'message' => $e->getMessage()]);
}
