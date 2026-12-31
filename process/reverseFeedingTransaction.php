<?php
// process/reverseFeedingTransaction.php
//
// Reverses a whole feeding batch (Super Admin): the feed goes back into the accounting inventory (the
// posting is voided), the cost comes off the animals' book values, and the feeding rows are removed.
if (session_status() === PHP_SESSION_NONE) session_start();
header('Content-Type: application/json');
require_once '../config/Connection.php';
require_once __DIR__ . '/../security/checkAccess.php';
require_once __DIR__ . '/../config/FarmBooks.php';
requireSuperAdmin();

$user_id = $_SESSION['user']['USER_ID'] ?? 1;
$username = $_SESSION['user']['FULL_NAME'] ?? 'System';
$ip = $_SERVER['REMOTE_ADDR'] ?? '';

try {
    if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
        throw new Exception("Invalid Request Method.");
    }
    $batch_id = trim((string)($_POST['batch_id'] ?? ''));
    if ($batch_id === '') {
        throw new Exception("No Batch ID provided for reversal.");
    }

    $conn->beginTransaction();

    // 1. Lock the batch (a second concurrent reversal then finds nothing)
    $stmt = $conn->prepare("SELECT * FROM feed_transactions WHERE BATCH_ID = ? FOR UPDATE");
    $stmt->execute([$batch_id]);
    $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);
    if (!$rows) {
        throw new Exception("Batch ID {$batch_id} not found or already reversed.");
    }
    $restore_qty = array_sum(array_map(fn($r) => (float)$r['QUANTITY_KG'], $rows));

    // 2. Remove the feeding cost booked on each animal, then the records
    $deleteOp = $conn->prepare("DELETE FROM operational_cost
                                WHERE animal_id = ? AND datetime_created = ? AND operation_cost = ? AND description LIKE 'Feed:%'
                                ORDER BY op_cost_id DESC LIMIT 1");
    foreach ($rows as $r) {
        if ((float)$r['TRANSACTION_COST'] > 0) {
            $deleteOp->execute([$r['ANIMAL_ID'], $r['TRANSACTION_DATE'], $r['TRANSACTION_COST']]);
        }
    }
    $conn->prepare("DELETE FROM feed_transactions WHERE BATCH_ID = ?")->execute([$batch_id]);

    // 3. Feed back into stock in the books; the animals' book values follow
    $res = farm_reverse_usage($conn, 'feed', $rows, "Feeding batch $batch_id reversed", $batch_id);

    // 4. Audit Log
    $details = "Reversed Feeding Batch: $batch_id. Restored " . farm_qty($restore_qty, 'kg') . " to the inventory"
             . ($res['txns'] ? ' (' . implode(', ', array_map([FarmBooks::class, 'txnNo'], $res['txns'])) . ')' : '') . '.';
    $audit = $conn->prepare("INSERT INTO audit_logs (USER_ID, USERNAME, ACTION_TYPE, TABLE_NAME, ACTION_DETAILS, IP_ADDRESS)
                             VALUES (?, ?, 'REVERSE_FEED', 'FEED_TRANSACTIONS', ?, ?)");
    $audit->execute([$user_id, $username, $details, $ip]);

    $conn->commit();
    $res = null;    // committed: nothing to undo in the books
    echo json_encode([
        'success' => true,
        'message' => "Batch {$batch_id} reversed! Restored " . number_format($restore_qty, 2) . "kg to inventory."
    ]);

} catch (Throwable $e) {
    // the farm side did not save: the stock put back in the books comes out again
    farm_undo_reversal($res ?? null, $e->getMessage());
    if (isset($conn) && $conn->inTransaction()) {
        $conn->rollBack();
    }
    if ($e instanceof PDOException) {
        error_log('[FarmSystem] reverseFeedingTransaction: ' . $e->getMessage());
    }
    echo json_encode(['success' => false, 'message' => $e instanceof PDOException ? 'A database error occurred.' : $e->getMessage()]);
}
