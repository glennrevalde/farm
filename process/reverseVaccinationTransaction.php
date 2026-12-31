<?php
// process/reverseVaccinationTransaction.php
//
// Reverses a vaccination batch (all records of one date and time, Super Admin): the vaccines go back into the
// accounting inventory, the costs come off the animals' operational costs and book values, and the records are
// removed. The service fees are farm records only and simply go with the records.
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
            $where = "BATCH_ID IS NULL AND VACCINATION_DATE = ?";
            $whereParams = [$target_date];
        } else {
            $where = 'BATCH_ID = ?';
            $whereParams = [$batch_key];
        }
    } elseif ($target_date !== '') {
        $where = "VACCINATION_DATE = ?";
        $whereParams = [$target_date];
    } else {
        throw new Exception("No batch selected for reversal.");
    }

    $conn->beginTransaction();

    // 1. Every record of this date and time (locked)
    $batch_transactions = farm_lock_usage($conn, 'vaccination', $where, $whereParams);
    if (empty($batch_transactions)) {
        throw new Exception("Batch records not found or already reversed.");
    }
    $target_date = (string)$batch_transactions[0]['VACCINATION_DATE'];

    // 2. Operational costs and the records
    $deleteOp = $conn->prepare("DELETE FROM operational_cost WHERE animal_id = ? AND datetime_created = ? AND description LIKE 'Vaccin%'
                               ORDER BY op_cost_id DESC LIMIT 1");
    $restored_items = [];
    $animal_tags = [];
    foreach ($batch_transactions as $trans) {
        $deleteOp->execute([$trans['ANIMAL_ID'], $trans['VACCINATION_DATE']]);
        $restored_items[] = $trans['ITEM_NAME'];
        $animal_tags[] = $trans['TAG_NO'];
    }
    $conn->prepare("DELETE FROM vaccination_records WHERE $where")->execute($whereParams);

    // 3. The vaccines back into stock in the books; the animals' book values follow
    $res = farm_reverse_usage($conn, 'vaccination', $batch_transactions, "Vaccination batch $target_date reversed", 'VAC-' . date('YmdHis', strtotime($target_date)));

    // 4. Audit log
    $total_restored_count = count($batch_transactions);
    $summary = "Restored: " . implode(', ', array_unique($restored_items)) . " for Animals: " . implode(', ', array_unique(array_filter($animal_tags)))
             . ($res['txns'] ? ' (' . implode(', ', array_map([FarmBooks::class, 'txnNo'], $res['txns'])) . ')' : '');
    $conn->prepare("INSERT INTO audit_logs (USER_ID, USERNAME, ACTION_TYPE, TABLE_NAME, ACTION_DETAILS, IP_ADDRESS)
                    VALUES (?, ?, 'REVERSE_BATCH_VACCINE', 'VACCINATION_RECORDS', ?, ?)")
         ->execute([$user_id, $username, "Batch Reversal at $target_date. Removed $total_restored_count vaccination records. $summary", $ip]);

    $conn->commit();
    $res = null;    // committed: nothing to undo in the books
    echo json_encode([
        'success' => true,
        'message' => "Batch Reversal Successful! Removed $total_restored_count vaccination records and restored inventory.",
    ]);

} catch (Throwable $e) {
    // the farm side did not save: the stock put back in the books comes out again
    farm_undo_reversal($res ?? null, $e->getMessage());
    if (isset($conn) && $conn->inTransaction()) {
        $conn->rollBack();
    }
    if ($e instanceof PDOException) {
        error_log('[FarmSystem] reverseVaccinationTransaction: ' . $e->getMessage());
    }
    echo json_encode(['success' => false, 'message' => $e instanceof PDOException ? 'A database error occurred.' : $e->getMessage()]);
}
