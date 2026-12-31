<?php
declare(strict_types=1);

/**
 * The link between the farm system and its accounting module.
 *
 *  - The farm session decides the farm and the person. The farm system validates it on every request
 *    (config/FarmConnection.php: farm_session_verify); only then is the farm's database switched on here.
 *  - Every farm user who opens the books gets an accounting user of their own (acct_users), linked by
 *    acct_users.farm_user_id and created on their first visit. What they may do in the books is decided by
 *    the accounting roles an administrator gives them (System Administration > User Accounts); the farm's
 *    owner and the farm's Super Admins have full authority (Tenant::isOwner).
 *  - A farm user restricted to one farm location works in the books at that location's inventory site only.
 */
final class FarmBridge
{
    /** Root folder of the farm system (the folder that holds config/, views/ and accounting/) */
    public static function farmRoot(): string
    {
        return dirname(APP_ROOT);
    }

    /** Web path of the farm system, e.g. "/FarmSystem/" */
    public static function farmBase(): string
    {
        return app_base_path();
    }

    public static function portalUrl(string $page = 'my_farms.php'): string
    {
        return self::farmBase() . 'globalxadminzportal/' . ltrim($page, '/');
    }

    public static function farmUrl(string $path = 'views/admin_dashboard.php'): string
    {
        return self::farmBase() . ltrim($path, '/');
    }

    // ------------------------------------------------------------------ start of a request

    /** Accounting pages: the farm session must be valid; then the farm's books open for its user */
    public static function bootWeb(): void
    {
        require_once self::farmRoot() . '/config/FarmConnection.php';
        if (session_status() === PHP_SESSION_NONE) {
            session_start();
        }
        // stops with the portal's own message (and sign-in or farm picker) when the session is not valid
        farm_session_verify();
        self::openFarm((int)$_SESSION['active_farm']['farm_id']);
        if (!Schema::ready()) {
            return;     // index.php explains how to update the farm's database
        }
        $user = self::signIn();
        if ($user['status'] !== 'active') {
            app_abort('Your access to the accounting books of ' . Tenant::name() . ' is switched off. Ask the farm owner or a Super Admin of the farm to switch it on in Accounting > System Administration > User Accounts.',
                403, self::farmUrl());
        }
    }

    /** Farm pages that post to the books (config/FarmBooks.php): same farm and person, no page output */
    public static function bootEmbedded(): void
    {
        if (Tenant::id() !== null && (int)Tenant::id() === (int)($_SESSION['active_farm']['farm_id'] ?? 0) && Auth::id()) {
            return;
        }
        if (empty($_SESSION['active_farm']['farm_id']) || empty($_SESSION['user']['USER_ID'])) {
            throw new RuntimeException('No farm is open in this session.');
        }
        self::openFarm((int)$_SESSION['active_farm']['farm_id']);
        if (!Schema::ready()) {
            throw new RuntimeException('The accounting tables of this farm\'s database are not set up yet. Ask the platform administrator to run the database update (tools/migrate.php).');
        }
        self::signIn();
    }

    /** Switches the accounting module to one farm's database */
    public static function openFarm(int $farmId): void
    {
        $farm = farm_record($farmId);
        if (!$farm || (int)$farm['farm_status'] !== 1 || empty($farm['db_name'])) {
            throw new RuntimeException('The farm could not be opened.');
        }
        $owner = central_db()->prepare('SELECT email FROM users WHERE user_id = ? LIMIT 1');
        $owner->execute([(int)$farm['owner_id']]);
        $farm['owner_email'] = (string)$owner->fetchColumn();
        if (($_SESSION['acct_farm_id'] ?? null) !== $farmId) {
            // another farm than the one these accounting values were made for: forget them all
            foreach (array_keys($_SESSION ?? []) as $k) {
                if (str_starts_with((string)$k, 'acct_')) {
                    unset($_SESSION[$k]);
                }
            }
            $_SESSION['acct_farm_id'] = $farmId;
        }
        Tenant::useFarm($farm, fn() => farm_connect($farm));
    }

    // ------------------------------------------------------------------ the person

