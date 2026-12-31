<?php
// views/animal_purchase.php
//
// Animal Purchases: register the animals bought from a supplier and record the purchase in Accounting in one step
// (a bill to pay later, a check or a cash voucher; each animal's cost goes to Livestock and becomes its book value).
error_reporting(0);
ini_set('display_errors', 0);
$page = "transactions";
include '../config/Connection.php';
include '../security/checkAccess.php';
checkAccess('purchases');
include '../common/navbar.php';
include '../functions/getUsersLocation.php';
require_once __DIR__ . '/../config/FarmBooks.php';

$is_super_admin = ((int)($_SESSION['user']['USER_TYPE'] ?? 0) === 4);
$locations = [];
$types = [];
$suppliers = [];
$cash_accounts = [];
$recent = [];
$earlier = 0;
try {
    if ($USER_LOCATION_ != 1000) {
        $st = $conn->prepare("SELECT LOCATION_ID, LOCATION_NAME FROM locations WHERE LOCATION_ID = ?");
        $st->execute([(int)$USER_LOCATION_]);
        $locations = $st->fetchAll(PDO::FETCH_ASSOC);
    } else {
        $locations = $conn->query("SELECT LOCATION_ID, LOCATION_NAME FROM locations ORDER BY LOCATION_NAME")->fetchAll(PDO::FETCH_ASSOC);
    }
    $types = $conn->query("SELECT ANIMAL_TYPE_ID, ANIMAL_TYPE_NAME FROM animal_type ORDER BY ANIMAL_TYPE_NAME")->fetchAll(PDO::FETCH_ASSOC);
    $suppliers = $conn->query("SELECT name FROM vendors WHERE is_active = 1 ORDER BY name")->fetchAll(PDO::FETCH_COLUMN);
    $cash_accounts = farm_cash_accounts($conn);

    $sql = "SELECT t.id, t.txn_no, t.txn_type, t.txn_date, t.ref_no, t.total, t.status, v.name AS supplier,
                   COUNT(a.ANIMAL_ID) AS heads, GROUP_CONCAT(a.TAG_NO ORDER BY a.TAG_NO SEPARATOR ', ') AS tags,
                   MIN(l.LOCATION_NAME) AS location_name
              FROM transactions t
              JOIN animal_records a ON a.PURCHASE_TXN_ID = t.id
              LEFT JOIN vendors v ON v.id = t.vendor_id
              LEFT JOIN locations l ON l.LOCATION_ID = a.LOCATION_ID
             WHERE t.farm_ref LIKE 'purchase:%' AND t.is_voided = 0"
         . ($USER_LOCATION_ != 1000 ? ' AND a.LOCATION_ID = ' . (int)$USER_LOCATION_ : '')
         . " GROUP BY t.id, t.txn_no, t.txn_type, t.txn_date, t.ref_no, t.total, t.status, v.name
             ORDER BY t.txn_date DESC, t.id DESC LIMIT 25";
    $recent = $conn->query($sql)->fetchAll(PDO::FETCH_ASSOC);

    if (farm_has_table($conn, 'legacy_items')) {
        $earlier = (int)$conn->query("SELECT COUNT(*) FROM legacy_items i WHERE i.ITEM_TYPE_ID = 13 AND i.STATUS = 1
                                        AND NOT EXISTS (SELECT 1 FROM animal_records ar WHERE ar.ANIMAL_ITEM_ID = i.ITEM_ID)")->fetchColumn();
    }
} catch (Exception $e) {
    error_log('[FarmSystem] animal_purchase: ' . $e->getMessage());
}
$how = ['bill' => 'Bill', 'check' => 'Check', 'cash_voucher' => 'Cash voucher'];
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Animal Purchases | FarmPro</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:ital,opsz,wght@0,9..40,300;0,9..40,400;0,9..40,500;0,9..40,600;0,9..40,700;1,9..40,400&family=DM+Mono:wght@400;500;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css" />
    <style>
        :root {
            --bg-base: #080f1a; --bg-surface: #0d1829; --bg-elevated: #111f35; --bg-hover: #162540;
            --border: rgba(255,255,255,0.07); --border-strong: rgba(255,255,255,0.14);
            --emerald: #10b981; --emerald-dim: rgba(16,185,129,0.12); --emerald-glow: rgba(16,185,129,0.25);
            --amber: #f59e0b; --amber-dim: rgba(245,158,11,0.12);
            --red: #ef4444; --red-dim: rgba(239,68,68,0.12);
            --blue: #3b82f6;
            --text-primary: #f1f5f9; --text-secondary: #94a3b8; --text-muted: #64748b;
            --radius-md: 10px; --radius-lg: 14px;
            --font: 'DM Sans', system-ui, sans-serif; --font-mono: 'DM Mono', monospace;
            --transition: 0.2s cubic-bezier(0.4, 0, 0.2, 1);
        }
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
        body { font-family: var(--font); background: var(--bg-base); color: var(--text-primary); min-height: 100vh; padding-bottom: 60px; }
        .container { max-width: 1480px; margin: 0 auto; padding: 2rem 1.5rem; }

        .top-bar { display: flex; align-items: center; justify-content: space-between; margin-bottom: 1.75rem; gap: 1rem; flex-wrap: wrap; }
        .back-link { display: inline-flex; align-items: center; gap: 8px; text-decoration: none; color: var(--text-secondary); font-size: 0.875rem; font-weight: 500;
            padding: 8px 14px; background: var(--bg-elevated); border: 1px solid var(--border); border-radius: var(--radius-md); transition: all var(--transition); }
        .back-link:hover { color: var(--text-primary); background: var(--bg-hover); border-color: var(--border-strong); }
        .top-links { display: flex; gap: 0.5rem; flex-wrap: wrap; }

        .page-header { margin-bottom: 1.75rem; }
        .page-header h1 { font-size: clamp(1.6rem, 3.5vw, 2.2rem); font-weight: 700; letter-spacing: -0.02em; color: #fff; margin-bottom: 0.4rem; }
        .page-header p { color: var(--text-secondary); font-size: 0.95rem; max-width: 760px; line-height: 1.55; }

        .notice { display: flex; gap: 12px; align-items: flex-start; background: var(--amber-dim); border: 1px solid rgba(245,158,11,0.3); color: #fde68a;
            border-radius: var(--radius-md); padding: 0.9rem 1.1rem; margin-bottom: 1.5rem; font-size: 0.9rem; line-height: 1.5; }
        .notice a { color: #fff; font-weight: 700; }

        .main-grid { display: grid; grid-template-columns: 380px 1fr; gap: 1.5rem; align-items: start; }
        .card { background: var(--bg-surface); border: 1px solid var(--border); border-radius: var(--radius-lg); }
        .card-body { padding: 1.5rem; }
        .card-title { font-size: 1.05rem; font-weight: 700; color: #fff; display: flex; align-items: center; gap: 10px; margin-bottom: 1.25rem; }
        .card-title i { color: var(--emerald); }
        .section-label { color: var(--text-secondary); font-size: 0.8rem; font-weight: 700; margin: 1.25rem 0 0.75rem; padding-top: 1rem; border-top: 1px solid var(--border); }

        .form-group { display: flex; flex-direction: column; gap: 6px; margin-bottom: 0.9rem; }
        .form-group label { color: var(--text-secondary); font-size: 0.8rem; font-weight: 600; }
        .form-control, .form-select { width: 100%; padding: 10px 12px; background: var(--bg-elevated); border: 1px solid var(--border); border-radius: var(--radius-md);
            color: var(--text-primary); font-size: 0.92rem; font-family: var(--font); outline: none; transition: var(--transition); }
        .form-select { appearance: none; cursor: pointer; background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='12' height='12' viewBox='0 0 24 24' fill='none' stroke='%2394a3b8' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'%3E%3Cpath d='M6 9l6 6 6-6'/%3E%3C/svg%3E");
            background-repeat: no-repeat; background-position: right 12px center; padding-right: 32px; }
        .form-control:focus, .form-select:focus { border-color: var(--emerald); box-shadow: 0 0 0 3px var(--emerald-glow); }
        .form-select:disabled { opacity: 0.5; cursor: not-allowed; }
        .row-2 { display: grid; grid-template-columns: 1fr 1fr; gap: 0.75rem; }
        .hint { color: var(--text-muted); font-size: 0.78rem; line-height: 1.45; }

        .btn { display: inline-flex; align-items: center; justify-content: center; gap: 8px; padding: 9px 14px; border-radius: var(--radius-md); font-family: var(--font);
            font-size: 0.85rem; font-weight: 700; cursor: pointer; border: 1px solid var(--border); background: var(--bg-elevated); color: var(--text-primary);
            text-decoration: none; transition: var(--transition); white-space: nowrap; }
        .btn:hover { background: var(--bg-hover); border-color: var(--border-strong); }
        .btn-primary { background: var(--emerald); border-color: var(--emerald); color: #04130d; }
        .btn-primary:hover { background: #0ea371; border-color: #0ea371; }
        .btn-primary:disabled { opacity: 0.5; cursor: not-allowed; }
        .btn-danger:hover { background: var(--red-dim); border-color: var(--red); color: var(--red); }
        .btn-block { width: 100%; padding: 12px; font-size: 0.95rem; }

        .table-head { display: flex; justify-content: space-between; align-items: center; gap: 0.75rem; flex-wrap: wrap; padding: 1.1rem 1.5rem; border-bottom: 1px solid var(--border); }
        .table-tools { display: flex; gap: 0.5rem; flex-wrap: wrap; }
        .table-wrap { overflow-x: auto; }
        table.grid { width: 100%; border-collapse: collapse; min-width: 720px; }
        table.grid th { background: var(--bg-base); color: var(--text-muted); font-size: 0.72rem; text-transform: uppercase; letter-spacing: 0.04em; font-weight: 700;
            padding: 12px 14px; text-align: left; border-bottom: 1px solid var(--border); }
        table.grid td { padding: 10px 14px; border-bottom: 1px solid rgba(255,255,255,0.04); vertical-align: middle; }
        table.grid input, table.grid select { width: 100%; background: var(--bg-base); border: 1px solid var(--border); color: #fff; padding: 9px 10px; border-radius: 8px;
            font-size: 0.9rem; font-family: var(--font); outline: none; }
        table.grid input:focus, table.grid select:focus { border-color: var(--emerald); }
        table.grid input.num { font-family: var(--font-mono); text-align: right; }
        .row-no { color: var(--text-muted); font-family: var(--font-mono); font-size: 0.85rem; width: 40px; }
        .btn-x { background: transparent; border: none; color: var(--text-muted); cursor: pointer; width: 32px; height: 32px; border-radius: 6px; font-size: 1rem; }
        .btn-x:hover { color: var(--red); background: var(--red-dim); }
        .totals { display: flex; justify-content: flex-end; gap: 2rem; padding: 1rem 1.5rem; border-top: 1px solid var(--border); flex-wrap: wrap; }
        .totals div { color: var(--text-secondary); font-size: 0.9rem; }
        .totals strong { color: #fff; font-family: var(--font-mono); font-size: 1.05rem; margin-left: 6px; }

        .history td { font-size: 0.88rem; }
        .mono { font-family: var(--font-mono); }
        .right { text-align: right; }
        .muted { color: var(--text-muted); }
        .status-open { color: var(--amber); font-weight: 600; }
        .status-paid { color: var(--emerald); font-weight: 600; }
        .empty { text-align: center; color: var(--text-muted); padding: 2.5rem 1rem; }
        .tags { color: var(--text-secondary); max-width: 280px; }

        #toast { position: fixed; top: 20px; right: 20px; z-index: 9999; display: flex; flex-direction: column; gap: 10px; }
        .toast { background: var(--bg-surface); border: 1px solid var(--border); color: #fff; padding: 0.9rem 1.2rem; border-radius: var(--radius-md);
            box-shadow: 0 10px 25px rgba(0,0,0,0.5); font-size: 0.9rem; font-weight: 600; max-width: 420px; line-height: 1.45; }
        .toast.ok { border-left: 4px solid var(--emerald); }
        .toast.err { border-left: 4px solid var(--red); }

        @media (max-width: 1100px) { .main-grid { grid-template-columns: 1fr; } }
        @media (max-width: 640px) {
            .container { padding: 1rem; }
            .row-2 { grid-template-columns: 1fr; }
            table.grid { min-width: 0; }
            table.grid thead { display: none; }
            table.grid, table.grid tbody, table.grid tr, table.grid td { display: block; width: 100%; }
            table.grid tr { border: 1px solid var(--border); border-radius: var(--radius-md); margin: 0.75rem 0; padding: 0.5rem 0.75rem; }
            table.grid td { border: none; padding: 6px 0; }
            table.grid td[data-label]::before { content: attr(data-label); display: block; color: var(--text-muted); font-size: 0.72rem; font-weight: 700; margin-bottom: 4px; }
            .table-wrap { padding: 0 1rem; }
            .totals { justify-content: space-between; }
        }
    </style>
</head>
<body>
<div id="toast"></div>
<div class="container">
    <div class="top-bar">
        <a href="transactions.php" class="back-link"><i class="fa-solid fa-arrow-left"></i> Back to Transactions</a>
        <div class="top-links">
            <?php if (hasAccess('suppliers') == 1 || (int)($_SESSION['user']['USER_TYPE'] ?? 0) >= 3): ?>
                <a href="suppliers.php" class="btn"><i class="fa-solid fa-truck-ramp-box"></i> Suppliers</a>
            <?php endif; ?>
            <?php if (farm_books_allowed()): ?>
                <a href="<?= htmlspecialchars(farm_books_url('vend.pay_bills')) ?>" class="btn"><i class="fa-solid fa-money-check-dollar"></i> Pay Bills in Accounting</a>
            <?php endif; ?>
        </div>
    </div>

    <header class="page-header">
        <h1>Animal Purchases</h1>
        <p>Register the animals you bought and record the purchase in Accounting in one step: a bill to pay the supplier later, or a check or cash payment now. Each animal's cost becomes its acquisition cost and its value in Livestock.</p>
    </header>

    <?php if ($earlier > 0): ?>
        <div class="notice"><i class="fa-solid fa-circle-info" style="margin-top:3px;"></i>
            <div><?= $earlier ?> animal(s) bought before Accounting was set up are not registered yet. <a href="animal_record.php?register_earlier=1">Register them on Animal Records</a>; their cost is brought onto the books when they are registered.</div>
        </div>
    <?php endif; ?>

    <div class="main-grid">
        <div class="card"><div class="card-body">
            <div class="card-title"><i class="fa-solid fa-file-invoice"></i> Purchase details</div>

            <div class="form-group">
                <label for="supplier">Supplier</label>
                <input type="text" id="supplier" class="form-control" list="supplier_list" placeholder="Type or choose a supplier" autocomplete="off">
                <datalist id="supplier_list">
                    <?php foreach ($suppliers as $s): ?><option value="<?= htmlspecialchars($s) ?>"></option><?php endforeach; ?>
                </datalist>
                <span class="hint">A new name is added to the supplier list (the vendors in Accounting).</span>
            </div>
            <div class="row-2">
                <div class="form-group">
                    <label for="purchase_date">Date of purchase</label>
                    <input type="date" id="purchase_date" class="form-control" value="<?= date('Y-m-d') ?>">
                </div>
                <div class="form-group">
                    <label for="reference_no">Supplier invoice / DR no.</label>
                    <input type="text" id="reference_no" class="form-control" maxlength="60" placeholder="Optional">
                </div>
            </div>
            <div class="form-group">
                <label for="payment_mode">Payment</label>
                <select id="payment_mode" class="form-select" onchange="togglePay()">
                    <option value="bill">On account: bill to pay later</option>
                    <option value="check">Paid now by check</option>
                    <option value="cash">Paid now in cash (cash voucher)</option>
                </select>
            </div>
            <div class="form-group" id="pay_wrap" style="display:none;">
                <label for="pay_account_id">Paid from</label>
                <select id="pay_account_id" class="form-select">
                    <option value="">Choose the account</option>
                    <?php foreach ($cash_accounts as $ca): ?>
                        <option value="<?= (int)$ca['id'] ?>"><?= htmlspecialchars($ca['code'] . ' ' . $ca['name']) ?></option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div class="form-group">
                <label for="memo">Memo</label>
                <input type="text" id="memo" class="form-control" maxlength="200" placeholder="Optional">
            </div>

            <div class="section-label">Where the animals go</div>
            <div class="form-group">
                <label for="location_id">Location</label>
                <select id="location_id" class="form-select" onchange="loadBuildings(this.value)">
                    <?php if ($USER_LOCATION_ == 1000): ?><option value="">Choose the location</option><?php endif; ?>
                    <?php foreach ($locations as $l): ?>
                        <option value="<?= (int)$l['LOCATION_ID'] ?>"><?= htmlspecialchars($l['LOCATION_NAME']) ?></option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div class="row-2">
                <div class="form-group">
                    <label for="building_id">Building</label>
                    <select id="building_id" class="form-select" onchange="loadPens(this.value)" disabled><option value="">Optional</option></select>
                </div>
                <div class="form-group">
                    <label for="pen_id">Pen</label>
                    <select id="pen_id" class="form-select" disabled><option value="">Optional</option></select>
                </div>
            </div>
            <div class="row-2">
                <div class="form-group">
                    <label for="animal_type_id">Animal type</label>
                    <select id="animal_type_id" class="form-select" onchange="loadBreeds(this.value)">
                        <option value="">Choose the type</option>
                        <?php foreach ($types as $t): ?>
                            <option value="<?= (int)$t['ANIMAL_TYPE_ID'] ?>"><?= htmlspecialchars($t['ANIMAL_TYPE_NAME']) ?></option>
                        <?php endforeach; ?>
                    </select>
                </div>
                <div class="form-group">
                    <label for="breed_id">Breed</label>
                    <select id="breed_id" class="form-select" disabled><option value="">Optional</option></select>
                </div>
            </div>

            <button type="button" id="btn_save" class="btn btn-primary btn-block" onclick="savePurchase()"><i class="fa-solid fa-check"></i> Record purchase</button>
            <p class="hint" style="margin-top:0.75rem;">The bill, check or cash voucher appears in Accounting with the supplier; a bill is paid there with Pay Bills.</p>
        </div></div>

        <div style="display:flex; flex-direction:column; gap:1.5rem; min-width:0;">
            <div class="card">
                <div class="table-head">
                    <div class="card-title" style="margin:0;"><i class="fa-solid fa-list"></i> Animals bought</div>
                    <div class="table-tools">
                        <button type="button" class="btn" onclick="addRows(1)"><i class="fa-solid fa-plus"></i> Add row</button>
                        <button type="button" class="btn" onclick="addRows(5)">Add 5 rows</button>
                        <button type="button" class="btn" onclick="copyFirst('cost')" title="Copy the first row's cost to every row">Same cost for all</button>
                        <button type="button" class="btn" onclick="copyFirst('sex')" title="Copy the first row's sex to every row">Same sex for all</button>
                    </div>
                </div>
                <div class="table-wrap">
                    <table class="grid">
                        <thead><tr><th>#</th><th>Tag no.</th><th>Sex</th><th>Birth date</th><th class="right">Weight (kg)</th><th class="right">Cost (₱)</th><th></th></tr></thead>
                        <tbody id="rows"></tbody>
                    </table>
                </div>
                <div class="totals">
                    <div>Head <strong id="t_heads">0</strong></div>
                    <div>Total cost <strong id="t_cost">₱0.00</strong></div>
                </div>
            </div>

            <div class="card">
                <div class="table-head"><div class="card-title" style="margin:0;"><i class="fa-solid fa-clock-rotate-left"></i> Recent animal purchases</div></div>
                <div class="table-wrap">
                    <table class="grid history">
                        <thead><tr><th>Date</th><th>Supplier</th><th>Recorded as</th><th>Head</th><th>Tags</th><th class="right">Total</th><th>Status</th><?php if ($is_super_admin): ?><th></th><?php endif; ?></tr></thead>
                        <tbody>
                        <?php if (!$recent): ?>
                            <tr><td colspan="<?= $is_super_admin ? 8 : 7 ?>" class="empty">No animal purchases recorded yet.</td></tr>
                        <?php else: foreach ($recent as $p):
                            $paid = in_array($p['txn_type'], ['check', 'cash_voucher'], true) || $p['status'] === 'paid'; ?>
                            <tr>
                                <td data-label="Date" class="mono"><?= htmlspecialchars(date('M d, Y', strtotime($p['txn_date']))) ?></td>
                                <td data-label="Supplier"><?= htmlspecialchars($p['supplier'] ?? '') ?></td>
                                <td data-label="Recorded as" class="mono"><?= htmlspecialchars(($how[$p['txn_type']] ?? $p['txn_type']) . ' ' . $p['txn_no']) ?><?= $p['ref_no'] ? '<div class="muted">Ref ' . htmlspecialchars($p['ref_no']) . '</div>' : '' ?></td>
                                <td data-label="Head" class="mono"><?= (int)$p['heads'] ?></td>
                                <td data-label="Tags" class="tags"><?= htmlspecialchars($p['tags']) ?></td>
                                <td data-label="Total" class="mono right">₱<?= number_format((float)$p['total'], 2) ?></td>
                                <td data-label="Status" class="<?= $paid ? 'status-paid' : 'status-open' ?>"><?= $paid ? 'Paid' : ($p['status'] === 'partial' ? 'Partly paid' : 'To pay') ?></td>
                                <?php if ($is_super_admin): ?>
                                    <td data-label=""><button type="button" class="btn btn-danger" onclick="reversePurchase(<?= (int)$p['id'] ?>, '<?= htmlspecialchars($p['txn_no'], ENT_QUOTES) ?>')" title="Remove the animals and void the entry in Accounting"><i class="fa-solid fa-rotate-left"></i> Reverse</button></td>
                                <?php endif; ?>
                            </tr>
                        <?php endforeach; endif; ?>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
    const esc = s => String(s ?? '').replace(/[&<>"']/g, c => ({'&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'}[c]));
    function toast(msg, ok) {
        const t = document.createElement('div');
        t.className = 'toast ' + (ok ? 'ok' : 'err');
        t.textContent = msg;
        document.getElementById('toast').appendChild(t);
        setTimeout(() => t.remove(), ok ? 4000 : 7000);
    }
    function togglePay() {
        document.getElementById('pay_wrap').style.display = document.getElementById('payment_mode').value === 'bill' ? 'none' : '';
    }

    // ── placement lookups ──
    function fillSelect(sel, list, idKey, nameKey, first) {
        sel.innerHTML = '<option value="">' + first + '</option>' + list.map(r => '<option value="' + esc(r[idKey]) + '">' + esc(r[nameKey]) + '</option>').join('');
        sel.disabled = list.length === 0;
    }
    function loadBuildings(loc) {
        const b = document.getElementById('building_id'), p = document.getElementById('pen_id');
        fillSelect(p, [], 'PEN_ID', 'PEN_NAME', 'Optional');
        if (!loc) { fillSelect(b, [], 'BUILDING_ID', 'BUILDING_NAME', 'Optional'); return; }
        fetch('../process/getBuildingsByLocation.php?location_id=' + encodeURIComponent(loc)).then(r => r.json())
            .then(d => fillSelect(b, d.buildings || [], 'BUILDING_ID', 'BUILDING_NAME', 'Optional')).catch(() => {});
    }
    function loadPens(bld) {
        const p = document.getElementById('pen_id');
        if (!bld) { fillSelect(p, [], 'PEN_ID', 'PEN_NAME', 'Optional'); return; }
        fetch('../process/getPensByBuilding.php?building_id=' + encodeURIComponent(bld)).then(r => r.json())
            .then(d => fillSelect(p, d.pens || [], 'PEN_ID', 'PEN_NAME', 'Optional')).catch(() => {});
    }
    function loadBreeds(type) {
        const s = document.getElementById('breed_id');
        if (!type) { fillSelect(s, [], 'BREED_ID', 'BREED_NAME', 'Optional'); return; }
        fetch('../process/getBreedsByAnimalType.php?animal_type_id=' + encodeURIComponent(type)).then(r => r.json())
            .then(d => fillSelect(s, d.breeds || [], 'BREED_ID', 'BREED_NAME', 'Optional')).catch(() => {});
    }

    // ── animal rows ──
    const tbody = document.getElementById('rows');
    function addRows(n) {
        for (let i = 0; i < n; i++) {
            const tr = document.createElement('tr');
            tr.innerHTML =
                '<td class="row-no" data-label="#"></td>' +
                '<td data-label="Tag no."><input type="text" class="f-tag" maxlength="50" placeholder="Tag no."></td>' +
                '<td data-label="Sex"><select class="f-sex"><option value="">Sex</option><option value="F">Female</option><option value="M">Male</option></select></td>' +
                '<td data-label="Birth date"><input type="date" class="f-birth"></td>' +
                '<td data-label="Weight (kg)"><input type="number" class="f-weight num" min="0" step="0.01" placeholder="0.00"></td>' +
                '<td data-label="Cost (₱)"><input type="number" class="f-cost num" min="0" step="0.01" placeholder="0.00"></td>' +
                '<td data-label=""><button type="button" class="btn-x" title="Remove row"><i class="fa-solid fa-xmark"></i></button></td>';
            tr.querySelector('.btn-x').onclick = () => { tr.remove(); renumber(); };
            tr.querySelector('.f-cost').oninput = totals;
            tr.querySelector('.f-tag').oninput = totals;
            tbody.appendChild(tr);
        }
        renumber();
    }
    function renumber() {
        [...tbody.rows].forEach((tr, i) => tr.querySelector('.row-no').textContent = i + 1);
        totals();
    }
    function totals() {
        let heads = 0, cost = 0;
        [...tbody.rows].forEach(tr => {
            if (tr.querySelector('.f-tag').value.trim() !== '') { heads++; cost += parseFloat(tr.querySelector('.f-cost').value) || 0; }
        });
        document.getElementById('t_heads').textContent = heads;
        document.getElementById('t_cost').textContent = '₱' + cost.toLocaleString(undefined, {minimumFractionDigits: 2, maximumFractionDigits: 2});
    }
    function copyFirst(what) {
        const rows = [...tbody.rows];
        if (!rows.length) return;
        const cls = what === 'cost' ? '.f-cost' : '.f-sex';
        const v = rows[0].querySelector(cls).value;
        rows.forEach(tr => tr.querySelector(cls).value = v);
        totals();
    }

    // ── save ──
    function savePurchase() {
        const animals = [...tbody.rows].map(tr => ({
            tag_no: tr.querySelector('.f-tag').value.trim(), sex: tr.querySelector('.f-sex').value, birth_date: tr.querySelector('.f-birth').value,
            weight: tr.querySelector('.f-weight').value, cost: tr.querySelector('.f-cost').value,
        })).filter(a => a.tag_no !== '' || a.cost !== '' || a.sex !== '');
        const data = {
            supplier: document.getElementById('supplier').value.trim(), purchase_date: document.getElementById('purchase_date').value,
            reference_no: document.getElementById('reference_no').value.trim(), payment_mode: document.getElementById('payment_mode').value,
            pay_account_id: document.getElementById('pay_account_id').value, memo: document.getElementById('memo').value.trim(),
            location_id: document.getElementById('location_id').value, building_id: document.getElementById('building_id').value,
            pen_id: document.getElementById('pen_id').value, animal_type_id: document.getElementById('animal_type_id').value,
            breed_id: document.getElementById('breed_id').value, animals: animals,
        };
        if (!data.supplier) return toast('Enter the supplier.', false);
        if (!data.location_id) return toast('Choose the location the animals go to.', false);
        if (!data.animal_type_id) return toast('Choose the animal type.', false);
        if (!animals.length) return toast('Add the animals bought.', false);
        if (data.payment_mode !== 'bill' && !data.pay_account_id) return toast('Choose the account the animals are paid from.', false);
        const btn = document.getElementById('btn_save');
        btn.disabled = true;
        btn.innerHTML = '<i class="fa-solid fa-spinner fa-spin"></i> Saving';
        fetch('../process/saveAnimalPurchase.php', { method: 'POST', headers: {'Content-Type': 'application/json'}, body: JSON.stringify(data) })
            .then(r => r.json())
            .then(res => {
                if (res.success) { toast(res.message, true); setTimeout(() => location.reload(), 1500); }
                else { toast(res.message || 'The purchase could not be saved.', false); btn.disabled = false; btn.innerHTML = '<i class="fa-solid fa-check"></i> Record purchase'; }
            })
            .catch(() => { toast('Connection error. Nothing was saved.', false); btn.disabled = false; btn.innerHTML = '<i class="fa-solid fa-check"></i> Record purchase'; });
    }

    function reversePurchase(id, no) {
        if (!confirm('Reverse purchase ' + no + '? Its animals are removed from the farm and the entry is voided in Accounting. This only works while the animals have no other records.')) return;
        const fd = new FormData();
        fd.append('txn_id', id);
        fetch('../process/reverseAnimalPurchase.php', { method: 'POST', body: fd }).then(r => r.json())
            .then(res => { toast(res.message, !!res.success); if (res.success) setTimeout(() => location.reload(), 1500); })
            .catch(() => toast('Connection error.', false));
    }

    addRows(3);
    <?php if ($USER_LOCATION_ != 1000 && $locations): ?>loadBuildings(document.getElementById('location_id').value);<?php endif; ?>
</script>
</body>
</html>
