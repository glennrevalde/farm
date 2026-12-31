<?php
// config/Connection.php
//
// Farm-app database connection. Every page in views/ and process/
// includes this file and gets $conn = PDO for the farm the user selected in the portal
// (globalxadminzportal/my_farms.php).
//
// On each request the active farm is validated (see farm_session_verify()):
//   - the portal login must still be valid,
//   - the user must still be assigned to the farm and the farm must be active,
//   - the farm account (tenant users row) must be active.
// Requests that fail are sent back to the portal (HTML) or receive a JSON error (AJAX).

require_once __DIR__ . '/FarmConnection.php';

if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

// Included more than once in the same request (e.g. by a page and by a helper) → reuse.
if (isset($GLOBALS['__farm_pdo']) && $GLOBALS['__farm_pdo'] instanceof PDO) {
    $conn = $GLOBALS['__farm_pdo'];
    return;
}

farm_session_verify();

try {
    $conn = getFarmConnection((int)$_SESSION['active_farm']['farm_id']);
} catch (Throwable $e) {
    error_log('[FarmSystem] ' . $e->getMessage() . ($e->getPrevious() ? ' — ' . $e->getPrevious()->getMessage() : ''));
    app_abort($e->getMessage() . ' Please choose another farm or try again later.', 503, app_base_path() . 'globalxadminzportal/my_farms.php');
}

$GLOBALS['__farm_pdo'] = $conn;
