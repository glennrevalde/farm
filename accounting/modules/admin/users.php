<?php
declare(strict_types=1);

/*
 * User Accounts inside the farm system.
 *
 * The people are the farm's users (Farm > Manage Accounts, and the farm portal for sign-in and passwords).
 * Here an administrator decides what each of them may do in the books: roles, inventory sites, POS
 * terminals and whether their access to the books is on. A farm user gets an accounting user the first
 * time they open the books, or when an administrator sets up their access here.
 */
$pageKey = 'admin.users';
$a = g('a');
$roles = DB::all('SELECT * FROM roles ORDER BY name');
$sites = DB::pairs('SELECT id, name FROM sites ORDER BY name');
$terminals = DB::pairs("SELECT id, CONCAT(code, ' - ', name) FROM pos_terminals ORDER BY code");
$farmTypes = DB::pairs('SELECT USER_TYPE_ID, USER_TYPE_NAME FROM user_types');

/** Page rights granted by a set of roles (for segregation-of-duties checks) */
function rights_for_roles(array $roleIds): array
{
    if (!$roleIds) {
        return [];
    }
    [$in, $p] = DB::in('r', $roleIds);
    if ((int)DB::value("SELECT COUNT(*) FROM roles WHERE is_admin = 1 AND id IN $in", $p) > 0) {
        return [];
    }
    $out = [];
    foreach (DB::all("SELECT pg.page_key, rpa.* FROM role_page_access rpa JOIN pages pg ON pg.id = rpa.page_id WHERE rpa.allowed = 1 AND rpa.role_id IN $in", $p) as $r) {
        $k = $r['page_key'];
        $out[$k]['allowed'] = true;
        foreach (['create', 'edit', 'delete', 'print', 'approve'] as $act) {
            $out[$k][$act] = !empty($out[$k][$act]) || (int)$r['can_' . $act] === 1;
        }
    }
    return $out;
}

/** The farm user (users row) behind an accounting user, or null */
function farm_user_of(array $u): ?array
{
    if (empty($u['farm_user_id'])) {
        return null;
    }
    return DB::row('SELECT USER_ID, FULL_NAME, EMAIL, USER_TYPE, IS_ACTIVE, LOCATION_ID FROM users WHERE USER_ID = :id', ['id' => (int)$u['farm_user_id']]);
}

// ------------------------------------------------------------------ set up a farm user's access (creates their accounting user)
if ($a === 'setup' && is_post()) {
    Access::require($pageKey, 'create');
    $fu = DB::row('SELECT * FROM users WHERE USER_ID = :id', ['id' => (int)p('farm_user_id')]);
    if (!$fu) {
        flash('danger', 'Farm user not found.');
        redirect(url($pageKey));
    }
    $u = FarmBridge::linkedUser($fu);
    redirect(url($pageKey, ['a' => 'edit', 'id' => $u['id']]));
}

// ------------------------------------------------------------------ switch access to the books off or on
if (in_array($a, ['deactivate', 'activate'], true) && is_post()) {
    Access::require($pageKey, 'edit');
    $u = DB::row('SELECT * FROM acct_users WHERE id = :id', ['id' => (int)g('id')]);
    try {
        if (!$u) {
            fail('User not found.');
        }
        if ($a === 'deactivate') {
            if ((int)$u['id'] === Auth::id()) {
                fail('You cannot switch off your own access.');
            }
            if (Tenant::isOwner((int)$u['id'])) {
                fail('The farm owner and the farm\'s Super Admins always have access to the books. Change their farm role first (Farm > Manage Accounts).');
            }
            DB::update('acct_users', ['status' => 'inactive'], 'id = :id', ['id' => $u['id']]);
            Audit::log('user_deactivated', 'admin', 'user', (int)$u['id'], $u['username'], ['reason' => p('reason') ?: null, 'page_key' => $pageKey,
                'changes' => [['field' => 'status', 'old' => $u['status'], 'new' => 'inactive']]]);
            flash('success', 'Access to the books switched off for ' . $u['full_name'] . '. Their name stays on every record they made.');
        } else {
            DB::update('acct_users', ['status' => 'active', 'failed_attempts' => 0], 'id = :id', ['id' => $u['id']]);
            Audit::log('user_activated', 'admin', 'user', (int)$u['id'], $u['username'], ['page_key' => $pageKey,
                'changes' => [['field' => 'status', 'old' => $u['status'], 'new' => 'active']]]);
            flash('success', 'Access to the books switched on for ' . $u['full_name'] . '.');
        }
    } catch (UserError $e) {
        flash('danger', $e->getMessage());
    }
    redirect(url($pageKey, ['a' => 'edit', 'id' => g('id')]));
}

