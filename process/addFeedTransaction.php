<?php
// process/addFeedTransaction.php
//
// Group feeding: one or more feeds for the selected animals, as one batch.
// The feeds come out of the accounting inventory at the animals' locations with one inventory adjustment
// (charged to Livestock); each animal's share of each feed's cost is recorded on its feeding row and book value.
if (session_status() === PHP_SESSION_NONE) session_start();
header('Content-Type: application/json');
require_once '../config/Connection.php';
require_once __DIR__ . '/../security/checkAccess.php';
require_once __DIR__ . '/../config/FarmBooks.php';
requireAccess(['feeding']);

$user_id = $_SESSION['user']['USER_ID'] ?? null;
$username = $_SESSION['user']['FULL_NAME'] ?? 'System';
$ip = $_SERVER['REMOTE_ADDR'] ?? '';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    echo json_encode(['success' => false, 'message' => 'Invalid Request']); exit;
}

$posting = null;
try {
    // 1. Inputs
    $animal_ids = array_values(array_unique(array_filter(array_map('intval', (array)($_POST['animal_ids'] ?? [])))));
    $feeds = json_decode($_POST['feeds'] ?? '[]', true);
    if (!is_array($feeds)) $feeds = [];

    $raw_date = $_POST['transaction_date'] ?? date('Y-m-d H:i');
    $trans_date = str_replace('T', ' ', $raw_date);
    if (strlen($trans_date) == 16) { $trans_date .= ':00'; }
    if (strtotime($trans_date) === false) throw new Exception("Invalid transaction date.");

    if (empty($animal_ids)) throw new Exception("No animals selected.");
    if (empty($feeds)) throw new Exception("No feeds selected.");

    // 2. Animals (tags and pens for the remarks)
    $placeholders = implode(',', array_fill(0, count($animal_ids), '?'));
    $stmt = $conn->prepare("
        SELECT a.ANIMAL_ID, a.TAG_NO, p.PEN_NAME
        FROM animal_records a
        LEFT JOIN pens p ON a.PEN_ID = p.PEN_ID
        WHERE a.ANIMAL_ID IN ($placeholders)
    ");
    $stmt->execute($animal_ids);
    $animals = $stmt->fetchAll(PDO::FETCH_ASSOC);
    $animal_count = count($animals);
    if ($animal_count === 0) throw new Exception("Selected animals were not found.");

    $unique_pens = array_unique(array_column($animals, 'PEN_NAME'));
    $pen_names_str = implode(', ', array_filter($unique_pens));
    if (empty($pen_names_str)) $pen_names_str = 'Various / Unassigned';

    // 3. One row per animal and feed
    $uses = [];
    $perHead = [];
    foreach ($feeds as $feed_item) {
        $feed_id = (int)($feed_item['feed_id'] ?? 0);
        $qty_per_head = farm_use_qty('feed', $feed_item['qty_per_head'] ?? 0);
        if (!$feed_id || $qty_per_head <= 0) continue;
        $perHead[$feed_id] = round(($perHead[$feed_id] ?? 0) + $qty_per_head, 3);
    }
    if (!$perHead) throw new Exception("No valid feed quantities were processed.");
    foreach ($perHead as $feed_id => $qty_per_head) {
        foreach ($animals as $a) {
            $uses[$feed_id . ':' . $a['ANIMAL_ID']] = ['animal_id' => (int)$a['ANIMAL_ID'], 'item_id' => $feed_id, 'qty' => $qty_per_head];
        }
    }

    $batch_id = uniqid('BATCH-', true);
    $conn->beginTransaction();

    // 4. Take the feeds out of stock (books)
    $posting = FarmBooks::useOnAnimals($conn, 'feed', $uses, $trans_date, "Bulk feeding: Pens ($pen_names_str), $animal_count animals", $batch_id);

    // 5. Farm records
    $insertTransStmt = $conn->prepare("INSERT INTO feed_transactions
        (FEED_ID, ANIMAL_ID, TRANSACTION_DATE, QUANTITY_KG, TRANSACTION_COST, REMARKS, BATCH_ID, ACCT_TXN_ID, LOCATION_ID)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)");
    $opCostStmt = $conn->prepare("INSERT INTO operational_cost (animal_id, operation_cost, description, datetime_created) VALUES (?, ?, ?, ?)");
    $remarks = "Bulk Feed: Pens ($pen_names_str)";
    $entries = [];
    $feed_names_used = [];
    $total_kg = 0;
    foreach ($posting['rows'] as $u) {
        $op_description = "Feed: " . $u['item_name'] . " (" . $u['qty'] . "kg)";
        $insertTransStmt->execute([$u['item_id'], $u['animal_id'], $trans_date, $u['qty'], $u['cost'], $remarks, $batch_id, $posting['txn_id'], $u['location_id']]);
        if ($u['cost'] > 0) {
            $opCostStmt->execute([$u['animal_id'], $u['cost'], $op_description, $trans_date]);
        }
        $entries[] = ['animal_id' => $u['animal_id'], 'date' => $trans_date, 'type' => 'feed', 'amount' => $u['cost'],
            'txn_id' => $posting['txn_id'], 'source_table' => 'feed_transactions', 'source_id' => $batch_id, 'notes' => $op_description];
        $feed_names_used[$u['item_name']] = true;
        $total_kg += $u['qty'];
    }
    FarmBooks::addBookEntries($conn, $entries);

    // 6. Audit Log
    $feed_list_str = implode(', ', array_keys($feed_names_used));
    $audit_msg = "Bulk Feeding (Batch: $batch_id) for Pens: '$pen_names_str'. Feeds applied: [$feed_list_str]. Fed $animal_count animals. "
               . "Total Inventory Deducted: $total_kg kg. Cost: " . number_format($posting['total'], 2) . " ({$posting['txn_no']}).";
    $audit = $conn->prepare("INSERT INTO audit_logs (USER_ID, USERNAME, ACTION_TYPE, TABLE_NAME, ACTION_DETAILS, IP_ADDRESS) VALUES (?, ?, 'BULK_FEED', 'FEED_TRANSACTIONS', ?, ?)");
    $audit->execute([$user_id, $username, $audit_msg, $ip]);

    $conn->commit();
    echo json_encode(['success' => true, 'message' => "Successfully fed $animal_count animals! Total: $total_kg kg distributed."]);

} catch (Throwable $e) {
    if ($conn->inTransaction()) $conn->rollBack();
    if ($posting) {
        FarmBooks::undoQuietly([$posting['txn_id']], $e->getMessage());
    }
    if ($e instanceof PDOException) {
        error_log('[FarmSystem] addFeedTransaction: ' . $e->getMessage());
    }
    echo json_encode(['success' => false, 'message' => $e instanceof PDOException ? 'A database error occurred.' : $e->getMessage()]);
}
