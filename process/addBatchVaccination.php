<?php
// process/addBatchVaccination.php
//
// Group vaccination: one vaccine for the selected animals, as one batch. The vaccine comes out of the accounting
// inventory at the animals' locations with one inventory adjustment (charged to Livestock); each record carries
// its share of the cost (VACCINE_COST, also on the animal's book value). The service fee per animal is a farm
// record only (operational cost).
header('Content-Type: application/json');

include '../config/Connection.php';
require_once __DIR__ . '/../security/checkAccess.php';
require_once __DIR__ . '/../config/FarmBooks.php';
requireAccess(['group_vaccination']);
include '../security/checkRole.php';
if (session_status() === PHP_SESSION_NONE) session_start();

$user_id    = !empty($_SESSION['user']['USER_ID'])   ? $_SESSION['user']['USER_ID']   : 1;
$username   = $_SESSION['user']['FULL_NAME']         ?? 'System';
$ip_address = $_SERVER['REMOTE_ADDR']                ?? 'Unknown';

$posting = null;
try {
    $input = json_decode(file_get_contents('php://input'), true);
    if (!$input) throw new Exception("Invalid data received.");

    $vaccine_id      = (int)($input['vaccine_id'] ?? 0);   // inventory item (accounting)
    $date            = str_replace('T', ' ', trim((string)($input['date'] ?? '')));
    if ($date === '') $date = date('Y-m-d H:i:s');
    if (strlen($date) == 16) $date .= ':00';
    if (strtotime($date) === false) throw new Exception("Invalid date.");
    $records         = $input['records']         ?? [];
    $administered_by = $input['administered_by'] ?? 'Unspecified';
    $service_fee     = isset($input['service_fee']) ? floatval($input['service_fee']) : 0;
    $event_ids_str   = $input['event_ids']       ?? '';

    if (!$vaccine_id || empty($records) || !is_array($records)) {
        throw new Exception("Missing required vaccine or animal selection.");
    }
    if ($service_fee < 0) throw new Exception("The service fee cannot be negative.");

    // 1. One use per record
    $records = array_values($records);
    $uses = [];
    $total_qty_needed = 0;
    foreach ($records as $i => $rec) {
        $q = farm_use_qty('vaccination', $rec['quantity'] ?? 0);
        $aid = (int)($rec['animal_id'] ?? 0);
        if ($q <= 0) throw new Exception("Quantity must be greater than 0.");
        if (!$aid) throw new Exception("Missing animal for one or more entries.");
        $uses[$i] = ['animal_id' => $aid, 'item_id' => $vaccine_id, 'qty' => $q];
        $total_qty_needed += $q;
    }

    $batch_id = uniqid('VACB-', true);
    $conn->beginTransaction();

    // 2. Take the vaccine out of stock (books)
    $posting = FarmBooks::useOnAnimals($conn, 'vaccination', $uses, $date, "Group vaccination: " . count($uses) . " animal(s)", $batch_id);
    $supply_name = $posting['lines'][0]['name'] ?? 'Vaccine';

    // 3. Vaccination records, operational costs and book values
    $insertStmt = $conn->prepare("
        INSERT INTO vaccination_records
            (ANIMAL_ID, ITEM_ID, VACCINATION_DATE, VET_NAME, REMARKS, QUANTITY, UNIT_ID, VACCINE_COST, VACCINATION_COST, ADMINISTERED_BY,
             BATCH_ID, ACCT_TXN_ID, LOCATION_ID)
        VALUES (?, ?, ?, ?, ?, ?, NULL, ?, ?, ?, ?, ?, ?)");
    $opCostStmt = $conn->prepare("INSERT INTO operational_cost (animal_id, operation_cost, description, datetime_created) VALUES (?, ?, ?, ?)");

    $entries = [];
    $inserted_count = 0;
    foreach ($records as $i => $row) {
        $u = $posting['rows'][$i];
        $insertStmt->execute([$u['animal_id'], $vaccine_id, $date, $administered_by, $row['remarks'] ?? '', $u['qty'], $u['cost'],
            $service_fee, $administered_by, $batch_id, $posting['txn_id'], $u['location_id']]);
        // format: "Vaccine: {Supply Name} (Qty: {qty})"; same total as the record (VACCINE_COST + VACCINATION_COST)
        $desc = 'Vaccine: ' . $u['item_name'] . ' (Qty: ' . $u['qty'] . ')';
        $opCostStmt->execute([$u['animal_id'], round($u['cost'] + $service_fee, 2), $desc, $date]);
        $entries[] = ['animal_id' => $u['animal_id'], 'date' => $date, 'type' => 'vaccination', 'amount' => $u['cost'],
            'txn_id' => $posting['txn_id'], 'source_table' => 'vaccination_records', 'source_id' => $batch_id, 'notes' => $desc];
        $inserted_count++;
    }
    FarmBooks::addBookEntries($conn, $entries);

    // 4. Close out scheduled events
    $closed_count = 0;
    if (!empty($event_ids_str)) {
        $event_ids = array_values(array_filter(array_map('intval', explode(',', (string)$event_ids_str))));
        if (!empty($event_ids)) {
            $placeholders = implode(',', array_fill(0, count($event_ids), '?'));
            $closeStmt = $conn->prepare("UPDATE event_schedules SET STATUS = 'Done', COMPLETED_AT = NOW()
                                          WHERE EVENT_ID IN ($placeholders) AND STATUS = 'Pending'");
            $closeStmt->execute($event_ids);
            $closed_count = $closeStmt->rowCount();
        }
    }

    // 5. Audit log
    $audit_details = "Vaccinated $inserted_count animals with $supply_name. Total Qty: $total_qty_needed. Administered by: $administered_by. "
        . "Vaccine cost: " . number_format($posting['total'], 2) . " ({$posting['txn_no']}). Closed $closed_count event(s).";
    $conn->prepare("INSERT INTO audit_logs (USER_ID, USERNAME, ACTION_TYPE, TABLE_NAME, ACTION_DETAILS, IP_ADDRESS)
                    VALUES (?, ?, 'BATCH_VACCINATION', 'VACCINATION_RECORDS', ?, ?)")
         ->execute([$user_id, $username, $audit_details, $ip_address]);

    $conn->commit();
    echo json_encode([
        'success'       => true,
        'message'       => "Batch processed successfully. $closed_count event(s) marked as Done.",
        'closed_events' => $closed_count,
    ]);

} catch (Throwable $e) {
    if ($conn->inTransaction()) $conn->rollBack();
    if ($posting) {
        FarmBooks::undoQuietly([$posting['txn_id']], $e->getMessage());
    }
    if ($e instanceof PDOException) {
        error_log('[FarmSystem] addBatchVaccination: ' . $e->getMessage());
    }
    echo json_encode(['success' => false, 'message' => $e instanceof PDOException ? 'A database error occurred.' : $e->getMessage()]);
}
