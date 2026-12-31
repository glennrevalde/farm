<?php
// globalxadminzportal/checkAuth.php
// Include at the top of portal pages that require a signed-in user.
if (session_status() === PHP_SESSION_NONE) session_start();

if (!isset($_SESSION['user_id'])) {
    if (!empty($_SERVER['HTTP_X_REQUESTED_WITH']) || ($_SERVER['REQUEST_METHOD'] ?? 'GET') === 'POST') {
        header('Content-Type: application/json');
        echo json_encode(['success' => false, 'message' => 'Session expired.']);
    } else {
        header('Location: login.php');
    }
    exit;
}

function isSuperAdmin(): bool { return ($_SESSION['role'] ?? '') === 'superadmin'; }
function isOwner(): bool      { return ($_SESSION['role'] ?? '') === 'owner'; }
function isManager(): bool    { return in_array($_SESSION['role'] ?? '', ['superadmin', 'owner'], true); }
function isGlobalAdmin(): bool { return (int)($_SESSION['is_global'] ?? 0) === 1; }

function checkRole($allowed): void {
    $role = $_SESSION['role'] ?? '';
    if (!in_array($role, (array)$allowed, true)) {
        header('Location: ' . (isGlobalAdmin() ? 'farm_page.php' : 'my_farms.php'));
        exit;
    }
}

/** Platform super admin only (farm provisioning, user approval, assignments). */
function requireGlobalAdmin(): void {
    if (!isGlobalAdmin()) {
        if (!empty($_SERVER['HTTP_X_REQUESTED_WITH']) || ($_SERVER['REQUEST_METHOD'] ?? 'GET') === 'POST' || isset($_GET['action'])) {
            header('Content-Type: application/json');
            echo json_encode(['success' => false, 'available' => false, 'message' => 'Only platform super admins can do this.']);
        } else {
            header('Location: my_farms.php');
        }
        exit;
    }
}
