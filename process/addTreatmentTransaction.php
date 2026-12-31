<?php
// process/addTreatmentTransaction.php
//
// One treatment of one animal. The medicine comes out of the accounting inventory at the animal's location
// (an inventory adjustment that charges Livestock); its cost is recorded on the treatment, on the animal's
// operational costs and on its book value.
if (session_status() === PHP_SESSION_NONE) session_start();
header('Content-Type: application/json');
error_reporting(0);
ini_set('display_errors', 0);

require_once '../config/Connection.php';
require_once __DIR__ . '/../security/checkAccess.php';
require_once __DIR__ . '/../config/FarmBooks.php';
requireAccess(['medication']);

$user_id = !empty($_SESSION['user']['USER_ID']) ? $_SESSION['user']['USER_ID'] : null;
$username = $_SESSION['user']['FULL_NAME'] ?? 'System';
$ip_address = $_SERVER['REMOTE_ADDR'] ?? 'Unknown';

$response = ['success' => false, 'message' => ''];

if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    echo json_encode(['success' => false, 'message' => 'Invalid request method.']);
    exit;
}

$posting = null;
try {
    $animal_id  = (int)($_POST['animal_id'] ?? 0);
    $item_id    = (int)($_POST['item_id'] ?? 0);      // inventory item (accounting)
    $dosage     = trim((string)($_POST['dosage'] ?? ''));
    $quantity   = farm_use_qty('medication', $_POST['quantity_used'] ?? 0);
    $trans_date = str_replace('T', ' ', trim((string)($_POST['transaction_date'] ?? '')));
    if ($trans_date === '') $trans_date = date('Y-m-d H:i:s');
    if (strlen($trans_date) == 16) $trans_date .= ':00';
    $remarks    = trim((string)($_POST['remarks'] ?? ''));

    if (!$animal_id || !$item_id || $quantity <= 0) {
        throw new Exception('Missing required fields or invalid quantity.');
    }
    if (strtotime($trans_date) === false) {
        throw new Exception('Invalid transaction date.');
    }

    $animalStmt = $conn->prepare("SELECT TAG_NO FROM animal_records WHERE ANIMAL_ID = ?");
    $animalStmt->execute([$animal_id]);
    $animal_tag = $animalStmt->fetchColumn();
    if ($animal_tag === false) {
        throw new Exception('Animal not found.');
    }

    $batch_id = uniqid('MED-', true);
    $conn->beginTransaction();

    // 1. Take the medicine out of stock (books)
    $posting = FarmBooks::useOnAnimals($conn, 'medication', [
        $animal_id => ['animal_id' => $animal_id, 'item_id' => $item_id, 'qty' => $quantity],
    ], $trans_date, "Treatment: Tag $animal_tag", $batch_id);
    $u = $posting['rows'][$animal_id];
    $medicine_name = $u['item_name'];
    $transaction_cost = (float)$u['cost'];

    // 2. The treatment
    $stmt = $conn->prepare("INSERT INTO treatment_transactions
        (ANIMAL_ID, ITEM_ID, DOSAGE, QUANTITY_USED, TOTAL_COST, TRANSACTION_DATE, REMARKS, CREATED_AT, BATCH_ID, ACCT_TXN_ID, LOCATION_ID)
        VALUES (?, ?, ?, ?, ?, ?, ?, NOW(), ?, ?, ?)");
    $stmt->execute([$animal_id, $item_id, $dosage, $quantity, $transaction_cost, $trans_date, $remarks, $batch_id, $posting['txn_id'], $u['location_id']]);

    // 3. Operational cost and book value of the animal
    $opDesc = "Treatment: " . $medicine_name . " (Qty: " . $quantity . ")";
    if ($transaction_cost > 0) {
        $conn->prepare("INSERT INTO operational_cost (animal_id, operation_cost, description, datetime_created) VALUES (?, ?, ?, ?)")
             ->execute([$animal_id, $transaction_cost, $opDesc, $trans_date]);
    }
    FarmBooks::addBookEntries($conn, [[
        'animal_id' => $animal_id, 'date' => $trans_date, 'type' => 'medication', 'amount' => $transaction_cost,
        'txn_id' => $posting['txn_id'], 'source_table' => 'treatment_transactions', 'source_id' => $batch_id, 'notes' => $opDesc,
    ]]);

    // 4. Audit log
    $cost_display = number_format($transaction_cost, 2);
    $logDetails = "Administered $quantity of $medicine_name (Cost: ₱$cost_display, {$posting['txn_no']}) to Animal $animal_tag (ID $animal_id). Dosage: $dosage.";
    $conn->prepare("INSERT INTO audit_logs (USER_ID, USERNAME, ACTION_TYPE, TABLE_NAME, ACTION_DETAILS, IP_ADDRESS)
                    VALUES (?, ?, 'ADD_TREATMENT', 'TREATMENT_TRANSACTIONS', ?, ?)")
         ->execute([$user_id, $username, $logDetails, $ip_address]);

    $conn->commit();
    $response['success'] = true;
    $response['message'] = "Treatment saved! Cost: ₱" . $cost_display;

} catch (Throwable $e) {
    if (isset($conn) && $conn->inTransaction()) {
        $conn->rollBack();
    }
    if ($posting) {
        FarmBooks::undoQuietly([$posting['txn_id']], $e->getMessage());
    }
    if ($e instanceof PDOException) {
        error_log('[FarmSystem] addTreatmentTransaction: ' . $e->getMessage());
    }
    $response['message'] = 'Error: ' . ($e instanceof PDOException ? 'A database error occurred.' : $e->getMessage());
}

echo json_encode($response);
