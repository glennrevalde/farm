<?php
declare(strict_types=1);

/**
 * The setup data of a farm's books: settings, the page list and module menus, a farm chart of accounts and
 * the module default accounts, terms, tax codes, the withholding tax table, payment methods, price levels,
 * customer types, units of measure, the farm's item categories, fixed asset categories, document number
 * sequences and the standard roles with their page access. No people, items, customers or transactions.
 *
 * It is written once into database/farm_seed.sql of the accounting module (see tools/make_farm_seed.php in the
 * farm system's tools), which new farms (database/tenant_schema.sql) and existing farms (tools/migrate.php)
 * load. Requires an empty set of accounting tables, opened through DB.
 */
function farm_books_seed(): void
{
    $reg = require APP_ROOT . '/app/registry.php';

    // ---------------------------------------------------------------- settings
    $settings = Settings::DEFAULTS;
    $settings['company_name'] = 'Farm';           // set to the farm's name when a farm is created or converted
    $settings['company_address'] = '';
    $settings['company_tin'] = '';
    $settings['company_phone'] = '';
    $settings['company_email'] = '';
    // a farm's stock may not go below zero: feeding, medication, vaccination and vitamins check the stock first
    $settings['allow_negative_stock'] = '0';
    $settings['farm_books_schema'] = (string)Schema::VERSION;
    $settings['inventory_adjust_reasons'] = "Physical count\nDamaged or spoiled\nExpired\nLost or stolen\nFound\nUsed on the farm\nCorrection";
    foreach ($settings as $k => $v) {
        DB::insert('settings', ['setting_key' => $k, 'setting_value' => $v]);
    }

    // ---------------------------------------------------------------- modules & pages
    $moduleIds = [];
    foreach ($reg['modules'] as $code => [$name, $icon, $sort]) {
        $moduleIds[$code] = DB::insert('modules', ['code' => $code, 'name' => $name, 'icon' => $icon, 'sort_order' => $sort]);
    }
    $pageIds = [];
    $sort = 0;
    foreach ($reg['pages'] as $key => [$module, $name, $type, $group, $file, $params, $menu]) {
        $pageIds[$key] = DB::insert('pages', [
            'page_key' => $key, 'module_id' => $moduleIds[$module], 'name' => $name, 'page_type' => $type,
            'menu_group' => $group, 'sort_order' => ++$sort * 10, 'show_in_menu' => $menu,
        ]);
    }

    // ---------------------------------------------------------------- chart of accounts (farm)
    $typeInfo = [
        'Bank' => ['Asset', 'Debit'], 'Accounts Receivable' => ['Asset', 'Debit'], 'Other Current Asset' => ['Asset', 'Debit'],
        'Fixed Asset' => ['Asset', 'Debit'], 'Other Asset' => ['Asset', 'Debit'], 'Accounts Payable' => ['Liability', 'Credit'],
        'Credit Card' => ['Liability', 'Credit'], 'Other Current Liability' => ['Liability', 'Credit'], 'Long Term Liability' => ['Liability', 'Credit'],
        'Equity' => ['Equity', 'Credit'], 'Income' => ['Income', 'Credit'], 'Other Income' => ['Income', 'Credit'],
        'Cost of Goods Sold' => ['Expense', 'Debit'], 'Expense' => ['Expense', 'Debit'], 'Other Expense' => ['Expense', 'Debit'],
    ];
    // code, name, type, normal balance override, parent code
    $coa = [
        ['1000', 'Cash', 'Bank', null, null],
        ['1001', 'Cash on Hand', 'Bank', null, '1000'],
        ['1005', 'Petty Cash Fund', 'Bank', null, '1000'],
        ['1010', 'Cash in Bank', 'Bank', null, '1000'],
        ['1050', 'Undeposited Funds', 'Other Current Asset', null, null],
        ['1060', 'Card Clearing', 'Other Current Asset', null, null],
        ['1065', 'E-wallet Clearing', 'Other Current Asset', null, null],
        ['1100', 'Accounts Receivable', 'Accounts Receivable', null, null],
        ['1150', 'Allowance for Doubtful Accounts', 'Other Current Asset', 'Credit', null],
        ['1200', 'Inventory - Farm Supplies', 'Other Current Asset', null, null],
        ['1201', 'Inventory - Feeds', 'Other Current Asset', null, null],
        ['1202', 'Inventory - Medicines', 'Other Current Asset', null, null],
        ['1203', 'Inventory - Vaccines', 'Other Current Asset', null, null],
        ['1204', 'Inventory - Vitamins and Supplements', 'Other Current Asset', null, null],
        ['1250', 'Livestock', 'Other Current Asset', null, null],
        ['1300', 'Input Tax', 'Other Current Asset', null, null],
        ['1310', 'Creditable Withholding Tax', 'Other Current Asset', null, null],
        ['1315', 'Creditable VAT Withheld', 'Other Current Asset', null, null],
        ['1400', 'Prepaid Expenses', 'Other Current Asset', null, null],
        ['1410', 'Advances to Suppliers', 'Other Current Asset', null, null],
        ['1500', 'Land', 'Fixed Asset', null, null],
        ['1510', 'Farm Buildings and Housing', 'Fixed Asset', null, null],
        ['1515', 'Accumulated Depreciation - Farm Buildings', 'Fixed Asset', 'Credit', null],
        ['1520', 'Farm Machinery and Equipment', 'Fixed Asset', null, null],
        ['1525', 'Accumulated Depreciation - Machinery', 'Fixed Asset', 'Credit', null],
        ['1530', 'Transportation Equipment', 'Fixed Asset', null, null],
        ['1535', 'Accumulated Depreciation - Transportation', 'Fixed Asset', 'Credit', null],
        ['1540', 'Furniture and Fixtures', 'Fixed Asset', null, null],
        ['1545', 'Accumulated Depreciation - Furniture', 'Fixed Asset', 'Credit', null],
        ['1550', 'Computer Equipment', 'Fixed Asset', null, null],
        ['1555', 'Accumulated Depreciation - Computer Equipment', 'Fixed Asset', 'Credit', null],
        ['1600', 'Security Deposits', 'Other Asset', null, null],
        ['2000', 'Accounts Payable', 'Accounts Payable', null, null],
        ['2050', 'Company Credit Card', 'Credit Card', null, null],
        ['2100', 'Output Tax', 'Other Current Liability', null, null],
        ['2110', 'Withholding Tax Payable', 'Other Current Liability', null, null],
        ['2115', 'VAT Withheld Payable', 'Other Current Liability', null, null],
        ['2120', 'Gift Vouchers Outstanding', 'Other Current Liability', null, null],
        ['2130', 'Customer Deposits', 'Other Current Liability', null, null],
        ['2200', 'Accrued Expenses', 'Other Current Liability', null, null],
        ['2500', 'Loans Payable', 'Long Term Liability', null, null],
        ['3000', "Owner's Capital", 'Equity', null, null],
        ['3100', "Owner's Drawings", 'Equity', 'Debit', null],
        ['3200', 'Retained Earnings', 'Equity', null, null],
        ['3900', 'Opening Balance Equity', 'Equity', null, null],
        ['4000', 'Sales of Livestock', 'Income', null, null],
        ['4005', 'Sales - Other Farm Products', 'Income', null, null],
        ['4010', 'Service Income', 'Income', null, null],
        ['4020', 'Delivery Income', 'Income', null, null],
        ['4050', 'Sales Returns and Allowances', 'Income', 'Debit', null],
        ['4060', 'Sales Discounts', 'Income', 'Debit', null],
        ['4070', 'Item Group Price Variance', 'Income', null, null],
        ['4110', 'Reimbursable Expense Income', 'Income', null, null],
        ['4100', 'Finance Charge Income', 'Other Income', null, null],
        ['4200', 'Interest Income', 'Other Income', null, null],
        ['4300', 'Gain (Loss) on Disposal of Assets', 'Other Income', null, null],
        ['4400', 'Recovery from Dead Animals', 'Other Income', null, null],
        ['5000', 'Cost of Goods Sold', 'Cost of Goods Sold', null, null],
        ['5005', 'Cost of Livestock Sold', 'Cost of Goods Sold', null, null],
        ['5050', 'Purchase Discounts', 'Cost of Goods Sold', 'Credit', null],
        ['5100', 'Inventory Adjustments and Shrinkage', 'Cost of Goods Sold', null, null],
        ['5200', 'Direct Labor Absorbed', 'Cost of Goods Sold', 'Credit', null],
        ['5300', 'Livestock Mortality Loss', 'Cost of Goods Sold', null, null],
        ['6000', 'Salaries and Wages', 'Expense', null, null],
        ['6010', 'Rent Expense', 'Expense', null, null],
        ['6020', 'Utilities Expense', 'Expense', null, null],
        ['6030', 'Repairs and Maintenance', 'Expense', null, null],
        ['6040', 'Office Supplies and Records', 'Expense', null, null],
        ['6050', 'Fuel and Oil', 'Expense', null, null],
        ['6070', 'Professional Fees', 'Expense', null, null],
        ['6075', 'Veterinary Services', 'Expense', null, null],
        ['6080', 'Bank and Merchant Charges', 'Expense', null, null],
        ['6090', 'Depreciation Expense', 'Expense', null, null],
        ['6100', 'Freight and Delivery', 'Expense', null, null],
        ['6110', 'Purchases - Non-inventory', 'Expense', null, null],
        ['6120', 'Sanitation and Waste Management', 'Expense', null, null],
        ['6130', 'Breeding and Reproduction Supplies', 'Expense', null, null],
        ['6140', 'Farm Supplies Used', 'Expense', null, null],
        ['6200', 'Cash Over and Short', 'Expense', null, null],
        ['6900', 'Miscellaneous Expense', 'Expense', null, null],
        ['7000', 'Interest Expense', 'Other Expense', null, null],
    ];
    $acct = [];
    foreach ($coa as [$code, $name, $type, $nb, $parent]) {
        [$cat, $normal] = $typeInfo[$type];
        $acct[$code] = DB::insert('accounts', [
            'code' => $code, 'name' => $name, 'account_type' => $type, 'category' => $cat,
            'normal_balance' => $nb ?? $normal, 'parent_id' => $parent ? $acct[$parent] : null,
            'is_system' => in_array($code, ['1050', '1100', '1200', '1250', '2000', '2100', '1300', '3200', '3900'], true) ? 1 : 0,
        ]);
    }

    $defaults = [
        'ar' => '1100', 'undeposited_funds' => '1050', 'sales_income' => '4005', 'sales_returns' => '4050',
        'sales_discounts' => '4060', 'finance_charge_income' => '4100', 'reimbursable_income' => '4110', 'cwt' => '1310',
        'output_tax' => '2100', 'ap' => '2000', 'input_tax' => '1300', 'purchase_discounts' => '5050',
        'default_expense' => '6110', 'inventory_asset' => '1200', 'cogs' => '5000', 'inventory_adjustment' => '5100',
        'cash_on_hand' => '1001', 'cash_over_short' => '6200', 'card_clearing' => '1060', 'ewallet_clearing' => '1065',
        'merchant_fees' => '6080', 'interest_income' => '4200', 'retained_earnings' => '3200', 'opening_equity' => '3900',
        'gain_loss_disposal' => '4300', 'processing_variance' => '5100', 'processing_absorbed' => '5200',
        'cvat_withheld' => '1315', 'wht_payable' => '2110', 'vat_withheld_payable' => '2115', 'vendor_advances' => '1410',
        'group_price_variance' => '4070',
        'livestock' => '1250', 'livestock_sales' => '4000', 'livestock_cogs' => '5005', 'livestock_mortality' => '5300',
        'mortality_recovery' => '4400',
    ];
    foreach (Accts::KEYS as $key => [$label, $module]) {
        DB::insert('default_accounts', ['setting_key' => $key, 'label' => $label, 'module' => $module, 'account_id' => $acct[$defaults[$key]]]);
    }
    Accts::reset();

    // ---------------------------------------------------------------- lists
    foreach ([['Due on receipt', 0, 0, 0], ['Net 15', 15, 0, 0], ['Net 30', 30, 0, 0], ['2% 10 Net 30', 30, 2, 10], ['Net 60', 60, 0, 0]] as [$n, $d, $p, $dd]) {
        DB::insert('terms', ['name' => $n, 'net_days' => $d, 'discount_pct' => $p, 'discount_days' => $dd]);
    }
    DB::insert('tax_codes', ['code' => 'VAT12', 'name' => 'VAT 12%', 'rate' => 12, 'sales_account_id' => $acct['2100'], 'purchase_account_id' => $acct['1300']]);
    DB::insert('tax_codes', ['code' => 'ZR', 'name' => 'Zero-rated', 'rate' => 0, 'sales_account_id' => $acct['2100'], 'purchase_account_id' => $acct['1300']]);
    $exempt = DB::insert('tax_codes', ['code' => 'EX', 'name' => 'VAT-exempt', 'rate' => 0, 'sales_account_id' => $acct['2100'], 'purchase_account_id' => $acct['1300']]);
    DB::insert('tax_codes', ['code' => 'NT', 'name' => 'Non-taxable', 'rate' => 0, 'sales_account_id' => $acct['2100'], 'purchase_account_id' => $acct['1300']]);

    foreach ([
        ['WT-GOODS', 'WC158', 'WT on Goods', 'income', 1, 'Goods bought from regular suppliers by government payors and top withholding agents (RR 11-2018)', 10],
        ['WT-SERVICES', 'WC160', 'WT on Services', 'income', 2, 'Services bought from regular suppliers by government payors and top withholding agents (RR 11-2018)', 20],
        ['WT-VAT', 'WV010', 'WT on VAT', 'vat', 5, 'Creditable VAT withheld by government buyers on VATable purchases (5% of the VAT-exclusive payment)', 30],
    ] as [$code, $atc, $name, $kind, $rate, $desc, $sortNo]) {
        DB::insert('withholding_taxes', ['code' => $code, 'atc' => $atc, 'name' => $name, 'tax_kind' => $kind, 'rate' => $rate,
            'base_type' => 'net_of_vat', 'applies_to' => 'both', 'description' => $desc, 'sort_order' => $sortNo]);
    }
    Withholding::reset();

    foreach ([
        ['Cash', 'cash', null, 1], ['Check', 'check', null, 0], ['Credit/Debit Card', 'card', '1060', 1], ['GCash', 'ewallet', '1065', 1],
        ['Maya', 'ewallet', '1065', 1], ['Bank Transfer', 'bank_transfer', null, 0], ['Gift Voucher', 'voucher', '2120', 1],
    ] as [$n, $t, $a, $pos]) {
        DB::insert('payment_methods', ['name' => $n, 'method_type' => $t, 'clearing_account_id' => $a ? $acct[$a] : null, 'show_in_pos' => $pos]);
    }
    foreach (['Wholesale', 'Retail', 'Price Level 3', 'Price Level 4', 'Price Level 5', 'Price Level 6', 'Price Level 7', 'Price Level 8', 'Price Level 9', 'Price Level 10'] as $n) {
        DB::insert('price_levels', ['name' => $n, 'adjust_pct' => 0]);
    }
    foreach (['Livestock Buyer', 'Trader', 'Meat Processor', 'Retail', 'Government'] as $n) {
        DB::insert('customer_types', ['name' => $n]);
    }

    // ---------------------------------------------------------------- units of measure
    foreach ([
        ['Piece', 'count', 'pc', [['pc', 'Piece', 1, 'SP'], ['dz', 'Dozen (12 pieces)', 12, ''], ['box', 'Box', 1, '']]],
        ['Weight (kg)', 'weight', 'kg', [['kg', 'Kilogram', 1, 'SP'], ['g', 'Gram', 0.001, ''], ['sack25', 'Sack of 25 kg', 25, ''], ['sack50', 'Sack of 50 kg', 50, '']]],
        ['Volume (L)', 'volume', 'L', [['L', 'Liter', 1, 'SP'], ['mL', 'Milliliter', 0.001, '']]],
        ['Dose', 'count', 'dose', [['dose', 'Dose', 1, 'SP'], ['vial10', 'Vial of 10 doses', 10, ''], ['vial50', 'Vial of 50 doses', 50, '']]],
        ['Time (hour)', 'time', 'hr', [['hr', 'Hour', 1, 'SP'], ['day', 'Day (8 hours)', 8, '']]],
    ] as [$sName, $kind, $baseUnit, $units]) {
        $sid = DB::insert('uom_sets', ['name' => $sName, 'uom_kind' => $kind, 'base_unit' => $baseUnit, 'is_active' => 1]);
        $n = 0;
        foreach ($units as [$code, $uName, $factor, $flags]) {
            DB::insert('uom_units', ['set_id' => $sid, 'code' => $code, 'name' => $uName, 'factor' => $factor,
                'is_base' => $factor == 1 && $n === 0 ? 1 : 0, 'is_sales_default' => str_contains($flags, 'S') ? 1 : 0,
                'is_purchase_default' => str_contains($flags, 'P') ? 1 : 0, 'sort_order' => $n++]);
        }
    }

    // the farm's purchase categories become the item categories
    foreach (FarmCategories::NAMES as $n) {
        DB::insert('item_categories', ['name' => $n]);
    }

    // ---------------------------------------------------------------- fixed asset categories
    foreach ([
        ['Farm Buildings and Housing', '1510', '1515', 'straight_line', 20],
        ['Farm Machinery and Equipment', '1520', '1525', 'straight_line', 5],
        ['Farm Tools', '1520', '1525', 'straight_line', 3],
        ['Transportation Equipment', '1530', '1535', 'declining_balance', 5],
        ['Furniture and Fixtures', '1540', '1545', 'straight_line', 5],
        ['Computer Equipment', '1550', '1555', 'declining_balance', 3],
    ] as [$n, $a, $ad, $m, $life]) {
        DB::insert('asset_categories', ['name' => $n, 'asset_account_id' => $acct[$a], 'accum_dep_account_id' => $acct[$ad],
            'dep_expense_account_id' => $acct['6090'], 'default_method' => $m, 'default_life_years' => $life]);
    }

    // ---------------------------------------------------------------- the farm's own items (non-stock, used by the farm postings)
    $farmCat = (int)DB::value('SELECT id FROM item_categories WHERE name = :n', ['n' => FarmCategories::LIVESTOCK]);
    DB::insert('items', ['item_type' => 'other_charge', 'code' => FarmCategories::ITEM_LIVESTOCK_SALE, 'name' => 'Sale of livestock',
        'description' => 'Sale of livestock (each animal on its own line)', 'category_id' => $farmCat, 'unit' => 'head',
        'cost' => 0, 'avg_cost' => 0, 'sales_price' => 0, 'income_account_id' => $acct['4000'], 'expense_account_id' => $acct['5005'],
        'tax_code_id' => $exempt, 'is_active' => 1]);
    DB::insert('items', ['item_type' => 'other_charge', 'code' => FarmCategories::ITEM_CARCASS_SALE, 'name' => 'Sale of dead animal (carcass)',
        'description' => 'Amount recovered from a dead animal', 'category_id' => $farmCat, 'unit' => 'head',
        'cost' => 0, 'avg_cost' => 0, 'sales_price' => 0, 'income_account_id' => $acct['4400'], 'expense_account_id' => $acct['5300'],
        'tax_code_id' => $exempt, 'is_active' => 1]);

    // ---------------------------------------------------------------- roles
    $pageDefs = [];
    foreach ($reg['pages'] as $k => $d) {
        $pageDefs[$k] = ['module' => $d[0], 'type' => $d[2], 'group' => $d[3]];
    }
    $adminSetup = ['admin.users', 'admin.roles', 'admin.page_access', 'admin.effective_access', 'admin.settings',
        'admin.utilities', 'admin.import', 'admin.backup'];
    $select = function (string $pattern) use ($pageDefs): array {
        // "module:*", "module:report", "module:!report", "group:Sales Reports", exact key
        if (isset($pageDefs[$pattern])) {
            return [$pattern];
        }
        [$a, $b] = explode(':', $pattern, 2) + [1 => '*'];
        $out = [];
        foreach ($pageDefs as $k => $d) {
            if ($a === 'group') {
                if ($d['group'] === $b) {
                    $out[] = $k;
                }
                continue;
            }
            if ($d['module'] !== $a) {
                continue;
            }
            if ($b === '*' || ($b === 'report' && $d['type'] === 'report') || ($b === '!report' && $d['type'] !== 'report')) {
                $out[] = $k;
            }
        }
        return $out;
    };

    $roleDefs = [
        'Administrator' => [
            'desc' => 'Everything in the books, including user access, roles, page access, the closing date, and the audit trail.',
            'admin' => 1, 'pages' => [], 'special' => [],
        ],
        'Accountant' => [
            'desc' => 'Financial set-up and reports, fixed assets, banking and reconciliation, the BIR Reports and Withholding Tax Table, all module reports, and the financial statements.',
            'pages' => [
                'home:*' => 'P', 'coa:*' => 'CEDP', 'fa:*' => 'CEDP', 'bank:*' => 'CEDP',
                'cust:report' => 'P', 'vend:report' => 'P', 'inv:report' => 'P', 'pos:report' => 'P',
                'cust.center' => 'P', 'cust.payments' => 'P', 'cust.invoices' => 'P', 'vend.center' => 'P',
                'vend.bill_tracker' => 'P', 'vend.bills' => 'P', 'vend.pay_bills' => 'P', 'vend.advances' => 'P', 'bir:*' => 'CEDP',
                'inv.center' => 'P', 'inv.items' => 'P', 'inv.categories' => 'P', 'inv.adjust' => 'P', 'inv.process' => 'P', 'inv.formulas' => 'P', 'inv.uom' => 'P',
                'admin.utilities' => 'P',
            ],
            'special' => ['view_costs' => '1', 'view_bank_balances' => '1', 'coa_changes' => '1', 'max_amount' => '', 'max_discount_pct' => '0', 'max_price_override_pct' => '0', 'credit_limit_override' => '0', 'closed_period_changes' => '0', 'design_reports' => '1'],
        ],
        'A/R Clerk' => [
            'desc' => 'Customer (livestock buyer) transactions and the Customer and Receivables reports.',
            'pages' => ['home:*' => 'P', 'cust:!report' => 'CEP', 'group:Customer and Receivables Reports' => 'P', 'inv.items' => ''],
            'special' => ['view_costs' => '0', 'view_bank_balances' => '0', 'max_discount_pct' => '10', 'max_price_override_pct' => '5', 'max_amount' => '50000', 'credit_limit_override' => '0'],
        ],
        'A/P Clerk' => [
            'desc' => 'Supplier purchases (purchase orders, receiving, bills), Pay Bills, advances to suppliers, the Vendors and Payables reports, and BIR Form 2307 for suppliers.',
            'pages' => ['home:*' => 'P', 'vend:!report' => 'CEP', 'vend.center' => 'P', 'vend:report' => 'P', 'inv.items' => '',
                'bir.form_2307' => 'P', 'bir.wht_table' => '', 'rpt.bir_wht_summary' => 'P', 'rpt.bir_ewt_register' => 'P', 'rpt.bir_vat_withholding' => 'P', 'rpt.bir_remittance' => 'P'],
            'special' => ['view_costs' => '1', 'view_bank_balances' => '0', 'max_amount' => '100000'],
        ],
        'Inventory Clerk' => [
            'desc' => 'Farm supplies: items, sites, receiving, adjustments, transfers between locations, stock counts, and inventory quantity reports.',
            'pages' => [
                'home:*' => 'P', 'inv.center' => 'P', 'inv.items' => 'CEP', 'inv.categories' => 'CEDP', 'inv.sites' => 'CEP', 'inv.transfers' => 'CEP',
                'inv.adjust' => 'CEP', 'inv.build' => 'CEP', 'inv.physical_count' => 'P',
                'inv.process' => 'CEP', 'inv.formulas' => 'CEP', 'inv.uom' => 'CEP', 'rpt.processing_register' => 'P', 'rpt.process_yield' => 'P',
                'vend.receive_items' => 'CEP', 'vend.purchase_orders' => 'P',
                'rpt.qoh_by_site' => 'P', 'rpt.stock_status_item' => 'P', 'rpt.stock_status_vendor' => 'P', 'rpt.stock_status_site' => 'P',
                'rpt.physical_worksheet' => 'P', 'rpt.pending_builds' => 'P', 'rpt.pending_builds_site' => 'P', 'rpt.negative_inventory' => 'P', 'rpt.inv_no_movement' => 'P',
                'rpt.inv_movement_summary' => 'P', 'rpt.inv_movement_detail' => 'P', 'rpt.inv_movement_txns' => 'P',
            ],
            'special' => ['view_costs' => '0', 'max_amount' => '20000'],
        ],
        'Sales Representative' => [
            'desc' => 'Estimates, sales orders, and invoices, and the Sales reports.',
            'pages' => [
                'home:*' => 'P', 'cust.center' => 'P', 'cust.estimates' => 'CEP', 'cust.sales_orders' => 'CEP', 'cust.invoices' => 'CEP',
                'group:Sales Reports' => 'P', 'rpt.item_price_list' => 'P', 'rpt.inv_movement_txns' => 'P',
            ],
            'special' => ['view_costs' => '0', 'max_discount_pct' => '5', 'max_price_override_pct' => '0'],
        ],
        'Cashier' => [
            'desc' => 'POS sales, returns, and cash drops at the assigned terminal only.',
            'pages' => ['home.dashboard' => '', 'pos.register' => 'CP', 'pos.shifts' => 'CP', 'pos.receipts' => 'CDP', 'rpt.pos_ending_inventory' => 'P'],
            'special' => ['view_costs' => '0', 'max_discount_pct' => '5', 'max_price_override_pct' => '0', 'max_amount' => '0'],
        ],
        'POS Supervisor' => [
            'desc' => 'Everything a cashier can do, plus approving voids, refunds, price overrides, and large discounts, and running X- and Z-readings.',
            'pages' => ['home.dashboard' => '', 'home.reports' => '', 'pos.register' => 'CEDPA', 'pos.shifts' => 'CEDPA', 'pos.receipts' => 'CEDPA', 'pos.approval_codes' => 'CEDPA', 'pos.terminals' => 'P', 'pos:report' => 'P'],
            'special' => ['view_costs' => '0', 'max_discount_pct' => '30', 'max_price_override_pct' => '20', 'max_amount' => '20000'],
        ],
        'Auditor' => [
            'desc' => 'View-only access to all transactions, reports, and the audit trail. Cannot create or change anything.',
            'pages' => ['*' => 'P'],
            'deny' => array_merge($adminSetup, ['pos.register', 'pos.shifts']),
            'special' => ['view_costs' => '1', 'view_bank_balances' => '1'],
        ],
    ];

    foreach ($roleDefs as $name => $def) {
        $rid = DB::insert('roles', [
            'name' => $name, 'description' => $def['desc'], 'is_admin' => $def['admin'] ?? 0, 'is_system' => 1, 'all_sites' => 1,
        ]);
        $grant = [];
        foreach ($def['pages'] as $pattern => $letters) {
            $keys = $pattern === '*' ? array_keys($pageDefs) : $select($pattern);
            foreach ($keys as $k) {
                $grant[$k] = ($grant[$k] ?? '') . $letters;
            }
        }
        foreach ($def['deny'] ?? [] as $k) {
            unset($grant[$k]);
        }
        foreach ($grant as $k => $letters) {
            DB::insert('role_page_access', [
                'role_id' => $rid, 'page_id' => $pageIds[$k], 'allowed' => 1,
                'can_create' => (int)str_contains($letters, 'C'), 'can_edit' => (int)str_contains($letters, 'E'),
                'can_delete' => (int)str_contains($letters, 'D'), 'can_print' => (int)str_contains($letters, 'P'),
                'can_approve' => (int)str_contains($letters, 'A'),
            ]);
        }
        foreach ($def['special'] as $k => $v) {
            DB::insert('role_special_permissions', ['role_id' => $rid, 'perm_key' => $k, 'perm_value' => $v]);
        }
    }

    // ---------------------------------------------------------------- sequences
    foreach ([
        ['estimate', 'EST-', 1, 5], ['sales_order', 'SO-', 1, 5], ['invoice', 'INV-', 1, 5], ['sales_receipt', 'SR-', 1, 5],
        ['statement_charge', 'SC-', 1, 5], ['finance_charge', 'FC-', 1, 5], ['payment', 'PMT-', 1, 5], ['credit_memo', 'CM-', 1, 5],
        ['purchase_order', 'PO-', 1, 5], ['bill', 'BILL-', 1, 5], ['item_receipt', 'IR-', 1, 5], ['check', '', 1001, 4],
        ['deposit', 'DEP-', 1, 5], ['transfer', 'TRF-', 1, 5], ['journal', 'JE-', 1, 5], ['adjustment', 'ADJ-', 1, 5],
        ['inv_transfer', 'IT-', 1, 5], ['build', 'BLD-', 1, 5], ['asset', 'FA-', 1, 5], ['pos', 'POS-', 1, 6],
        ['processing', 'PRC-', 1, 5], ['cash_voucher', 'CAV-', 1, 5],
        ['maintenance', 'MNT-', 1, 5], ['debit_memo', 'DM-', 1, 5], ['vendor_advance', 'ADV-', 1, 5], ['advance_apply', 'AAP-', 1, 5],
    ] as [$k, $pfx, $next, $pad]) {
        DB::insert('sequences', ['seq_key' => $k, 'prefix' => $pfx, 'next_no' => $next, 'pad' => $pad]);
    }
}
