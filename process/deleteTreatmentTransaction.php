<?php
// process/deleteTreatmentTransaction.php
//
// Deletes one treatment: the medicine goes back into the accounting inventory (the posting is voided when it
// was this treatment's alone, otherwise the quantity is returned at the cost it carried) and the cost comes off
// the animal's operational costs and book value.
if (session_status() === PHP_SESSION_NONE) session_start();
error_reporting(0);
ini_set('display_errors', 0);
require_once '../config/Connection.php';
require_once __DIR__ . '/../security/checkAccess.php';
require_once __DIR__ . '/../config/FarmBooks.php';
requireAccess(['medication']);

$user_id = !empty($_SESSION['user']['USER_ID']) ? $_SESSION['user']['USER_ID'] : null;
$username = $_SESSION['user']['FULL_NAME'] ?? 'System';
$ip_address = $_SERVER['REMOTE_ADDR'] ?? 'Unknown';

$redirect_page = '../views/medication.php';

if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    header("Location: $redirect_page");
    exit;
}

$tt_id = (int)($_POST['tt_id'] ?? 0);
if (!$tt_id) {
    header("Location: $redirect_page?status=error&msg=" . urlencode('Transaction ID is missing.'));
    exit;
}

try {
    $conn->beginTransaction();

    // 1. The treatment (locked)
    $row = farm_lock_usage($conn, 'medication', 'TT_ID = ?', [$tt_id])[0] ?? null;
    if (!$row) {
        throw new Exception("Transaction not found or already deleted.");
    }
    $qty = (float)$row['QUANTITY_USED'];
    $cost = (float)$row['TOTAL_COST'];
    $medicine_name = $row['ITEM_NAME'];
    $animal_tag = $row['TAG_NO'] ?? 'Unknown';

    // 2. The treatment and its operational cost. Edited records carry "... Ref: TT-[ID]"; others match the animal
    //    and the transaction date.
    $conn->prepare("DELETE FROM treatment_transactions WHERE TT_ID = ?")->execute([$tt_id]);
    $findOp = $conn->prepare("SELECT op_cost_id FROM operational_cost WHERE description LIKE ? LIMIT 1");
    $findOp->execute(["% Ref: TT-" . $tt_id]);
    $op_id = $findOp->fetchColumn();
    if (!$op_id && $cost > 0) {
        $findOp = $conn->prepare("SELECT op_cost_id FROM operational_cost
                                  WHERE animal_id = ? AND datetime_created = ? AND description LIKE 'Treatment:%'
                                    AND description NOT LIKE '%Ref: TT-%'
                                  ORDER BY (operation_cost = ?) DESC, op_cost_id ASC LIMIT 1");
        $findOp->execute([$row['ANIMAL_ID'], $row['TRANSACTION_DATE'], $cost]);
        $op_id = $findOp->fetchColumn();
    }
    if ($op_id) {
        $conn->prepare("DELETE FROM operational_cost WHERE op_cost_id = ?")->execute([$op_id]);
    }

    // 3. The medicine back into stock in the books; the animal's book value follows
    $res = farm_reverse_usage($conn, 'medication', [$row], "Treatment TT-$tt_id deleted (Tag $animal_tag)", $row['BATCH_ID'] ?: ('TT-' . $tt_id));

    // 4. Audit log
    $logDetails = "Deleted Treatment Transaction (ID: $tt_id, Animal: $animal_tag). Restored $qty of $medicine_name"
                . ($res['txns'] ? ' (' . implode(', ', array_map([FarmBooks::class, 'txnNo'], $res['txns'])) . ')' : '') . '.';
    $conn->prepare("INSERT INTO audit_logs (USER_ID, USERNAME, ACTION_TYPE, TABLE_NAME, ACTION_DETAILS, IP_ADDRESS)
                    VALUES (?, ?, 'DELETE_TREATMENT_TXN', 'TREATMENT_TRANSACTIONS', ?, ?)")
         ->execute([$user_id, $username, $logDetails, $ip_address]);

    $conn->commit();
    $res = null;    // committed: nothing to undo in the books
    header("Location: $redirect_page?status=success&msg=" . urlencode("Treatment transaction deleted and $medicine_name stock restored."));
    exit;

} catch (Throwable $e) {
    // the farm side did not save: the stock put back in the books comes out again
    farm_undo_reversal($res ?? null, $e->getMessage());
    if (isset($conn) && $conn->inTransaction()) {
        $conn->rollBack();
    }
    if ($e instanceof PDOException) {
        error_log('[FarmSystem] deleteTreatmentTransaction: ' . $e->getMessage());
    }
    $msg = $e instanceof PDOException ? 'A database error occurred.' : $e->getMessage();
    header("Location: $redirect_page?status=error&msg=" . urlencode('Error deleting transaction: ' . $msg));
    exit;
}
