<?php
// process/addVaccination.php
//
// One vaccination of one animal. The vaccine comes out of the accounting inventory at the animal's location (an
// inventory adjustment that charges Livestock); its cost (VACCINE_COST) also goes on the animal's book value.
// The vet's service fee (VACCINATION_COST) is a farm record only: with the vaccine cost it makes the
// operational cost, but it is not posted to the books (the fee is paid through Accounting like any other bill).
if (session_status() === PHP_SESSION_NONE) session_start();
header('Content-Type: application/json');
require_once '../config/Connection.php';
require_once __DIR__ . '/../security/checkAccess.php';
require_once __DIR__ . '/../config/FarmBooks.php';
requireAccess(['vaccination']);

error_reporting(0);
ini_set('display_errors', 0);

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
    $animal_id        = (int)($_POST['animal_id'] ?? 0);
    $vaccine_item_id  = (int)($_POST['vaccine_item_id'] ?? 0);   // inventory item (accounting)
    $vaccination_date = str_replace('T', ' ', trim((string)($_POST['vaccination_date'] ?? '')));
    if ($vaccination_date === '') $vaccination_date = date('Y-m-d H:i:s');
    if (strlen($vaccination_date) == 16) $vaccination_date .= ':00';
    $quantity         = farm_use_qty('vaccination', $_POST['quantity'] ?? 0);
    $vet_name         = trim((string)($_POST['vet_name'] ?? ''));
    $vaccination_cost = !empty($_POST['cost']) ? floatval($_POST['cost']) : 0;   // service fee
    $remarks          = trim((string)($_POST['remarks'] ?? ''));

    if (!$animal_id || !$vaccine_item_id || $quantity <= 0 || $vet_name === '') {
        throw new Exception('Missing required fields (Animal, Vaccine, Vet, or valid Quantity).');
    }
    if ($vaccination_cost < 0) {
        throw new Exception('The vaccination cost cannot be negative.');
    }
    if (strtotime($vaccination_date) === false) {
        throw new Exception('Invalid vaccination date.');
    }

    $animalStmt = $conn->prepare("SELECT TAG_NO FROM animal_records WHERE ANIMAL_ID = ?");
    $animalStmt->execute([$animal_id]);
    $animal_tag = $animalStmt->fetchColumn();
    if ($animal_tag === false) {
        throw new Exception('Animal not found.');
    }

    $batch_id = uniqid('VAC-', true);
    $conn->beginTransaction();

    // 1. Take the vaccine out of stock (books)
    $posting = FarmBooks::useOnAnimals($conn, 'vaccination', [
        $animal_id => ['animal_id' => $animal_id, 'item_id' => $vaccine_item_id, 'qty' => $quantity],
    ], $vaccination_date, "Vaccination: Tag $animal_tag", $batch_id);
    $u = $posting['rows'][$animal_id];
    $vaccine_name = $u['item_name'];
    $vaccine_cost = (float)$u['cost'];

    // 2. The vaccination
    $conn->prepare("INSERT INTO vaccination_records
        (ANIMAL_ID, ITEM_ID, VET_NAME, QUANTITY, UNIT_ID, VACCINATION_COST, VACCINE_COST, REMARKS, VACCINATION_DATE, DATE_UPDATED,
         BATCH_ID, ACCT_TXN_ID, LOCATION_ID)
        VALUES (?, ?, ?, ?, NULL, ?, ?, ?, ?, NOW(), ?, ?, ?)")
         ->execute([$animal_id, $vaccine_item_id, $vet_name, $quantity, $vaccination_cost, $vaccine_cost, $remarks, $vaccination_date,
                    $batch_id, $posting['txn_id'], $u['location_id']]);

    // 3. Operational cost (service fee + vaccine) and book value (vaccine)
    $total_op_cost = round($vaccination_cost + $vaccine_cost, 2);
    $opDesc = "Vaccine: " . $vaccine_name . " (Qty: " . $quantity . ")";
    if ($total_op_cost > 0) {
        $conn->prepare("INSERT INTO operational_cost (animal_id, operation_cost, description, datetime_created) VALUES (?, ?, ?, ?)")
             ->execute([$animal_id, $total_op_cost, $opDesc, $vaccination_date]);
    }
    FarmBooks::addBookEntries($conn, [[
        'animal_id' => $animal_id, 'date' => $vaccination_date, 'type' => 'vaccination', 'amount' => $vaccine_cost,
        'txn_id' => $posting['txn_id'], 'source_table' => 'vaccination_records', 'source_id' => $batch_id, 'notes' => $opDesc,
    ]]);

    // 4. Audit log
    $prettyDate = date("M d, Y h:i A", strtotime($vaccination_date));
    $logDetails = "Vaccinated Animal $animal_tag with $quantity of $vaccine_name on $prettyDate (Vet: $vet_name). Total Value: ₱"
                . number_format($total_op_cost, 2) . " (vaccine " . number_format($vaccine_cost, 2) . ", {$posting['txn_no']})";
    $conn->prepare("INSERT INTO audit_logs (USER_ID, USERNAME, ACTION_TYPE, TABLE_NAME, ACTION_DETAILS, IP_ADDRESS)
                    VALUES (?, ?, 'ADD_VACCINATION', 'VACCINATION_RECORDS', ?, ?)")
         ->execute([$user_id, $username, $logDetails, $ip_address]);

    $conn->commit();
    $response['success'] = true;
    $response['message'] = "Vaccination recorded successfully.";

} catch (Throwable $e) {
    if (isset($conn) && $conn->inTransaction()) {
        $conn->rollBack();
    }
    if ($posting) {
        FarmBooks::undoQuietly([$posting['txn_id']], $e->getMessage());
    }
    if ($e instanceof PDOException) {
        error_log('[FarmSystem] addVaccination: ' . $e->getMessage());
    }
    $response['message'] = 'Error: ' . ($e instanceof PDOException ? 'A database error occurred.' : $e->getMessage());
}

echo json_encode($response);
