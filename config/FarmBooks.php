<?php
// config/FarmBooks.php
//
// The farm pages' link to the accounting books of the active farm (the accounting module lives in
// accounting/ and keeps its tables in the same farm database).
//
//   farm_books_allowed()      → may the signed-in farm user open Accounting? (navigation bar)
//   farm_books()              → loads the accounting module for this request (FarmBridge::bootEmbedded)
//   farm_books_*()            → stock and postings used by feeding, medication, vaccination, vitamins,
//                               animal purchases, sales and mortality (defined further down)
//
// Accounting classes are only loaded when a function below needs them, so including this file costs nothing.

require_once __DIR__ . '/FarmConnection.php';

if (!function_exists('farm_books_allowed')) {

    /** Web path of the accounting module, e.g. "/FarmSystem/accounting/index.php" */
    function farm_books_url(string $route = 'home.dashboard', array $params = []): string
    {
        $q = http_build_query(array_merge(['p' => $route], $params));
        return app_base_path() . 'accounting/index.php?' . $q;
    }

    /**
     * True when the signed-in farm user can open the books: the farm's owner and its Super Admins always,
     * anyone else once an accounting role has been given to them (Accounting > User Accounts).
     */
    function farm_books_allowed(): bool
    {
        $fu = $_SESSION['user'] ?? null;
        if (!is_array($fu) || empty($fu['USER_ID']) || empty($_SESSION['active_farm']['farm_id'])) {
            return false;
        }
        if ((int)($fu['USER_TYPE'] ?? 0) >= 4) {
            return true;
        }
        $key = (int)$_SESSION['active_farm']['farm_id'] . ':' . (int)$fu['USER_ID'];
        $cache = $_SESSION['farm_books_nav'] ?? null;
        if (is_array($cache) && ($cache['key'] ?? '') === $key && time() - (int)($cache['at'] ?? 0) < 60) {
            return (bool)$cache['ok'];
        }
        $ok = false;
        try {
            $pdo = $GLOBALS['__farm_pdo'] ?? getFarmConnection((int)$_SESSION['active_farm']['farm_id']);
            $st = $pdo->prepare("SELECT 1 FROM acct_users a JOIN user_roles ur ON ur.user_id = a.id
                                  WHERE a.farm_user_id = ? AND a.status = 'active' LIMIT 1");
            $st->execute([(int)$fu['USER_ID']]);
            $ok = (bool)$st->fetchColumn();
            if (!$ok) {
                // the farm's owner (by e-mail of the central owner account)
                $farm = farm_record((int)$_SESSION['active_farm']['farm_id']);
                if ($farm) {
                    $o = central_db()->prepare('SELECT email FROM users WHERE user_id = ? LIMIT 1');
                    $o->execute([(int)$farm['owner_id']]);
                    $ok = strcasecmp(trim((string)$o->fetchColumn()), trim((string)($fu['EMAIL'] ?? ''))) === 0;
                }
            }
        } catch (Throwable $e) {
            $ok = false;    // the farm's database has no accounting tables yet
        }
        $_SESSION['farm_books_nav'] = ['key' => $key, 'ok' => $ok, 'at' => time()];
        return $ok;
    }

    /** Loads the accounting module and opens the active farm's books for the signed-in farm user */
    function farm_books(): void
    {
        require_once __DIR__ . '/../accounting/app/embed.php';
        FarmBridge::bootEmbedded();
    }

    /** Category of the accounting inventory each farm use takes its items from */
    function farm_use_category(string $use): string
    {
        return [
            'feed'        => 'Feeds & Feeding Supplies',
            'medication'  => 'Medicines',
            'vaccination' => 'Vaccines',
            'vitamins'    => 'Vitamins & Supplements',
        ][$use] ?? '';
    }

    /** The inventory category of a farm use (feed, medication, ...) or, given a category name, that name */
    function farm_category_name(string $useOrCategory): string
    {
        return farm_use_category($useOrCategory) ?: $useOrCategory;
    }

    /**
     * The stock of a farm use (feed, medication, vaccination, vitamins) or of any inventory category, by item and
     * farm location, read straight from the books' tables with the farm's own connection (no posting involved).
     * Rows: item_id, code, name, description, unit, avg_cost, unit_cost, reorder_point, location_id, location_name,
     * qty, value, first_date and last_date (first and latest stock movement of the item at that location).
     * $which: true = only the locations that have some of the item; 'stocked' = the locations the item has been
     * stocked at (on hand now or not); false = every active item at every location.
     */
    function farm_stock_rows(PDO $conn, string $use, ?int $locationId = null, $which = true): array
    {
        $sql = "SELECT i.id AS item_id, i.code, i.name, i.description, i.unit, i.avg_cost, i.cost, i.reorder_point,
                       s.farm_location_id AS location_id, l.LOCATION_NAME AS location_name,
                       COALESCE(st.qty_on_hand, 0) AS qty, mv.first_date, mv.last_date
                  FROM items i
                  JOIN item_categories c ON c.id = i.category_id AND c.name = ?
                  JOIN sites s ON s.farm_location_id IS NOT NULL AND s.is_active = 1
                  LEFT JOIN locations l ON l.LOCATION_ID = s.farm_location_id
                  LEFT JOIN item_site_stock st ON st.item_id = i.id AND st.site_id = s.id
                  LEFT JOIN (SELECT m.item_id, m.site_id, MIN(m.txn_date) AS first_date, MAX(m.txn_date) AS last_date
                               FROM inventory_movements m
                               JOIN items mi ON mi.id = m.item_id
                               JOIN item_categories mc ON mc.id = mi.category_id AND mc.name = ?
                              GROUP BY m.item_id, m.site_id) mv ON mv.item_id = i.id AND mv.site_id = s.id
                 WHERE i.is_active = 1 AND i.item_type IN ('inventory', 'assembly')"
             . ($locationId !== null ? ' AND s.farm_location_id = ?' : '')
             . ($which === true ? ' AND COALESCE(st.qty_on_hand, 0) > 0' : '')
             . ($which === 'stocked' ? ' AND (st.item_id IS NOT NULL OR mv.item_id IS NOT NULL)' : '')
             . ' ORDER BY i.name, l.LOCATION_NAME';
        $cat = farm_category_name($use);
        try {
            $st = $conn->prepare($sql);
            $st->execute($locationId !== null ? [$cat, $cat, $locationId] : [$cat, $cat]);
            $rows = $st->fetchAll(PDO::FETCH_ASSOC);
        } catch (PDOException $e) {
            error_log('[FarmSystem] farm_stock_rows: ' . $e->getMessage());
            return [];      // the farm's database has no accounting tables yet
        }
        foreach ($rows as &$r) {
            $r['item_id'] = (int)$r['item_id'];
            $r['location_id'] = (int)$r['location_id'];
            $r['qty'] = round((float)$r['qty'], 4);
            $r['unit_cost'] = (float)$r['avg_cost'] > 0 ? (float)$r['avg_cost'] : (float)$r['cost'];
            $r['value'] = round($r['qty'] * $r['unit_cost'], 2);
        }
        unset($r);
        return $rows;
    }

    /**
     * Rows for the farm's stock reports, with the column names of its old stock tables (FEED_ID / SUPPLY_ID,
     * FEED_NAME / SUPPLY_NAME, TOTAL_WEIGHT_KG / TOTAL_STOCK, TOTAL_COST = value at average cost, UNIT_NAME,
     * DATE_CREATED(_FMT) = first stock movement, DATE_UPDATED_FMT / LAST_UPDATED_FMT = latest one, LOCATION_ID,
     * LOCATION_NAME, CODE, REORDER_POINT).
     *   $f: location_id, date_from, date_to (latest movement in the range), search, by_location (default true:
     *   one row per item and location; false: one row per item, all locations together)
     */
    function farm_stock_report(PDO $conn, string $use, array $f = []): array
    {
        $loc = !empty($f['location_id']) ? (int)$f['location_id'] : null;
        $rows = farm_stock_rows($conn, $use, $loc, 'stocked');
        $search = strtolower(trim((string)($f['search'] ?? '')));
        $out = [];
        foreach ($rows as $r) {
            if ($search !== '' && strpos(strtolower($r['name'] . ' ' . $r['code']), $search) === false) {
                continue;
            }
            $key = ($f['by_location'] ?? true) ? $r['item_id'] . ':' . $r['location_id'] : (string)$r['item_id'];
            if (!isset($out[$key])) {
                $out[$key] = $r;
                continue;
            }
            $o = &$out[$key];
            $o['qty'] += $r['qty'];
            $o['value'] += $r['value'];
            $o['first_date'] = min(array_filter([$o['first_date'], $r['first_date']]) ?: [null]);
            $o['last_date'] = max(array_filter([$o['last_date'], $r['last_date']]) ?: [null]);
            $o['location_id'] = null;
            $o['location_name'] = 'All locations';
            unset($o);
        }
        $list = [];
        foreach ($out as $r) {
            if (!empty($f['date_from']) && !empty($f['date_to'])
                && (!$r['last_date'] || $r['last_date'] < $f['date_from'] || $r['last_date'] > $f['date_to'])) {
                continue;
            }
            $first = $r['first_date'] ? strtotime($r['first_date']) : false;
            $last = $r['last_date'] ? strtotime($r['last_date']) : false;
            $list[] = [
                'ITEM_ID' => $r['item_id'], 'FEED_ID' => $r['item_id'], 'SUPPLY_ID' => $r['item_id'], 'CODE' => $r['code'],
                'FEED_NAME' => $r['name'], 'SUPPLY_NAME' => $r['name'], 'ITEM_NAME' => $r['name'],
                'TOTAL_WEIGHT_KG' => round($r['qty'], 4), 'TOTAL_STOCK' => round($r['qty'], 4),
                'TOTAL_COST' => round($r['value'], 2), 'UNIT_COST' => $r['unit_cost'], 'UNIT_ID' => null, 'UNIT_NAME' => $r['unit'], 'UNIT_ABBR' => $r['unit'],
                'REORDER_POINT' => (float)$r['reorder_point'],
                'DATE_CREATED' => $r['first_date'], 'DATE_CREATED_FMT' => $first ? date('m/d/Y', $first) : '',
                'DATE_UPDATED' => $r['last_date'], 'DATE_UPDATED_FMT' => $last ? date('m/d/Y', $last) : '',
                'LAST_UPDATED_FMT' => $last ? date('m/d/Y', $last) : '', 'EXPIRATION_DATE' => null, 'EXPIRATION_DATE_FMT' => '',
                'LOCATION_ID' => $r['location_id'], 'LOCATION_NAME' => $r['location_name'],
            ];
        }
        return $list;
    }

    /**
     * Stock ledger of one inventory item of a farm use, from the books' stock movements (at one farm location or
     * at all of them). The stock carried over from the farm's old inventory shows as one opening line.
     *   $usageLabel: what the farm's own use is called on the page ("Feeding Usage", "Vaccination", ...)
     * Returns null when the item is not an item of that use, else ['item' => [...], 'rows' => [...]] where item has
     * ITEM_ID, CODE, NAME (and FEED_NAME / SUPPLY_NAME), QTY (and TOTAL_WEIGHT_KG / TOTAL_STOCK), UNIT_ABBR,
     * UNIT_NAME, LOCATION_NAME, EXPIRATION_DATE (null) and each row raw_date, txn_date_fmt, txn_type
     * ('Purchase', the usage label, 'Adjustment (...)', ...), effect ('Add' / 'Deduct'), qty (positive), remarks.
     */
    function farm_item_ledger(PDO $conn, string $use, int $itemId, ?int $locationId, string $usageLabel): ?array
    {
        try {
            $st = $conn->prepare('SELECT i.id, i.code, i.name, i.unit FROM items i JOIN item_categories c ON c.id = i.category_id AND c.name = ? WHERE i.id = ?');
            $st->execute([farm_category_name($use), $itemId]);
            $item = $st->fetch(PDO::FETCH_ASSOC);
        } catch (PDOException $e) {
            error_log('[FarmSystem] farm_item_ledger: ' . $e->getMessage());
            return null;
        }
        if (!$item) {
            return null;
        }
        $qty = 0.0;
        $locName = 'All locations';
        foreach (farm_stock_rows($conn, $use, $locationId, 'stocked') as $r) {
            if ($r['item_id'] === (int)$item['id']) {
                $qty += $r['qty'];
                if ($locationId !== null) {
                    $locName = (string)$r['location_name'];
                }
            }
        }
        $sql = "SELECT m.qty, m.created_at, t.txn_date, t.txn_type, t.txn_no, t.ref_no, t.memo, t.farm_ref,
                       COALESCE(v.name, t.payee_name) AS party, loc.LOCATION_NAME
                  FROM inventory_movements m
                  JOIN transactions t ON t.id = m.txn_id
                  LEFT JOIN vendors v ON v.id = t.vendor_id
                  LEFT JOIN sites s ON s.id = m.site_id
                  LEFT JOIN locations loc ON loc.LOCATION_ID = s.farm_location_id
                 WHERE m.item_id = ? AND t.is_voided = 0 AND m.qty <> 0" . ($locationId !== null ? ' AND s.farm_location_id = ?' : '');
        $st = $conn->prepare($sql);
        $st->execute($locationId !== null ? [$itemId, $locationId] : [$itemId]);
        $rows = [];
        foreach ($st->fetchAll(PDO::FETCH_ASSOC) as $m) {
            $ref = (string)$m['farm_ref'];
            $in = (float)$m['qty'] > 0;
            $where = $locationId === null && $m['LOCATION_NAME'] ? ' | ' . $m['LOCATION_NAME'] : '';
            if (in_array($m['txn_type'], ['bill', 'item_receipt', 'check'], true)) {
                $type = 'Purchase';
                $remarks = 'Supplier: ' . ($m['party'] ?: 'N/A') . ' | Ref: ' . ($m['ref_no'] ?: $m['txn_no']);
            } elseif ($m['txn_type'] === 'vendor_credit') {
                $type = 'Returned to Supplier';
                $remarks = 'Supplier: ' . ($m['party'] ?: 'N/A') . ' | Ref: ' . ($m['ref_no'] ?: $m['txn_no']);
            } elseif (strpos($ref, 'opening:') === 0) {
                $type = 'Adjustment (Opening balance)';
                $remarks = 'Stock carried over from the farm inventory | ' . $m['txn_no'];
            } elseif (strpos($ref, 'return:') === 0) {
                $type = 'Adjustment (Reversal)';
                $remarks = trim(($m['memo'] ?? '') . ' | ' . $m['txn_no'], ' |');
            } elseif ($ref !== '' && strpos($ref, $use . ':') === 0) {
                $type = $usageLabel;
                $remarks = trim(($m['memo'] ?? '') . ' | ' . $m['txn_no'], ' |');
            } else {
                $type = 'Adjustment (' . (class_exists('Txn', false) ? Txn::label($m['txn_type']) : ucwords(str_replace('_', ' ', $m['txn_type']))) . ')';
                $remarks = trim(($m['memo'] ?? '') . ' | ' . $m['txn_no'], ' |');
            }
            $when = $m['txn_date'] . ' ' . date('H:i:s', strtotime((string)$m['created_at']));
            $rows[] = ['raw_date' => $when, 'txn_date_fmt' => date('m/d/Y h:i A', strtotime($when)), 'txn_type' => $type,
                'effect' => $in ? 'Add' : 'Deduct', 'qty' => round(abs((float)$m['qty']), 4), 'remarks' => $remarks . $where];
        }
        $unit = $item['unit'] ?: 'units';
        return [
            'item' => [
                'ITEM_ID' => (int)$item['id'], 'CODE' => $item['code'], 'NAME' => $item['name'], 'FEED_NAME' => $item['name'],
                'SUPPLY_NAME' => $item['name'], 'QTY' => round($qty, 4), 'TOTAL_WEIGHT_KG' => round($qty, 4), 'TOTAL_STOCK' => round($qty, 4),
                'UNIT_ABBR' => $unit, 'UNIT_NAME' => $unit, 'LOCATION_NAME' => $locName, 'EXPIRATION_DATE' => null,
            ],
            'rows' => $rows,
        ];
    }

    /**
     * The items a farm use can pick from (medication, vaccination, vitamins forms): every item of the use's
     * category that has been stocked at a farm location, with ITEM_ID, ITEM_NAME, CODE, UNIT_ABBR, UNIT_COST,
     * TOTAL_QTY (all locations), BY_LOCATION ([location_id => qty]) and EXPIRATION_DATE (null: the books do not
     * track expiry). $locationId limits the quantities to one location (a user restricted to it).
     */
    function farm_use_item_options(PDO $conn, string $use, ?int $locationId = null): array
    {
        $items = [];
        foreach (farm_stock_rows($conn, $use, $locationId, 'stocked') as $r) {
            $id = $r['item_id'];
            if (!isset($items[$id])) {
                $items[$id] = ['ITEM_ID' => $id, 'ITEM_NAME' => $r['name'], 'CODE' => $r['code'], 'UNIT_ABBR' => $r['unit'] ?: 'units',
                    'UNIT_COST' => $r['unit_cost'], 'TOTAL_QTY' => 0.0, 'BY_LOCATION' => [], 'EXPIRATION_DATE' => null];
            }
            $items[$id]['TOTAL_QTY'] = round($items[$id]['TOTAL_QTY'] + $r['qty'], 4);
            $items[$id]['BY_LOCATION'][$r['location_id']] = $r['qty'];
        }
        return array_values($items);
    }

    /** Quantity on hand of a farm use's items (all of them), at one farm location or at all of them */
    function farm_stock_total(PDO $conn, string $use, ?int $locationId = null): float
    {
        return round(array_sum(array_column(farm_stock_rows($conn, $use, $locationId, true), 'qty')), 4);
    }

    /** True when the farm database has the table (e.g. the archives of the old inventory, legacy_*) */
    function farm_has_table(PDO $conn, string $table): bool
    {
        static $known = [];
        $key = spl_object_hash($conn) . ':' . $table;
        if (!isset($known[$key])) {
            try {
                $st = $conn->prepare('SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = ?');
                $st->execute([$table]);
                $known[$key] = (int)$st->fetchColumn() > 0;
            } catch (PDOException $e) {
                $known[$key] = false;
            }
        }
        return $known[$key];
    }

    /** Item type of a category in the farm's purchase records from before the books (legacy_items) */
    function farm_legacy_item_type(string $category): ?int
    {
        return [
            'Medicines' => 1, 'Feeds & Feeding Supplies' => 2, 'Housing & Facilities' => 3, 'Farm Equipment & Tools' => 4,
            'Sanitation & Waste Management' => 5, 'Breeding & Reproduction' => 6, 'Administration & Records' => 7,
            'Maintenance & Parts' => 8, 'Utilities & Consumables' => 9, 'Vitamins & Supplements' => 10, 'Vaccines' => 11,
            'Others' => 12, 'Livestock' => 13,
        ][$category] ?? null;
    }

    /**
     * How many purchases of stock were recorded in the books between two dates (bills, item receipts and checks with
     * item lines; animal purchases are not stock), optionally at one farm location. Used by the activity counters.
     */
    function farm_purchase_count(PDO $conn, string $from, string $to, ?int $loc = null): int
    {
        $sql = "SELECT COUNT(DISTINCT t.id)
                  FROM transaction_lines l
                  JOIN transactions t ON t.id = l.txn_id
                  JOIN items i ON i.id = l.item_id
                  LEFT JOIN sites s ON s.id = COALESCE(l.site_id, t.site_id)
                 WHERE t.txn_type IN ('bill', 'item_receipt', 'check') AND t.is_voided = 0 AND t.is_pending = 0
                   AND l.line_kind <> 'expense' AND i.item_type IN ('inventory', 'assembly', 'non_inventory')
                   AND t.txn_date BETWEEN ? AND ?";
        $p = [$from, $to];
        if ($loc !== null) {
            $sql .= ' AND s.farm_location_id = ?';
            $p[] = $loc;
        }
        try {
            $st = $conn->prepare($sql);
            $st->execute($p);
            return (int)$st->fetchColumn();
        } catch (PDOException $e) {
            error_log('[FarmSystem] farm_purchase_count: ' . $e->getMessage());
            return 0;
        }
    }

    /**
     * Purchases of the items of a category (or farm use): the item lines of bills, item receipts and checks in the
     * books (supplier debit memos count negative) and, unless $f['archive'] is false, the farm's confirmed purchase
     * records from before it had its books (legacy_items).
     *   $f: location_id, date_from, date_to (Y-m-d), search, archive, status (not given: confirmed archive records
     *   only; '' = every archive record, confirmed (1) or never confirmed (0); '1' / '0' = only those — the books
     *   only hold confirmed purchases)
     * Rows, newest first, with the column names of the farm's old purchase records:
     *   SOURCE ('books' / 'archive'), TXN_ID, TXN_NO, TXN_TYPE, ITEM_ID, ITEM_NAME, ITEM_DESCRIPTION, UNIT,
     *   DATE_OF_PURCHASE (Y-m-d), DATE_OF_PURCHASE_FMT, CREATED_AT, DATE_ADDED_FMT, QUANTITY, BASE_QTY (quantity in
     *   the item's stock unit), UNIT_COST, TOTAL_COST, LOCATION_ID, LOCATION_NAME, SUPPLIER, REFERENCE_NO,
     *   EXPIRATION_DATE, STATUS (1)
     */
    function farm_purchase_lines(PDO $conn, string $useOrCategory, array $f = []): array
    {
        $cat = farm_category_name($useOrCategory);
        $loc = !empty($f['location_id']) ? (int)$f['location_id'] : null;
        $from = !empty($f['date_from']) ? (string)$f['date_from'] : null;
        $to = !empty($f['date_to']) ? (string)$f['date_to'] : null;
        $search = trim((string)($f['search'] ?? ''));
        $status = array_key_exists('status', $f) ? (string)$f['status'] : '1';
        $rows = [];

        $sql = "SELECT 'books' AS SOURCE, t.id AS TXN_ID, t.txn_no AS TXN_NO, t.txn_type AS TXN_TYPE,
                       i.id AS ITEM_ID, i.name AS ITEM_NAME,
                       COALESCE(NULLIF(l.description, ''), NULLIF(i.purchase_description, ''), i.description) AS ITEM_DESCRIPTION,
                       COALESCE(NULLIF(l.unit, ''), i.unit) AS UNIT, t.txn_date AS DATE_OF_PURCHASE, t.created_at AS CREATED_AT,
                       (CASE WHEN t.txn_type = 'vendor_credit' THEN -1 ELSE 1 END) * (CASE WHEN l.uom_qty <> 0 THEN l.uom_qty ELSE l.qty END) AS QUANTITY,
                       CASE WHEN t.txn_type = 'vendor_credit' THEN -l.qty ELSE l.qty END AS BASE_QTY,
                       CASE WHEN l.uom_qty <> 0 THEN l.uom_rate ELSE l.rate END AS UNIT_COST,
                       CASE WHEN t.txn_type = 'vendor_credit' THEN -l.amount ELSE l.amount END AS TOTAL_COST,
                       s.farm_location_id AS LOCATION_ID, loc.LOCATION_NAME,
                       COALESCE(v.name, t.payee_name) AS SUPPLIER, COALESCE(NULLIF(t.ref_no, ''), t.txn_no) AS REFERENCE_NO,
                       NULL AS EXPIRATION_DATE, NULL AS ITEM_NET_WEIGHT, 1 AS STATUS
                  FROM transaction_lines l
                  JOIN transactions t ON t.id = l.txn_id
                  JOIN items i ON i.id = l.item_id
                  JOIN item_categories c ON c.id = i.category_id AND c.name = ?
                  LEFT JOIN sites s ON s.id = COALESCE(l.site_id, t.site_id)
                  LEFT JOIN locations loc ON loc.LOCATION_ID = s.farm_location_id
                  LEFT JOIN vendors v ON v.id = t.vendor_id
                 WHERE t.txn_type IN ('bill', 'item_receipt', 'check', 'vendor_credit') AND t.is_voided = 0 AND t.is_pending = 0
                   AND l.line_kind <> 'expense' AND i.item_type IN ('inventory', 'assembly', 'non_inventory')";
        $p = [$cat];
        if ($loc !== null) {
            $sql .= ' AND s.farm_location_id = ?';
            $p[] = $loc;
        }
        if ($from && $to) {
            $sql .= ' AND t.txn_date BETWEEN ? AND ?';
            array_push($p, $from, $to);
        }
        if ($search !== '') {
            $sql .= ' AND (LOWER(i.name) LIKE ? OR LOWER(COALESCE(l.description, \'\')) LIKE ?)';
            array_push($p, '%' . strtolower($search) . '%', '%' . strtolower($search) . '%');
        }
        try {
            if ($status !== '0') {
                $st = $conn->prepare($sql);
                $st->execute($p);
                $rows = $st->fetchAll(PDO::FETCH_ASSOC);
            }
        } catch (PDOException $e) {
            error_log('[FarmSystem] farm_purchase_lines: ' . $e->getMessage());
        }

        $type = farm_legacy_item_type($cat);
        if (($f['archive'] ?? true) && $type && farm_has_table($conn, 'legacy_items')) {
            $date = "COALESCE(NULLIF(DATE(i.DATE_OF_PURCHASE), ''), DATE(i.CREATED_AT))";
            $sql = "SELECT 'archive' AS SOURCE, NULL AS TXN_ID, NULL AS TXN_NO, 'purchase' AS TXN_TYPE,
                           i.ITEM_ID, i.ITEM_NAME, i.ITEM_DESCRIPTION, NULL AS UNIT, $date AS DATE_OF_PURCHASE, i.CREATED_AT,
                           i.QUANTITY, COALESCE(i.TOTAL_QTY, (i.QUANTITY * i.ITEM_NET_WEIGHT), i.QUANTITY) AS BASE_QTY,
                           i.UNIT_COST, COALESCE(NULLIF(i.TOTAL_COST, 0), i.QUANTITY * i.UNIT_COST) AS TOTAL_COST,
                           i.LOCATION_ID, loc.LOCATION_NAME, i.SUPPLIER, i.REFERENCE_NO, i.EXPIRATION_DATE, i.ITEM_NET_WEIGHT, i.STATUS
                      FROM legacy_items i
                      LEFT JOIN locations loc ON loc.LOCATION_ID = i.LOCATION_ID
                     WHERE i.ITEM_TYPE_ID = ?";
            $p = [$type];
            if ($status !== '') {
                $sql .= ' AND i.STATUS = ?';
                $p[] = (int)$status;
            }
            if ($loc !== null) {
                $sql .= ' AND i.LOCATION_ID = ?';
                $p[] = $loc;
            }
            if ($from && $to) {
                $sql .= " AND $date BETWEEN ? AND ?";
                array_push($p, $from, $to);
            }
            if ($search !== '') {
                $sql .= ' AND (LOWER(i.ITEM_NAME) LIKE ? OR LOWER(COALESCE(i.ITEM_DESCRIPTION, \'\')) LIKE ?)';
                array_push($p, '%' . strtolower($search) . '%', '%' . strtolower($search) . '%');
            }
            try {
                $st = $conn->prepare($sql);
                $st->execute($p);
                $rows = array_merge($rows, $st->fetchAll(PDO::FETCH_ASSOC));
            } catch (PDOException $e) {
                error_log('[FarmSystem] farm_purchase_lines (archive): ' . $e->getMessage());
            }
        }

        foreach ($rows as &$r) {
            $r['STATUS'] = (int)$r['STATUS'];
            foreach (['QUANTITY', 'BASE_QTY', 'UNIT_COST', 'TOTAL_COST'] as $k) {
                $r[$k] = round((float)$r[$k], 4);
            }
            $d = $r['DATE_OF_PURCHASE'] ? strtotime((string)$r['DATE_OF_PURCHASE']) : false;
            $r['DATE_OF_PURCHASE'] = $d ? date('Y-m-d', $d) : null;
            $r['DATE_OF_PURCHASE_FMT'] = $d ? date('m/d/Y', $d) : '';
            $c = $r['CREATED_AT'] ? strtotime((string)$r['CREATED_AT']) : false;
            $r['DATE_ADDED_FMT'] = $c ? date('m/d/Y', $c) : '';
            $r['LOCATION_NAME'] = $r['LOCATION_NAME'] ?? null;
        }
        unset($r);
        usort($rows, fn($a, $b) => [(string)$b['DATE_OF_PURCHASE'], (string)$b['CREATED_AT']] <=> [(string)$a['DATE_OF_PURCHASE'], (string)$a['CREATED_AT']]);
        return $rows;
    }

    /**
     * Figures of the purchase analytics pages for a category (books and archive, confirmed purchases):
     * ['count' => purchase lines, 'value' => total cost, 'units' => total quantity,
     *  'dist' => top 5 items by cost [ITEM_NAME, TOTAL_COST], 'qty' => top 5 items by quantity [ITEM_NAME, QUANTITY],
     *  'trend' => cost per month over the last 12 months [month_year (Y-m), cost], 'items' => distinct items]
     */
    function farm_purchase_analytics(PDO $conn, string $useOrCategory): array
    {
        $lines = farm_purchase_lines($conn, $useOrCategory);
        $byItem = [];
        $byMonth = [];
        $since = date('Y-m', strtotime('-12 months'));
        $value = 0.0;
        $units = 0.0;
        foreach ($lines as $l) {
            $value += $l['TOTAL_COST'];
            $units += $l['QUANTITY'];
            $n = (string)$l['ITEM_NAME'];
            $byItem[$n]['cost'] = ($byItem[$n]['cost'] ?? 0) + $l['TOTAL_COST'];
            $byItem[$n]['qty'] = ($byItem[$n]['qty'] ?? 0) + $l['QUANTITY'];
            $m = $l['DATE_OF_PURCHASE'] ? substr($l['DATE_OF_PURCHASE'], 0, 7) : null;
            if ($m !== null && $m >= $since) {
                $byMonth[$m] = ($byMonth[$m] ?? 0) + $l['TOTAL_COST'];
            }
        }
        $dist = [];
        $qty = [];
        foreach ($byItem as $n => $v) {
            if ($v['cost'] > 0) {
                $dist[] = ['ITEM_NAME' => $n, 'TOTAL_COST' => round($v['cost'], 2)];
            }
            $qty[] = ['ITEM_NAME' => $n, 'QUANTITY' => round($v['qty'], 4)];
        }
        usort($dist, fn($a, $b) => $b['TOTAL_COST'] <=> $a['TOTAL_COST']);
        usort($qty, fn($a, $b) => $b['QUANTITY'] <=> $a['QUANTITY']);
        ksort($byMonth);
        $trend = [];
        foreach ($byMonth as $m => $c) {
            $trend[] = ['month_year' => $m, 'cost' => round($c, 2)];
        }
        return ['count' => count($lines), 'items' => count($byItem), 'value' => round($value, 2), 'units' => round($units, 4),
            'dist' => array_slice($dist, 0, 5), 'qty' => array_slice($qty, 0, 5), 'trend' => $trend];
    }

    /**
     * Purchases of a farm use for the usage reports: totals and, per location and item, the quantity (stock unit),
     * the cost and the delivery / reference numbers.
     * Returns ['qty' =>, 'cost' =>, 'by_item' => ["location_item" (lower case) => ['qty', 'cost', 'original_name',
     * 'location_name', 'dr_numbers']]]
     */
    function farm_purchase_summary(PDO $conn, string $use, array $f = []): array
    {
        $out = ['qty' => 0.0, 'cost' => 0.0, 'by_item' => []];
        foreach (farm_purchase_lines($conn, $use, $f) as $r) {
            $locName = $r['LOCATION_NAME'] ?? 'Unassigned Location';
            $key = strtolower(trim($locName)) . '_' . strtolower(trim((string)$r['ITEM_NAME']));
            $out['qty'] += $r['BASE_QTY'];
            $out['cost'] += $r['TOTAL_COST'];
            $b = &$out['by_item'][$key];
            $b['qty'] = ($b['qty'] ?? 0) + $r['BASE_QTY'];
            $b['cost'] = ($b['cost'] ?? 0) + $r['TOTAL_COST'];
            $b['original_name'] = $r['ITEM_NAME'];
            $b['location_name'] = $locName;
            $refs = array_filter(array_map('trim', explode(', ', (string)($b['dr_numbers'] ?? ''))));
            if (trim((string)$r['REFERENCE_NO']) !== '' && !in_array(trim((string)$r['REFERENCE_NO']), $refs, true)) {
                $refs[] = trim((string)$r['REFERENCE_NO']);
            }
            sort($refs);
            $b['dr_numbers'] = implode(', ', $refs);
            unset($b);
        }
        return $out;
    }

    /**
     * Stock changes of a farm use other than purchases and the farm's own use on animals: inventory adjustments,
     * transfers between locations, sales and the like made in the books, plus the farm's stock adjustments from
     * before it had its books (legacy_inventory_adjustments). Rows in the shape of the farm's old adjustments:
     * TRANSACTION_DATE, TRANSACTION_DATE_FMT, ITEM_NAME, ADJUSTMENT_TYPE ('add' / 'deduct'), QUANTITY (positive),
     * REASON, REMARKS, LOCATION_NAME, TXN_NO.
     *   $f: location_id, date_from, date_to
     */
    function farm_stock_changes(PDO $conn, string $use, array $f = []): array
    {
        $cat = farm_category_name($use);
        $loc = !empty($f['location_id']) ? (int)$f['location_id'] : null;
        $from = !empty($f['date_from']) ? (string)$f['date_from'] : null;
        $to = !empty($f['date_to']) ? (string)$f['date_to'] : null;
        $rows = [];
        $sql = "SELECT m.created_at AS TRANSACTION_DATE, t.txn_date, i.name AS ITEM_NAME, m.qty, t.txn_type, t.txn_no AS TXN_NO,
                       COALESCE(t.memo, '') AS REMARKS, COALESCE(loc.LOCATION_NAME, 'Unassigned') AS LOCATION_NAME
                  FROM inventory_movements m
                  JOIN transactions t ON t.id = m.txn_id
                  JOIN items i ON i.id = m.item_id
                  JOIN item_categories c ON c.id = i.category_id AND c.name = ?
                  LEFT JOIN sites s ON s.id = m.site_id
                  LEFT JOIN locations loc ON loc.LOCATION_ID = s.farm_location_id
                 WHERE t.is_voided = 0 AND t.farm_ref IS NULL
                   AND t.txn_type NOT IN ('bill', 'item_receipt', 'check', 'vendor_credit') AND m.qty <> 0";
        $p = [$cat];
        if ($loc !== null) {
            $sql .= ' AND s.farm_location_id = ?';
            $p[] = $loc;
        }
        if ($from && $to) {
            $sql .= ' AND t.txn_date BETWEEN ? AND ?';
            array_push($p, $from, $to);
        }
        try {
            $st = $conn->prepare($sql);
            $st->execute($p);
            foreach ($st->fetchAll(PDO::FETCH_ASSOC) as $r) {
                $when = $r['txn_date'] . ' ' . date('H:i:s', strtotime((string)$r['TRANSACTION_DATE']));
                $rows[] = [
                    'TRANSACTION_DATE' => $when,
                    'TRANSACTION_DATE_FMT' => date('m/d/Y h:i A', strtotime($when)),
                    'ITEM_NAME' => $r['ITEM_NAME'],
                    'ADJUSTMENT_TYPE' => (float)$r['qty'] > 0 ? 'add' : 'deduct',
                    'QUANTITY' => round(abs((float)$r['qty']), 4),
                    'REASON' => class_exists('Txn', false) ? Txn::label($r['txn_type']) : ucwords(str_replace('_', ' ', $r['txn_type'])),
                    'REMARKS' => trim($r['TXN_NO'] . ' ' . $r['REMARKS']),
                    'LOCATION_NAME' => $r['LOCATION_NAME'],
                    'TXN_NO' => $r['TXN_NO'],
                ];
            }
        } catch (PDOException $e) {
            error_log('[FarmSystem] farm_stock_changes: ' . $e->getMessage());
        }

        $old = ['feed' => ['feed', 'legacy_feeds', 'FEED_ID'], 'medication' => ['medicine', 'legacy_medicines', 'SUPPLY_ID'],
                'vaccination' => ['vaccine', 'legacy_vaccines', 'SUPPLY_ID'], 'vitamins' => ['vitamin', 'legacy_vitamins_supplements', 'SUPPLY_ID']][$use] ?? null;
        if ($old && farm_has_table($conn, 'legacy_inventory_adjustments') && farm_has_table($conn, $old[1])) {
            $sql = "SELECT ia.TRANSACTION_DATE, ia.ITEM_NAME, ia.ADJUSTMENT_TYPE, ia.QUANTITY, ia.REASON, ia.REMARKS,
                           COALESCE(l.LOCATION_NAME, 'Unassigned') AS LOCATION_NAME
                      FROM legacy_inventory_adjustments ia
                      LEFT JOIN `{$old[1]}` x ON x.`{$old[2]}` = ia.REF_ID
                      LEFT JOIN locations l ON l.LOCATION_ID = x.LOCATION_ID
                     WHERE ia.CATEGORY = ?";
            $p = [$old[0]];
            if ($loc !== null) {
                $sql .= ' AND x.LOCATION_ID = ?';
                $p[] = $loc;
            }
            if ($from && $to) {
                $sql .= ' AND DATE(ia.TRANSACTION_DATE) BETWEEN ? AND ?';
                array_push($p, $from, $to);
            }
            try {
                $st = $conn->prepare($sql);
                $st->execute($p);
                foreach ($st->fetchAll(PDO::FETCH_ASSOC) as $r) {
                    $r['TRANSACTION_DATE_FMT'] = date('m/d/Y h:i A', strtotime((string)$r['TRANSACTION_DATE']));
                    $r['ADJUSTMENT_TYPE'] = strtolower((string)$r['ADJUSTMENT_TYPE']) === 'add' ? 'add' : 'deduct';
                    $r['QUANTITY'] = round(abs((float)$r['QUANTITY']), 4);
                    $r['TXN_NO'] = null;
                    $rows[] = $r;
                }
            } catch (PDOException $e) {
                error_log('[FarmSystem] farm_stock_changes (archive): ' . $e->getMessage());
            }
        }
        usort($rows, fn($a, $b) => strcmp((string)$b['TRANSACTION_DATE'], (string)$a['TRANSACTION_DATE']));
        return $rows;
    }

    /**
     * farm_stock_rows() with the keys a page expects, e.g. ['item_id' => 'FEED_ID', 'name' => 'FEED_NAME',
     * 'qty' => 'TOTAL_WEIGHT_KG', 'location_id' => 'LOCATION_ID'] (the names the farm's old stock tables used).
     * $userLocation: the signed-in user's location restriction (1000 or null = all locations).
     */
    function farm_stock_shape(PDO $conn, string $use, $userLocation, array $names): array
    {
        $loc = ($userLocation === null || (int)$userLocation === 1000) ? null : (int)$userLocation;
        $out = [];
        foreach (farm_stock_rows($conn, $use, $loc) as $r) {
            $row = [];
            foreach ($names as $from => $to) {
                $row[$to] = $r[$from] ?? null;
            }
            $out[] = $row;
        }
        return $out;
    }

    /** Farm location of each animal (its pen's building, else the animal's own location): [animal_id => location_id] */
    function farm_animal_locations(PDO $conn, array $animalIds): array
    {
        $ids = array_values(array_unique(array_filter(array_map('intval', $animalIds))));
        if (!$ids) {
            return [];
        }
        $in = implode(',', array_fill(0, count($ids), '?'));
        $st = $conn->prepare("SELECT a.ANIMAL_ID, COALESCE(b.LOCATION_ID, a.LOCATION_ID) AS LOC
                                FROM animal_records a
                                LEFT JOIN pens p ON p.PEN_ID = a.PEN_ID
                                LEFT JOIN buildings b ON b.BUILDING_ID = p.BUILDING_ID
                               WHERE a.ANIMAL_ID IN ($in)");
        $st->execute($ids);
        $out = [];
        foreach ($st->fetchAll(PDO::FETCH_ASSOC) as $r) {
            $out[(int)$r['ANIMAL_ID']] = $r['LOC'] !== null ? (int)$r['LOC'] : null;
        }
        return $out;
    }

    /** Where each farm use keeps its records (one row per animal) */
    function farm_use_table(string $use): array
    {
        $t = [
            'feed'        => ['table' => 'feed_transactions', 'id' => 'FT_ID', 'item' => 'FEED_ID', 'qty' => 'QUANTITY_KG',
                              'cost' => 'TRANSACTION_COST', 'date' => 'TRANSACTION_DATE', 'ops' => ['Feed:%', 'Bulk Feed:%'], 'scale' => 3],
            'medication'  => ['table' => 'treatment_transactions', 'id' => 'TT_ID', 'item' => 'ITEM_ID', 'qty' => 'QUANTITY_USED',
                              'cost' => 'TOTAL_COST', 'date' => 'TRANSACTION_DATE', 'ops' => ['Treatment:%'], 'scale' => 2],
            'vaccination' => ['table' => 'vaccination_records', 'id' => 'VACCINATION_ID', 'item' => 'ITEM_ID', 'qty' => 'QUANTITY',
                              'cost' => 'VACCINE_COST', 'date' => 'VACCINATION_DATE', 'ops' => ['Vaccine:%', 'Vaccination:%'], 'scale' => 3],
            'vitamins'    => ['table' => 'vitamins_supplements_transactions', 'id' => 'VST_ID', 'item' => 'ITEM_ID', 'qty' => 'QUANTITY_USED',
                              'cost' => 'TOTAL_COST', 'date' => 'TRANSACTION_DATE', 'ops' => ['Vitamin:%'], 'scale' => 2],
        ];
        if (!isset($t[$use])) {
            throw new InvalidArgumentException('Unknown farm use ' . $use);
        }
        return $t[$use];
    }

    /**
     * A quantity entered on a farm usage page, rounded to the decimals its record keeps (feed and vaccines 3,
     * medicines and vitamins 2), so the stock taken out of the books is exactly what the record shows.
     */
    function farm_use_qty(string $use, $value): float
    {
        return round((float)$value, farm_use_table($use)['scale']);
    }

    /**
     * Locks farm usage records before they are changed or reversed, and adds ITEM_NAME and TAG_NO to each row.
     * Only the record table is locked (SELECT ... FOR UPDATE): a join to the inventory items here would lock
     * their rows too, and the books' own connection, which updates those rows when it posts, would then wait on
     * this one until the lock wait timeout.
     *   $where: condition on the record table, e.g. "TT_ID = ?" or "TRANSACTION_DATE = ?"
     */
    function farm_lock_usage(PDO $conn, string $use, string $where, array $params): array
    {
        $t = farm_use_table($use);
        $st = $conn->prepare("SELECT * FROM `{$t['table']}` WHERE $where FOR UPDATE");
        $st->execute($params);
        $rows = $st->fetchAll(PDO::FETCH_ASSOC);
        if (!$rows) {
            return [];
        }
        $items = array_values(array_unique(array_filter(array_map('intval', array_column($rows, $t['item'])))));
        $animals = array_values(array_unique(array_filter(array_map('intval', array_column($rows, 'ANIMAL_ID')))));
        $names = [];
        $tags = [];
        if ($items) {
            $names = $conn->query('SELECT id, name FROM items WHERE id IN (' . implode(',', $items) . ')')->fetchAll(PDO::FETCH_KEY_PAIR);
        }
        if ($animals) {
            $tags = $conn->query('SELECT ANIMAL_ID, TAG_NO FROM animal_records WHERE ANIMAL_ID IN (' . implode(',', $animals) . ')')->fetchAll(PDO::FETCH_KEY_PAIR);
        }
        foreach ($rows as &$r) {
            $r['ITEM_NAME'] = $names[(int)$r[$t['item']]] ?? 'Item no longer listed';
            $r['TAG_NO'] = $tags[(int)$r['ANIMAL_ID']] ?? null;
        }
        unset($r);
        return $rows;
    }

    /**
     * Locks the animals for the rest of the farm's open transaction and refuses when one of them has been sold, has
     * died or was removed: a cost added to (or taken off) such an animal would stay in Livestock, or come off Cost of
     * Livestock Sold or the mortality loss the wrong way. A sale or a death of the same animals waits for this
     * transaction, so it relieves the book value with this cost in it.
     */
    function farm_lock_active_animals(PDO $conn, array $animalIds, string $what = 'This record'): void
    {
        $ids = array_values(array_unique(array_filter(array_map('intval', $animalIds))));
        if (!$ids) {
            return;
        }
        sort($ids);
        $st = $conn->prepare('SELECT ANIMAL_ID, TAG_NO, IS_ACTIVE, CURRENT_STATUS FROM animal_records WHERE ANIMAL_ID IN ('
            . implode(',', array_fill(0, count($ids), '?')) . ') ORDER BY ANIMAL_ID FOR UPDATE');
        $st->execute($ids);
        $found = [];
        foreach ($st->fetchAll(PDO::FETCH_ASSOC) as $a) {
            $found[(int)$a['ANIMAL_ID']] = true;
            if ((int)$a['IS_ACTIVE'] !== 1) {
                throw new RuntimeException($what . ' cannot change: Tag ' . $a['TAG_NO'] . ' is no longer active ('
                    . ($a['CURRENT_STATUS'] ?: 'inactive') . '), and its cost has already left the books. Reverse the sale or the death first.');
            }
        }
        foreach ($ids as $id) {
            if (!isset($found[$id])) {
                throw new RuntimeException($what . ' cannot change: animal #' . $id . ' no longer exists.');
            }
        }
    }

    /**
     * Reverses farm usage records (rows of feed_transactions, treatment_transactions, vaccination_records or
     * vitamins_supplements_transactions, as fetched with SELECT *): the stock goes back into the books (the
     * whole posting is voided when all its records go, otherwise the stock is returned at the records' cost)
     * and the same amounts come off the animals' book values.
     * Call it inside the farm transaction, after locking the rows and deleting them (and their operational_cost
     * lines): the books are changed last, so a failure there rolls the farm's deletions back.
     * Returns ['txns' => [...], 'amounts' => [row id => amount]].
     */
    function farm_reverse_usage(PDO $conn, string $use, array $rows, string $reason, string $ref): array
    {
        $t = farm_use_table($use);
        if (!$rows) {
            return ['txns' => [], 'amounts' => []];
        }
        farm_lock_active_animals($conn, array_column($rows, 'ANIMAL_ID'), 'The ' . (count($rows) > 1 ? 'records' : 'record'));
        $locs = farm_animal_locations($conn, array_column($rows, 'ANIMAL_ID'));
        // the stock goes back where it was used; when that location has since been deleted, where the animal is now
        $exists = array_flip(array_map('intval', $conn->query('SELECT LOCATION_ID FROM locations')->fetchAll(PDO::FETCH_COLUMN)));
        $in = [];
        foreach ($rows as $r) {
            $loc = !empty($r['LOCATION_ID']) && isset($exists[(int)$r['LOCATION_ID']]) ? (int)$r['LOCATION_ID'] : ($locs[(int)$r['ANIMAL_ID']] ?? null);
            $in[(int)$r[$t['id']]] = [
                'txn_id'      => !empty($r['ACCT_TXN_ID']) ? (int)$r['ACCT_TXN_ID'] : null,
                'item_id'     => (int)($r[$t['item']] ?? 0),
                'tag'         => (string)($r['TAG_NO'] ?? ''),
                'location_id' => $loc !== null && isset($exists[$loc]) ? $loc : null,
                'qty'         => (float)$r[$t['qty']],
                'cost'        => (float)$r[$t['cost']],
            ];
        }
        $count = $conn->prepare("SELECT COUNT(*) FROM `{$t['table']}` WHERE ACCT_TXN_ID = ?");
        $res = FarmBooks::reverseUses($use, $in, function (int $txnId) use ($count) {
            $count->execute([$txnId]);
            return (int)$count->fetchColumn();
        }, $reason, $ref);
        $entries = [];
        foreach ($rows as $r) {
            $amt = (float)($res['amounts'][(int)$r[$t['id']]] ?? 0);
            if (abs($amt) >= 0.005) {
                $entries[] = ['animal_id' => (int)$r['ANIMAL_ID'], 'date' => null, 'type' => 'reversal', 'amount' => -$amt,
                    'txn_id' => $res['txns'][0] ?? null, 'source_table' => $t['table'], 'source_id' => $ref, 'notes' => $reason];
            }
        }
        try {
            FarmBooks::addBookEntries($conn, $entries);
        } catch (Throwable $e) {
            farm_undo_reversal($res, $e->getMessage());
            throw $e;
        }
        return $res;
    }

    /**
     * After farm_reverse_usage(), when the farm's own records could not be saved (the farm transaction rolled back):
     * the stock put back in the books is taken out again, so it is not put back twice when the reversal is retried.
     * Postings voided by the reversal stay voided; a retry sees that and only moves the animals' book values.
     */
    function farm_undo_reversal(?array $res, string $why): void
    {
        if (!empty($res['returned'])) {
            FarmBooks::undoQuietly($res['returned'], $why);
        }
    }

    /** Cash and bank accounts of the books (money received or paid by the farm pages): [['id', 'code', 'name'], ...] */
    function farm_cash_accounts(PDO $conn): array
    {
        try {
            return $conn->query("SELECT id, code, name FROM accounts WHERE account_type = 'Bank' AND is_active = 1 ORDER BY code")->fetchAll(PDO::FETCH_ASSOC);
        } catch (PDOException $e) {
            return [];
        }
    }

    /** Active buyers (customers of the books) for the farm's sale and mortality pages: [['id', 'FULL_NAME'], ...] */
    function farm_buyers(PDO $conn): array
    {
        try {
            return $conn->query("SELECT id, name AS FULL_NAME FROM customers WHERE is_active = 1 AND parent_id IS NULL ORDER BY name")->fetchAll(PDO::FETCH_ASSOC);
        } catch (PDOException $e) {
            return [];
        }
    }

    /** Total quantity on hand (all items) at a farm location's inventory site: a location with stock cannot be deleted */
    function farm_location_stock(PDO $conn, int $locationId): float
    {
        try {
            $st = $conn->prepare('SELECT COALESCE(SUM(ABS(st.qty_on_hand)), 0) FROM item_site_stock st JOIN sites s ON s.id = st.site_id WHERE s.farm_location_id = ?');
            $st->execute([$locationId]);
            return (float)$st->fetchColumn();
        } catch (PDOException $e) {
            return 0.0;     // no accounting tables yet
        }
    }

    /** "12.5 kg" */
    function farm_qty($qty, string $unit = ''): string
    {
        $q = rtrim(rtrim(number_format((float)$qty, 3, '.', ','), '0'), '.');
        return trim($q . ' ' . $unit);
    }
}

if (!class_exists('FarmBooks', false)) {

    /**
     * Stock and postings of the farm in its books.
     *
     * Items (feeds, medicines, vaccines, vitamins and every other supply) live in the accounting inventory:
     * one item, stock per inventory site, one site per farm location. What the farm uses on its animals is
     * taken out of stock with an inventory adjustment that charges the Livestock account; each animal's share
     * is its book value (livestock_book_entries). A sale or a death relieves the animal's book value.
     *
     * The books have their own connection to the farm database. A farm page that posts does it in this order:
     * its own checks and locks, the posting (committed in the books), then its own records; if its records
     * cannot be written, the posting is reversed again (FarmBooks::undoQuietly), so the two always agree.
     */
    final class FarmBooks
    {
        public const USES = ['feed', 'medication', 'vaccination', 'vitamins'];

        /** Loads the accounting module and opens the active farm's books (once per request) */
        public static function open(): void
        {
            farm_books();
        }

        /** Runs a change of the books that the farm system is allowed to make on its own transactions */
        private static function asFarm(callable $fn)
        {
            self::open();
            $was = Txn::$farmPosting;
            Txn::$farmPosting = true;
            try {
                return $fn();
            } finally {
                Txn::$farmPosting = $was;
            }
        }

        // ------------------------------------------------------------------ locations and items

        /** Brings the inventory sites in line with the farm's locations (one site per location, same name) */
        public static function syncSites(): void
        {
            self::open();
            FarmBridge::syncLocations();
        }

        /**
         * After a farm location is deleted: its inventory site is made inactive and unlinked (its history stays).
         * The location's stock must be gone first (farm_location_stock() == 0).
         */
        public static function retireSite(int $locationId): void
        {
            self::open();
            $site = DB::row('SELECT * FROM sites WHERE farm_location_id = :l', ['l' => $locationId]);
            if (!$site) {
                return;
            }
            DB::update('sites', ['is_active' => 0, 'farm_location_id' => null], 'id = :id', ['id' => $site['id']]);
            Audit::log('edit', 'inv', 'site', (int)$site['id'], $site['name'], ['before' => ['is_active' => (int)$site['is_active']], 'after' => ['is_active' => 0],
                'reason' => 'Its farm location was deleted', 'page_key' => 'farm.location']);
        }

        /** The inventory site of a farm location (created when the location has none yet) */
        public static function siteOf(int $locationId): int
        {
            self::open();
            static $map = null;
            if ($map === null || !isset($map[$locationId])) {
                $map = FarmBridge::syncLocations();
            }
            if (empty($map[$locationId])) {
                throw new RuntimeException('The farm location #' . $locationId . ' was not found.');
            }
            return (int)$map[$locationId];
        }

        /**
         * The active inventory items of a farm use (feed, medication, vaccination, vitamins), with the quantity on
         * hand at a location (or at all locations) and the average cost.
         */
        public static function items(string $use, ?int $locationId = null, bool $inStockOnly = false): array
        {
            self::open();
            $cat = FarmCategories::idFor($use);
            if (!$cat) {
                return [];
            }
            $site = $locationId ? self::siteOf($locationId) : null;
            $rows = DB::all(
                "SELECT i.id, i.code, i.name, i.unit, i.avg_cost, i.cost, i.reorder_point,
                        COALESCE((SELECT SUM(s.qty_on_hand) FROM item_site_stock s WHERE s.item_id = i.id" . ($site ? ' AND s.site_id = :site' : '') . "), 0) AS on_hand
                   FROM items i
                  WHERE i.category_id = :cat AND i.is_active = 1 AND i.item_type IN ('inventory', 'assembly')
                  ORDER BY i.name",
                $site ? ['cat' => $cat, 'site' => $site] : ['cat' => $cat]
            );
            foreach ($rows as &$r) {
                $r['on_hand'] = (float)$r['on_hand'];
                $r['unit_cost'] = (float)$r['avg_cost'] > 0 ? (float)$r['avg_cost'] : (float)$r['cost'];
            }
            unset($r);
            return $inStockOnly ? array_values(array_filter($rows, fn($r) => $r['on_hand'] > 0.000001)) : $rows;
        }

        /** One inventory item (of a farm use when given), or null */
        public static function item(int $itemId, ?string $use = null): ?array
        {
            self::open();
            $row = DB::row("SELECT i.*, c.name AS category FROM items i LEFT JOIN item_categories c ON c.id = i.category_id WHERE i.id = :id", ['id' => $itemId]);
            if (!$row) {
                return null;
            }
            if ($use !== null && (int)$row['category_id'] !== (int)FarmCategories::idFor($use)) {
                return null;
            }
            return $row;
        }

        /** Quantity on hand of an item at a farm location */
        public static function onHand(int $itemId, int $locationId): float
        {
            self::open();
            return Stock::onHand($itemId, self::siteOf($locationId));
        }

        /** Splits an amount over weights to the cent; the last non-zero weight takes the remainder */
        public static function split(float $total, array $weights): array
        {
            $sum = array_sum(array_map('floatval', $weights));
            $out = [];
            $given = 0.0;
            $keys = array_keys($weights);
            $last = null;
            foreach ($keys as $k) {
                if ((float)$weights[$k] != 0.0) {
                    $last = $k;
                }
            }
            foreach ($keys as $k) {
                if ($sum == 0.0 || (float)$weights[$k] == 0.0) {
                    $out[$k] = 0.0;
                    continue;
                }
                if ($k === $last) {
                    $out[$k] = round($total - $given, 2);
                } else {
                    $out[$k] = round($total * (float)$weights[$k] / $sum, 2);
                    $given += $out[$k];
                }
            }
            return $out;
        }

        // ------------------------------------------------------------------ using stock on animals

        /**
         * Takes items out of stock for animals: one inventory adjustment that debits Livestock and credits each
         * item's inventory account at its average cost.
         *   $lines: [['item_id' => , 'location_id' => , 'qty' => ], ...]   (qty in the item's unit, > 0)
         * Returns ['txn_id', 'txn_no', 'total', 'lines' => [index => ['item_id', 'location_id', 'qty', 'cost', 'name', 'unit']]]
         * in the order of $lines. Refuses (RuntimeException) when a location has not enough of an item.
         */
        public static function issue(string $use, array $lines, string $date, string $memo, string $ref): array
        {
            return self::asFarm(function () use ($use, $lines, $date, $memo, $ref) {
                if (!in_array($use, self::USES, true)) {
                    throw new InvalidArgumentException('Unknown farm use ' . $use);
                }
                if (!$lines) {
                    throw new RuntimeException('Nothing to take out of stock.');
                }
                $catId = FarmCategories::idFor($use);
                $need = [];
                $items = [];
                foreach ($lines as $i => $l) {
                    $itemId = (int)($l['item_id'] ?? 0);
                    $qty = round((float)($l['qty'] ?? 0), 4);
                    if ($qty <= 0) {
                        throw new RuntimeException('The quantity must be more than zero.');
                    }
                    $it = $items[$itemId] ??= DB::row('SELECT id, code, name, unit, item_type, category_id, is_active FROM items WHERE id = :id', ['id' => $itemId]);
                    if (!$it || !in_array($it['item_type'], ['inventory', 'assembly'], true)) {
                        throw new RuntimeException('The item was not found in the inventory.');
                    }
                    if ((int)$it['is_active'] !== 1) {
                        throw new RuntimeException($it['name'] . ' is inactive in the inventory.');
                    }
                    if ($catId && (int)$it['category_id'] !== $catId) {
                        throw new RuntimeException($it['name'] . ' is not in the ' . FarmCategories::USES[$use] . ' category of the inventory.');
                    }
                    $site = self::siteOf((int)$l['location_id']);
                    $lines[$i]['site_id'] = $site;
                    $need[$itemId . ':' . $site] = ($need[$itemId . ':' . $site] ?? 0) + $qty;
                }
                foreach ($need as $k => $qty) {
                    [$itemId, $site] = array_map('intval', explode(':', $k));
                    $have = Stock::onHand($itemId, $site);
                    if ($have + 0.00001 < $qty) {
                        $siteName = (string)DB::value('SELECT name FROM sites WHERE id = :s', ['s' => $site]);
                        $u = $items[$itemId]['unit'] ?: 'unit(s)';
                        throw new RuntimeException('Insufficient stock of ' . $items[$itemId]['name'] . ' at ' . $siteName . ': '
                            . rtrim(rtrim(number_format($have, 4, '.', ''), '0'), '.') . " $u on hand, "
                            . rtrim(rtrim(number_format($qty, 4, '.', ''), '0'), '.') . " $u needed.");
                    }
                }
                $txnLines = [];
                foreach ($lines as $l) {
                    $txnLines[] = ['line_kind' => 'item', 'item_id' => (int)$l['item_id'], 'qty' => -round((float)$l['qty'], 4), 'rate' => 0,
                        'value_change' => 0, 'site_id' => $l['site_id'], 'description' => mb_substr($memo, 0, 255), 'class_id' => null];
                }
                $id = Txn::save('inventory_adjustment', [
                    'txn_date' => substr($date, 0, 10), 'site_id' => $lines[0]['site_id'], 'account_id' => Accts::get('livestock'),
                    'memo' => mb_substr($memo, 0, 255), 'ref_no' => mb_substr($ref, 0, 40), 'status' => 'open', 'class_id' => null,
                    'farm_ref' => mb_substr($use . ':' . $ref, 0, 60),
                ], $txnLines, null, ['reason' => $memo]);
                return self::result($id, $lines, $items);
            });
        }

        /**
         * Puts items back into stock at the cost they were taken out at (reversals of part of a posting, and of
         * records made before the farm had its books): inventory adjustment Dr the item's inventory, Cr Livestock.
         *   $lines: [['item_id' => , 'location_id' => , 'qty' => , 'cost' => total cost of that quantity], ...]
         */
        public static function returnToStock(string $use, array $lines, string $date, string $memo, string $ref): array
        {
            return self::asFarm(function () use ($use, $lines, $date, $memo, $ref) {
                $txnLines = [];
                $items = [];
                foreach ($lines as $i => $l) {
                    $itemId = (int)$l['item_id'];
                    $qty = round((float)$l['qty'], 4);
                    if ($qty <= 0) {
                        continue;
                    }
                    $items[$itemId] ??= DB::row('SELECT id, code, name, unit, item_type FROM items WHERE id = :id', ['id' => $itemId]);
                    if (!$items[$itemId]) {
                        throw new RuntimeException('The item #' . $itemId . ' was not found in the inventory.');
                    }
                    $site = self::siteOf((int)$l['location_id']);
                    $lines[$i]['site_id'] = $site;
                    $rate = $qty > 0 ? round(max(0, (float)($l['cost'] ?? 0)) / $qty, 6) : 0;
                    $txnLines[] = ['line_kind' => 'item', 'item_id' => $itemId, 'qty' => $qty, 'rate' => $rate,
                        'value_change' => 0, 'site_id' => $site, 'description' => mb_substr($memo, 0, 255), 'class_id' => null];
                }
                if (!$txnLines) {
                    return ['txn_id' => null, 'txn_no' => null, 'total' => 0.0, 'lines' => []];
                }
                $id = Txn::save('inventory_adjustment', [
                    'txn_date' => substr($date, 0, 10), 'site_id' => $txnLines[0]['site_id'], 'account_id' => Accts::get('livestock'),
                    'memo' => mb_substr($memo, 0, 255), 'ref_no' => mb_substr($ref, 0, 40), 'status' => 'open', 'class_id' => null,
                    'farm_ref' => mb_substr('return:' . $use . ':' . $ref, 0, 60),
                ], $txnLines, null, ['reason' => $memo]);
                return self::result($id, array_values(array_filter($lines, fn($l) => round((float)$l['qty'], 4) > 0)), $items);
            });
        }

        /** The posted lines of an adjustment, in the order they were given, with the cost each one carried */
        private static function result(int $id, array $lines, array $items): array
        {
            $t = Txn::load($id);
            $posted = DB::all('SELECT id, item_id, site_id, qty, cost_amount FROM transaction_lines WHERE txn_id = :t ORDER BY line_no', ['t' => $id]);
            $out = [];
            $total = 0.0;
            foreach (array_values($lines) as $i => $l) {
                $p = $posted[$i] ?? null;
                $cost = $p ? round(abs((float)$p['cost_amount']), 2) : 0.0;
                $total += $cost;
                $out[$i] = [
                    'item_id' => (int)$l['item_id'], 'location_id' => (int)$l['location_id'], 'qty' => round((float)$l['qty'], 4),
                    'cost' => $cost, 'name' => $items[(int)$l['item_id']]['name'] ?? '', 'unit' => $items[(int)$l['item_id']]['unit'] ?? '',
                ];
            }
            return ['txn_id' => $id, 'txn_no' => (string)$t['txn_no'], 'total' => round($total, 2), 'lines' => $out];
        }

        /** Reverses a whole posting of the farm (voids it: stock, costs and ledger lines all come back out) */
        public static function reverse(?int $txnId, string $reason): void
        {
            if (!$txnId) {
                return;
            }
            self::asFarm(function () use ($txnId, $reason) {
                $t = Txn::load($txnId);
                if (!$t || (int)$t['is_voided'] === 1) {
                    return;
                }
                if (empty($t['farm_ref'])) {
                    throw new RuntimeException('Transaction ' . $t['txn_no'] . ' was not made by the farm system.');
                }
                Txn::void($txnId, mb_substr($reason, 0, 255));
            });
        }

        /** Reverses postings after the farm's own records could not be written; problems only go to the log */
        public static function undoQuietly(array $txnIds, string $why): void
        {
            foreach (array_filter(array_map('intval', $txnIds)) as $id) {
                try {
                    self::reverse($id, 'Farm record not saved: ' . $why);
                } catch (Throwable $e) {
                    error_log('[FarmSystem] could not reverse posting #' . $id . ' after a failed farm save: ' . $e->getMessage());
                }
            }
        }

        /** Number of a farm posting, for messages ("ADJ-00012") */
        public static function txnNo(?int $txnId): string
        {
            if (!$txnId) {
                return '';
            }
            self::open();
            return (string)DB::value('SELECT txn_no FROM transactions WHERE id = :id', ['id' => $txnId]);
        }

        /**
         * Uses items on animals with one posting: each row is one animal and one item.
         *   $rows: [key => ['animal_id' => , 'item_id' => , 'qty' => ], ...]   (qty used on that animal)
         * The location of each animal (farm_animal_locations) decides which location's stock is used.
         * Returns ['txn_id', 'txn_no', 'total', 'rows' => the rows with 'location_id' and 'cost' (the animal's
         * share of the posted cost, to the cent, so the rows add up to the posting exactly)].
         */
        public static function useOnAnimals(PDO $conn, string $use, array $rows, string $date, string $memo, string $ref): array
        {
            farm_lock_active_animals($conn, array_column($rows, 'animal_id'), 'The record');
            $locs = farm_animal_locations($conn, array_column($rows, 'animal_id'));
            $groups = [];
            foreach ($rows as $k => $r) {
                // the quantity the farm record will keep (its column has fewer decimals than the books)
                $r['qty'] = farm_use_qty($use, $r['qty']);
                if ($r['qty'] <= 0) {
                    throw new RuntimeException('The quantity used must be greater than 0.');
                }
                $rows[$k]['qty'] = $r['qty'];
                $loc = $r['location_id'] ?? ($locs[(int)$r['animal_id']] ?? null);
                if (!$loc) {
                    throw new RuntimeException('The animal #' . (int)$r['animal_id'] . ' has no farm location, so the stock to use cannot be chosen.');
                }
                $rows[$k]['location_id'] = (int)$loc;
                $g = (int)$r['item_id'] . ':' . (int)$loc;
                $groups[$g]['item_id'] = (int)$r['item_id'];
                $groups[$g]['location_id'] = (int)$loc;
                $groups[$g]['qty'] = ($groups[$g]['qty'] ?? 0) + (float)$r['qty'];
                $groups[$g]['keys'][] = $k;
            }
            $lines = [];
            foreach ($groups as $g) {
                $lines[] = ['item_id' => $g['item_id'], 'location_id' => $g['location_id'], 'qty' => $g['qty']];
            }
            $post = self::issue($use, $lines, $date, $memo, $ref);
            $i = 0;
            foreach ($groups as $g) {
                $line = $post['lines'][$i++];
                $weights = [];
                foreach ($g['keys'] as $k) {
                    $weights[$k] = (float)$rows[$k]['qty'];
                }
                foreach (self::split($line['cost'], $weights) as $k => $cost) {
                    $rows[$k]['cost'] = $cost;
                    $rows[$k]['item_name'] = $line['name'];
                    $rows[$k]['unit'] = $line['unit'];
                }
            }
            $post['rows'] = $rows;
            return $post;
        }

        /**
         * Reverses farm records that used stock (feeding, medication, vaccination, vitamins).
         *   $rows: [key => ['txn_id' => posting or null, 'item_id' => , 'location_id' => , 'qty' => , 'cost' => ], ...]
         *   $remaining: function (int $txnId): int — how many farm records of the posting are left once these
         *   are deleted (call it after deleting them in the farm's open transaction)
         * A posting whose records all go is voided; for part of a posting, and for records made before the farm
         * had its books, the stock is put back at the cost the records carried (Dr inventory, Cr Livestock).
         * Records whose item is no longer known (item 0) put nothing back.
         * Returns ['txns' => transaction ids touched, 'amounts' => [key => what came off Livestock for that record]];
         * the caller takes the same amounts off the animals' book values.
         */
        public static function reverseUses(string $use, array $rows, callable $remaining, string $reason, string $ref): array
        {
            $byTxn = [];
            $loose = [];
            $amounts = [];
            foreach ($rows as $k => $r) {
                $amounts[$k] = 0.0;
                if (!empty($r['txn_id'])) {
                    $byTxn[(int)$r['txn_id']][$k] = $r;
                } elseif ((int)($r['item_id'] ?? 0) > 0) {
                    $loose[$k] = $r;    // made before the farm had its books: goes back at the cost it carried
                }
            }
            $touched = [];
            $void = [];
            foreach ($byTxn as $txnId => $list) {
                if (self::isVoided($txnId)) {
                    // already voided (an earlier attempt that the farm could not finish): its stock is back and
                    // Livestock was credited, so only the animals' book values follow
                    foreach ($list as $k => $r) {
                        $amounts[$k] = round((float)$r['cost'], 2);
                    }
                    continue;
                }
                // void the posting only when these records are all that is left of it and they account for all of it
                // (part of it may have been put back already, when other records of it were edited or deleted);
                // one dated in a closed period stays, and the stock goes back today instead
                if ($remaining($txnId) === 0 && self::coversPosting($txnId, $list) && !self::inClosedPeriod($txnId)) {
                    $void[$txnId] = $list;
                } else {
                    $loose += $list;
                }
            }
            // nothing changes in the books before every void is known to be allowed and every location is known
            self::checkVoidable(array_keys($void));
            foreach ($loose as $r) {
                if (empty($r['location_id'])) {
                    throw new RuntimeException('The stock used' . (($r['tag'] ?? '') !== '' ? ' on Tag ' . $r['tag'] : '') . ' cannot be put back: '
                        . 'the farm location where it was used was deleted and the animal has no location now. Put the animal in a pen or a location first.');
                }
                self::siteOf((int)$r['location_id']);
            }
            $ret = null;
            if ($loose) {
                $groups = [];
                foreach ($loose as $k => $r) {
                    $g = (int)$r['item_id'] . ':' . (int)$r['location_id'];
                    $groups[$g]['item_id'] = (int)$r['item_id'];
                    $groups[$g]['location_id'] = (int)$r['location_id'];
                    $groups[$g]['qty'] = ($groups[$g]['qty'] ?? 0) + (float)$r['qty'];
                    $groups[$g]['cost'] = ($groups[$g]['cost'] ?? 0) + (float)$r['cost'];
                    $groups[$g]['keys'][] = $k;
                }
                $ret = self::returnToStock($use, array_values($groups), date('Y-m-d'), $reason, $ref);
                if ($ret['txn_id']) {
                    $touched[] = $ret['txn_id'];
                    $i = 0;
                    foreach ($groups as $g) {
                        if (round($g['qty'], 4) <= 0) {
                            continue;
                        }
                        $line = $ret['lines'][$i++];
                        // each record takes back the cost it carried (records of one item may carry different costs)
                        $weights = [];
                        foreach ($g['keys'] as $k) {
                            $weights[$k] = max(0.0, (float)$loose[$k]['cost']);
                        }
                        foreach (self::split($line['cost'], $weights) as $k => $amt) {
                            $amounts[$k] = $amt;
                        }
                    }
                }
            }
            // the voids last: should one fail after all, the stock put back above is withdrawn again
            try {
                foreach ($void as $txnId => $list) {
                    self::reverse($txnId, $reason);
                    $touched[] = $txnId;
                    foreach ($list as $k => $r) {
                        $amounts[$k] = round((float)$r['cost'], 2);
                    }
                }
            } catch (Throwable $e) {
                if ($ret && $ret['txn_id']) {
                    self::undoQuietly([$ret['txn_id']], $e->getMessage());
                }
                throw $e;
            }
            return ['txns' => $touched, 'amounts' => $amounts, 'returned' => $ret && $ret['txn_id'] ? [(int)$ret['txn_id']] : []];
        }

        /** True when the posting is dated in a period of the books that the person may no longer change */
        private static function inClosedPeriod(int $txnId): bool
        {
            return (bool)self::asFarm(function () use ($txnId) {
                $t = Txn::load($txnId);
                if (!$t) {
                    return false;
                }
                try {
                    Txn::assertPeriod(null, $t);
                    return false;
                } catch (UserError $e) {
                    return true;
                }
            });
        }

        public static function isVoided(int $txnId): bool
        {
            self::open();
            return (int)DB::value('SELECT is_voided FROM transactions WHERE id = :id', ['id' => $txnId]) === 1;
        }

        /** Refuses (changing nothing) when one of the farm's postings can no longer be voided */
        private static function checkVoidable(array $txnIds): void
        {
            if (!$txnIds) {
                return;
            }
            self::asFarm(function () use ($txnIds) {
                foreach ($txnIds as $id) {
                    $t = Txn::load((int)$id);
                    if (!$t || (int)$t['is_voided'] === 1) {
                        continue;
                    }
                    if (empty($t['farm_ref'])) {
                        throw new RuntimeException('Transaction ' . $t['txn_no'] . ' was not made by the farm system.');
                    }
                    Txn::assertPeriod(null, $t);    // a posting dated in a closed period stays as it is
                    if ($b = Txn::blockers($t, false)) {
                        throw new RuntimeException(Txn::label($t['txn_type']) . ' ' . $t['txn_no'] . ' cannot be reversed: ' . implode(' ', $b));
                    }
                }
            });
        }

        /**
         * True when the records add up to everything a posting took out of stock (per item and location), so voiding
         * the posting puts back exactly what the records used.
         *   $records: [['item_id', 'location_id', 'qty'], ...]
         */
        private static function coversPosting(int $txnId, array $records): bool
        {
            self::open();
            $t = Txn::load($txnId);
            if (!$t || (int)$t['is_voided'] === 1 || $t['txn_type'] !== 'inventory_adjustment') {
                return false;
            }
            $posted = [];
            foreach (DB::all("SELECT item_id, site_id, SUM(-qty) AS q FROM transaction_lines WHERE txn_id = :t AND line_kind = 'item' GROUP BY item_id, site_id", ['t' => $txnId]) as $l) {
                $posted[(int)$l['item_id'] . ':' . (int)$l['site_id']] = round((float)$l['q'], 4);
            }
            $mine = [];
            foreach ($records as $r) {
                if ((int)($r['item_id'] ?? 0) <= 0 || empty($r['location_id'])) {
                    return false;
                }
                try {
                    $k = (int)$r['item_id'] . ':' . self::siteOf((int)$r['location_id']);
                } catch (RuntimeException $e) {
                    return false;
                }
                $mine[$k] = round(($mine[$k] ?? 0) + (float)$r['qty'], 4);
            }
            if (count($posted) !== count($mine)) {
                return false;
            }
            foreach ($posted as $k => $q) {
                if (!isset($mine[$k]) || abs($mine[$k] - $q) > 0.0001) {
                    return false;
                }
            }
            return true;
        }

        /**
         * Re-posts one farm usage record that is being edited: the record's old quantity goes back into stock at
         * the cost it carried (Dr inventory, Cr Livestock) and the new quantity is taken out (a new posting).
         *   $old: the record as fetched with SELECT * (feed_transactions, treatment_transactions, ...)
         *   $new: ['animal_id' =>, 'item_id' =>, 'qty' =>, 'date' =>]
         * Returns ['returned' => the return posting (txn_id null when nothing went back), 'post' => the new posting,
         * 'row' => the new usage row (location_id, cost, item_name, unit), 'old_amount' => what came off Livestock
         * for the old record]. The caller updates its record (ACCT_TXN_ID = post txn_id) and the animals' book
         * values; if that fails it calls undoQuietly() with both postings.
         */
        public static function editUse(PDO $conn, string $use, array $old, array $new, string $memo, string $ref): array
        {
            $t = farm_use_table($use);
            farm_lock_active_animals($conn, [(int)$old['ANIMAL_ID'], (int)$new['animal_id']], 'The record');
            $oldItem = (int)($old[$t['item']] ?? 0);
            // the old quantity goes back where it was used; when that location has since been deleted, where the animal is now
            $st = $conn->prepare('SELECT COUNT(*) FROM locations WHERE LOCATION_ID = ?');
            $st->execute([(int)($old['LOCATION_ID'] ?? 0)]);
            $oldLoc = (int)$st->fetchColumn() > 0 ? (int)$old['LOCATION_ID'] : (farm_animal_locations($conn, [(int)$old['ANIMAL_ID']])[(int)$old['ANIMAL_ID']] ?? null);
            $ret = ['txn_id' => null, 'txn_no' => null, 'total' => 0.0, 'lines' => []];
            $oldAmount = null;
            if (!empty($old['ACCT_TXN_ID']) && self::isVoided((int)$old['ACCT_TXN_ID'])) {
                // its posting was voided already (a reversal the farm could not finish): the stock is back and
                // Livestock was credited, so only the animal's book value follows
                $oldAmount = round((float)$old[$t['cost']], 2);
            } elseif ($oldItem > 0 && (float)$old[$t['qty']] > 0) {
                if (!$oldLoc) {
                    throw new RuntimeException('The stock used on this record cannot be put back: the farm location where it was used was deleted '
                        . 'and the animal has no location now. Put the animal in a pen or a location first.');
                }
                $ret = self::returnToStock($use, [['item_id' => $oldItem, 'location_id' => $oldLoc, 'qty' => (float)$old[$t['qty']],
                    'cost' => (float)$old[$t['cost']]]], date('Y-m-d'), 'Edited: ' . $memo, $ref);
            }
            try {
                $post = self::useOnAnimals($conn, $use, ['new' => ['animal_id' => (int)$new['animal_id'], 'item_id' => (int)$new['item_id'],
                    'qty' => (float)$new['qty']]], (string)$new['date'], $memo, $ref);
            } catch (Throwable $e) {
                self::undoQuietly([$ret['txn_id']], $e->getMessage());
                throw $e;
            }
            return ['returned' => $ret, 'post' => $post, 'row' => $post['rows']['new'], 'old_amount' => $oldAmount ?? round((float)$ret['total'], 2)];
        }

        // ------------------------------------------------------------------ buying, selling and losing animals

        /** Accounts money can be received in or paid from (cash and bank accounts of the chart) */
        public static function cashAccounts(): array
        {
            self::open();
            return DB::all("SELECT id, code, name FROM accounts WHERE account_type = 'Bank' AND is_active = 1 ORDER BY code");
        }

        /** The id of one of the farm's own non-stock items (FarmCategories::ITEM_LIVESTOCK_SALE / ITEM_CARCASS_SALE) */
        private static function farmItem(string $code): array
        {
            $it = DB::row('SELECT id, name, tax_code_id, unit FROM items WHERE code = :c', ['c' => $code]);
            if (!$it) {
                throw new RuntimeException('The item ' . $code . ' is missing from the Item List of the books. Ask the platform administrator to run the database update.');
            }
            return $it;
        }

        /**
         * A sales receipt (paid now) or an invoice (on account) of the farm to a buyer.
         *   $lines: [['item' => item row, 'description' =>, 'amount' =>], ...]
         *   $o: customer_id, date, ref, memo, mode ('receipt' | 'invoice'), deposit_account_id (receipt), farm_ref
         */
        private static function saleDocument(array $lines, array $o): int
        {
            $txnLines = [];
            foreach ($lines as $l) {
                $amt = round((float)$l['amount'], 2);
                $txnLines[] = ['line_kind' => 'item', 'item_id' => (int)$l['item']['id'], 'description' => mb_substr((string)$l['description'], 0, 255),
                    'qty' => 1, 'rate' => $amt, 'amount' => $amt, 'uom_qty' => 1, 'uom_rate' => $amt, 'unit' => $l['item']['unit'] ?: 'head',
                    'tax_code_id' => $l['item']['tax_code_id'] ?: null, 'tax_amount' => 0, 'class_id' => null];
            }
            $h = ['txn_date' => substr((string)$o['date'], 0, 10), 'customer_id' => !empty($o['customer_id']) ? (int)$o['customer_id'] : null, 'ref_no' => mb_substr((string)($o['ref'] ?? ''), 0, 60) ?: null,
                'memo' => mb_substr((string)($o['memo'] ?? ''), 0, 255) ?: null, 'class_id' => null, 'farm_ref' => mb_substr((string)$o['farm_ref'], 0, 60)];
            if (($o['mode'] ?? 'receipt') === 'invoice') {
                if (!$h['customer_id']) {
                    throw new RuntimeException('Choose the buyer: an invoice is owed by a customer.');
                }
                $terms = DB::value('SELECT terms_id FROM customers WHERE id = :c', ['c' => (int)$o['customer_id']]);
                $h += ['account_id' => Accts::get('ar'), 'terms_id' => $terms ?: null, 'due_date' => Txn::dueDate($h['txn_date'], $terms ? (int)$terms : null)];
                return Txn::save('invoice', $h, $txnLines, null, ['reason' => $h['memo']]);
            }
            $deposit = (int)($o['deposit_account_id'] ?? 0);
            if ($deposit && !DB::value("SELECT id FROM accounts WHERE id = :a AND account_type = 'Bank'", ['a' => $deposit])) {
                throw new RuntimeException('Choose a cash or bank account to receive the money in.');
            }
            $h += ['account_id' => $deposit ?: Accts::get('undeposited_funds'), 'status' => 'open'];
            return Txn::save('sales_receipt', $h, $txnLines, null, ['reason' => $h['memo']]);
        }

        /**
         * Takes animals' book values out of Livestock into another account (cost of livestock sold, mortality loss)
         * with one journal entry. Returns [txn_id or null, [animal_id => value]].
         */
        private static function relieveLivestock(PDO $conn, array $animals, string $toKey, string $date, string $memo, string $farmRef): array
        {
            $values = [];
            $lines = [];
            $total = 0.0;
            foreach ($animals as $aid => $tag) {
                $v = self::bookValue($conn, (int)$aid);
                $values[(int)$aid] = $v;
                if (abs($v) < 0.005) {
                    continue;
                }
                $lines[] = ['line_kind' => 'journal', 'account_id' => Accts::get('livestock'), 'amount' => -$v,
                    'description' => mb_substr('Tag ' . $tag, 0, 255), 'class_id' => null];
                $total += $v;
            }
            $total = round($total, 2);
            if (!$lines) {
                return [null, $values];
            }
            array_unshift($lines, ['line_kind' => 'journal', 'account_id' => Accts::get($toKey), 'amount' => $total,
                'description' => mb_substr($memo, 0, 255), 'class_id' => null]);
            $id = Txn::save('journal', ['txn_date' => substr($date, 0, 10), 'memo' => mb_substr($memo, 0, 255), 'ref_no' => null,
                'status' => 'open', 'class_id' => null, 'farm_ref' => mb_substr($farmRef, 0, 60)], $lines, null, ['reason' => $memo]);
            return [$id, $values];
        }

        /**
         * Sells animals in the books: a sales receipt (paid now) or an invoice (on account) to the buyer, one line per
         * animal (item FARM-LIVESTOCK, income Sales of Livestock), and the animals' book values out of Livestock into
         * Cost of Livestock Sold (journal entry). The farm page then writes its sale rows and calls
         * addBookEntries() with the 'sale' lines this returns; if it cannot, it calls undoQuietly() with both postings.
         *   $sales: [animal_id => ['tag' =>, 'price' =>, 'weight' =>]]
         *   $o: customer_id, date, ref (the farm's batch), memo, mode ('receipt' | 'invoice'), deposit_account_id
         * Returns ['sale_txn_id', 'sale_txn_no', 'cost_txn_id', 'cost_txn_no', 'book_values' => [animal_id => value],
         *          'entries' => book-value lines to add]
         */
        public static function sellAnimals(PDO $conn, array $sales, array $o): array
        {
            return self::asFarm(function () use ($conn, $sales, $o) {
                if (!$sales) {
                    throw new RuntimeException('No animals to sell.');
                }
                if (empty($o['customer_id'])) {
                    throw new RuntimeException('Choose the buyer.');
                }
                $item = self::farmItem(FarmCategories::ITEM_LIVESTOCK_SALE);
                $lines = [];
                foreach ($sales as $aid => $s) {
                    $price = round((float)$s['price'], 2);
                    if ($price < 0) {
                        throw new RuntimeException('The price of Tag ' . $s['tag'] . ' cannot be negative.');
                    }
                    $w = (float)($s['weight'] ?? 0);
                    $lines[] = ['item' => $item, 'amount' => $price,
                        'description' => 'Tag ' . $s['tag'] . ($w > 0 ? ' (' . rtrim(rtrim(number_format($w, 2, '.', ''), '0'), '.') . ' kg)' : '')];
                }
                $ref = (string)$o['ref'];
                $saleId = null;
                if (array_sum(array_column($lines, 'amount')) > 0) {
                    $saleId = self::saleDocument($lines, $o + ['farm_ref' => 'sale:' . $ref]);
                }
                try {
                    [$costId, $values] = self::relieveLivestock($conn, array_map(fn($s) => $s['tag'], $sales), 'livestock_cogs', (string)$o['date'],
                        'Cost of livestock sold (' . count($sales) . ' head)', 'sale_cost:' . $ref);
                } catch (Throwable $e) {
                    self::undoQuietly([$saleId], $e->getMessage());
                    throw $e;
                }
                $entries = [];
                foreach ($values as $aid => $v) {
                    $entries[] = ['animal_id' => $aid, 'date' => $o['date'], 'type' => 'sale', 'amount' => -$v, 'txn_id' => $costId,
                        'source_table' => 'animal_sales', 'source_id' => $ref, 'notes' => 'Sold (book value to Cost of Livestock Sold)'];
                }
                return ['sale_txn_id' => $saleId, 'sale_txn_no' => $saleId ? (string)Txn::load($saleId)['txn_no'] : '',
                    'cost_txn_id' => $costId, 'cost_txn_no' => $costId ? (string)Txn::load($costId)['txn_no'] : '',
                    'book_values' => $values, 'entries' => $entries];
            });
        }

        /**
         * Records deaths in the books: the animals' book values out of Livestock into Livestock Mortality Loss (one
         * journal entry) and, when something was recovered (the carcass sold), a sales receipt to the buyer
         * (item FARM-CARCASS, income Recovery from Dead Animals).
         *   $deaths: [animal_id => ['tag' =>, 'recovered' =>]]
         *   $o: customer_id (who bought the carcass; may be empty), date, ref, memo, deposit_account_id
         * Returns ['loss_txn_id', 'loss_txn_no', 'recovery_txn_id', 'recovery_txn_no', 'book_values', 'entries']
         */
        public static function recordDeaths(PDO $conn, array $deaths, array $o): array
        {
            return self::asFarm(function () use ($conn, $deaths, $o) {
                if (!$deaths) {
                    throw new RuntimeException('No animals to record.');
                }
                $ref = (string)$o['ref'];
                $recovered = array_sum(array_map(fn($d) => round(max(0, (float)($d['recovered'] ?? 0)), 2), $deaths));
                $recId = null;
                if ($recovered > 0) {
                    $item = self::farmItem(FarmCategories::ITEM_CARCASS_SALE);
                    $lines = [];
                    foreach ($deaths as $d) {
                        if ((float)($d['recovered'] ?? 0) > 0) {
                            $lines[] = ['item' => $item, 'amount' => (float)$d['recovered'], 'description' => 'Carcass of Tag ' . $d['tag']];
                        }
                    }
                    $recId = self::saleDocument($lines, $o + ['mode' => 'receipt', 'farm_ref' => 'mortality_recovery:' . $ref]);
                }
                try {
                    [$lossId, $values] = self::relieveLivestock($conn, array_map(fn($d) => $d['tag'], $deaths), 'livestock_mortality', (string)$o['date'],
                        'Livestock mortality (' . count($deaths) . ' head)', 'mortality:' . $ref);
                } catch (Throwable $e) {
                    self::undoQuietly([$recId], $e->getMessage());
                    throw $e;
                }
                $entries = [];
                foreach ($values as $aid => $v) {
                    $entries[] = ['animal_id' => $aid, 'date' => $o['date'], 'type' => 'mortality', 'amount' => -$v, 'txn_id' => $lossId,
                        'source_table' => 'mortality_records', 'source_id' => $ref, 'notes' => 'Died (book value to Livestock Mortality Loss)'];
                }
                return ['loss_txn_id' => $lossId, 'loss_txn_no' => $lossId ? (string)Txn::load($lossId)['txn_no'] : '',
                    'recovery_txn_id' => $recId, 'recovery_txn_no' => $recId ? (string)Txn::load($recId)['txn_no'] : '',
                    'book_values' => $values, 'entries' => $entries];
            });
        }

        /**
         * Buys animals in the books: a bill to the supplier (pay later in Accounting), a check or a cash voucher, with
         * one line per animal to Livestock.
         *   $animals: [key => ['tag' =>, 'cost' =>]]
         *   $o: vendor_id, date, ref (supplier's invoice / DR no.), memo, mode ('bill' | 'check' | 'cash'),
         *       pay_account_id (check / cash), farm_ref
         * Returns ['txn_id', 'txn_no', 'total']
         */
        public static function buyAnimals(array $animals, array $o): array
        {
            return self::asFarm(function () use ($animals, $o) {
                $mode = (string)($o['mode'] ?? 'bill');
                if (!in_array($mode, ['bill', 'check', 'cash'], true)) {
                    throw new RuntimeException('Choose how the animals are paid for.');
                }
                $vendorId = (int)($o['vendor_id'] ?? 0);
                if (!$vendorId) {
                    throw new RuntimeException('Choose the supplier.');
                }
                $date = substr((string)$o['date'], 0, 10);
                $memo = mb_substr((string)($o['memo'] ?? ''), 0, 255);
                $acct = Accts::get('livestock');
                $lines = [];
                $total = 0.0;
                foreach ($animals as $a) {
                    $c = round((float)$a['cost'], 2);
                    if ($c < 0) {
                        throw new RuntimeException('The cost of Tag ' . $a['tag'] . ' cannot be negative.');
                    }
                    if ($c < 0.005) {
                        continue;
                    }
                    $lines[] = ['line_kind' => $mode === 'cash' ? 'journal' : 'expense', 'account_id' => $acct, 'amount' => $c,
                        'description' => mb_substr('Animal bought, Tag ' . $a['tag'], 0, 255), 'vendor_id' => $mode === 'cash' ? $vendorId : null, 'class_id' => null];
                    $total += $c;
                }
                $total = round($total, 2);
                if (!$lines) {
                    return ['txn_id' => null, 'txn_no' => '', 'total' => 0.0];
                }
                $h = ['txn_date' => $date, 'vendor_id' => $vendorId, 'ref_no' => mb_substr((string)($o['ref'] ?? ''), 0, 60) ?: null, 'memo' => $memo ?: null,
                    'class_id' => null, 'farm_ref' => mb_substr((string)$o['farm_ref'], 0, 60)];
                if ($mode === 'bill') {
                    $terms = DB::value('SELECT terms_id FROM vendors WHERE id = :v', ['v' => $vendorId]);
                    $h += ['account_id' => Accts::get('ap'), 'terms_id' => $terms ?: null, 'due_date' => Txn::dueDate($date, $terms ? (int)$terms : null)];
                    $id = Txn::save('bill', $h, $lines, null, ['reason' => $memo ?: null]);
                } else {
                    $pay = (int)($o['pay_account_id'] ?? 0);
                    if (!$pay || !DB::value("SELECT id FROM accounts WHERE id = :a AND account_type = 'Bank' AND is_active = 1", ['a' => $pay])) {
                        throw new RuntimeException('Choose the cash or bank account the animals are paid from.');
                    }
                    $h['account_id'] = $pay;
                    if ($mode === 'check') {
                        $id = Txn::save('check', $h, $lines, null, ['reason' => $memo ?: null]);
                    } else {
                        $h += ['subtotal' => $total, 'total' => $total, 'status' => 'open'];
                        $id = Txn::save('cash_voucher', $h, $lines, null, ['reason' => $memo ?: null, 'keep_totals' => true]);
                    }
                }
                return ['txn_id' => $id, 'txn_no' => (string)Txn::load($id)['txn_no'], 'total' => $total];
            });
        }

        /**
         * Brings animals onto the books at a value they already had (animals entered as existing, or bought before
         * the farm had its books): one journal entry Dr Livestock, Cr Opening Balance Equity, and their book values.
         *   $animals: [animal_id => ['tag' =>, 'value' =>]]
         * Returns ['txn_id' (null when nothing had a value), 'txn_no', 'entries' => book-value lines to add].
         */
        public static function openingValues(array $animals, string $date, string $memo, string $ref): array
        {
            return self::asFarm(function () use ($animals, $date, $memo, $ref) {
                $total = 0.0;
                $lines = [];
                $entries = [];
                foreach ($animals as $aid => $a) {
                    $v = round((float)$a['value'], 2);
                    if ($v < 0.005) {
                        continue;
                    }
                    $lines[] = ['line_kind' => 'journal', 'account_id' => Accts::get('livestock'), 'amount' => $v,
                        'description' => mb_substr('Tag ' . $a['tag'], 0, 255), 'class_id' => null];
                    $entries[] = ['animal_id' => (int)$aid, 'date' => $date, 'type' => 'opening', 'amount' => $v, 'txn_id' => null,
                        'source_table' => 'animal_records', 'source_id' => (string)$aid, 'notes' => mb_substr($memo, 0, 255)];
                    $total += $v;
                }
                if (!$lines) {
                    return ['txn_id' => null, 'txn_no' => '', 'entries' => []];
                }
                $lines[] = ['line_kind' => 'journal', 'account_id' => Accts::get('opening_equity'), 'amount' => -round($total, 2),
                    'description' => mb_substr($memo, 0, 255), 'class_id' => null];
                $id = Txn::save('journal', ['txn_date' => substr($date, 0, 10), 'memo' => mb_substr($memo, 0, 255), 'ref_no' => null,
                    'status' => 'open', 'class_id' => null, 'farm_ref' => mb_substr('opening:animals:' . $ref, 0, 60)], $lines, null, ['reason' => $memo]);
                foreach ($entries as &$e) {
                    $e['txn_id'] = $id;
                }
                unset($e);
                return ['txn_id' => $id, 'txn_no' => (string)Txn::load($id)['txn_no'], 'entries' => $entries];
            });
        }

        /**
         * Voids several postings of the farm together (a sale's receipt and cost entry, a death's loss entry and
         * recovery receipt, an animal purchase): every one is checked first, so either all go or none does.
         */
        public static function reverseAll(array $txnIds, string $reason): void
        {
            $ids = array_values(array_unique(array_filter(array_map('intval', $txnIds))));
            if (!$ids) {
                return;
            }
            self::checkVoidable($ids);
            foreach ($ids as $id) {
                self::reverse($id, $reason);
            }
        }

        // ------------------------------------------------------------------ suppliers and buyers

        /** table, accounting module, audit entity, label of a farm name list */
        private static function nameKind(string $kind): array
        {
            $k = ['supplier' => ['vendors', 'vend', 'vendor', 'supplier'], 'buyer' => ['customers', 'cust', 'customer', 'buyer']][$kind] ?? null;
            if (!$k) {
                throw new InvalidArgumentException('Unknown name list ' . $kind);
            }
            return $k;
        }

        /**
         * Saves a supplier (a vendor of the books) or a buyer (a customer of the books) from a farm page.
         *   $data: name, contact_person, phone, email, address, is_active (1/0)
         * Returns its id. The change is in the books' audit trail like one made in Accounting.
         */
        public static function saveName(string $kind, array $data, ?int $id = null): int
        {
            self::open();
            [$table, $module, $entity, $label] = self::nameKind($kind);
            $cut = fn($v, int $n) => ($v = trim((string)$v)) === '' ? null : mb_substr($v, 0, $n);
            $name = $cut($data['name'] ?? '', 120);
            if ($name === null) {
                throw new RuntimeException('Enter the ' . $label . '\'s name.');
            }
            // only the fields the farm page has: whatever else Accounting keeps for the name stays as it is
            $row = ['name' => $name];
            foreach (['contact_person' => 120, 'phone' => 40, 'email' => 120] as $f => $n) {
                if (array_key_exists($f, $data)) {
                    $row[$f] = $cut($data[$f], $n);
                }
            }
            if (array_key_exists('address', $data)) {
                $row[$table === 'vendors' ? 'address' : 'billing_address'] = $cut($data['address'], 255);
            }
            if (array_key_exists('is_active', $data) || !$id) {
                $row['is_active'] = (int)($data['is_active'] ?? 1) === 1 ? 1 : 0;
            }
            $same = DB::value("SELECT id FROM $table WHERE LOWER(name) = LOWER(:n) AND id <> :id" . ($table === 'customers' ? ' AND parent_id IS NULL' : ''),
                ['n' => $name, 'id' => (int)$id]);
            if ($same) {
                throw new RuntimeException('Another ' . $label . ' already has this name.');
            }
            if ($id) {
                $old = DB::row("SELECT * FROM $table WHERE id = :id", ['id' => $id]);
                if (!$old) {
                    throw new RuntimeException('The ' . $label . ' was not found.');
                }
                DB::update($table, $row, 'id = :id', ['id' => $id]);
                Audit::log('edit', $module, $entity, $id, $name, ['before' => $old, 'after' => $row, 'page_key' => 'farm.' . $kind . 's']);
                return $id;
            }
            $row['company_name'] = $name;
            if ($table === 'customers') {
                $type = DB::value("SELECT id FROM customer_types WHERE name = 'Livestock Buyer'");
                $row['customer_type_id'] = $type ? (int)$type : null;
            }
            $row['notes'] = 'Added from the farm system';
            $newId = DB::insert($table, $row);
            Audit::log('create', $module, $entity, $newId, $name, ['snapshot' => $row, 'page_key' => 'farm.' . $kind . 's']);
            return $newId;
        }

        /** The id of a supplier / buyer by name (case-insensitive), added to the books when there is none yet */
        public static function nameId(string $kind, string $name): int
        {
            self::open();
            [$table] = self::nameKind($kind);
            $name = trim($name);
            $id = DB::value("SELECT id FROM $table WHERE LOWER(name) = LOWER(:n)" . ($table === 'customers' ? ' AND parent_id IS NULL' : '') . ' ORDER BY is_active DESC, id LIMIT 1', ['n' => $name]);
            return $id ? (int)$id : self::saveName($kind, ['name' => $name]);
        }

        /**
         * Removes a supplier / buyer: deleted when nothing in the books or on the farm refers to it, otherwise
         * made inactive (its history stays). Returns 'deleted' or 'deactivated'.
         */
        public static function removeName(string $kind, int $id): string
        {
            self::open();
            [$table, $module, $entity, $label] = self::nameKind($kind);
            $row = DB::row("SELECT * FROM $table WHERE id = :id", ['id' => $id]);
            if (!$row) {
                throw new RuntimeException('The ' . $label . ' was not found.');
            }
            $col = $table === 'vendors' ? 'vendor_id' : 'customer_id';
            $refs = ["SELECT 1 FROM transactions WHERE $col = :id LIMIT 1", "SELECT 1 FROM transaction_lines WHERE $col = :id LIMIT 1",
                     "SELECT 1 FROM journal_lines WHERE $col = :id LIMIT 1"];
            if ($table === 'vendors') {
                $refs[] = 'SELECT 1 FROM items WHERE preferred_vendor_id = :id LIMIT 1';
            } else {
                $refs[] = 'SELECT 1 FROM customers WHERE parent_id = :id LIMIT 1';
                $refs[] = 'SELECT 1 FROM animal_sales WHERE customer_id = :id LIMIT 1';
                $refs[] = 'SELECT 1 FROM mortality_records WHERE customer_id = :id LIMIT 1';
            }
            $used = false;
            foreach ($refs as $q) {
                if (DB::value($q, ['id' => $id])) {
                    $used = true;
                    break;
                }
            }
            if (!$used) {
                try {
                    DB::run("DELETE FROM $table WHERE id = :id", ['id' => $id]);
                    Audit::log('delete', $module, $entity, $id, $row['name'], ['snapshot' => $row, 'page_key' => 'farm.' . $kind . 's']);
                    return 'deleted';
                } catch (PDOException $e) {
                    // still referred to somewhere else in the books
                }
            }
            DB::update($table, ['is_active' => 0], 'id = :id', ['id' => $id]);
            Audit::log('edit', $module, $entity, $id, $row['name'], ['before' => ['is_active' => (int)$row['is_active']], 'after' => ['is_active' => 0],
                'reason' => 'Removed from the farm\'s ' . $label . ' list; kept for its history', 'page_key' => 'farm.' . $kind . 's']);
            return 'deactivated';
        }

        // ------------------------------------------------------------------ book value of the animals

        /**
         * Adds lines to the animals' book values (farm table livestock_book_entries).
         *   $entries: [['animal_id', 'date', 'type', 'amount', 'txn_id', 'source_table', 'source_id', 'notes'], ...]
         */
        public static function addBookEntries(PDO $conn, array $entries): void
        {
            if (!$entries) {
                return;
            }
            $st = $conn->prepare('INSERT INTO livestock_book_entries (ANIMAL_ID, ENTRY_DATE, ENTRY_TYPE, AMOUNT, ACCT_TXN_ID, SOURCE_TABLE, SOURCE_ID, NOTES, CREATED_BY)
                                  VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)');
            $by = (int)($_SESSION['user']['USER_ID'] ?? 0) ?: null;
            foreach ($entries as $e) {
                if (abs((float)$e['amount']) < 0.005) {
                    continue;
                }
                $st->execute([(int)$e['animal_id'], self::dt($e['date'] ?? null), (string)$e['type'], round((float)$e['amount'], 2),
                    $e['txn_id'] ?? null, $e['source_table'] ?? null, isset($e['source_id']) ? (string)$e['source_id'] : null,
                    isset($e['notes']) ? mb_substr((string)$e['notes'], 0, 255) : null, $by]);
            }
        }

        /** Book value of an animal (what the books carry for it under Livestock) */
        public static function bookValue(PDO $conn, int $animalId): float
        {
            $st = $conn->prepare('SELECT COALESCE(SUM(AMOUNT), 0) FROM livestock_book_entries WHERE ANIMAL_ID = ?');
            $st->execute([$animalId]);
            return round((float)$st->fetchColumn(), 2);
        }

        /**
         * Takes back the book-value lines of one farm record (e.g. a feeding batch) with lines of the opposite
         * sign, so the history stays readable. Returns the lines taken back.
         */
        public static function reverseBookEntries(PDO $conn, string $sourceTable, array $sourceIds, ?int $txnId, string $notes): array
        {
            if (!$sourceIds) {
                return [];
            }
            $in = implode(',', array_fill(0, count($sourceIds), '?'));
            $st = $conn->prepare("SELECT ANIMAL_ID, SUM(AMOUNT) AS amt FROM livestock_book_entries
                                   WHERE SOURCE_TABLE = ? AND SOURCE_ID IN ($in) GROUP BY ANIMAL_ID HAVING ABS(SUM(AMOUNT)) >= 0.005");
            $st->execute(array_merge([$sourceTable], array_map('strval', $sourceIds)));
            $rows = $st->fetchAll(PDO::FETCH_ASSOC);
            $entries = [];
            foreach ($rows as $r) {
                $entries[] = ['animal_id' => (int)$r['ANIMAL_ID'], 'date' => null, 'type' => 'reversal', 'amount' => -(float)$r['amt'],
                    'txn_id' => $txnId, 'source_table' => $sourceTable, 'source_id' => $sourceIds[0], 'notes' => $notes];
            }
            self::addBookEntries($conn, $entries);
            return $entries;
        }

        private static function dt($d): string
        {
            $d = trim((string)$d);
            if ($d === '') {
                return date('Y-m-d H:i:s');
            }
            return strlen($d) === 10 ? $d . ' ' . date('H:i:s') : substr(str_replace('T', ' ', $d), 0, 19);
        }
    }
}

