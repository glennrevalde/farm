<?php
declare(strict_types=1);

require __DIR__ . '/app/bootstrap.php';
require __DIR__ . '/views/layout.php';

verify_csrf();

$route = (string)($_GET['p'] ?? 'home.dashboard');
if (!preg_match('/^[a-z_]+\.[a-z0-9_]+$/', $route)) {
    $route = 'home.dashboard';
}

$GLOBALS['CURRENT_PAGE'] = $route;

// The program files are newer than the farm's database: stop with clear instructions instead of failing half-way through a save.
if ($route !== 'auth.logout' && ($pendingSql = Schema::pending())) {
    http_response_code(503);
    layout_start('Database update needed', ['bare' => true]);
    ?>
    <div class="card mx-auto mt-4" style="max-width:720px"><div class="card-body">
      <p>The accounting books of <strong><?= h(Tenant::name()) ?></strong> need a database update before they can be opened. No data is lost, and nothing has been changed yet.</p>
      <p>Please ask the platform administrator to update this farm's database: <strong>Admin Portal &gt; Farm Dashboard &gt; Update Databases</strong>,
        or on the server <code>php tools/migrate.php</code> from the farm system's folder. Then reload this page.</p>
      <p class="small text-muted mb-3">The update is written for MySQL 5.5 and newer, keeps every existing record, and can safely be run again.</p>
      <a class="btn btn-primary btn-sm" href="<?= h(current_url()) ?>"><i class="bi bi-arrow-clockwise"></i> Reload</a>
      <a class="btn btn-outline-secondary btn-sm" href="<?= h(FarmBridge::farmUrl()) ?>">Back to the farm</a>
    </div></div>
    <?php
    layout_end();
    exit;
}

Auth::requireLogin($route);

// Memorized transactions set to "enter automatically" are recorded on their due date, the first time
// anyone opens the system that day. Doing it here means no page can render before they are in the books.
$memKey = 'acct_mem_auto_day' . (Tenant::id() ? ':' . Tenant::id() : '');
if ($route !== 'auth.logout' && ($_SESSION[$memKey] ?? '') !== today()) {
    $_SESSION[$memKey] = today();
    foreach (Memorized::runAutomatic() as $entered) {
        flash('info', 'Memorized transaction "' . $entered['name'] . '" was entered automatically for ' . fdate($entered['date']) . '.');
    }
}

// routes every logged-in user can open
if ($open = Access::openRoute($route)) {
    require __DIR__ . '/modules/' . $open;
    exit;
}

$def = Access::pageDef($route);
if (!$def) {
    http_response_code(404);
    layout_start('Page not found');
    echo '<p>The page you asked for does not exist.</p>';
    layout_end();
    exit;
}

// page access: denied pages are recorded in the audit trail
Access::requirePage($route);

$PAGE = $def;
$PARAMS = $def['params'];
require __DIR__ . '/modules/' . $def['file'];
