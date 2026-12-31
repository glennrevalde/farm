<?php
// config/FarmMigrator.php
//
// Brings the central database and every farm database up to date WITHOUT deleting anything.
// Used by tools/migrate.php (command line) and by the platform admin's "Update Databases"
// (globalxadminzportal/updateFarmDatabases.php).
//
// Central database: users.reset_attempts; database_connections.schema_version / schema_updated_at.
// Each farm database:
//   1. the farm's old stock and purchase tables are renamed legacy_* (items, item_types, units, feeds,
//      medicines, vaccines, vitamins_supplements, inventory_adjustments, suppliers, buyers), after the two
//      foreign keys that tied feeding and vaccination records to the old stock tables are taken off;
//   2. missing tables and columns are added from database/tenant_schema.sql (farm tables and the
//      accounting tables), missing triggers are created, default reference rows are inserted;
//   3. empty accounting tables get their setup data (accounting/database/farm_seed.sql);
//   4. the farm's records are carried over into its books once (accounting/app/FarmConversion.php);
//   5. the farm's schema version is recorded in the central database.
// Works on MySQL 5.5+ / MariaDB.

require_once __DIR__ . '/Database.php';
require_once __DIR__ . '/SqlRunner.php';

final class FarmMigrator
{
    /** Version of the farm database these program files need (accounting/app/Schema.php VERSION) */
    public const VERSION = 1;

    /** Old farm tables replaced by the accounting inventory: kept as legacy_<name> */
    public const LEGACY = ['items', 'item_types', 'units', 'feeds', 'medicines', 'vaccines', 'vitamins_supplements',
        'inventory_adjustments', 'suppliers', 'buyers'];

    private bool $dry;
    /** @var callable */
    private $out;
    private array $m;
    private PDO $server;
    private PDO $central;
    public int $changes = 0;
    public int $errors = 0;

    private bool $locked = false;
    private ?string $refDb = null;
    private array $refTables = [];
    private array $triggerSql = [];
    private array $seedSql = [];

    public function __construct(bool $dry = false, ?callable $out = null)
    {
        $this->dry = $dry;
        $this->out = $out ?? function (string $s): void { echo $s . PHP_EOL; };
        $this->m = master_db_credentials();
        $this->server = db_connect($this->m['host'], $this->m['port'], 'information_schema', $this->m['user'], $this->m['pass']);
        $this->central = central_db();
    }

    private function say(string $s): void
    {
        ($this->out)($s);
    }

    private function apply(PDO $pdo, string $sql, string $label): bool
    {
        $this->say(($this->dry ? '  [dry-run] ' : '  + ') . $label);
        if ($this->dry) {
            $this->changes++;
            return true;
        }
        try {
            $pdo->exec($sql);
            $this->changes++;
            return true;
        } catch (PDOException $e) {
            $this->errors++;
            $this->say('    ! failed: ' . $e->getMessage());
            return false;
        }
    }

    /** column name => full definition line from SHOW CREATE TABLE (without trailing comma) */
    private function columnDefs(string $db, string $table): array
    {
        $row = $this->server->query("SHOW CREATE TABLE `$db`.`$table`")->fetch(PDO::FETCH_NUM);
        $defs = [];
        $order = [];
        foreach (preg_split('/\R/', $row[1]) as $line) {
            if (preg_match('/^\s*`([^`]+)`\s+(.*?),?\s*$/', $line, $mm)) {
                $defs[$mm[1]] = '`' . $mm[1] . '` ' . $mm[2];
                $order[] = $mm[1];
            }
        }
        return [$defs, $order];
    }

    private function tables(string $db): array
    {
        $s = $this->server->prepare("SELECT TABLE_NAME FROM information_schema.TABLES WHERE TABLE_SCHEMA = ? AND TABLE_TYPE = 'BASE TABLE'");
        $s->execute([$db]);
        return array_map('strtolower', $s->fetchAll(PDO::FETCH_COLUMN));
    }

    private function hasColumn(string $db, string $table, string $col): bool
    {
        $s = $this->server->prepare('SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = ? AND TABLE_NAME = ? AND COLUMN_NAME = ?');
        $s->execute([$db, $table, $col]);
        return (bool)$s->fetchColumn();
    }