// ------------------------------------------------------------------ roles, sites and terminals of one person
if ($a === 'edit') {
    Access::require($pageKey, 'edit');
    $u = DB::row('SELECT * FROM acct_users WHERE id = :id', ['id' => (int)g('id')]);
    if (!$u) {
        redirect(url($pageKey));
    }
    $fu = farm_user_of($u);
    $authority = Tenant::isOwner((int)$u['id']);
    $farmRestricted = $fu && $fu['LOCATION_ID'] !== null && (int)$fu['LOCATION_ID'] !== 1000;
    $userRoles = array_map('intval', DB::column('SELECT role_id FROM user_roles WHERE user_id = :u', ['u' => $u['id']]));
    $userSites = array_map('intval', DB::column('SELECT site_id FROM user_sites WHERE user_id = :u', ['u' => $u['id']]));
    $userTerms = array_map('intval', DB::column('SELECT terminal_id FROM user_terminals WHERE user_id = :u', ['u' => $u['id']]));
    $sod = [];

    handle_post(function () use ($u, $userRoles, $userSites, $userTerms, $pageKey, &$sod, $farmRestricted) {
        $d = ['employee_no' => p('employee_no') ? mb_substr((string)p('employee_no'), 0, 30) : null];
        $roleIds = array_map('intval', (array)($_POST['roles'] ?? []));
        // a farm user restricted to one location keeps that location's site (it follows the farm setting)
        $siteIds = $farmRestricted ? $userSites : array_map('intval', (array)($_POST['sites'] ?? []));
        $termIds = array_map('intval', (array)($_POST['terminals'] ?? []));
        if ((int)$u['id'] === Auth::id() && Access::isAdmin() && !Tenant::isOwner() && $roleIds
            && !(int)DB::value('SELECT COUNT(*) FROM roles WHERE is_admin = 1 AND id IN ' . DB::in('rr', $roleIds)[0], DB::in('rr', $roleIds)[1])) {
            fail('You cannot remove the Administrator role from your own account.');
        }
        if ((int)$u['id'] === Auth::id() && Access::isAdmin() && !Tenant::isOwner() && !$roleIds) {
            fail('You cannot remove the Administrator role from your own account.');
        }
        $sod = Access::sodConflicts(rights_for_roles($roleIds));
        if ($sod && p('sod_ack') !== '1') {
            fail('These roles combine duties that should be kept apart. Review the warning below and tick the box to save anyway.');
        }
        DB::tx(function () use ($u, $d, $roleIds, $siteIds, $termIds, $userRoles, $userSites, $userTerms, $pageKey, $sod) {
            $id = (int)$u['id'];
            DB::update('acct_users', $d, 'id = :id', ['id' => $id]);
            DB::run('DELETE FROM user_roles WHERE user_id = :u', ['u' => $id]);
            foreach ($roleIds as $r) {
                DB::insert('user_roles', ['user_id' => $id, 'role_id' => $r]);
            }
            DB::run('DELETE FROM user_sites WHERE user_id = :u', ['u' => $id]);
            foreach ($siteIds as $s) {
                DB::insert('user_sites', ['user_id' => $id, 'site_id' => $s]);
            }
            DB::run('DELETE FROM user_terminals WHERE user_id = :u', ['u' => $id]);
            foreach ($termIds as $t) {
                DB::insert('user_terminals', ['user_id' => $id, 'terminal_id' => $t]);
            }
            $roleName = fn(array $ids) => implode(', ', DB::column('SELECT name FROM roles WHERE id IN ' . DB::in('x', $ids ?: [0])[0] . ' ORDER BY name', DB::in('x', $ids ?: [0])[1]));
            $siteName = fn(array $ids) => implode(', ', DB::column('SELECT code FROM sites WHERE id IN ' . DB::in('x', $ids ?: [0])[0] . ' ORDER BY id', DB::in('x', $ids ?: [0])[1]));
            Audit::log('user_edit', 'admin', 'user', $id, $u['username'], [
                'before' => ['employee_no' => $u['employee_no'], 'roles' => $roleName($userRoles), 'sites' => $siteName($userSites), 'terminals' => implode(',', $userTerms)],
                'after' => ['employee_no' => $d['employee_no'], 'roles' => $roleName($roleIds), 'sites' => $siteName($siteIds), 'terminals' => implode(',', $termIds)],
                'page_key' => $pageKey,
                'reason' => $sod ? 'Segregation of duties warning accepted: ' . implode('; ', $sod) : null,
            ]);
            if ($sod) {
                Audit::log('sod_override', 'admin', 'user', $id, $u['username'], ['reason' => implode('; ', $sod), 'page_key' => $pageKey]);
            }
        });
        Access::reset();
        flash('success', 'Access saved for ' . $u['full_name'] . '.');
        redirect(url($pageKey, ['a' => 'edit', 'id' => $u['id']]));
    });

    $selRoles = is_post() ? array_map('intval', (array)($_POST['roles'] ?? [])) : $userRoles;
    $selSites = is_post() && !$farmRestricted ? array_map('intval', (array)($_POST['sites'] ?? [])) : $userSites;
    $selTerms = is_post() ? array_map('intval', (array)($_POST['terminals'] ?? [])) : $userTerms;
    layout_start('User: ' . $u['full_name'], ['actions' => (Access::page('admin.effective_access') ? btn_link(url('admin.effective_access', ['user_id' => $u['id']]), 'Effective access', 'btn-outline-primary', 'eye') . ' ' : '')
        . (Access::page('rpt.user_activity') ? btn_link(url('rpt.user_activity', ['user_id' => $u['id']]), 'Activity', 'btn-outline-secondary', 'activity') . ' ' : '')
        . btn_link(url($pageKey), 'Back')]);
    ?>
    <div class="row g-3">
    <div class="col-lg-8">
    <form method="post" class="card"><div class="card-body">
      <?= csrf_field() ?>
      <div class="row g-2">
        <div class="col-md-6"><label class="form-label">Name</label><div class="form-control form-control-sm bg-transparent"><?= h($u['full_name']) ?></div></div>
        <div class="col-md-6"><label class="form-label">Username (farm e-mail)</label><div class="form-control form-control-sm bg-transparent"><?= h($u['username']) ?></div></div>
        <?= input_field('employee_no', 'Employee no.', fv('employee_no', $u), ['class' => 'col-md-4']) ?>
        <div class="col-md-8 small text-muted d-flex align-items-end pb-1">The name, e-mail and password are those of the farm account (Farm &gt; Manage Accounts, and the farm portal).</div>
      </div>
      <hr>
      <?php if ($authority): ?>
        <div class="alert alert-info small py-2">This person is the farm's owner or a Super Admin of the farm, so they can open every page of the books whatever roles are ticked below.</div>
      <?php endif; ?>
      <div class="row g-3">
        <div class="col-md-5"><div class="fw-semibold mb-1">Roles</div>
          <?php foreach ($roles as $r): ?>
            <div class="form-check"><input class="form-check-input" type="checkbox" name="roles[]" value="<?= (int)$r['id'] ?>" id="r<?= (int)$r['id'] ?>" <?= in_array((int)$r['id'], $selRoles, true) ? 'checked' : '' ?>>
              <label class="form-check-label" for="r<?= (int)$r['id'] ?>"><?= h($r['name']) ?> <span class="small text-muted"><?= $r['is_admin'] ? '(full access)' : '' ?></span></label></div>
          <?php endforeach; ?>
          <div class="small text-muted mt-1">Permissions from several roles add together. No role ticked: no access to the books.</div>
        </div>
        <div class="col-md-4"><div class="fw-semibold mb-1">Inventory sites the user may work at</div>
          <?php if ($farmRestricted): ?>
            <div class="small"><?= h(implode(', ', array_map(fn($id) => $sites[$id] ?? ('#' . $id), $userSites)) ?: 'none') ?></div>
            <div class="small text-muted mt-1">Follows the farm location this person is restricted to (Farm &gt; Manage Access).</div>
          <?php else: ?>
          <?php foreach ($sites as $sid => $sn): ?>
            <div class="form-check"><input class="form-check-input" type="checkbox" name="sites[]" value="<?= (int)$sid ?>" id="s<?= (int)$sid ?>" <?= in_array((int)$sid, $selSites, true) ? 'checked' : '' ?>><label class="form-check-label" for="s<?= (int)$sid ?>"><?= h($sn) ?></label></div>
          <?php endforeach; ?>
          <div class="small text-muted mt-1">None ticked = all sites the roles allow.</div>
          <?php endif; ?>
        </div>
        <div class="col-md-3"><div class="fw-semibold mb-1">POS terminals</div>
          <?php foreach ($terminals as $tid => $tn): ?>
            <div class="form-check"><input class="form-check-input" type="checkbox" name="terminals[]" value="<?= (int)$tid ?>" id="t<?= (int)$tid ?>" <?= in_array((int)$tid, $selTerms, true) ? 'checked' : '' ?>><label class="form-check-label small" for="t<?= (int)$tid ?>"><?= h($tn) ?></label></div>
          <?php endforeach; ?>
          <?php if (!$terminals): ?><div class="small text-muted">No POS terminals set up.</div><?php endif; ?>
        </div>
      </div>
      <?php if ($sod): ?>
        <div class="alert alert-warning mt-3"><strong>Segregation of duties.</strong> These roles let one person handle: <?= h(implode('; ', $sod)) ?>.
          <div class="form-check mt-1"><input class="form-check-input" type="checkbox" name="sod_ack" value="1" id="sodAck"><label class="form-check-label" for="sodAck">I understand; save anyway (the decision is recorded in the audit trail)</label></div></div>
      <?php endif; ?>
      <div class="mt-3"><?= save_buttons('Save access', url($pageKey), false) ?></div>
    </div></form>
    </div>
    <div class="col-lg-4">
      <div class="card mb-3"><div class="card-body small">
        <div>Access to the books: <?= status_badge($u['status']) ?></div>
        <?php if ($fu): ?>
        <div>Farm role: <?= h($farmTypes[(int)$fu['USER_TYPE']] ?? ('Type ' . (int)$fu['USER_TYPE'])) ?></div>
        <div>Farm account: <?= (int)$fu['IS_ACTIVE'] === 1 ? 'active' : 'inactive' ?></div>
        <?php else: ?>
        <div class="text-warning">Not linked to a farm user.</div>
        <?php endif; ?>
        <div>Added to the books: <?= h(fdatetime($u['created_at'])) ?></div>
      </div></div>
      <?php if (Access::can($pageKey, 'edit') && (int)$u['id'] !== Auth::id()): ?>
      <div class="card mb-3"><div class="card-body d-grid gap-2">
        <?php if ($u['status'] !== 'inactive'): ?>
          <form method="post" action="<?= h(url($pageKey, ['a' => 'deactivate', 'id' => $u['id']])) ?>"><?= csrf_field() ?><input class="form-control form-control-sm mb-1" name="reason" placeholder="Reason"><button class="btn btn-outline-danger btn-sm w-100" data-confirm="Switch off <?= h($u['full_name']) ?>'s access to the books? Their farm account is not changed.">Switch off access to the books</button></form>
        <?php else: ?>
          <form method="post" action="<?= h(url($pageKey, ['a' => 'activate', 'id' => $u['id']])) ?>"><?= csrf_field() ?><button class="btn btn-outline-success btn-sm w-100">Switch access to the books back on</button></form>
        <?php endif; ?>
        <p class="small text-muted mb-0">Users are never deleted, so their names stay on the transactions and audit entries they created.</p>
      </div></div>
      <?php endif; ?>
    </div>
    </div>
    <?php
    layout_end();
    return;
}

