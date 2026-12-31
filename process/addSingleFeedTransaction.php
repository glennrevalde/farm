<?php
// process/addSingleFeedTransaction.php
//
// Feeds one animal, or every active animal of a pen ("Bulk by Pen"), with one feed.
// The feed comes out of the accounting inventory at the animals' location (one inventory adjustment that
// charges Livestock); each animal's share of its cost is recorded on the feeding row and on its book value.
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
    $animal_id = (int)($_POST['animal_id'] ?? 0);
    $pen_id = (int)($_POST['pen_id'] ?? 0); // "Bulk by Pen" mode sends only the pen
    $feed_id = (int)($_POST['feed_id'] ?? 0); // inventory item (accounting)
    $qty_kg = farm_use_qty('feed', $_POST['qty_per_head'] ?? 0);
    $trans_date = str_replace('T', ' ', trim($_POST['transaction_date'] ?? ''));
    if (strlen($trans_date) == 16) { $trans_date .= ':00'; }

    if ((!$animal_id && !$pen_id) || !$feed_id) throw new Exception("Missing Animal or Feed ID.");
    if ($qty_kg <= 0) throw new Exception("Quantity must be greater than 0 kg.");
    if ($trans_date === '' || strtotime($trans_date) === false) throw new Exception("Transaction date is required.");

    // 2. Animals
    if ($animal_id) {
        $stmt = $conn->prepare("SELECT ANIMAL_ID, TAG_NO, CURRENT_STATUS FROM animal_records WHERE ANIMAL_ID = ? AND IS_ACTIVE = 1");
        $stmt->execute([$animal_id]);
    } else {
        // Whole pen: same filter as the pen head count shown on the page (getHierarchyPlaceData get_pen_details)
        $stmt = $conn->prepare("SELECT ANIMAL_ID, TAG_NO, CURRENT_STATUS FROM animal_records WHERE PEN_ID = ? AND IS_ACTIVE = 1 AND CURRENT_STATUS = 'Active'");
        $stmt->execute([$pen_id]);
    }
    $animals = $stmt->fetchAll(PDO::FETCH_ASSOC);
    if (!$animals) throw new Exception($animal_id ? "Animal not found or inactive." : "No active animals found in this pen.");
    $animal = $animals[0];
    $animal_count = count($animals);
    $total_qty = $qty_kg * $animal_count;

    $batch_id = uniqid('SGL-', true);
    $conn->beginTransaction();

    // 3. Take the feed out of stock (books), each animal getting its share of the cost
    $uses = [];
    foreach ($animals as $a) {
        $uses[(int)$a['ANIMAL_ID']] = ['animal_id' => (int)$a['ANIMAL_ID'], 'item_id' => $feed_id, 'qty' => $qty_kg];
    }
    $memo = $animal_id ? "Feeding: Tag {$animal['TAG_NO']}" : "Feeding: Pen #$pen_id ($animal_count animals)";
    $posting = FarmBooks::useOnAnimals($conn, 'feed', $uses, $trans_date, $memo, $batch_id);
    $feed_name = $posting['lines'][0]['name'] ?? 'Feed';

    // 4. Farm records
    $stmtFeed = $conn->prepare("INSERT INTO feed_transactions
                (FEED_ID, ANIMAL_ID, TRANSACTION_DATE, QUANTITY_KG, TRANSACTION_COST, REMARKS, BATCH_ID, ACCT_TXN_ID, LOCATION_ID)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)");
    $stmtOp = $conn->prepare("INSERT INTO operational_cost (animal_id, operation_cost, description, datetime_created) VALUES (?, ?, ?, ?)");
    $opDescription = "Feed: " . $feed_name . " (" . number_format($qty_kg, 2) . "kg)";
    $entries = [];
    foreach ($animals as $a) {
        $u = $posting['rows'][(int)$a['ANIMAL_ID']];
        $remarks = ($animal_id ? "Individual Feeding: Tag " : "Pen Feeding: Tag ") . $a['TAG_NO'];
        $stmtFeed->execute([$feed_id, $a['ANIMAL_ID'], $trans_date, $qty_kg, $u['cost'], $remarks, $batch_id, $posting['txn_id'], $u['location_id']]);
        if ($u['cost'] > 0) {
            $stmtOp->execute([$a['ANIMAL_ID'], $u['cost'], $opDescription, $trans_date]);
        }
        $entries[] = ['animal_id' => $a['ANIMAL_ID'], 'date' => $trans_date, 'type' => 'feed', 'amount' => $u['cost'],
            'txn_id' => $posting['txn_id'], 'source_table' => 'feed_transactions', 'source_id' => $batch_id, 'notes' => $opDescription];
    }
    FarmBooks::addBookEntries($conn, $entries);

    // 5. Audit Log
    $log_details = $animal_id
        ? "Fed Animal {$animal['TAG_NO']} with $qty_kg kg of {$feed_name}. Cost: " . number_format($posting['total'], 2) . " ({$posting['txn_no']})"
        : "Fed $animal_count animals in Pen #$pen_id with $qty_kg kg/head of {$feed_name} (Total: $total_qty kg). Cost: " . number_format($posting['total'], 2) . " ({$posting['txn_no']})";
    $audit = $conn->prepare("INSERT INTO audit_logs (USER_ID, USERNAME, ACTION_TYPE, TABLE_NAME, ACTION_DETAILS, IP_ADDRESS)
                             VALUES (?, ?, 'SINGLE_FEED', 'FEED_TRANSACTIONS', ?, ?)");
    $audit->execute([$user_id, $username, $log_details, $ip]);

    $conn->commit();

    echo json_encode([
        'success' => true,
        'message' => $animal_id ? "Successfully fed Tag {$animal['TAG_NO']}!" : "Successfully fed $animal_count animals!"
    ]);

} catch (Throwable $e) {
    if ($conn->inTransaction()) {
        $conn->rollBack();
    }
    if ($posting) {
        FarmBooks::undoQuietly([$posting['txn_id']], $e->getMessage());
    }
    if ($e instanceof PDOException) {
        error_log('[FarmSystem] addSingleFeedTransaction: ' . $e->getMessage());
    }
    echo json_encode([
        'success' => false,
        'message' => $e instanceof PDOException ? 'A database error occurred.' : $e->getMessage()
    ]);
}