    // ------------------------------------------------------------------ central database

    /**
     * One update at a time on this server, from the portal page or the command line: two runs side by side would
     * carry a farm's records over into its books twice. Held until cleanup().
     */
    private function lock(): void
    {
        if ($this->locked) {
            return;
        }
        if ((int)$this->server->query("SELECT GET_LOCK('farmsystem_migrate', 5)")->fetchColumn() !== 1) {
            throw new RuntimeException('Another database update is running on this server. Wait for it to finish, then try again.');
        }
        $this->locked = true;
    }

    public function central(): void
    {
        $this->lock();
        $db = env_value('DB_NAME', 'sadmin_farms');
        $this->say("Central database: $db");
        $before = $this->changes;
        if (!$this->hasColumn($db, 'users', 'reset_attempts')) {
            $this->apply($this->central, "ALTER TABLE `users` ADD COLUMN `reset_attempts` tinyint(4) NOT NULL DEFAULT 0 AFTER `reset_expires`", 'users.reset_attempts');
        }
        if (!$this->hasColumn($db, 'database_connections', 'schema_version')) {
            $this->apply($this->central, "ALTER TABLE `database_connections` ADD COLUMN `schema_version` int(11) NOT NULL DEFAULT 0 COMMENT 'version of the farm database (tools/migrate.php)'",
                'database_connections.schema_version');
        }
        if (!$this->hasColumn($db, 'database_connections', 'schema_updated_at')) {
            $this->apply($this->central, "ALTER TABLE `database_connections` ADD COLUMN `schema_updated_at` datetime NULL DEFAULT NULL COMMENT 'when tools/migrate.php last updated the farm database'",
                'database_connections.schema_updated_at');
        }
        if ($this->changes === $before) {
            $this->say('  up to date');
        }
    }

    // ------------------------------------------------------------------ reference copy of a farm database

    private function prepareReference(): void
    {
        if ($this->refDb !== null) {
            return;
        }
        $root = dirname(__DIR__);
        $statements = sql_split_statements((string)file_get_contents($root . '/database/tenant_schema.sql'));
        foreach ($statements as $st) {
            if (preg_match('/^CREATE\s+TRIGGER\s+`?(\w+)`?/i', $st, $mm)) {
                $this->triggerSql[$mm[1]] = $st;
            } elseif (preg_match('/^INSERT\s+INTO\s+`?(\w+)`?/i', $st, $mm)) {
                $this->seedSql[$mm[1]][] = $st;
            }
        }
        $this->refDb = '__farm_schema_ref_' . bin2hex(random_bytes(3));
        $this->server->exec("CREATE DATABASE `{$this->refDb}` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci");
        $ref = db_connect($this->m['host'], $this->m['port'], $this->refDb, $this->m['user'], $this->m['pass']);
        foreach ($statements as $st) {
            if (preg_match('/^(SET|DROP TABLE|CREATE TABLE)/i', $st)) {
                $ref->exec($st);
            }
        }
        $this->refTables = $this->tables($this->refDb);
    }

    public function cleanup(): void
    {
        if ($this->refDb !== null) {
            $this->server->exec("DROP DATABASE IF EXISTS `{$this->refDb}`");
            $this->refDb = null;
        }
        if ($this->locked) {
            $this->server->query("SELECT RELEASE_LOCK('farmsystem_migrate')");
            $this->locked = false;
        }
    }

    // ------------------------------------------------------------------ farm databases

