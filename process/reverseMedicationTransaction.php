<?php
// process/reverseMedicationTransaction.php
//
// Reverses a medication batch (all treatments of one date and time, Super Admin): the medicines go back into
// the accounting inventory, the costs come off the animals' operational costs and book values, and the
// treatments are removed.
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
    // the batch: its batch id (group entries), or the date and time of a record made without one (single entries and
    // records from before batch ids); batch_date alone (older callers) still means every record of that date and time
    $batch_key = trim((string)($_POST['batch_key'] ?? ''));
    $target_date = trim((string)($_POST['batch_date'] ?? ''));
    if ($batch_key !== '') {
        if (strpos($batch_key, 'date:') === 0) {
            $target_date = substr($batch_key, 5);
            $where = "BATCH_ID IS NULL AND TRANSACTION_DATE = ?";
            $whereParams = [$target_date];
        } else {
            $where = 'BATCH_ID = ?';
            $whereParams = [$batch_key];
        }
    } elseif ($target_date !== '') {
        $where = "TRANSACTION_DATE = ?";
        $whereParams = [$target_date];
    } else {
        throw new Exception("No batch selected for reversal.");
    }

    $conn->beginTransaction();

    // 1. The batch (locked)
    $batch = farm_lock_usage($conn, 'medication', $where, $whereParams);
    if (empty($batch)) {
        throw new Exception("Batch records not found or already reversed.");
    }
    $target_date = (string)$batch[0]['TRANSACTION_DATE'];

    // 2. Operational costs ("Treatment: {Name} (Qty: {qty})", see addTreatmentTransaction / addBatchMedication) and the treatments
    $deleteOp = $conn->prepare("DELETE FROM operational_cost WHERE animal_id = ? AND datetime_created = ? AND description LIKE 'Treatment:%'
                               ORDER BY op_cost_id DESC LIMIT 1");
    $restored_items = [];
    $animal_tags = [];
    foreach ($batch as $row) {
        $deleteOp->execute([$row['ANIMAL_ID'], $row['TRANSACTION_DATE']]);
        $restored_items[] = $row['ITEM_NAME'];
        $animal_tags[] = $row['TAG_NO'];
    }
    $conn->prepare("DELETE FROM treatment_transactions WHERE $where")->execute($whereParams);

    // 3. The medicines back into stock in the books; the animals' book values follow
    $res = farm_reverse_usage($conn, 'medication', $batch, "Medication batch $target_date reversed", 'MED-' . date('YmdHis', strtotime($target_date)));

    // 4. Audit log
    $summary = "Restored: " . implode(', ', array_unique($restored_items)) . " for Animals: " . implode(', ', array_unique(array_filter($animal_tags)))
             . ($res['txns'] ? ' (' . implode(', ', array_map([FarmBooks::class, 'txnNo'], $res['txns'])) . ')' : '');
    $conn->prepare("INSERT INTO audit_logs (USER_ID, USERNAME, ACTION_TYPE, TABLE_NAME, ACTION_DETAILS, IP_ADDRESS) VALUES (?, ?, 'REVERSE_BATCH_MED', 'TREATMENT_TRANSACTIONS', ?, ?)")
         ->execute([$user_id, $username, "Batch Reversed ($target_date). $summary", $ip]);

    $conn->commit();
    $res = null;    // committed: nothing to undo in the books
    echo json_encode(['success' => true, 'message' => "Successfully reversed batch from $target_date (" . count($batch) . " records restored)."]);

} catch (Throwable $e) {
    // the farm side did not save: the stock put back in the books comes out again
    farm_undo_reversal($res ?? null, $e->getMessage());
    if (isset($conn) && $conn->inTransaction()) $conn->rollBack();
    if ($e instanceof PDOException) {
        error_log('[FarmSystem] reverseMedicationTransaction: ' . $e->getMessage());
    }
    echo json_encode(['success' => false, 'message' => $e instanceof PDOException ? 'A database error occurred.' : $e->getMessage()]);
}