    /**
     * The accounting user of the farm user in the session, created on the first visit. Their name and e-mail
     * follow the farm account; their roles, sites and status are managed in the books.
     */
    public static function signIn(): array
    {
        $fu = $_SESSION['user'] ?? null;
        if (!is_array($fu) || empty($fu['USER_ID'])) {
            throw new RuntimeException('No farm user is signed in.');
        }
        $u = self::linkedUser($fu);
        $first = (int)($_SESSION['acct_user_id'] ?? 0) !== (int)$u['id'];
        Auth::actAs((int)$u['id']);
        if ($first && $u['status'] === 'active') {
            // the first page of the books in this sign-in (Login History)
            Audit::log('login', 'security', 'user', (int)$u['id'], $u['username'], ['reason' => 'Opened the books from the farm system']);
        }
        self::syncSites((int)$u['id'], $fu);
        return $u;
    }

    /** Finds or creates the accounting user of a farm user (a row of the farm's users table) */
    public static function linkedUser(array $fu): array
    {
        $farmUserId = (int)$fu['USER_ID'];
        $email = strtolower(trim((string)($fu['EMAIL'] ?? '')));
        $name = trim((string)($fu['FULL_NAME'] ?? '')) ?: $email;

        $u = DB::row('SELECT * FROM acct_users WHERE farm_user_id = :f', ['f' => $farmUserId]);
        if (!$u && $email !== '') {
            // an accounting user of the same e-mail that lost its link (restored backup, recreated farm user)
            $u = DB::row('SELECT * FROM acct_users WHERE username = :u AND farm_user_id IS NULL', ['u' => $email]);
            if ($u) {
                DB::update('acct_users', ['farm_user_id' => $farmUserId], 'id = :id', ['id' => $u['id']]);
                $u['farm_user_id'] = $farmUserId;
            }
        }
        if (!$u) {
            $username = $email !== '' ? $email : 'farm-user-' . $farmUserId;
            if (DB::value('SELECT id FROM acct_users WHERE username = :u', ['u' => $username])) {
                $username = mb_substr('farm-user-' . $farmUserId . '-' . $username, 0, 60);
            }
            $id = DB::insert('acct_users', [
                'username'             => mb_substr($username, 0, 60),
                'password_hash'        => '!farm-portal',     // never used: people sign in through the farm portal
                'full_name'            => mb_substr($name, 0, 120),
                'email'                => $email !== '' ? mb_substr($email, 0, 150) : null,
                'status'               => 'active',
                'approval_status'      => 'approved',
                'created_via'          => 'farm',
                'farm_user_id'         => $farmUserId,
                'must_change_password' => 0,
                'password_changed_at'  => date('Y-m-d H:i:s'),
            ]);
            $u = DB::row('SELECT * FROM acct_users WHERE id = :id', ['id' => $id]);
            Audit::log('create', 'admin', 'user', $id, $u['username'], [
                'user_id' => $id, 'username' => $u['username'], 'roles' => '',
                'after' => ['username' => $u['username'], 'full_name' => $u['full_name'], 'farm_user_id' => $farmUserId],
                'reason' => 'First visit to the books from the farm system',
            ]);
            return $u;
        }

        // name and e-mail follow the farm account
        $set = [];
        if ($name !== '' && $name !== (string)$u['full_name']) {
            $set['full_name'] = mb_substr($name, 0, 120);
        }
        if ($email !== '' && $email !== strtolower((string)$u['email'])) {
            $set['email'] = mb_substr($email, 0, 150);
            if ($email !== (string)$u['username'] && !DB::value('SELECT id FROM acct_users WHERE username = :u AND id <> :id', ['u' => $email, 'id' => $u['id']])) {
                $set['username'] = mb_substr($email, 0, 60);
            }
        }
        if ($set) {
            DB::update('acct_users', $set, 'id = :id', ['id' => $u['id']]);
            $u = array_merge($u, $set);
        }
        return $u;
    }