    /** Every farm database (or one, by database name); returns [db => 'ok'|'error'|'skipped'] */
    public function farms(?string $only = null): array
    {
        $this->lock();
        $this->prepareReference();
        $list = $this->central->query("
            SELECT dc.db_key, dc.db_name, f.farm_id, f.farm_name
            FROM   database_connections dc
            LEFT JOIN farms f ON f.db_key = dc.db_key
            ORDER  BY dc.db_name
        ")->fetchAll(PDO::FETCH_ASSOC);
        $result = [];
        foreach ($list as $farm) {
            if ($only !== null && $farm['db_name'] !== $only) {
                continue;
            }
            $errorsBefore = $this->errors;
            $result[$farm['db_name']] = $this->farm($farm) ? ($this->errors === $errorsBefore ? 'ok' : 'error') : 'skipped';
        }
        return $result;
    }

    /** One farm database; false when it does not exist */
    public function farm(array $farm): bool
    {
        $this->prepareReference();
        $db = (string)$farm['db_name'];
        $this->say('');
        $this->say("Farm database: $db" . (!empty($farm['farm_name']) ? " ({$farm['farm_name']})" : ''));
        $exists = $this->server->prepare('SELECT 1 FROM information_schema.SCHEMATA WHERE SCHEMA_NAME = ?');
        $exists->execute([$db]);
        if (!$exists->fetch()) {
            $this->say('  ! database does not exist on this server — skipped');
            return false;
        }
        $tenant = db_connect($this->m['host'], $this->m['port'], $db, $this->m['user'], $this->m['pass']);
        $tenant->exec('SET FOREIGN_KEY_CHECKS = 0');
        $before = $this->changes;
        $errorsBefore = $this->errors;
        try {
            $renamed = $this->legacy($tenant, $db);
            $this->syncTables($tenant, $db, $renamed);
            $this->triggers($tenant, $db);
            $this->referenceRows($tenant);
            $this->seedBooks($tenant, $db);
            if (!$this->dry && $this->errors === $errorsBefore) {
                $this->convert($farm);
            } elseif ($this->dry && !$this->converted($tenant)) {
                $this->say('  [dry-run] carry the farm\'s stock, suppliers, buyers and livestock over into its books (once)');
            }
            if (!$this->dry && !empty($farm['db_key']) && $this->errors === $errorsBefore) {
                $this->central->prepare('UPDATE database_connections SET schema_version = ?, schema_updated_at = NOW() WHERE db_key = ?')
                    ->execute([self::VERSION, $farm['db_key']]);
            }
        } finally {
            $tenant->exec('SET FOREIGN_KEY_CHECKS = 1');
        }
        if ($this->changes === $before) {
            $this->say('  up to date');
        }
        return true;
    }

    /** True when the farm's earlier records were already carried over into its books (or it was made with them) */
    private function converted(PDO $tenant): bool
    {
        try {
            return (bool)$tenant->query("SELECT 1 FROM settings WHERE setting_key = 'farm_books_converted'")->fetchColumn();
        } catch (PDOException $e) {
            return false;
        }
    }

    /** 1. the old stock and purchase tables become legacy_* */
    private function legacy(PDO $tenant, string $db): array
    {
        $renamed = [];
        $tables = $this->tables($db);
        // the farm's purchase list is the "items" table with ITEM_TYPE_ID (the accounting items table has item_type)
        $farmItems = in_array('items', $tables, true) && $this->hasColumn($db, 'items', 'ITEM_TYPE_ID');
        // the farm records' links to the old stock and purchase tables (the records now point to the books' inventory
        // items, vendors and customers; farm_transactions, no longer written, pointed to the farm's items). Links
        // between the old tables themselves stay with them.
        $old = array_values(array_filter(self::LEGACY, fn($t) => $t !== 'items' || $farmItems));
        $in = implode(',', array_fill(0, count($old), '?'));
        $fk = $this->server->prepare("SELECT DISTINCT TABLE_NAME, CONSTRAINT_NAME FROM information_schema.KEY_COLUMN_USAGE
                                       WHERE TABLE_SCHEMA = ? AND TABLE_NAME NOT LIKE 'legacy\\_%'
                                         AND ((REFERENCED_TABLE_NAME IN ($in) AND TABLE_NAME NOT IN ($in))
                                           OR REFERENCED_TABLE_NAME LIKE 'legacy\\_%')");
        $fk->execute(array_merge([$db], $old, $old));
        $idx = $this->server->prepare('SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = ? AND TABLE_NAME = ? AND INDEX_NAME = ?');
        foreach ($fk->fetchAll(PDO::FETCH_ASSOC) as $f) {
            $this->apply($tenant, "ALTER TABLE `{$f['TABLE_NAME']}` DROP FOREIGN KEY `{$f['CONSTRAINT_NAME']}`",
                "foreign key {$f['TABLE_NAME']}.{$f['CONSTRAINT_NAME']} taken off (records now point to inventory items)");
            // the index MySQL made for that foreign key (same name); the keys the farm uses are added below
            $idx->execute([$db, $f['TABLE_NAME'], $f['CONSTRAINT_NAME']]);
            if ($idx->fetchColumn()) {
                $this->apply($tenant, "ALTER TABLE `{$f['TABLE_NAME']}` DROP INDEX `{$f['CONSTRAINT_NAME']}`",
                    "index {$f['TABLE_NAME']}.{$f['CONSTRAINT_NAME']} of that foreign key taken off");
            }
        }
        foreach (self::LEGACY as $t) {
            if (!in_array($t, $tables, true) || in_array('legacy_' . $t, $tables, true)) {
                continue;
            }
            if ($t === 'items' && !$farmItems) {
                continue;
            }
            $this->apply($tenant, "RENAME TABLE `$t` TO `legacy_$t`", "table $t kept as legacy_$t (replaced by the accounting inventory)");
            $renamed[] = $t;
        }
        return $renamed;
    }

    /** 2. missing tables and columns */
    private function syncTables(PDO $tenant, string $db, array $renamed): void
    {
        // in a dry run the renamed tables are still there under their old names: they do not count
        $current = fn() => array_values(array_diff($this->tables($db), $this->dry ? $renamed : []));
        $tables = $current();
        foreach ($this->refTables as $t) {
            if (!in_array($t, $tables, true)) {
                $ddl = $this->server->query("SHOW CREATE TABLE `{$this->refDb}`.`$t`")->fetch(PDO::FETCH_NUM)[1];
                $ddl = preg_replace('/AUTO_INCREMENT=\d+\s*/', '', $ddl);
                $this->apply($tenant, $ddl, "table $t");
            }
        }
        $tables = $this->dry ? $tables : $current();
        foreach ($this->refTables as $t) {
            if (!in_array($t, $tables, true)) {
                continue;
            }
            [$refDefs, $refOrder] = $this->columnDefs($this->refDb, $t);
            [$curDefs] = $this->columnDefs($db, $t);
            $curLower = array_change_key_case($curDefs, CASE_LOWER);
            $prev = null;
            foreach ($refOrder as $col) {
                if (!isset($curLower[strtolower($col)])) {
                    $def = $refDefs[$col];
                    $after = $prev ? " AFTER `$prev`" : ' FIRST';
                    $ok = $this->apply($tenant, "ALTER TABLE `$t` ADD COLUMN $def$after", "column $t.$col");
                    if (!$ok && stripos($def, 'CURRENT_TIMESTAMP') !== false) {
                        // MySQL 5.5 allows only one CURRENT_TIMESTAMP column per table
                        $this->errors--;
                        $relaxed = preg_replace('/\s+NOT NULL|\s+DEFAULT\s+current_timestamp(\(\))?|\s+ON UPDATE\s+current_timestamp(\(\))?/i', '', $def) . ' NULL DEFAULT NULL';
                        $this->apply($tenant, "ALTER TABLE `$t` ADD COLUMN $relaxed$after", "column $t.$col (without automatic timestamp)");
                    }
                }
                $prev = $col;
            }
        }
        // keys the accounting module relies on (unique links between farm users / locations and the books)
        foreach ([['acct_users', 'uq_acct_users_farm_user', 'UNIQUE KEY `uq_acct_users_farm_user` (`farm_user_id`)'],
                  ['sites', 'uq_sites_farm_location', 'UNIQUE KEY `uq_sites_farm_location` (`farm_location_id`)'],
                  ['transactions', 'ix_txn_farm_ref', 'KEY `ix_txn_farm_ref` (`farm_ref`)'],
                  // the farm's reversals lock their records by these columns: without a key they would lock the whole table
                  ['animal_records', 'ix_ar_purchase_txn', 'KEY `ix_ar_purchase_txn` (`PURCHASE_TXN_ID`)'],
                  ['animal_sales', 'ix_as_sale_date', 'KEY `ix_as_sale_date` (`sale_date`)'],
                  ['mortality_records', 'ix_mr_date', 'KEY `ix_mr_date` (`mortality_date`)'],
                  ['mortality_records', 'ix_mr_batch', 'KEY `ix_mr_batch` (`batch_id`)'],
                  ['treatment_transactions', 'ix_tt_date', 'KEY `ix_tt_date` (`TRANSACTION_DATE`)'],
                  ['treatment_transactions', 'ix_tt_batch', 'KEY `ix_tt_batch` (`BATCH_ID`)'],
                  ['vaccination_records', 'ix_vr_date', 'KEY `ix_vr_date` (`VACCINATION_DATE`)'],
                  ['vaccination_records', 'ix_vr_batch', 'KEY `ix_vr_batch` (`BATCH_ID`)'],
                  ['vitamins_supplements_transactions', 'ix_vst_date', 'KEY `ix_vst_date` (`TRANSACTION_DATE`)'],
                  ['vitamins_supplements_transactions', 'ix_vst_batch', 'KEY `ix_vst_batch` (`BATCH_ID`)'],
                  // usage records by inventory item (stock ledgers) and by posting (reversals)
                  ['feed_transactions', 'ix_ft_txn', 'KEY `ix_ft_txn` (`ACCT_TXN_ID`)'],
                  ['treatment_transactions', 'ix_tt_item', 'KEY `ix_tt_item` (`ITEM_ID`)'],
                  ['treatment_transactions', 'ix_tt_txn', 'KEY `ix_tt_txn` (`ACCT_TXN_ID`)'],
                  ['vaccination_records', 'ix_vr_item', 'KEY `ix_vr_item` (`ITEM_ID`)'],
                  ['vaccination_records', 'ix_vr_txn', 'KEY `ix_vr_txn` (`ACCT_TXN_ID`)'],
                  ['vitamins_supplements_transactions', 'ix_vst_item', 'KEY `ix_vst_item` (`ITEM_ID`)'],
                  ['vitamins_supplements_transactions', 'ix_vst_txn', 'KEY `ix_vst_txn` (`ACCT_TXN_ID`)']] as [$t, $k, $def]) {
            if (!in_array($t, $tables, true)) {
                continue;
            }
            $s = $this->server->prepare('SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = ? AND TABLE_NAME = ? AND INDEX_NAME = ?');
            $s->execute([$db, $t, $k]);
            if (!$s->fetchColumn()) {
                $this->apply($tenant, "ALTER TABLE `$t` ADD $def", "key $t.$k");
            }
        }
    }

    /** missing triggers (farm classification, audit trail protection) */
    private function triggers(PDO $tenant, string $db): void
    {
        foreach ($this->triggerSql as $name => $sql) {
            $tr = $this->server->prepare('SELECT 1 FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA = ? AND TRIGGER_NAME = ?');
            $tr->execute([$db, $name]);
            if (!$tr->fetch()) {
                $this->apply($tenant, $sql, "trigger $name");
            }
        }
    }

    /** default reference rows of the farm tables (only rows that are missing) */
    private function referenceRows(PDO $tenant): void
    {
        if ($this->dry) {
            return;
        }
        foreach (['user_types', 'service_day_limits'] as $t) {
            foreach ($this->seedSql[$t] ?? [] as $sql) {
                try {
                    $n = $tenant->exec(preg_replace('/^INSERT\s+INTO/i', 'INSERT IGNORE INTO', $sql));
                    if ($n > 0) {
                        $this->say("  + $n default row(s) in $t");
                        $this->changes++;
                    }
                } catch (PDOException $e) {
                    $this->errors++;
                    $this->say("    ! seeding $t failed: " . $e->getMessage());
                }
            }
        }
        foreach (['animal_classifications'] as $t) {
            if (isset($this->seedSql[$t]) && (int)$tenant->query("SELECT COUNT(*) FROM `$t`")->fetchColumn() === 0) {
                foreach ($this->seedSql[$t] as $sql) {
                    $this->apply($tenant, $sql, "default rows in $t");
                }
            }
        }
    }

    /** 3. setup data of the books, when its tables are still empty; farm settings added later come in too */
    private function seedBooks(PDO $tenant, string $db): void
    {
        if ($this->dry && !in_array('accounts', $this->tables($db), true)) {
            $this->say('  [dry-run] setup data of the books (chart of accounts, lists, roles)');
            return;
        }
        $empty = (int)$tenant->query('SELECT COUNT(*) FROM accounts')->fetchColumn() === 0;
        $seed = (string)file_get_contents(dirname(__DIR__) . '/accounting/database/farm_seed.sql');
        if ($empty) {
            $this->say(($this->dry ? '  [dry-run] ' : '  + ') . 'setup data of the books (chart of accounts, default accounts, lists, roles)');
            if ($this->dry) {
                $this->changes++;
                return;
            }
            try {
                run_sql_script($tenant, $seed);
                $this->changes++;
            } catch (PDOException $e) {
                $this->errors++;
                $this->say('    ! failed: ' . $e->getMessage());
            }
            $this->keepClosedUntilConverted($tenant);
            return;
        }
        // books already set up: only settings and default accounts that a newer version added
        if ($this->dry) {
            return;
        }
        foreach (sql_split_statements($seed) as $st) {
            if (preg_match('/^INSERT\s+INTO\s+`?(settings|default_accounts)`?/i', $st, $mm)) {
                try {
                    $n = $tenant->exec(preg_replace('/^INSERT\s+INTO/i', 'INSERT IGNORE INTO', $st));
                    if ($n > 0) {
                        $this->say("  + $n new row(s) in {$mm[1]}");
                        $this->changes++;
                    }
                } catch (PDOException $e) {
                    $this->errors++;
                    $this->say("    ! {$mm[1]} failed: " . $e->getMessage());
                }
            }
        }
        $this->keepClosedUntilConverted($tenant);
    }

    /**
     * The books of a farm that existed before them open (settings.farm_books_schema) only once its earlier
     * stock, suppliers, buyers and animal costs have been carried over (FarmConversion sets both markers in one
     * transaction). Until then the farm's usage pages and the books say the database needs its update, so
     * nothing can be posted on top of a half-converted farm.
     */
    private function keepClosedUntilConverted(PDO $tenant): void
    {
        $converted = (int)$tenant->query("SELECT COUNT(*) FROM settings WHERE setting_key = 'farm_books_converted'")->fetchColumn() > 0;
        if (!$converted) {
            $tenant->exec("DELETE FROM settings WHERE setting_key = 'farm_books_schema'");
        }
    }

    /** 4. carry the farm's records over into its books (once) */
    private function convert(array $farm): void
    {
        require_once dirname(__DIR__) . '/accounting/app/init.php';
        $m = $this->m;
        $db = (string)$farm['db_name'];
        $record = ['farm_id' => (int)($farm['farm_id'] ?? 0), 'farm_name' => (string)($farm['farm_name'] ?? $db), 'db_name' => $db,
            'farm_code' => '', 'owner_email' => ''];
        Tenant::useFarm($record, fn() => db_connect($m['host'], $m['port'], $db, $m['user'], $m['pass']));
        if (FarmConversion::done()) {
            return;
        }
        $this->say('  + carrying the farm\'s records over into its books');
        try {
            $sum = (new FarmConversion(fn(string $s) => $this->say($s)))->run($record['farm_name']);
            $this->changes++;
            $this->say('    done: ' . $sum['sites'] . ' site(s), ' . $sum['items'] . ' item(s), stock ' . number_format($sum['stock_value'], 2)
                . ', ' . $sum['animals'] . ' animal(s), livestock ' . number_format($sum['livestock_value'], 2));
        } catch (Throwable $e) {
            if (DB::inTransaction()) {
                DB::rollBack();
            }
            $this->errors++;
            $this->say('    ! failed: ' . $e->getMessage());
        }
    }
}
