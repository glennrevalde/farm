<?php
/**
 * Accounting settings.
 *
 * The accounting module has no database settings of its own: it works in the database of the farm
 * that is open in the farm session (app/FarmBridge.php). The server, port and fallback account come
 * from the farm system's config/.env; each farm's own MySQL account comes from the central
 * database (database_connections), exactly as for the farm pages.
 */
require_once __DIR__ . '/../../config/Database.php';

return [
    'db' => [
        'host'    => (string)env_value('DB_HOST', '127.0.0.1'),
        'port'    => (string)env_value('DB_PORT', '3306'),
        'name'    => '',          // set per request: the active farm's database
        'user'    => (string)env_value('DB_USER', 'root'),
        'pass'    => (string)env_value('DB_PASS', ''),
        'charset' => 'utf8mb4',
    ],
    'app' => [
        'name'        => 'Accounting',
        'timezone'    => (string)env_value('APP_TIMEZONE', 'Asia/Manila'),
        'currency'    => '₱',
        'debug'       => env_bool('APP_DEBUG', false),
        // uploaded receipts are kept per farm under storage/farms/fNNN/receipts (see Tenant::storage)
        'upload_dir'  => null,
    ],
];
