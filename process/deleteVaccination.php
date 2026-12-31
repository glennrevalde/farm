<?php
// process/deleteVaccination.php
//
// Deletes one vaccination: the vaccine goes back into the accounting inventory (the posting is voided when it was
// this record's alone, otherwise the quantity is returned at the cost it carried); the cost comes off the
// animal's operational costs and book value.
if (session_status() === PHP_SESSION_NONE) session_start();
header('Content-Type: application/json');
error_reporting(0);
ini_set('display_errors', 0);
include '../config/Connection.php';
require_once __DIR__ . '/../security/checkAccess.php';
require_once __DIR__ . '/../config/FarmBooks.php';
requireAccess(['vaccination']);

$user_id = !empty($_SESSION['user']['USER_ID']) ? $_SESSION['user']['USER_ID'] : null;
$username = $_SESSION['user']['FULL_NAME'] ?? 'System';
$ip_address = $_SERVER['REMOTE_ADDR'] ?? 'Unknown';

if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    echo json_encode(['success' => false, 'message' => 'Invalid request method.']);
    exit;
}

try {
    $vaccination_id = (int)($_POST['vaccination_id'] ?? 0);
    if (!$vaccination_id) {
        throw new Exception('Vaccination ID is missing.');
    }

    $conn->beginTransaction();

    // 1. The record (locked)
    $row = farm_lock_usage($conn, 'vaccination', 'VACCINATION_ID = ?', [$vaccination_id])[0] ?? null;
    if (!$row) {
        throw new Exception("Vaccination record not found or already deleted.");
    }
    $qty = (float)$row['QUANTITY'];
    $animal_tag = $row['TAG_NO'] ?? 'Unknown';
    $vaccine_name = $row['ITEM_NAME'];

    // 2. The record and its operational cost (edited records carry "... Ref: VR-[ID]"; others match the animal and date)
    $conn->prepare("DELETE FROM vaccination_records WHERE VACCINATION_ID = ?")->execute([$vaccination_id]);
    $findOp = $conn->prepare("SELECT op_cost_id FROM operational_cost WHERE description LIKE ? LIMIT 1");
    $findOp->execute(["% Ref: VR-" . $vaccination_id]);
    $op_id = $findOp->fetchColumn();
    $op_cost = round((float)$row['VACCINATION_COST'] + (float)$row['VACCINE_COST'], 2);
    if (!$op_id && $op_cost > 0) {
        $findOp = $conn->prepare("SELECT op_cost_id FROM operational_cost
                                  WHERE animal_id = ? AND datetime_created = ? AND description LIKE 'Vaccin%'
                                    AND description NOT LIKE '%Ref: VR-%'
                                  ORDER BY (operation_cost = ?) DESC, op_cost_id ASC LIMIT 1");
        $findOp->execute([$row['ANIMAL_ID'], $row['VACCINATION_DATE'], $op_cost]);
        $op_id = $findOp->fetchColumn();
    }
    if ($op_id) {
        $conn->prepare("DELETE FROM operational_cost WHERE op_cost_id = ?")->execute([$op_id]);
    }

    // 3. The vaccine back into stock in the books; the animal's book value follows
    $res = farm_reverse_usage($conn, 'vaccination', [$row], "Vaccination VR-$vaccination_id deleted (Tag $animal_tag)", $row['BATCH_ID'] ?: ('VR-' . $vaccination_id));

    // 4. Audit log
    $logDetails = "Deleted Vaccination Record (ID: $vaccination_id) for Animal $animal_tag. Restored $qty of $vaccine_name"
                . ($res['txns'] ? ' (' . implode(', ', array_map([FarmBooks::class, 'txnNo'], $res['txns'])) . ')' : '') . '.';
    $conn->prepare("INSERT INTO audit_logs (USER_ID, USERNAME, ACTION_TYPE, TABLE_NAME, ACTION_DETAILS, IP_ADDRESS)
                    VALUES (?, ?, 'DELETE_VACCINATION', 'VACCINATION_RECORDS', ?, ?)")
         ->execute([$user_id, $username, $logDetails, $ip_address]);

    $conn->commit();
    $res = null;    // committed: nothing to undo in the books
    echo json_encode(['success' => true, 'message' => "Record deleted and $vaccine_name stock restored."]);

} catch (Throwable $e) {
    // the farm side did not save: the stock put back in the books comes out again
    farm_undo_reversal($res ?? null, $e->getMessage());
    if (isset($conn) && $conn->inTransaction()) {
        $conn->rollBack();
    }
    if ($e instanceof PDOException) {
        error_log('[FarmSystem] deleteVaccination: ' . $e->getMessage());
    }
    echo json_encode(['success' => false, 'message' => 'Delete Failed: ' . ($e instanceof PDOException ? 'A database error occurred.' : $e->getMessage())]);
}
