<?php
// process/deleteSupplier.php
//
// Removes a supplier (a vendor of the farm's books). A supplier that the books or the farm still refer to is
// made inactive instead, so its bills and history stay readable.
header('Content-Type: application/json');
include '../config/Connection.php';
require_once __DIR__ . '/../security/checkAccess.php';
require_once __DIR__ . '/../config/FarmBooks.php';
requireAccess(['suppliers']);
if (session_status() === PHP_SESSION_NONE) session_start();

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    echo json_encode(['success' => false, 'message' => 'Invalid request method.']);
    exit;
}

$user_id = !empty($_SESSION['user']['USER_ID']) ? $_SESSION['user']['USER_ID'] : 1;
$username = $_SESSION['user']['FULL_NAME'] ?? 'System';
$ip_address = $_SERVER['REMOTE_ADDR'] ?? 'Unknown';

$supplier_id = (int)($_POST['supplier_id'] ?? 0);
if (!$supplier_id) {
    echo json_encode(['success' => false, 'message' => 'Supplier ID is required.']);
    exit;
}

try {
    $name = $conn->prepare('SELECT name FROM vendors WHERE id = ?');
    $name->execute([$supplier_id]);
    $supplier_name = (string)$name->fetchColumn();
    $result = FarmBooks::removeName('supplier', $supplier_id);

    $conn->prepare("INSERT INTO audit_logs (USER_ID, USERNAME, ACTION_TYPE, TABLE_NAME, ACTION_DETAILS, IP_ADDRESS) VALUES (?, ?, ?, 'SUPPLIERS', ?, ?)")
         ->execute([$user_id, $username, $result === 'deleted' ? 'DELETE_SUPPLIER' : 'DEACTIVATE_SUPPLIER',
                    ($result === 'deleted' ? 'Deleted' : 'Made inactive (it has records in the books)') . " supplier: $supplier_name (ID: $supplier_id).", $ip_address]);

    echo json_encode(['success' => true, 'message' => $result === 'deleted'
        ? 'Supplier deleted successfully.'
        : 'The supplier has records in the books, so it was made inactive instead of deleted.']);
} catch (Throwable $e) {
    if ($e instanceof PDOException) {
        error_log('[FarmSystem] deleteSupplier: ' . $e->getMessage());
    }
    echo json_encode(['success' => false, 'message' => $e instanceof PDOException ? 'A database error occurred.' : $e->getMessage()]);
}