    /** A farm user restricted to one location works at that location's inventory site only */
    private static function syncSites(int $acctUserId, array $fu): void
    {
        // the site this sync gave the user, so it can be taken back when the farm no longer limits them
        // (sites chosen for them in User Accounts are left alone)
        $key = 'farm_site_of_user_' . $acctUserId;
        $given = (int)Settings::get($key, '0');
        $now = array_map('intval', DB::column('SELECT site_id FROM user_sites WHERE user_id = :u', ['u' => $acctUserId]));
        $loc = $fu['LOCATION_ID'] ?? null;
        if ($loc === null || $loc === '' || (int)$loc === 1000 || Tenant::isOwner($acctUserId)) {
            if ($given) {
                DB::tx(function () use ($acctUserId, $given, $now, $key) {
                    if ($now === [$given]) {
                        DB::run('DELETE FROM user_sites WHERE user_id = :u', ['u' => $acctUserId]);
                        Audit::log('edit', 'admin', 'user', $acctUserId, null, [
                            'changes' => [['field' => 'Sites', 'old' => (string)$given, 'new' => 'All']],
                            'reason'  => 'The farm user is no longer limited to one farm location',
                        ]);
                    }
                    Settings::set($key, '0');
                });
                Access::reset();
            }
            return;
        }
        $site = (int)DB::value('SELECT id FROM sites WHERE farm_location_id = :l', ['l' => (int)$loc]);
        if (!$site) {
            return;
        }
        if ($now === [$site] && $given === $site) {
            return;
        }
        DB::tx(function () use ($acctUserId, $site, $now, $key) {
            if ($now !== [$site]) {
                DB::run('DELETE FROM user_sites WHERE user_id = :u', ['u' => $acctUserId]);
                DB::insert('user_sites', ['user_id' => $acctUserId, 'site_id' => $site]);
                Audit::log('edit', 'admin', 'user', $acctUserId, null, [
                    'changes' => [['field' => 'Sites', 'old' => implode(',', $now), 'new' => (string)$site]],
                    'reason'  => 'Follows the farm location the farm user is restricted to',
                ]);
            }
            Settings::set($key, (string)$site);
        });
        Access::reset();
    }

    /** The password people sign in to the farm portal with (supervisor approvals in the books) */
    public static function portalPasswordOk(string $email, string $password): bool
    {
        if ($email === '' || $password === '') {
            return false;
        }
        $s = central_db()->prepare('SELECT password FROM users WHERE email = ? AND status = 1 LIMIT 1');
        $s->execute([$email]);
        $hash = (string)$s->fetchColumn();
        return $hash !== '' && password_verify($password, $hash);
    }

    // ------------------------------------------------------------------ farm locations = inventory sites

    /**
     * Makes sure every farm location has its inventory site (sites.farm_location_id) and that the site
     * follows the location's name. Returns location id => site id.
     */
    public static function syncLocations(): array
    {
        $map = [];
        foreach (DB::all('SELECT LOCATION_ID, LOCATION_NAME, COMPLETE_ADDRESS FROM locations ORDER BY LOCATION_ID') as $l) {
            $locId = (int)$l['LOCATION_ID'];
            $name = mb_substr(trim((string)$l['LOCATION_NAME']) ?: 'Location ' . $locId, 0, 100);
            $site = DB::row('SELECT * FROM sites WHERE farm_location_id = :l', ['l' => $locId]);
            if (!$site) {
                $code = 'LOC' . $locId;
                $n = 1;
                while (DB::value('SELECT id FROM sites WHERE code = :c', ['c' => $code])) {
                    $code = 'LOC' . $locId . '-' . (++$n);
                }
                $id = DB::insert('sites', ['code' => $code, 'name' => $name, 'site_type' => 'warehouse',
                    'address' => $l['COMPLETE_ADDRESS'] !== null ? mb_substr((string)$l['COMPLETE_ADDRESS'], 0, 255) : null,
                    'is_active' => 1, 'farm_location_id' => $locId]);
                $map[$locId] = $id;
            } else {
                if ((string)$site['name'] !== $name) {
                    DB::update('sites', ['name' => $name], 'id = :id', ['id' => $site['id']]);
                }
                $map[$locId] = (int)$site['id'];
            }
        }
        return $map;
    }

    // ------------------------------------------------------------------ farm triggers

    /**
     * Puts back the farm's own triggers (database/tenant_schema.sql of the farm system) that are missing,
     * e.g. after a restore created a table again. Returns '' or the problem.
     */
    public static function ensureFarmTriggers(): string
    {
        try {
            require_once self::farmRoot() . '/config/SqlRunner.php';
            $file = self::farmRoot() . '/database/tenant_schema.sql';
            if (!is_readable($file)) {
                return 'database/tenant_schema.sql is missing.';
            }
            foreach (sql_split_statements((string)file_get_contents($file)) as $st) {
                if (!preg_match('/^CREATE\s+TRIGGER\s+`?(\w+)`?/i', ltrim($st), $m) || str_starts_with($m[1], 'trg_audit_trail_')) {
                    continue;
                }
                $have = DB::value('SELECT COUNT(*) FROM information_schema.triggers WHERE trigger_schema = DATABASE() AND trigger_name = :n', ['n' => $m[1]]);
                if (!(int)$have) {
                    DB::pdo()->exec($st);
                }
            }
            return '';
        } catch (Throwable $e) {
            return $e->getMessage();
        }
    }
}
