<?php
declare(strict_types=1);

/**
 * Knows whether this farm's database has the accounting tables the program files need. index.php stops
 * with instructions while it has not, so nobody works on a half-upgraded database.
 *
 * Farm databases are brought up to date by the farm system (tools/migrate.php, or Admin Portal > Farm Dashboard >
 * Update Databases), which creates the accounting tables and records the version in settings.farm_books_schema.
 */
final class Schema
{
    /** The accounting schema version these program files need (see tools/migrate.php in the farm system) */
    public const VERSION = 1;

    private const FLAG = 'acct_schema_ok_v1';

    /**
     * name => one cheap probe; pending when the query fails or does not give back what is expected.
     */
    private const MIGRATIONS = [
        'tools/migrate.php' =>
            ["SELECT (SELECT COUNT(farm_user_id) FROM acct_users WHERE 1 = 0)
                   + (SELECT COUNT(farm_location_id) FROM sites WHERE 1 = 0)
                   + (SELECT COUNT(*) FROM settings WHERE setting_key = 'farm_books_schema' AND setting_value = '1')", 1],
    ];

    private static ?array $pending = null;

    public static function flush(): void
    {
        self::$pending = null;
    }

    /** Upgrade scripts still to be run on this request's database, oldest first (empty = up to date) */
    public static function pending(): array
    {
        if (self::$pending !== null) {
            return self::$pending;
        }
        // remembered per database: a Super Admin moves between companies in one session
        $flag = self::FLAG . ':' . DB::databaseName();
        $inSession = session_status() === PHP_SESSION_ACTIVE;
        if ($inSession && !empty($_SESSION[$flag])) {
            return self::$pending = [];
        }
        $out = self::pendingWith(fn(string $sql) => DB::value($sql));
        if (!$out && $inSession) {
            $_SESSION[$flag] = 1;
        }
        return self::$pending = $out;
    }

    /** Upgrade scripts still to be run on another company's database (the platform's update page) */
    public static function pendingOn(Sql $db): array
    {
        return self::pendingWith(fn(string $sql) => $db->value($sql));
    }

    /** @return string[] every upgrade script the program knows, oldest first */
    public static function files(): array
    {
        return array_keys(self::MIGRATIONS);
    }

    private static function pendingWith(callable $value): array
    {
        $out = [];
        foreach (self::MIGRATIONS as $file => $probe) {
            [$sql, $want] = is_array($probe) ? $probe : [$probe, null];
            try {
                $got = $value($sql);
                if ($want !== null && (int)$got !== (int)$want) {
                    $out[] = $file;
                }
            } catch (Throwable $e) {
                $out[] = $file;
            }
        }
        return $out;
    }

    public static function ready(): bool
    {
        return !self::pending();
    }
}
