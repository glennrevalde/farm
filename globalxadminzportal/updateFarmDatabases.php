<?php
// globalxadminzportal/updateFarmDatabases.php
//
// Platform owner page: brings the central database and the farm databases up to date with these program files
// (the same work as "php tools/migrate.php", see config/FarmMigrator.php). Nothing is deleted: the farms' old
// stock and purchase tables are kept as legacy_* and the farm's stock, suppliers, buyers and animals are carried
// over into its accounting books once.
session_start();
require_once __DIR__ . '/../config/SadminConnection.php';
require_once __DIR__ . '/../config/FarmConnection.php';
require_once __DIR__ . '/../config/FarmMigrator.php';
portal_refresh_session($conn);
if (!isset($_SESSION['user_id'])) { header('Location: login.php'); exit; }
if ((int)($_SESSION['is_global'] ?? 0) !== 1) { header('Location: my_farms.php'); exit; }

date_default_timezone_set('Asia/Manila');
$full_name = $_SESSION['full_name'] ?? 'Admin';
if (empty($_SESSION['migrate_token'])) {
    $_SESSION['migrate_token'] = bin2hex(random_bytes(16));
}

$log = [];
$ran = null;
$error = '';
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    if (!hash_equals((string)$_SESSION['migrate_token'], (string)($_POST['token'] ?? ''))) {
        $error = 'The page expired. Open it again and repeat the update.';
    } else {
        $dry = !empty($_POST['dry_run']);
        $only = trim((string)($_POST['db_name'] ?? ''));
        @set_time_limit(0);
        ignore_user_abort(true);
        // FarmMigrator lets one update run at a time on this server (portal or command line)
        try {
            $mig = new FarmMigrator($dry, function (string $s) use (&$log): void { $log[] = $s; });
            try {
                $mig->central();
                $mig->farms($only !== '' ? $only : null);
            } finally {
                $mig->cleanup();
            }
            $ran = ['dry' => $dry, 'changes' => $mig->changes, 'errors' => $mig->errors, 'only' => $only];
        } catch (Throwable $e) {
            error_log('[FarmSystem] updateFarmDatabases: ' . $e->getMessage());
            $error = 'The update stopped: ' . $e->getMessage();
        }
    }
}

