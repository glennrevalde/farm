<?php
declare(strict_types=1);

/**
 * Which farm this request works for, and so which farm database every module reads and writes.
 *
 * Inside the farm system every farm is one company of the books. The farm is never taken from the
 * address, a form or a cookie: it is the farm open in the farm session, validated on every request by
 * the farm system (config/FarmConnection.php: farm_session_verify) before FarmBridge switches the
 * database on here.
 *
 * Full authority inside a farm's books (every page, whatever the roles say) belongs to the farm's owner
 * and to the farm's Super Admins (farm user type 4).
 */
final class Tenant
{
    private static ?array $company = null;
    private static array $authority = [];

    /** Switches every module to this farm's database (FarmBridge calls this, and only it) */
    public static function useFarm(array $farm, callable $connector): void
    {
        DB::useFarm((string)$farm['db_name'], $connector);
        self::$company = [
            'id'          => (int)$farm['farm_id'],
            'name'        => (string)$farm['farm_name'],
            'db_name'     => (string)$farm['db_name'],
            'farm_code'   => (string)($farm['farm_code'] ?? ''),
            'owner_email' => (string)($farm['owner_email'] ?? ''),
            'status'      => 'active',
            'is_primary'  => 0,
        ];
        self::$authority = [];
        Settings::flush();
        Access::reset();
        Auth::flush();
        Schema::flush();
        Logo::flush();
    }

    // ------------------------------------------------------------------ the session's farm

    /** The platform's multi-company pages are not used inside the farm system */
    public static function isMulti(): bool
    {
        return false;
    }

    public static function company(): ?array
    {
        return self::$company;
    }

    public static function id(): ?int
    {
        return self::$company ? (int)self::$company['id'] : null;
    }

    /** Every farm keeps its own files (storage/farms/fNNN) */
    public static function isPrimary(): bool
    {
        return false;
    }

    public static function platformSession(): bool
    {
        return false;
    }

    /**
     * The user has full authority in this farm's books: the farm's owner, or a Super Admin of the farm
     * (farm user type 4, the farm role that bypasses every permission check).
     */
    public static function isOwner(?int $userId = null): bool
    {
        if (!self::$company) {
            return false;
        }
        $userId ??= Auth::id();
        if ($userId === null) {
            return false;
        }
        if (!array_key_exists($userId, self::$authority)) {
            $row = DB::row('SELECT fu.USER_TYPE, fu.EMAIL, fu.IS_ACTIVE FROM acct_users a JOIN users fu ON fu.USER_ID = a.farm_user_id WHERE a.id = :id',
                ['id' => $userId]);
            $owner = strtolower(trim((string)self::$company['owner_email']));
            self::$authority[$userId] = $row !== null && (int)$row['IS_ACTIVE'] === 1
                && ((int)$row['USER_TYPE'] >= 4 || ($owner !== '' && strtolower(trim((string)$row['EMAIL'])) === $owner));
        }
        return self::$authority[$userId];
    }

    /** No platform (Super Admin) accounts work inside a farm's books */
    public static function isPlatformUser(?int $userId = null): bool
    {
        return false;
    }

    public static function hasAuthority(?int $userId = null): bool
    {
        return self::isOwner($userId);
    }

    /** The farm's name (central record, else the company settings) */
    public static function name(): string
    {
        return (string)(self::$company['name'] ?? Settings::get('company_name'));
    }

    // ------------------------------------------------------------------ files

    /** The folder for one kind of file of this farm: storage/farms/fNNN/<sub> */
    public static function storage(string $sub): string
    {
        $sub = trim(preg_replace('/[^a-z0-9_\/-]/i', '', $sub), '/');
        if (!self::$company) {
            throw new RuntimeException('No farm is open in this session.');
        }
        $dir = APP_ROOT . '/storage/farms/' . self::storageKey((int)self::$company['id']) . '/' . $sub;
        if (!is_dir($dir)) {
            @mkdir($dir, 0775, true);
        }
        self::protectDir($dir);
        return $dir;
    }

    public static function storageKey(int $farmId): string
    {
        return 'f' . str_pad((string)$farmId, 3, '0', STR_PAD_LEFT);
    }

    /** Stored files are sent by the program to signed-in users only, never served by the web server */
    public static function protectDir(string $dir): void
    {
        if (!is_dir($dir)) {
            return;
        }
        if (!file_exists($dir . '/.htaccess')) {
            @file_put_contents($dir . '/.htaccess', "<IfModule mod_authz_core.c>\n    Require all denied\n</IfModule>\n<IfModule !mod_authz_core.c>\n    Order allow,deny\n    Deny from all\n</IfModule>\n");
        }
        if (!file_exists($dir . '/index.html')) {
            @file_put_contents($dir . '/index.html', '');
        }
    }

    /** How the farm is named in backup file names: its database name */
    public static function fileStem(): string
    {
        return DB::databaseName();
    }
}
