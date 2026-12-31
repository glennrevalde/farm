<?php
declare(strict_types=1);

require_once __DIR__ . '/init.php';

error_reporting(E_ALL);
ini_set('display_errors', $GLOBALS['CONFIG']['app']['debug'] ? '1' : '0');

// The accounting pages share the farm system's session: the farm, the person and their sign-in come from it.
if (PHP_SAPI !== 'cli' && session_status() !== PHP_SESSION_ACTIVE) {
    session_start();
}

set_exception_handler(function (Throwable $e): void {
    if (DB::inTransaction()) {
        DB::rollBack();
    }
    error_log((string)$e);
    if (PHP_SAPI === 'cli') {
        fwrite(STDERR, (string)$e . PHP_EOL);
        exit(1);
    }
    $debug = (bool)$GLOBALS['CONFIG']['app']['debug'];
    $msg = $debug ? (string)$e
        : ($e instanceof PDOException ? 'A database error occurred. The details are in the server\'s error log.' : $e->getMessage());
    // the farm system's own error page (or JSON for fetch requests)
    app_abort($msg, 500);
});

// Which farm this request works for, and so which farm database every module uses (app/FarmBridge.php):
// the farm open in the farm session, checked by the farm system first. Command-line tools open a farm themselves.
if (PHP_SAPI !== 'cli') {
    FarmBridge::bootWeb();
}
