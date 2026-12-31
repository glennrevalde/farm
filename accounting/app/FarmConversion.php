<?php
declare(strict_types=1);

/**
 * Carries an existing farm's records over into its new books (run once per farm by tools/migrate.php,
 * after the accounting tables and their setup data are in place). Nothing is deleted: the farm's old
 * stock and purchase tables stay in the database as legacy_* tables.
 *
 *   1. one inventory site per farm location
 *   2. suppliers become vendors, buyers become customers
 *   3. every feed, medicine, vaccine and vitamin in the old stock tables becomes an inventory item
 *      (one item per name and unit within a category), its quantity and value at each location brought in
 *      by one opening inventory adjustment per location against Opening Balance Equity
 *   4. the feeding, medication, vaccination, vitamin and schedule records point to those items
 *      (the old stock row is kept in LEGACY_FEED_ID / LEGACY_ITEM_ID)
 *   5. every animal on the farm gets its book value (acquisition cost plus the feed, medicine, vaccine and
 *      vitamin costs recorded on it, less the costs it passed on to piglets), and Livestock gets the total
 *      by one opening journal entry against Opening Balance Equity
 *
 * The farm is marked converted in settings (farm_books_converted); running it again does nothing.
 */
final class FarmConversion
{
    /** legacy stock table => [farm use, id column, name column, quantity column, fixed unit or null] */
    private const STOCK = [
        'legacy_feeds'                => ['feed', 'FEED_ID', 'FEED_NAME', 'TOTAL_WEIGHT_KG', 'kg'],
        'legacy_medicines'            => ['medication', 'SUPPLY_ID', 'SUPPLY_NAME', 'TOTAL_STOCK', null],
        'legacy_vaccines'             => ['vaccination', 'SUPPLY_ID', 'SUPPLY_NAME', 'TOTAL_STOCK', null],
        'legacy_vitamins_supplements' => ['vitamins', 'SUPPLY_ID', 'SUPPLY_NAME', 'TOTAL_STOCK', null],
    ];

    private const CODE_PREFIX = ['feed' => 'FEED', 'medication' => 'MED', 'vaccination' => 'VAC', 'vitamins' => 'VIT'];

    /** @var callable */
    private $out;

    public function __construct(callable $out)
    {
        $this->out = $out;
    }

    private function say(string $s): void
    {
        ($this->out)($s);
    }

    public static function done(): bool
    {
        return (string)Settings::get('farm_books_converted', '') !== '';
    }

    private static function hasTable(string $t): bool
    {
        return (int)DB::value('SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = DATABASE() AND table_name = :t', ['t' => $t]) > 0;
    }

