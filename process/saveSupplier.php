<?php
// process/saveSupplier.php
//
// Adds or edits a supplier. Suppliers are the vendors of the farm's books (Accounting > Vendor Center), so a
// supplier saved here is the one picked on bills, checks and animal purchases.
header('Content-Type: application/json');
ob_start();

include '../config/Connection.php';
require_once __DIR__ . '/../security/checkAccess.php';
require_once __DIR__ . '/../config/FarmBooks.php';
requireAccess(['suppliers']);

if (session_status() === PHP_SESSION_NONE) session_start();
ob_end_clean();

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    echo json_encode(['success' => false, 'message' => 'Invalid request method.']);
    exit;
}

$user_id = !empty($_SESSION['user']['USER_ID']) ? $_SESSION['user']['USER_ID'] : 1;
$username = $_SESSION['user']['FULL_NAME'] ?? 'System';
$ip_address = $_SERVER['REMOTE_ADDR'] ?? 'Unknown';

$supplier_id   = (int)($_POST['supplier_id'] ?? 0);
$supplier_name = trim((string)($_POST['supplier_name'] ?? ''));
if ($supplier_name === '') {
    echo json_encode(['success' => false, 'message' => 'Company / Supplier Name is required.']);
    exit;
}

try {
    $id = FarmBooks::saveName('supplier', [
        'name'           => $supplier_name,
        'contact_person' => $_POST['contact_person'] ?? '',
        'phone'          => $_POST['contact_number'] ?? '',
        'email'          => $_POST['email'] ?? '',
        'address'        => $_POST['address'] ?? '',
        'is_active'      => (($_POST['status'] ?? 'Active') === 'Active') ? 1 : 0,
    ], $supplier_id ?: null);

    $conn->prepare("INSERT INTO audit_logs (USER_ID, USERNAME, ACTION_TYPE, TABLE_NAME, ACTION_DETAILS, IP_ADDRESS) VALUES (?, ?, ?, 'SUPPLIERS', ?, ?)")
         ->execute([$user_id, $username, $supplier_id ? 'UPDATE_SUPPLIER' : 'ADD_SUPPLIER',
                    ($supplier_id ? "Updated details for supplier ID: $id" : 'Added new supplier') . " ($supplier_name).", $ip_address]);

    echo json_encode(['success' => true, 'message' => $supplier_id ? 'Supplier updated successfully.' : 'Supplier added successfully.']);
} catch (Throwable $e) {
    if ($e instanceof PDOException) {
        error_log('[FarmSystem] saveSupplier: ' . $e->getMessage());
    }
    echo json_encode(['success' => false, 'message' => $e instanceof PDOException ? 'A database error occurred.' : $e->getMessage()]);
}
