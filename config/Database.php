<?php
// config/Database.php
//
// Low-level connection helpers shared by the portal (central DB) and the farm app (tenant DBs).
//   central_db()          → PDO for the central "sadmin_farms" database (credentials from config/.env)
//   db_connect(...)       → open any MySQL PDO connection with the project's standard options
//   master_db_credentials → the server-level account from .env (used for provisioning / fallback)
//   app_is_json_request() → true when the caller expects JSON (fetch/AJAX) instead of an HTML page
//   app_abort()           → stop with a friendly message (JSON or HTML) without leaking internals

require_once __DIR__ . '/RetrieveEnvironment.php';

// Errors go to the PHP error log; they are only shown on screen when APP_DEBUG=true.
ini_set('log_errors', '1');
ini_set('display_errors', env_bool('APP_DEBUG', false) ? '1' : '0');

if (!function_exists('db_connect')) {

    function db_connect(string $host, $port, string $dbname, string $user, string $pass, string $charset = 'utf8mb4'): PDO
    {
        $port = (int)($port ?: 3306);
        $dsn  = "mysql:host={$host};port={$port};dbname={$dbname};charset={$charset}";
        return new PDO($dsn, $user, $pass, [
            PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES   => false,
        ]);
    }

    function master_db_credentials(): array
    {
        return [
            'host'    => env_value('DB_HOST', '127.0.0.1'),
            'port'    => env_value('DB_PORT', '3306'),
            'user'    => env_value('DB_USER', 'root'),
            'pass'    => env_value('DB_PASS', ''),
            'charset' => env_value('DB_CHARSET', 'utf8mb4'),
        ];
    }

    function central_db(): PDO
    {
        static $pdo = null;
        if ($pdo instanceof PDO) {
            return $pdo;
        }
        $m = master_db_credentials();
        try {
            $pdo = db_connect($m['host'], $m['port'], env_value('DB_NAME', 'sadmin_farms'), $m['user'], $m['pass'], $m['charset']);
        } catch (PDOException $e) {
            error_log('[FarmSystem] central DB connection failed: ' . $e->getMessage());
            app_abort('The system database is not reachable right now. Please try again in a moment.', 503);
        }
        return $pdo;
    }

    function app_is_json_request(): bool
    {
        if (PHP_SAPI === 'cli') {
            return false;
        }
        $accept = $_SERVER['HTTP_ACCEPT'] ?? '';
        if (!empty($_SERVER['HTTP_X_REQUESTED_WITH'])) {
            return true;
        }
        if (stripos($accept, 'application/json') !== false) {
            return true;
        }
        // Browser page navigations always advertise text/html; fetch() sends */* by default.
        return stripos($accept, 'text/html') === false;
    }

    function app_debug(): bool
    {
        return env_bool('APP_DEBUG', false);
    }

    /**
     * Stops the request with a user-friendly message.
     * $redirect (optional) is used for HTML requests instead of printing a page.
     */
    function app_abort(string $message, int $status = 400, ?string $redirect = null): void
    {
        while (ob_get_level() > 0) {
            @ob_end_clean();
        }
        if (PHP_SAPI === 'cli') {
            fwrite(STDERR, $message . PHP_EOL);
            exit(1);
        }
        if (app_is_json_request()) {
            if (!headers_sent()) {
                http_response_code($status);
                header('Content-Type: application/json');
            }
            echo json_encode(['success' => false, 'status' => 'error', 'message' => $message]);
            exit;
        }
        if ($redirect !== null && !headers_sent()) {
            header('Location: ' . $redirect);
            exit;
        }
        if (!headers_sent()) {
            http_response_code($status);
            header('Content-Type: text/html; charset=utf-8');
        }
        $msg = htmlspecialchars($message, ENT_QUOTES, 'UTF-8');
        echo '<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">'
           . '<title>GATZ SmartFarm</title><style>body{margin:0;min-height:100vh;display:flex;align-items:center;justify-content:center;'
           . 'background:#080f1a;color:#e2e8f0;font-family:system-ui,-apple-system,Segoe UI,Roboto,sans-serif;padding:16px}'
           . '.box{max-width:440px;width:100%;background:#0f172a;border:1px solid rgba(255,255,255,.08);border-radius:14px;padding:28px;'
           . 'box-shadow:0 20px 40px rgba(0,0,0,.35)}h1{font-size:1.1rem;margin:0 0 10px;color:#10b981}p{margin:0 0 20px;line-height:1.5;color:#94a3b8}'
           . 'a{color:#10b981;font-weight:600;text-decoration:none}</style></head><body><div class="box"><h1>Something needs your attention</h1>'
           . '<p>' . $msg . '</p><a href="/' . ltrim(app_base_path(), '/') . 'globalxadminzportal/login.php">Back to the portal</a></div></body></html>';
        exit;
    }

    /** Web path of the project root (e.g. "/FarmSystem/"), derived from this file's location. */
    function app_base_path(): string
    {
        $docRoot = isset($_SERVER['DOCUMENT_ROOT']) ? realpath($_SERVER['DOCUMENT_ROOT']) : false;
        $project = realpath(__DIR__ . '/..');
        if ($docRoot && $project && strpos($project, $docRoot) === 0) {
            $rel = str_replace('\\', '/', substr($project, strlen($docRoot)));
            return rtrim($rel, '/') . '/';
        }
        return '/FarmSystem/';
    }
}
