<?php
declare(strict_types=1);

/**
 * Who is working in the books.
 *
 * Inside the farm system nobody logs in to the accounting module separately: the farm session decides
 * the person (FarmBridge::signIn links the farm user to an accounting user, acct_users.farm_user_id),
 * and logging out, passwords, lockout and session time-outs are those of the farm portal.
 */
final class Auth
{
    private static ?array $user = null;
    private static bool $loaded = false;

    public static function user(): ?array
    {
        if (!self::$loaded) {
            self::$loaded = true;
            $id = $_SESSION['acct_user_id'] ?? null;
            if ($id && !DB::isBlocked()) {
                self::$user = DB::row('SELECT * FROM acct_users WHERE id = :id', ['id' => $id]);
                if (!self::$user || self::$user['status'] !== 'active' || (self::$user['approval_status'] ?? 'approved') !== 'approved') {
                    self::$user = null;
                    unset($_SESSION['acct_user_id']);
                }
            }
        }
        return self::$user;
    }

    /** Forget the loaded user (another farm's database was switched on) */
    public static function flush(): void
    {
        self::$loaded = false;
        self::$user = null;
    }

    public static function id(): ?int
    {
        $u = self::user();
        return $u ? (int)$u['id'] : null;
    }

    /** For FarmBridge, command-line tools and tests */
    public static function actAs(int $userId): void
    {
        $_SESSION['acct_user_id'] = $userId;
        self::$loaded = false;
        self::$user = null;
        Access::reset();
    }

    /** Leaves the books; the farm portal's own log-out ends the whole session */
    public static function logout(string $reason = ''): void
    {
        if (self::user()) {
            Audit::log('logout', 'security', 'user', self::id(), self::user()['username']);
        }
        foreach (array_keys($_SESSION) as $k) {
            if (str_starts_with((string)$k, 'acct_')) {
                unset($_SESSION[$k]);
            }
        }
        self::$user = null;
        self::$loaded = true;
    }

    /** Every accounting page needs a farm user linked to an active accounting user */
    public static function requireLogin(string $route): void
    {
        if (!self::user()) {
            redirect(FarmBridge::portalUrl('login.php'));
        }
        $_SESSION['acct_last_activity'] = time();
    }

    /**
     * Returns a list of policy violations (empty = OK) for a password checked against this farm's
     * accounting rules. The farm portal sets the passwords people sign in with.
     */
    public static function passwordProblems(string $pw, ?string $username = null, ?array $settings = null): array
    {
        $s = ($settings ?? []) + Settings::DEFAULTS;
        if ($settings === null) {
            $s = Settings::all();
        }
        $errors = [];
        $min = (int)$s['pw_min_length'];
        if (mb_strlen($pw) < $min) {
            $errors[] = "at least $min characters";
        }
        if ($s['pw_require_upper'] === '1' && (!preg_match('/[A-Z]/', $pw) || !preg_match('/[a-z]/', $pw))) {
            $errors[] = 'upper- and lower-case letters';
        }
        if ($s['pw_require_number'] === '1' && !preg_match('/\d/', $pw)) {
            $errors[] = 'a number';
        }
        if ($s['pw_require_symbol'] === '1' && !preg_match('/[^A-Za-z0-9]/', $pw)) {
            $errors[] = 'a symbol';
        }
        if ($username && stripos($pw, $username) !== false) {
            $errors[] = 'not contain the username';
        }
        return $errors;
    }

    public static function hash(string $pw): string
    {
        return password_hash($pw, PASSWORD_DEFAULT);
    }

    /**
     * Verify another user's credentials (supervisor approval): the user's e-mail (their username here) and
     * the password they sign in to the farm portal with. The approver must still be an active user of this farm.
     */
    public static function verifyOther(string $username, string $password): ?array
    {
        $u = DB::row("SELECT a.* FROM acct_users a JOIN users fu ON fu.USER_ID = a.farm_user_id
                       WHERE a.username = :u AND a.status = 'active' AND a.approval_status = 'approved' AND fu.IS_ACTIVE = 1",
            ['u' => strtolower(trim($username))]);
        if (!$u) {
            return null;
        }
        return FarmBridge::portalPasswordOk((string)$u['email'], $password) ? $u : null;
    }
}
