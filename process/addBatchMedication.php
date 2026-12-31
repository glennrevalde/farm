<?php
// process/addBatchMedication.php
//
// Group medication: one treatment per record (animal, medicine, quantity) as one batch. The medicines come out
// of the accounting inventory at the animals' locations with one inventory adjustment (charged to Livestock);
// each treatment carries its share of the cost, which also goes on the animal's operational costs and book value.
header('Content-Type: application/json');

include '../config/Connection.php';
require_once __DIR__ . '/../security/checkAccess.php';
require_once __DIR__ . '/../config/FarmBooks.php';
requireAccess(['group_medication']);
include '../security/checkRole.php';
if (session_status() === PHP_SESSION_NONE) session_start();

$user_id    = !empty($_SESSION['user']['USER_ID'])   ? $_SESSION['user']['USER_ID']   : 1;
$username   = $_SESSION['user']['FULL_NAME']         ?? 'System';
$ip_address = $_SERVER['REMOTE_ADDR']                ?? 'Unknown';

$posting = null;
try {
    $input = json_decode(file_get_contents('php://input'), true);
    if (!$input) throw new Exception("Invalid data received.");

    $date            = str_replace('T', ' ', trim((string)($input['date'] ?? '')));
    if ($date === '') $date = date('Y-m-d H:i:s');
    if (strlen($date) == 16) $date .= ':00';
    if (strtotime($date) === false) throw new Exception("Invalid date.");
    $administered_by = $input['administered_by'] ?? 'Unspecified';
    $records         = $input['records']         ?? [];
    $event_ids_str   = $input['event_ids']       ?? '';

    if (empty($records) || !is_array($records)) throw new Exception("No records to process.");

    // 1. One use per record
    $uses = [];
    foreach (array_values($records) as $i => $row) {
        $iid = (int)($row['item_id'] ?? 0);
        $aid = (int)($row['animal_id'] ?? 0);
        $qty = farm_use_qty('medication', $row['quantity'] ?? 0);
        if (!$iid) throw new Exception("Missing medication for one or more entries.");
        if (!$aid) throw new Exception("Missing animal for one or more entries.");
        if ($qty <= 0) throw new Exception("Quantity must be greater than 0.");
        $uses[$i] = ['animal_id' => $aid, 'item_id' => $iid, 'qty' => $qty];
    }
    $records = array_values($records);

    $batch_id = uniqid('MEDB-', true);
    $conn->beginTransaction();

    // 2. Take the medicines out of stock (books)
    $posting = FarmBooks::useOnAnimals($conn, 'medication', $uses, $date, "Group medication: " . count($uses) . " treatment(s)", $batch_id);

    // 3. Treatments, operational costs and book values
    $insertStmt = $conn->prepare("
        INSERT INTO treatment_transactions
            (ANIMAL_ID, ITEM_ID, TRANSACTION_DATE, QUANTITY_USED, REMARKS, TOTAL_COST, DOSAGE, ADMINISTERED_BY, BATCH_ID, ACCT_TXN_ID, LOCATION_ID)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)");
    $opCostStmt = $conn->prepare("INSERT INTO operational_cost (animal_id, operation_cost, description, datetime_created) VALUES (?, ?, ?, ?)");

    $entries = [];
    $inserted_count = 0;
    foreach ($records as $i => $row) {
        $u = $posting['rows'][$i];
        $insertStmt->execute([$u['animal_id'], $u['item_id'], $date, $u['qty'], $row['remarks'] ?? '', $u['cost'],
            $row['dosage'] ?? '', $administered_by, $batch_id, $posting['txn_id'], $u['location_id']]);
        // format: "Treatment: {Supply Name} (Qty: {qty})"
        $desc = 'Treatment: ' . $u['item_name'] . ' (Qty: ' . $u['qty'] . ')';
        $opCostStmt->execute([$u['animal_id'], $u['cost'], $desc, $date]);
        $entries[] = ['animal_id' => $u['animal_id'], 'date' => $date, 'type' => 'medication', 'amount' => $u['cost'],
            'txn_id' => $posting['txn_id'], 'source_table' => 'treatment_transactions', 'source_id' => $batch_id, 'notes' => $desc];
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
    $audit_details = "Processed $inserted_count medication records. Administered by: $administered_by. Date: $date. "
        . "Cost: " . number_format($posting['total'], 2) . " ({$posting['txn_no']}). Closed $closed_count event(s).";
    $conn->prepare("INSERT INTO audit_logs (USER_ID, USERNAME, ACTION_TYPE, TABLE_NAME, ACTION_DETAILS, IP_ADDRESS)
                    VALUES (?, ?, 'BATCH_MEDICATION', 'TREATMENT_TRANSACTIONS', ?, ?)")
         ->execute([$user_id, $username, $audit_details, $ip_address]);

    $conn->commit();
    echo json_encode([
        'success'       => true,
        'message'       => "Successfully processed $inserted_count treatments. $closed_count event(s) marked as Done.",
        'closed_events' => $closed_count,
    ]);

} catch (Throwable $e) {
    if ($conn->inTransaction()) $conn->rollBack();
    if ($posting) {
        FarmBooks::undoQuietly([$posting['txn_id']], $e->getMessage());
    }
    if ($e instanceof PDOException) {
        error_log('[FarmSystem] addBatchMedication: ' . $e->getMessage());
    }
    echo json_encode(['success' => false, 'message' => $e instanceof PDOException ? 'A database error occurred.' : $e->getMessage()]);
}
