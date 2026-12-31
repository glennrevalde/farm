<?php
// globalxadminzportal/getUserInfoForFarm.php
//
// Last hop between the farm picker (my_farms.php) and the farm app.
// my_farms.php already switched the session to the chosen farm; this page re-validates it
// (or activates ?farm_id=N) and sends the user to the farm dashboard.

session_start();
require_once __DIR__ . '/../config/SadminConnection.php';
require_once __DIR__ . '/../config/FarmConnection.php';
portal_refresh_session($conn); // signs out disabled accounts, refreshes role flags

if (empty($_SESSION['user_id'])) {
    header('Location: login.php');
    exit;
}

$farm_id = (int)($_GET['farm_id'] ?? ($_SESSION['active_farm']['farm_id'] ?? 0));
if (!$farm_id) {
    $_SESSION['portal_notice'] = 'Please choose a farm first.';
    header('Location: my_farms.php');
    exit;
}

$alreadyActive = (int)($_SESSION['active_farm']['farm_id'] ?? 0) === $farm_id
    && (int)($_SESSION['farm_user_central_id'] ?? 0) === (int)$_SESSION['user_id']
    && !empty($_SESSION['user']['USER_ID']);

if ($alreadyActive) {
    $type = (int)($_SESSION['user']['USER_TYPE'] ?? 1);
    header('Location: ' . ($type === 1 ? '../views/new_user.php' : '../views/admin_dashboard.php'));
    exit;
}

$r = activateFarmSession($conn, (int)$_SESSION['user_id'], $farm_id);
if (!$r['ok']) {
    $_SESSION['portal_notice'] = $r['message'];
    header('Location: my_farms.php');
    exit;
}

header('Location: ' . $r['redirect']);
exit;