// ------------------------------------------------------------------ list: every farm user, with their access to the books
$status = g('status');
$rows = DB::all(
    "SELECT fu.USER_ID AS farm_user_id, fu.FULL_NAME AS farm_name, fu.EMAIL AS farm_email, fu.USER_TYPE, fu.IS_ACTIVE AS farm_active,
            u.id, u.username, u.full_name, u.employee_no, u.status, u.created_at,
            GROUP_CONCAT(DISTINCT r.name ORDER BY r.name SEPARATOR ', ') AS roles,
            (SELECT GROUP_CONCAT(s.code ORDER BY s.id SEPARATOR ', ') FROM user_sites us JOIN sites s ON s.id = us.site_id WHERE us.user_id = u.id) AS sites,
            (SELECT COUNT(*) FROM user_page_overrides o WHERE o.user_id = u.id) AS overrides
       FROM users fu
       LEFT JOIN acct_users u ON u.farm_user_id = fu.USER_ID
       LEFT JOIN user_roles ur ON ur.user_id = u.id LEFT JOIN roles r ON r.id = ur.role_id
      GROUP BY fu.USER_ID, u.id
      ORDER BY fu.FULL_NAME"
);
// accounting users whose farm user no longer exists keep their history
$orphans = DB::all('SELECT u.*, NULL AS roles FROM acct_users u LEFT JOIN users fu ON fu.USER_ID = u.farm_user_id WHERE fu.USER_ID IS NULL ORDER BY u.full_name');
if ($status) {
    $rows = array_values(array_filter($rows, fn($r) => $status === 'none' ? $r['id'] === null : ($r['status'] ?? '') === $status));
}
layout_start('User Accounts');
?>
<p class="text-muted small">Everyone with an account in this farm. Give a person one or more roles to let them work in the books; the farm's owner and its Super Admins can open every page.</p>
<form method="get" class="mb-2 filters"><input type="hidden" name="p" value="<?= h($pageKey) ?>">
  <select class="form-select form-select-sm w-auto d-inline" name="status" data-autosubmit><?= options(['active' => 'Access on', 'inactive' => 'Access switched off', 'none' => 'Not set up yet'], $status, 'Everyone') ?></select></form>