// the farm databases and the version each one is at
$hasVersion = (bool)$conn->query("SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE()
                                    AND TABLE_NAME = 'database_connections' AND COLUMN_NAME = 'schema_version'")->fetchColumn();
$farms = $conn->query("SELECT dc.db_name, " . ($hasVersion ? 'dc.schema_version, dc.schema_updated_at' : '0 AS schema_version, NULL AS schema_updated_at') . ",
                              f.farm_id, f.farm_name, f.farm_status
                         FROM database_connections dc
                         LEFT JOIN farms f ON f.db_key = dc.db_key
                        ORDER BY f.farm_name, dc.db_name")->fetchAll(PDO::FETCH_ASSOC);
$behind = count(array_filter($farms, fn($f) => (int)$f['schema_version'] < FarmMigrator::VERSION && (int)($f['farm_status'] ?? 0) !== -1));
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Update Farm Databases | FarmPro</title>
    <link rel="icon" type="image/x-icon" href="../common/tab-icon1.ico">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Bebas+Neue&family=DM+Sans:ital,wght@0,300;0,400;0,500;0,600;0,700;1,300&family=DM+Mono:wght@400;500&display=swap" rel="stylesheet">
    <style>
        :root {
            --bg: #07090f; --surface: #0d1117; --card: #111720; --card2: #141c27; --border: #1c2535; --border2: #243045;
            --text: #c8d8ec; --muted: #6b7f99; --accent: #3dd68c; --accent2: #07955a; --gold: #f4c542; --red: #f05252; --nav-h: 64px;
        }
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
        body { font-family: 'DM Sans', sans-serif; background: var(--bg); color: var(--text); min-height: 100vh; }
        .navbar { position: fixed; top: 0; left: 0; right: 0; z-index: 100; height: var(--nav-h); display: flex; align-items: center; justify-content: space-between;
            padding: 0 2rem; background: rgba(7,9,15,.85); backdrop-filter: blur(16px) saturate(1.4); border-bottom: 1px solid var(--border); }
        .nav-brand { display: flex; align-items: center; gap: 10px; text-decoration: none; }
        .nav-logo { font-family: 'Bebas Neue', sans-serif; font-size: 1.55rem; letter-spacing: .06em; color: var(--accent); line-height: 1; }
        .nav-logo span { color: var(--gold); }
        .nav-divider { width: 1px; height: 22px; background: var(--border2); margin: 0 .5rem; }
        .nav-page-label { font-size: .72rem; font-weight: 600; letter-spacing: .16em; text-transform: uppercase; color: var(--muted); }
        .nav-links { display: flex; align-items: center; gap: 4px; }
        .nav-link, .nav-logout { display: flex; align-items: center; gap: 7px; padding: .45rem .9rem; border-radius: 8px; font-size: .82rem; font-weight: 500; color: var(--muted); text-decoration: none; transition: color .18s, background .18s; }
        .nav-link svg, .nav-logout svg { width: 15px; height: 15px; flex-shrink: 0; }
        .nav-link:hover { color: var(--text); background: rgba(255,255,255,.04); }
        .nav-sep { width: 1px; height: 20px; background: var(--border2); margin: 0 4px; }
        .nav-logout { font-weight: 600; color: #f87171; }
        .nav-logout:hover { color: #fca5a5; background: rgba(248,113,113,.08); }
        .nav-user { display: flex; align-items: center; gap: 9px; padding: .35rem .75rem .35rem .45rem; border-radius: 100px; background: rgba(255,255,255,.03); border: 1px solid var(--border2); margin-left: .5rem; }
        .nav-avatar { width: 28px; height: 28px; border-radius: 50%; background: linear-gradient(135deg, var(--accent), var(--accent2)); display: flex; align-items: center; justify-content: center; font-size: .75rem; font-weight: 700; color: #051a0e; flex-shrink: 0; }
        .nav-username { font-size: .8rem; font-weight: 600; color: var(--text); max-width: 120px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
        .back { display: inline-flex; align-items: center; gap: 6px; color: var(--muted); text-decoration: none; font-size: .85rem; margin-bottom: 1rem; }
        .back:hover { color: var(--text); }
        .back svg { width: 14px; height: 14px; }
        .page-wrap { padding: calc(var(--nav-h) + 2.25rem) 2rem 3rem; max-width: 1180px; margin: 0 auto; }
        h1 { font-family: 'Bebas Neue', sans-serif; font-size: 2.4rem; letter-spacing: .04em; color: #fff; line-height: 1; margin-bottom: .6rem; }
        .lead { color: var(--muted); max-width: 820px; line-height: 1.6; margin-bottom: 1.75rem; font-size: .95rem; }
        .card { background: var(--card); border: 1px solid var(--border2); border-radius: 14px; margin-bottom: 1.5rem; overflow: hidden; }
        .card-head { padding: 1rem 1.25rem; border-bottom: 1px solid var(--border); display: flex; justify-content: space-between; align-items: center; gap: 1rem; flex-wrap: wrap; }
        .card-head h2 { font-size: 1rem; font-weight: 700; color: #fff; }
        .card-body { padding: 1.25rem; }
        table { width: 100%; border-collapse: collapse; }
        th { text-align: left; font-size: .72rem; text-transform: uppercase; letter-spacing: .06em; color: var(--muted); padding: .75rem 1.25rem; border-bottom: 1px solid var(--border); font-weight: 600; }
        td { padding: .8rem 1.25rem; border-bottom: 1px solid var(--border); font-size: .9rem; }
        td.mono { font-family: 'DM Mono', monospace; font-size: .85rem; }
        .ok { color: var(--accent); font-weight: 600; }
        .due { color: var(--gold); font-weight: 600; }
        form.run { display: flex; flex-wrap: wrap; gap: 1rem; align-items: flex-end; }
        .field { display: flex; flex-direction: column; gap: 6px; }
        .field label { font-size: .78rem; color: var(--muted); font-weight: 600; }
        select { background: var(--card2); border: 1px solid var(--border2); color: var(--text); padding: .6rem .8rem; border-radius: 8px; font-family: inherit; min-width: 280px; }
        .check { display: flex; gap: 8px; align-items: center; font-size: .9rem; padding-bottom: .55rem; }
        .btn { background: var(--accent); color: #04130d; border: none; padding: .7rem 1.2rem; border-radius: 8px; font-weight: 700; cursor: pointer; font-family: inherit; font-size: .9rem; }
        .btn:hover { background: #34c47f; }
        .note { color: var(--muted); font-size: .85rem; line-height: 1.55; margin-top: 1rem; }
        .alert { border-radius: 10px; padding: .9rem 1.1rem; margin-bottom: 1.25rem; font-size: .9rem; line-height: 1.5; }
        .alert-err { background: rgba(240,82,82,.1); border: 1px solid rgba(240,82,82,.35); color: #fca5a5; }
        .alert-ok { background: rgba(61,214,140,.08); border: 1px solid rgba(61,214,140,.3); color: #a7f3d0; }
        .alert-warn { background: rgba(244,197,66,.08); border: 1px solid rgba(244,197,66,.3); color: #fde68a; }
        pre { background: #05070c; border-top: 1px solid var(--border); padding: 1rem 1.25rem; font-family: 'DM Mono', monospace; font-size: .8rem; line-height: 1.55;
            color: #b6c6dc; max-height: 520px; overflow: auto; white-space: pre-wrap; word-break: break-word; }
        @media (max-width: 760px) {
            .navbar { padding: 0 1rem; }
            .nav-divider, .nav-page-label, .nav-username { display: none; }
            .nav-links .nav-link span, .nav-logout span { display: none; }
            .nav-link, .nav-logout { padding: .45rem .6rem; }
            .page-wrap { padding: calc(var(--nav-h) + 1.5rem) 1rem 2rem; }
            select { min-width: 0; width: 100%; }
            .field { width: 100%; }
            .nav-user { display: none; }
            .nav-logo { font-size: 1.35rem; }
            .nav-links { gap: 0; }
            h1 { font-size: 2rem; }
            thead { display: none; }
            tbody tr { display: block; padding: .75rem 1rem; border-bottom: 1px solid var(--border); }
            tbody td { display: flex; justify-content: space-between; gap: 1rem; padding: .25rem 0; border: none; text-align: right; }
            tbody td::before { content: attr(data-label); font-size: .7rem; font-weight: 700; letter-spacing: .06em; text-transform: uppercase; color: var(--muted); text-align: left; }
            tbody td.empty { display: block; text-align: center; }
            tbody td.empty::before { content: none; }
        }
    </style>
</head>
<body>
<nav class="navbar">
    <a href="farm_page.php" class="nav-brand">
        <div class="nav-logo">Farm<span>Pro</span></div>
        <div class="nav-divider"></div>
        <div class="nav-page-label">Admin Portal</div>
    </a>
    <div class="nav-links">
        <a href="farm_page.php" class="nav-link">
            <svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.7" d="M3 12l2-2m0 0l7-7 7 7M5 10v10a1 1 0 001 1h3m10-11l2 2m-2-2v10a1 1 0 01-1 1h-3m-6 0a1 1 0 001-1v-4a1 1 0 011-1h2a1 1 0 011 1v4a1 1 0 001 1m-6 0h6"/></svg>
            <span>Dashboard</span>
        </a>
        <a href="users.php" class="nav-link">
            <svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.7" d="M12 4.354a4 4 0 110 5.292M15 21H3v-1a6 6 0 0112 0v1zm0 0h6v-1a6 6 0 00-9-5.197M13 7a4 4 0 11-8 0 4 4 0 018 0z"/></svg>
            <span>Users</span>
        </a>
        <a href="verification.php" class="nav-link">
            <svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.7" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"/></svg>
            <span>Verification</span>
        </a>
        <a href="create_client_farm.php" class="nav-link">
            <svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.7" d="M12 4v16m8-8H4"/></svg>
            <span>Create Farm</span>
        </a>
        <a href="profile.php" class="nav-link">
            <svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.7" d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z"/></svg>
            <span>Profile</span>
        </a>
        <div class="nav-sep"></div>
        <a href="logout.php" class="nav-logout">
            <svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.7" d="M17 16l4-4m0 0l-4-4m4 4H7m6 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h4a3 3 0 013 3v1"/></svg>
            <span>Logout</span>
        </a>
        <div class="nav-user">
            <div class="nav-avatar"><?= htmlspecialchars(strtoupper(substr($full_name, 0, 1))) ?></div>
            <span class="nav-username"><?= htmlspecialchars($full_name) ?></span>
        </div>
    </div>
</nav>

<main class="page-wrap">
    <a href="farm_page.php" class="back"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 19l-7-7 7-7"/></svg> Farm Dashboard</a>
    <h1>Update Farm Databases</h1>
    <p class="lead">After new program files are installed, bring the central database and every farm database up to date here. Missing tables, columns, triggers and default rows are added; nothing is deleted. The first update of a farm also sets up its accounting books: its old stock becomes opening inventory per location, its suppliers and buyers become vendors and customers, and its animals' costs become their opening book value. The farm's old stock and purchase tables are kept as archives (legacy_*). Back up the databases first.</p>

    <?php if ($error !== ''): ?>
        <div class="alert alert-err"><?= htmlspecialchars($error) ?></div>
    <?php elseif ($ran): ?>
        <div class="alert <?= $ran['errors'] ? 'alert-err' : 'alert-ok' ?>">
            <?= $ran['dry'] ? 'Dry run finished' : 'Update finished' ?><?= $ran['only'] !== '' ? ' for ' . htmlspecialchars($ran['only']) : ' for all farms' ?>:
            <?= (int)$ran['changes'] ?> change(s), <?= (int)$ran['errors'] ?> error(s).<?= $ran['errors'] ? ' See the log below; nothing that failed was left half done.' : '' ?>
        </div>
    <?php elseif ($behind > 0): ?>
        <div class="alert alert-warn"><?= $behind ?> farm database(s) need the update.</div>
    <?php endif; ?>

    <div class="card">
        <div class="card-head"><h2>Run the update</h2></div>
        <div class="card-body">
            <form method="post" class="run" onsubmit="document.getElementById('runbtn').disabled = true; document.getElementById('runbtn').textContent = 'Working…';">
                <input type="hidden" name="token" value="<?= htmlspecialchars($_SESSION['migrate_token']) ?>">
                <div class="field">
                    <label for="db_name">Farm databases</label>
                    <select id="db_name" name="db_name">
                        <option value="">All farm databases</option>
                        <?php foreach ($farms as $f): ?>
                            <option value="<?= htmlspecialchars($f['db_name']) ?>"><?= htmlspecialchars(($f['farm_name'] ?: 'No farm') . ' (' . $f['db_name'] . ')') ?></option>
                        <?php endforeach; ?>
                    </select>
                </div>
                <label class="check"><input type="checkbox" name="dry_run" value="1"> Dry run: only list what would change</label>
                <button type="submit" class="btn" id="runbtn">Update</button>
            </form>
            <p class="note">The same update can be run from a terminal: php tools/migrate.php (add --dry-run, or --farm=database_name). A large farm can take a few minutes; keep this page open until it finishes.</p>
        </div>
        <?php if ($log): ?><pre><?= htmlspecialchars(implode("\n", $log)) ?></pre><?php endif; ?>
    </div>

    <div class="card">
        <div class="card-head"><h2>Farm databases</h2><span style="color:var(--muted); font-size:.85rem;">Version needed by these files: <?= FarmMigrator::VERSION ?></span></div>
        <table>
            <thead><tr><th>Farm</th><th>Database</th><th>Version</th><th>Last updated</th><th>State</th></tr></thead>
            <tbody>
            <?php if (!$farms): ?>
                <tr><td colspan="5" class="empty" style="color:var(--muted); text-align:center; padding:2rem;">No farm databases yet.</td></tr>
            <?php else: foreach ($farms as $f): $cur = (int)$f['schema_version'] >= FarmMigrator::VERSION; ?>
                <tr>
                    <td data-label="Farm"><?= htmlspecialchars($f['farm_name'] ?: 'No farm') ?><?= (int)($f['farm_status'] ?? 1) === -1 ? ' <span style="color:var(--muted);">(archived)</span>' : '' ?></td>
                    <td class="mono" data-label="Database"><?= htmlspecialchars($f['db_name']) ?></td>
                    <td class="mono" data-label="Version"><?= (int)$f['schema_version'] ?></td>
                    <td class="mono" data-label="Last updated"><?= $f['schema_updated_at'] ? htmlspecialchars(date('M j, Y H:i', strtotime($f['schema_updated_at']))) : '—' ?></td>
                    <td class="<?= $cur ? 'ok' : 'due' ?>" data-label="State"><?= $cur ? 'Up to date' : 'Needs update' ?></td>
                </tr>
            <?php endforeach; endif; ?>
            </tbody>
        </table>
    </div>
</main>
</body>
</html>
