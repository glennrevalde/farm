<?php
// config/RetrieveEnvironment.php
//
// Loads config/.env exactly once and exposes env_value().
// A small hand-written parser is used instead of parse_ini_file(): parse_ini_file()
// fails on perfectly normal passwords that contain characters such as ! ( ) ^ " ~ { }.
//
// Supported syntax:  KEY=value   KEY="value with spaces"   # comment   ; comment

if (!function_exists('env_load')) {

    function env_load(): array
    {
        static $env = null;
        if ($env !== null) {
            return $env;
        }

        $env  = [];
        $path = __DIR__ . '/.env';
        if (!is_readable($path)) {
            throw new RuntimeException('config/.env was not found. Copy config/.env.example to config/.env and fill in your settings.');
        }

        foreach (file($path, FILE_IGNORE_NEW_LINES) as $line) {
            $line = trim($line);
            if ($line === '' || $line[0] === '#' || $line[0] === ';') {
                continue;
            }
            $pos = strpos($line, '=');
            if ($pos === false) {
                continue;
            }
            $key = trim(substr($line, 0, $pos));
            $val = trim(substr($line, $pos + 1));
            if (strlen($val) >= 2 && ($val[0] === '"' || $val[0] === "'") && substr($val, -1) === $val[0]) {
                $val = substr($val, 1, -1);
            }
            $env[$key] = $val;
        }
        return $env;
    }

    /**
     * Returns the value of a .env key, or $default when the key is missing.
     * An empty value (KEY=) is returned as an empty string, so an empty
     * database password works as expected.
     */
    function env_value($key, $default = null)
    {
        $env = env_load();
        return array_key_exists($key, $env) ? $env[$key] : $default;
    }

    function env_bool($key, $default = false): bool
    {
        $v = env_value($key, null);
        if ($v === null || $v === '') {
            return $default;
        }
        return in_array(strtolower($v), ['1', 'true', 'yes', 'on'], true);
    }
}

// Legacy variables kept for files that still read them directly.
$dbHost    = env_value('DB_HOST', '127.0.0.1');
$dbPort    = env_value('DB_PORT', '3306');
$dbName    = env_value('DB_NAME', 'sadmin_farms');
$dbUser    = env_value('DB_USER', 'root');
$dbPass    = env_value('DB_PASS', '');
$dbCharset = env_value('DB_CHARSET', 'utf8mb4');

if (!defined('FARM_APP_TIMEZONE')) {
    define('FARM_APP_TIMEZONE', env_value('APP_TIMEZONE', 'Asia/Manila'));
    @date_default_timezone_set(FARM_APP_TIMEZONE);
}