    /** Converts the farm; returns a short summary */
    public function run(string $farmName): array
    {
        if (self::done()) {
            return ['skipped' => true];
        }
        $date = date('Y-m-d');
        $sum = ['sites' => 0, 'vendors' => 0, 'customers' => 0, 'items' => 0, 'stock_value' => 0.0, 'animals' => 0, 'livestock_value' => 0.0];

        // made before the transaction: a CREATE TABLE would commit it half-way
        DB::run("CREATE TABLE IF NOT EXISTS legacy_item_map (
                   SOURCE_TABLE varchar(40) NOT NULL,
                   SOURCE_ID int(11) NOT NULL,
                   ITEM_ID int(11) NOT NULL,
                   LOCATION_ID int(11) NULL DEFAULT NULL,
                   PRIMARY KEY (SOURCE_TABLE, SOURCE_ID)
                 ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci");

        $was = Txn::$farmPosting;
        Txn::$farmPosting = true;
        try {
            // all or nothing: a failure leaves the farm unconverted, and the next run starts again
            DB::tx(function () use ($farmName, $date, &$sum) {
                // books that already hold the farm's own postings were opened without this carry-over (a farm built
                // from tenant_schema.sql, or an older update): converting now would count its stock and animals twice
                $used = (int)DB::value("SELECT (SELECT COUNT(*) FROM transactions WHERE farm_ref IS NOT NULL)
                                             + (SELECT COUNT(*) FROM livestock_book_entries)");
                if ($used > 0) {
                    throw new RuntimeException('the books of this farm are already in use, so its earlier records cannot be carried over automatically '
                        . '(they would be counted twice). Enter any opening balances that are missing in Accounting, then mark the farm '
                        . "as converted: INSERT INTO settings (setting_key, setting_value) VALUES ('farm_books_converted', NOW()).");
                }
                if ((string)Settings::get('company_name') === 'Farm' || trim((string)Settings::get('company_name')) === '') {
                    Settings::set('company_name', $farmName);
                }
                $sites = FarmBridge::syncLocations();
                $sum['sites'] = count($sites);
                $sum['vendors'] = $this->vendors();
                $sum['customers'] = $this->customers();
                [$sum['items'], $sum['stock_value']] = $this->stock($sites, $date);
                $this->remap();
                [$sum['animals'], $sum['livestock_value']] = $this->livestock($date);
                Settings::set('farm_books_converted', date('Y-m-d H:i:s'));
                // the books open for the farm only now, together with the carried-over figures
                Settings::set('farm_books_schema', (string)Schema::VERSION);
            });
        } finally {
            Txn::$farmPosting = $was;
            Settings::flush();
        }
        return $sum;
    }

    // ------------------------------------------------------------------ suppliers and buyers

    private function vendors(): int
    {
        $n = 0;
        $exists = fn(string $name) => (bool)DB::value('SELECT id FROM vendors WHERE LOWER(name) = LOWER(:n)', ['n' => $name]);
        if (self::hasTable('legacy_suppliers')) {
            foreach (DB::all('SELECT * FROM legacy_suppliers ORDER BY SUPPLIER_ID') as $s) {
                $name = mb_substr(trim((string)$s['SUPPLIER_NAME']), 0, 120);
                if ($name === '' || $exists($name)) {
                    continue;
                }
                DB::insert('vendors', [
                    'name' => $name, 'company_name' => $name,
                    'contact_person' => self::cut($s['CONTACT_PERSON'] ?? null, 100), 'phone' => self::cut($s['CONTACT_NUMBER'] ?? null, 40),
                    'email' => self::cut($s['EMAIL'] ?? null, 120), 'address' => self::cut($s['ADDRESS'] ?? null, 255),
                    'is_active' => in_array(strtolower(trim((string)($s['STATUS'] ?? 'active'))), ['0', 'inactive', 'disabled'], true) ? 0 : 1,
                    'notes' => 'Supplier from the farm system',
                ]);
                $n++;
            }
        }
        if (self::hasTable('legacy_items')) {
            foreach (DB::column("SELECT DISTINCT TRIM(SUPPLIER) FROM legacy_items WHERE SUPPLIER IS NOT NULL AND TRIM(SUPPLIER) <> ''") as $name) {
                $name = mb_substr((string)$name, 0, 120);
                if ($exists($name)) {
                    continue;
                }
                DB::insert('vendors', ['name' => $name, 'company_name' => $name, 'is_active' => 1, 'notes' => 'Supplier named on the farm\'s purchases']);
                $n++;
            }
        }
        $this->say("    vendors added: $n");
        return $n;
    }

    private function customers(): int
    {
        $n = 0;
        $find = fn(string $name) => DB::value('SELECT id FROM customers WHERE parent_id IS NULL AND LOWER(name) = LOWER(:n)', ['n' => $name]);
        $type = DB::value("SELECT id FROM customer_types WHERE name = 'Livestock Buyer'");
        $add = function (string $name, array $extra = []) use (&$n, $find, $type) {
            $name = mb_substr(trim($name), 0, 120);
            if ($name === '' || $find($name)) {
                return;
            }
            DB::insert('customers', $extra + ['name' => $name, 'company_name' => $name, 'customer_type_id' => $type ?: null, 'is_active' => 1,
                'notes' => 'Buyer from the farm system']);
            $n++;
        };
        if (self::hasTable('legacy_buyers')) {
            foreach (DB::all('SELECT * FROM legacy_buyers ORDER BY BUYER_ID') as $b) {
                $add((string)$b['FULL_NAME'], ['phone' => self::cut($b['CONTACT_NO'] ?? null, 40), 'billing_address' => self::cut($b['ADDRESS'] ?? null, 255),
                    'is_active' => (int)($b['IS_ACTIVE'] ?? 1) === 0 ? 0 : 1]);
            }
        }
        foreach (DB::column("SELECT DISTINCT TRIM(customer_name) FROM animal_sales WHERE customer_name IS NOT NULL AND TRIM(customer_name) <> ''") as $name) {
            $add((string)$name);
        }
        foreach (DB::column("SELECT DISTINCT TRIM(recipient_buyer) FROM mortality_records WHERE recipient_buyer IS NOT NULL AND TRIM(recipient_buyer) <> ''") as $name) {
            $add((string)$name);
        }
        // the farm tables use other character sets and collations than the books: compare in the books' collation
        DB::run('UPDATE animal_sales s JOIN customers c ON c.parent_id IS NULL
                    AND LOWER(c.name) = LOWER(CONVERT(TRIM(s.customer_name) USING utf8mb4)) COLLATE utf8mb4_unicode_ci
                    SET s.customer_id = c.id WHERE s.customer_id IS NULL');
        DB::run('UPDATE mortality_records m JOIN customers c ON c.parent_id IS NULL
                    AND LOWER(c.name) = LOWER(CONVERT(TRIM(m.recipient_buyer) USING utf8mb4)) COLLATE utf8mb4_unicode_ci
                    SET m.customer_id = c.id WHERE m.customer_id IS NULL');
        $this->say("    customers added: $n");
        return $n;
    }

    // ------------------------------------------------------------------ items and opening stock

    private function stock(array $sites, string $date): array
    {
        $units = self::hasTable('legacy_units') ? DB::pairs('SELECT UNIT_ID, UNIT_ABBR FROM legacy_units') : [];
        $uomSets = DB::pairs('SELECT base_unit, id FROM uom_sets');
        $assetAccts = [];
        foreach (FarmCategories::ASSET_ACCOUNTS as $cat => $code) {
            $assetAccts[$cat] = (int)DB::value('SELECT id FROM accounts WHERE code = :c', ['c' => $code]);
        }
        $defaultAsset = Accts::get('inventory_asset');
        $itemsMade = 0;
        $byKey = [];
        $opening = [];     // site => lines
        foreach (self::STOCK as $table => [$use, $idCol, $nameCol, $qtyCol, $fixedUnit]) {
            if (!self::hasTable($table)) {
                continue;
            }
            $catName = FarmCategories::USES[$use];
            $catId = (int)DB::value('SELECT id FROM item_categories WHERE name = :n', ['n' => $catName]);
            foreach (DB::all("SELECT * FROM `$table` ORDER BY `$idCol`") as $r) {
                $name = mb_substr(trim((string)$r[$nameCol]), 0, 120);
                if ($name === '') {
                    $name = $catName . ' #' . $r[$idCol];
                }
                $unit = $fixedUnit ?? (string)($units[(int)($r['UNIT_ID'] ?? 0)] ?? '');
                $unit = $unit === 'pcs' ? 'pc' : ($unit === 'ml' ? 'mL' : $unit);
                $unit = mb_substr($unit !== '' ? $unit : 'pc', 0, 20);
                $key = $use . '|' . mb_strtolower($name) . '|' . mb_strtolower($unit);
                $qty = round((float)$r[$qtyCol], 4);
                $value = round((float)($r['TOTAL_COST'] ?? 0), 2);
                if (!isset($byKey[$key])) {
                    $code = $this->freeCode(self::CODE_PREFIX[$use]);
                    $byKey[$key] = DB::insert('items', [
                        'item_type' => 'inventory', 'code' => $code, 'name' => $name, 'description' => $name, 'purchase_description' => $name,
                        'category_id' => $catId ?: null, 'unit' => $unit, 'uom_set_id' => $uomSets[$unit] ?? null,
                        'cost' => $qty > 0 ? round($value / $qty, 4) : 0, 'avg_cost' => 0, 'sales_price' => 0,
                        'income_account_id' => Accts::get('sales_income'), 'cogs_account_id' => Accts::get('cogs'),
                        'asset_account_id' => ($assetAccts[$catName] ?? 0) ?: $defaultAsset, 'is_active' => 1,
                    ]);
                    $itemsMade++;
                }
                $itemId = $byKey[$key];
                $loc = isset($r['LOCATION_ID']) && $r['LOCATION_ID'] !== null ? (int)$r['LOCATION_ID'] : null;
                DB::run('INSERT IGNORE INTO legacy_item_map (SOURCE_TABLE, SOURCE_ID, ITEM_ID, LOCATION_ID) VALUES (:t, :s, :i, :l)',
                    ['t' => $table, 's' => (int)$r[$idCol], 'i' => $itemId, 'l' => $loc]);
                if ($qty > 0 && $loc !== null && isset($sites[$loc])) {
                    $opening[$sites[$loc]][] = ['line_kind' => 'item', 'item_id' => $itemId, 'qty' => $qty,
                        'rate' => $value > 0 ? round($value / $qty, 6) : 0, 'value_change' => 0, 'site_id' => $sites[$loc],
                        'description' => 'Opening stock (' . $table . ' #' . $r[$idCol] . ')', 'class_id' => null];
                } elseif ($qty > 0) {
                    $this->say("    ! $table #{$r[$idCol]} ($name) has no farm location; its stock was not brought in");
                } elseif ($qty < 0) {
                    $this->say("    ! $table #{$r[$idCol]} ($name) had a negative stock (" . $qty . "); not brought in");
                }
            }
        }
        $value = 0.0;
        foreach ($opening as $site => $lines) {
            $id = Txn::save('inventory_adjustment', [
                'txn_date' => $date, 'site_id' => $site, 'account_id' => Accts::get('opening_equity'),
                'memo' => 'Opening stock carried over from the farm\'s inventory', 'ref_no' => 'OPENING', 'status' => 'open',
                'class_id' => null, 'farm_ref' => 'opening:stock:' . $site,
            ], $lines, null, ['reason' => 'Farm data conversion']);
            $value += (float)DB::value('SELECT COALESCE(SUM(ABS(cost_amount)), 0) FROM transaction_lines WHERE txn_id = :t', ['t' => $id]);
        }
        $this->say("    items made: $itemsMade, opening stock value: " . number_format($value, 2));
        return [$itemsMade, round($value, 2)];
    }

    private function freeCode(string $prefix): string
    {
        $n = (int)DB::value("SELECT COUNT(*) FROM items WHERE code LIKE :p", ['p' => $prefix . '-%']);
        do {
            $code = sprintf('%s-%04d', $prefix, ++$n);
        } while (DB::value('SELECT id FROM items WHERE code = :c', ['c' => $code]));
        return $code;
    }

    // ------------------------------------------------------------------ farm records point to the items

    private function remap(): void
    {
        $map = fn(string $table) => "SELECT SOURCE_ID, ITEM_ID, LOCATION_ID FROM legacy_item_map WHERE SOURCE_TABLE = '$table'";
        // a record whose old stock row no longer exists keeps the old id in LEGACY_*_ID and points to no item (0)
        DB::run("UPDATE feed_transactions ft LEFT JOIN (" . $map('legacy_feeds') . ") m ON m.SOURCE_ID = ft.FEED_ID
                    SET ft.LEGACY_FEED_ID = ft.FEED_ID, ft.FEED_ID = COALESCE(m.ITEM_ID, 0), ft.LOCATION_ID = COALESCE(ft.LOCATION_ID, m.LOCATION_ID)
                  WHERE ft.LEGACY_FEED_ID IS NULL AND ft.ACCT_TXN_ID IS NULL");
        foreach ([
            'treatment_transactions' => 'legacy_medicines',
            'vaccination_records' => 'legacy_vaccines',
            'vitamins_supplements_transactions' => 'legacy_vitamins_supplements',
        ] as $t => $src) {
            DB::run("UPDATE `$t` x LEFT JOIN (" . $map($src) . ") m ON m.SOURCE_ID = x.ITEM_ID
                        SET x.LEGACY_ITEM_ID = x.ITEM_ID, x.ITEM_ID = COALESCE(m.ITEM_ID, 0), x.LOCATION_ID = COALESCE(x.LOCATION_ID, m.LOCATION_ID)
                      WHERE x.LEGACY_ITEM_ID IS NULL AND x.ACCT_TXN_ID IS NULL AND x.ITEM_ID IS NOT NULL");
        }
        foreach (['Medication' => 'legacy_medicines', 'Vaccination' => 'legacy_vaccines', 'Vitamins' => 'legacy_vitamins_supplements'] as $type => $src) {
            DB::run("UPDATE event_schedules e LEFT JOIN (" . $map($src) . ") m ON m.SOURCE_ID = e.ITEM_ID
                        SET e.LEGACY_ITEM_ID = e.ITEM_ID, e.ITEM_ID = m.ITEM_ID
                      WHERE e.EVENT_TYPE = :t AND e.LEGACY_ITEM_ID IS NULL AND e.ITEM_ID IS NOT NULL", ['t' => $type]);
        }
        $this->say('    feeding, medication, vaccination, vitamin and schedule records now point to the inventory items');
    }

    // ------------------------------------------------------------------ livestock

    private function livestock(string $date): array
    {
        if ((int)DB::value("SELECT COUNT(*) FROM livestock_book_entries WHERE ENTRY_TYPE = 'opening'") > 0) {
            return [0, 0.0];
        }
        $rows = DB::all("
            SELECT a.ANIMAL_ID, a.TAG_NO,
                   COALESCE(a.ACQUISITION_COST, 0)
                 + COALESCE((SELECT SUM(TRANSACTION_COST) FROM feed_transactions WHERE ANIMAL_ID = a.ANIMAL_ID), 0)
                 + COALESCE((SELECT SUM(TOTAL_COST) FROM treatment_transactions WHERE ANIMAL_ID = a.ANIMAL_ID), 0)
                 + COALESCE((SELECT SUM(VACCINE_COST) FROM vaccination_records WHERE ANIMAL_ID = a.ANIMAL_ID), 0)
                 + COALESCE((SELECT SUM(TOTAL_COST) FROM vitamins_supplements_transactions WHERE ANIMAL_ID = a.ANIMAL_ID), 0)
                 - COALESCE((SELECT SUM(SOW_COST) FROM cost_transfers WHERE SOW_ID = a.ANIMAL_ID), 0)
                 - COALESCE((SELECT SUM(BOAR_COST) FROM cost_transfers WHERE BOAR_ID = a.ANIMAL_ID), 0) AS book_value
              FROM animal_records a
             WHERE a.IS_ACTIVE = 1 AND COALESCE(a.CURRENT_STATUS, '') NOT IN ('Sold', 'Dead', 'Deceased')
             ORDER BY a.ANIMAL_ID");
        $total = 0.0;
        $count = 0;
        $entries = [];
        foreach ($rows as $r) {
            $v = round(max(0, (float)$r['book_value']), 2);
            if ($v < 0.005) {
                continue;
            }
            $entries[] = [(int)$r['ANIMAL_ID'], $v];
            $total += $v;
            $count++;
        }
        $total = round($total, 2);
        $txn = null;
        if ($total > 0) {
            $txn = Txn::save('journal', [
                'txn_date' => $date, 'memo' => 'Opening book value of the animals on the farm', 'ref_no' => 'OPENING', 'status' => 'open',
                'class_id' => null, 'farm_ref' => 'opening:livestock',
            ], [
                ['line_kind' => 'journal', 'account_id' => Accts::get('livestock'), 'amount' => $total, 'description' => $count . ' animals on the farm', 'class_id' => null],
                ['line_kind' => 'journal', 'account_id' => Accts::get('opening_equity'), 'amount' => -$total, 'description' => 'Opening book value of livestock', 'class_id' => null],
            ], null, ['reason' => 'Farm data conversion']);
        }
        foreach ($entries as [$animal, $v]) {
            DB::insert('livestock_book_entries', ['ANIMAL_ID' => $animal, 'ENTRY_DATE' => $date . ' 00:00:00', 'ENTRY_TYPE' => 'opening',
                'AMOUNT' => $v, 'ACCT_TXN_ID' => $txn, 'SOURCE_TABLE' => 'animal_records', 'SOURCE_ID' => (string)$animal,
                'NOTES' => 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets']);
        }
        $this->say("    livestock: $count animals, opening book value " . number_format($total, 2));
        return [$count, $total];
    }

    private static function cut($v, int $len): ?string
    {
        $v = trim((string)$v);
        return $v === '' ? null : mb_substr($v, 0, $len);
    }
}
