<?php
// config/FarmConnection.php
//
// Multi-farm (multi-company) helpers. Every farm has its own MySQL database; the central
// database (sadmin_farms) records which farm uses which database and who may open it.
//
//   getFarmConnection($farm_id)           → PDO to that farm's database
//   user_active_farms($central, $user_id) → farms the user can open right now
//   activateFarmSession($central, $uid, $farm_id) → validates access and switches the session to that farm
//   farm_session_verify()                 → re-validates the active farm on later requests (used by Connection.php)
//   ensureTenantUser(...)                 → makes sure a central user has a matching row in a farm database
//
// Tenant credentials: database_connections stores a dedicated MySQL account per farm.
// TENANT_DB_AUTH in config/.env decides how farm databases are opened:
//   auto   (default) use the farm's own account, fall back to the DB_USER account if that login fails
//   tenant only the farm's own account (strictest isolation)
//   master always the DB_USER account from config/.env

require_once __DIR__ . '/Database.php';

if (!function_exists('getFarmConnection')) {

    /** Farm row joined with its database connection record (any status). */
    function farm_record(int $farm_id): ?array
    {
        $stmt = central_db()->prepare("
            SELECT f.farm_id, f.farm_name, f.farm_status, f.farm_code, f.owner_id, f.db_key,
                   dc.db_name, dc.db_host, dc.db_user, dc.db_pass, dc.db_port, dc.is_active AS dc_active
            FROM   farms f
            LEFT JOIN database_connections dc ON dc.db_key = f.db_key
            WHERE  f.farm_id = ?
            LIMIT  1
        ");
        $stmt->execute([$farm_id]);
        $row = $stmt->fetch(PDO::FETCH_ASSOC);
        return $row ?: null;
    }

    /** Opens a farm database using the strategy configured by TENANT_DB_AUTH. */
    function farm_connect(array $farm): PDO
    {
        $mode   = strtolower((string)env_value('TENANT_DB_AUTH', 'auto'));
        $master = master_db_credentials();
        $host   = $farm['db_host'] ?: $master['host'];
        $port   = $farm['db_port'] ?: $master['port'];
        $dbName = (string)$farm['db_name'];

        if ($mode !== 'master' && !empty($farm['db_user'])) {
            try {
                return db_connect($host, $port, $dbName, (string)$farm['db_user'], (string)$farm['db_pass']);
            } catch (PDOException $e) {
                if ($mode === 'tenant') {
                    throw new RuntimeException("Could not open the database of farm #{$farm['farm_id']}.", 0, $e);
                }
                static $warned = [];
                if (empty($warned[$dbName])) {
                    $warned[$dbName] = true;
                    error_log("[FarmSystem] farm account login failed for {$dbName}, using DB_USER instead: " . $e->getMessage());
                }
            }
        }
        return db_connect($host, $port, $dbName, $master['user'], $master['pass']);
    }

    /** PDO for an ACTIVE farm. Throws RuntimeException with a user-safe message otherwise. */
    function getFarmConnection(int $farm_id): PDO
    {
        static $pool = [];
        if (isset($pool[$farm_id])) {
            return $pool[$farm_id];
        }

        $farm = farm_record($farm_id);
        if (!$farm) {
            throw new RuntimeException("Farm #{$farm_id} was not found.");
        }
        if ((int)$farm['farm_status'] !== 1) {
            throw new RuntimeException("{$farm['farm_name']} is not active.");
        }
        if (empty($farm['db_name'])) {
            throw new RuntimeException("{$farm['farm_name']} has no database assigned.");
        }
        if ((int)$farm['dc_active'] !== 1) {
            throw new RuntimeException("The database of {$farm['farm_name']} is disabled.");
        }

        try {
            $pool[$farm_id] = farm_connect($farm);
        } catch (PDOException $e) {
            throw new RuntimeException("The database of {$farm['farm_name']} is not reachable.", 0, $e);
        }
        return $pool[$farm_id];
    }

    /** Throws if the logged-in central user may not open the farm. */
    function assertFarmAccess(int $farm_id): void
    {
        $uid = (int)($_SESSION['user_id'] ?? 0);
        if (!$uid || !farm_user_access(central_db(), $uid, $farm_id)) {
            throw new RuntimeException("Access denied to farm #{$farm_id}.");
        }
    }

    /** Assignment + farm info when the user is assigned to an active farm; null otherwise. */
    function farm_user_access(PDO $central, int $user_id, int $farm_id): ?array
    {
        $stmt = $central->prepare("
            SELECT f.farm_id, f.farm_name, f.farm_status, f.farm_code, f.owner_id,
                   dc.db_name, dc.is_active AS dc_active
            FROM   assigned_farms af
            JOIN   farms f ON f.farm_id = af.farm_id
            LEFT JOIN database_connections dc ON dc.db_key = f.db_key
            WHERE  af.user_id = ? AND af.farm_id = ? AND f.farm_status = 1
            LIMIT  1
        ");
        $stmt->execute([$user_id, $farm_id]);
        $row = $stmt->fetch(PDO::FETCH_ASSOC);
        return $row ?: null;
    }

    /** Farms (active, with an active database) the user is assigned to. */
    function user_active_farms(PDO $central, int $user_id): array
    {
        $stmt = $central->prepare("
            SELECT f.farm_id, f.farm_name, f.farm_code, f.owner_id
            FROM   assigned_farms af
            JOIN   farms f ON f.farm_id = af.farm_id
            JOIN   database_connections dc ON dc.db_key = f.db_key AND dc.is_active = 1
            WHERE  af.user_id = ? AND f.farm_status = 1
            ORDER  BY f.farm_name ASC
        ");
        $stmt->execute([$user_id]);
        return $stmt->fetchAll(PDO::FETCH_ASSOC);
    }

    /** True when the user may manage people of the farm (owner of it, or an owner/superadmin assigned to it). */
    /**
     * Portal people management (approve / reject / assign) for one farm: only that farm's owner
     * (farms.owner_id) or a platform super admin, with an active account. Owning another farm,
     * or the 'owner' / 'superadmin' role alone, is not enough.
     */
    function user_can_manage_farm(PDO $central, int $user_id, int $farm_id): bool
    {
        $stmt = $central->prepare("
            SELECT f.owner_id, u.is_global
            FROM   farms f
            JOIN   users u ON u.user_id = ? AND u.status = 1
            WHERE  f.farm_id = ? AND f.farm_status != -1
            LIMIT  1
        ");
        $stmt->execute([$user_id, $farm_id]);
        $r = $stmt->fetch(PDO::FETCH_ASSOC);
        if (!$r) {
            return false;
        }
        return (int)$r['owner_id'] === $user_id || (int)$r['is_global'] === 1;
    }

    function tenant_find_user(PDO $farm, string $email): ?array
    {
        $stmt = $farm->prepare("
            SELECT USER_ID, FULL_NAME, EMAIL, USER_TYPE, CONTACT_INFO, IS_ACTIVE, LOCATION_ID
            FROM   users
            WHERE  EMAIL = ?
            LIMIT  1
        ");
        $stmt->execute([$email]);
        $row = $stmt->fetch(PDO::FETCH_ASSOC);
        return $row ?: null;
    }

    /** Permission columns of access_control (everything except bookkeeping columns). */
    function tenant_permission_columns(PDO $farm): array
    {
        $cols = [];
        foreach ($farm->query("SHOW COLUMNS FROM access_control")->fetchAll(PDO::FETCH_ASSOC) as $c) {
            if (!in_array($c['Field'], ['id', 'user_id', 'created_at', 'updated_at'], true)) {
                $cols[] = $c['Field'];
            }
        }
        return $cols;
    }

    /**
     * Makes sure $centralUser (row from sadmin_farms.users) exists in the farm database.
     * Never lowers an existing USER_TYPE. Returns the farm USER_ID.
     *   $userType   1 New User, 2 Farm Employee, 3 Admin, 4 Super Admin
     *   $fullAccess grant every permission (farm owner)
     */
    function ensureTenantUser(PDO $farm, array $centralUser, int $userType, bool $activate = true, bool $fullAccess = false): int
    {
        $existing = tenant_find_user($farm, $centralUser['email']);
        if ($existing) {
            $uid = (int)$existing['USER_ID'];
            $sets = [];
            $args = [];
            if ($userType > (int)$existing['USER_TYPE']) {
                $sets[] = 'USER_TYPE = ?';
                $args[] = $userType;
            }
            if ($activate && (int)$existing['IS_ACTIVE'] !== 1) {
                $sets[] = 'IS_ACTIVE = 1';
            }
            if ($sets) {
                $args[] = $uid;
                $farm->prepare('UPDATE users SET ' . implode(', ', $sets) . ' WHERE USER_ID = ?')->execute($args);
            }
        } else {
            $digits = preg_replace('/\D/', '', (string)($centralUser['phone_no'] ?? ''));
            $farm->prepare("
                INSERT INTO users (FULL_NAME, EMAIL, PASSWORD, CREATED_AT, USER_TYPE, CONTACT_INFO, IS_ACTIVE, LOCATION_ID)
                VALUES (?, ?, ?, NOW(), ?, ?, ?, ?)
            ")->execute([
                $centralUser['full_name'],
                $centralUser['email'],
                $centralUser['password'] ?? password_hash(bin2hex(random_bytes(12)), PASSWORD_DEFAULT),
                $userType,
                ($digits !== '' && strlen($digits) <= 18) ? $digits : null,
                $activate ? 1 : 0,
                $userType >= 4 ? 1000 : null,
            ]);
            $uid = (int)$farm->lastInsertId();
        }

        // access_control row (all permissions 0 unless full access)
        $has = $farm->prepare("SELECT id FROM access_control WHERE user_id = ? LIMIT 1");
        $has->execute([$uid]);
        if (!$has->fetchColumn()) {
            $farm->prepare("INSERT INTO access_control (user_id, created_at) VALUES (?, NOW())")->execute([$uid]);
        }
        if ($fullAccess) {
            $cols = tenant_permission_columns($farm);
            if ($cols) {
                $set = implode(', ', array_map(function ($c) { return "`$c` = 1"; }, $cols));
                $farm->prepare("UPDATE access_control SET $set WHERE user_id = ?")->execute([$uid]);
            }
        }
        return $uid;
    }

    /**
     * Portal pages: re-reads the signed-in account so a disabled account is signed out at once and
     * role / platform-admin / owner changes apply without a new login.
     */
    function portal_refresh_session(PDO $central): void
    {
        $uid = (int)($_SESSION['user_id'] ?? 0);
        if ($uid === 0) {
            return;
        }
        $s = $central->prepare("SELECT status, role, is_global, is_owner, full_name, email FROM users WHERE user_id = ? LIMIT 1");
        $s->execute([$uid]);
        $u = $s->fetch(PDO::FETCH_ASSOC);
        if (!$u || (int)$u['status'] !== 1) {
            $_SESSION = [];
            if (session_status() === PHP_SESSION_ACTIVE) {
                session_destroy();
            }
            app_abort('Your account is no longer active. Please sign in again.', 401, app_base_path() . 'globalxadminzportal/login.php');
        }
        $_SESSION['role']      = $u['role'];
        $_SESSION['is_global'] = (int)$u['is_global'];
        $_SESSION['is_owner']  = (int)$u['is_owner'];
        $_SESSION['full_name'] = $u['full_name'];
        $_SESSION['email']     = $u['email'];
    }

    /** Removes every farm-scoped value from the session (keeps the portal login). */
    function farm_session_reset(): void
    {
        foreach ([
            'active_farm', 'user', 'farm_name', 'farm_user_central_id', 'farm_verified_at',
            'last_sale_id', 'animal_report_url', 'flash_message', 'flash_error', 'flash_success',
            'RESET_SUCCESS', 'reset_email', 'reset_otp', 'reset_timestamp', 'OTP_SENT_SUCCESSFULLY',
            'provider', 'tenantId', 'clientId', 'clientSecret', 'role_id', 'farm_books_nav',
        ] as $k) {
            unset($_SESSION[$k]);
        }
        // everything the accounting module kept for the previous farm (accounting/app: acct_* keys)
        foreach (array_keys($_SESSION ?? []) as $k) {
            if (strpos((string)$k, 'acct_') === 0) {
                unset($_SESSION[$k]);
            }
        }
    }

    /**
     * Resolves the farm session for a central user.
     * Returns ['ok' => bool, 'message' => string, 'farm' => array|null, 'user' => array|null].
     * Does not touch the session; see activateFarmSession().
     */
    function resolve_farm_user(PDO $central, int $user_id, int $farm_id, bool $provision = true): array
    {
        $fail = function ($msg) { return ['ok' => false, 'message' => $msg, 'farm' => null, 'user' => null]; };

        $u = $central->prepare("SELECT user_id, full_name, email, password, phone_no, status, role, is_owner, is_global FROM users WHERE user_id = ? LIMIT 1");
        $u->execute([$user_id]);
        $cu = $u->fetch(PDO::FETCH_ASSOC);
        if (!$cu) {
            return $fail('Your account no longer exists.');
        }
        if ((int)$cu['status'] !== 1) {
            return $fail((int)$cu['status'] === 0 ? 'Your account is pending approval.' : 'Your account has been disabled. Contact your administrator.');
        }

        $access = farm_user_access($central, $user_id, $farm_id);
        if (!$access) {
            return $fail('You no longer have access to this farm, or the farm is inactive.');
        }
        if (empty($access['db_name']) || (int)$access['dc_active'] !== 1) {
            return $fail("The database of {$access['farm_name']} is unavailable. Contact support.");
        }

        try {
            $farmPdo = getFarmConnection($farm_id);
        } catch (Throwable $e) {
            error_log('[FarmSystem] ' . $e->getMessage() . ($e->getPrevious() ? ' — ' . $e->getPrevious()->getMessage() : ''));
            return $fail("The database of {$access['farm_name']} could not be opened. Please try again later.");
        }

        $tenant = tenant_find_user($farmPdo, $cu['email']);
        if (!$tenant && $provision) {
            // Assigned centrally but missing in the farm database (e.g. assigned by a super admin).
            // The farm owner gets full access; everyone else starts as "New User" with no permissions
            // until the farm administrator grants access in Manage Access.
            $isOwner = (int)$access['owner_id'] === $user_id;
            try {
                ensureTenantUser($farmPdo, $cu, $isOwner ? 4 : 1, true, $isOwner);
                $tenant = tenant_find_user($farmPdo, $cu['email']);
            } catch (Throwable $e) {
                error_log('[FarmSystem] tenant user provisioning failed: ' . $e->getMessage());
            }
        }
        if (!$tenant) {
            return $fail("Your account was not found in {$access['farm_name']}. Contact your farm administrator.");
        }
        if ((int)$tenant['IS_ACTIVE'] !== 1) {
            return $fail("Your account in {$access['farm_name']} is waiting for activation by the farm administrator.");
        }

        return ['ok' => true, 'message' => '', 'farm' => $access, 'user' => $tenant];
    }

    /** Validates and switches the session to $farm_id. Returns ['ok','message','redirect']. */
    function activateFarmSession(PDO $central, int $user_id, int $farm_id): array
    {
        $r = resolve_farm_user($central, $user_id, $farm_id, true);
        if (!$r['ok']) {
            return ['ok' => false, 'message' => $r['message'], 'redirect' => null];
        }

        farm_session_reset();
        if (session_status() === PHP_SESSION_ACTIVE && !headers_sent()) {
            session_regenerate_id(true);
        }
        $_SESSION['active_farm'] = [
            'farm_id'   => (int)$r['farm']['farm_id'],
            'farm_name' => $r['farm']['farm_name'],
            'db_name'   => $r['farm']['db_name'],
            'farm_code' => $r['farm']['farm_code'],
        ];
        $_SESSION['farm_name']            = $r['farm']['farm_name'];
        $_SESSION['user']                 = $r['user'];
        $_SESSION['farm_user_central_id'] = $user_id;
        $_SESSION['farm_verified_at']     = time();
        $_SESSION['farm_count']           = count(user_active_farms($central, $user_id));

        $redirect = ((int)$r['user']['USER_TYPE'] === 1) ? '../views/new_user.php' : '../views/admin_dashboard.php';
        return ['ok' => true, 'message' => '', 'redirect' => $redirect, 'farm_name' => $r['farm']['farm_name']];
    }

    /**
     * Called on every farm-app request (config/Connection.php).
     * Re-checks the central login, the farm assignment and the farm account every
     * FARM_ACCESS_RECHECK seconds (default 60) so that removed access, disabled farms and
     * role changes take effect without waiting for the user to log out.
     */
    function farm_session_verify(): void
    {
        $portal = app_base_path() . 'globalxadminzportal/';

        if (empty($_SESSION['user_id'])) {
            app_abort('Your session has expired. Please sign in again.', 401, $portal . 'login.php');
        }
        if (empty($_SESSION['active_farm']['farm_id'])) {
            app_abort('Please choose a farm first.', 409, $portal . 'my_farms.php');
        }

        $uid     = (int)$_SESSION['user_id'];
        $farmId  = (int)$_SESSION['active_farm']['farm_id'];
        $ttl     = (int)env_value('FARM_ACCESS_RECHECK', 60);
        $stale   = (time() - (int)($_SESSION['farm_verified_at'] ?? 0)) >= max(0, $ttl);
        $foreign = (int)($_SESSION['farm_user_central_id'] ?? 0) !== $uid || empty($_SESSION['user']['USER_ID']);

        if (!$stale && !$foreign) {
            return;
        }

        $r = resolve_farm_user(central_db(), $uid, $farmId, true);
        if (!$r['ok']) {
            farm_session_reset();
            $_SESSION['portal_notice'] = $r['message'];
            app_abort($r['message'], 403, $portal . 'my_farms.php');
        }
        $_SESSION['user']                 = $r['user'];
        $_SESSION['farm_user_central_id'] = $uid;
        $_SESSION['farm_verified_at']     = time();
        $_SESSION['active_farm']['farm_name'] = $r['farm']['farm_name'];
        $_SESSION['active_farm']['db_name']   = $r['farm']['db_name'];
        $_SESSION['farm_name']                = $r['farm']['farm_name'];
    }
}