<div class="card"><div class="table-responsive"><table class="table table-sm table-hover mb-0">
  <thead><tr><th>Name</th><th>E-mail</th><th>Farm role</th><th>Roles in the books</th><th>Sites</th><th>Access</th><th class="num">Overrides</th><th></th></tr></thead>
  <?php foreach ($rows as $r): $full = $r['id'] !== null && Tenant::isOwner((int)$r['id']); ?>
    <tr>
      <td><?= $r['id'] !== null ? '<a href="' . h(url($pageKey, ['a' => 'edit', 'id' => $r['id']])) . '">' . h($r['farm_name']) . '</a>' : h($r['farm_name']) ?></td>
      <td class="small"><?= h($r['farm_email']) ?></td>
      <td class="small"><?= h($farmTypes[(int)$r['USER_TYPE']] ?? ('Type ' . (int)$r['USER_TYPE'])) ?><?= (int)$r['farm_active'] === 1 ? '' : ', inactive' ?></td>
      <td class="small"><?= $full ? 'Full authority' . ($r['roles'] ? ', ' . h($r['roles']) : '') : h((string)$r['roles']) ?></td>
      <td class="small"><?= $r['id'] !== null ? h($r['sites'] ?: 'all') : '' ?></td>
      <td><?= $r['id'] === null ? '<span class="small text-muted">Not set up</span>' : status_badge($r['status']) ?></td>
      <td class="num"><?= (int)$r['overrides'] ? badge((string)$r['overrides'], 'warning') : '' ?></td>
      <td class="text-end">
        <?php if ($r['id'] === null && Access::can($pageKey, 'create')): ?>
          <form method="post" action="<?= h(url($pageKey, ['a' => 'setup'])) ?>" class="d-inline"><?= csrf_field() ?><input type="hidden" name="farm_user_id" value="<?= (int)$r['farm_user_id'] ?>"><button class="btn btn-outline-primary btn-sm">Set up access</button></form>
        <?php elseif ($r['id'] !== null): ?>
          <a class="btn btn-outline-secondary btn-sm" href="<?= h(url($pageKey, ['a' => 'edit', 'id' => $r['id']])) ?>">Edit</a>
        <?php endif; ?>
      </td>
    </tr>
  <?php endforeach; ?>
</table></div></div>
<?php if ($orphans): ?>
<h2 class="h6 mt-4">Former users</h2>
<div class="card"><div class="table-responsive"><table class="table table-sm mb-0">
  <thead><tr><th>Name</th><th>Username</th><th>Access</th></tr></thead>
  <?php foreach ($orphans as $o): ?>
    <tr><td><?= h($o['full_name']) ?></td><td class="small"><?= h($o['username']) ?></td><td><?= status_badge($o['status']) ?></td></tr>
  <?php endforeach; ?>
</table></div></div>
<?php endif; ?>
<?php
layout_end();
