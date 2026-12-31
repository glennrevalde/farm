<?php
// process/editTreatmentTransaction.php
//
// Edits one treatment. In the books the old quantity goes back into stock at the cost it carried and the new
// quantity is taken out at the animal's location (FarmBooks::editUse); the treatment, its operational cost and
// the book values of the animals follow.
if (session_status() === PHP_SESSION_NONE) session_start();
header('Content-Type: application/json');
error_reporting(0);
ini_set('display_errors', 0);

include '../config/Connection.php';
require_once __DIR__ . '/../security/checkAccess.php';
require_once __DIR__ . '/../config/FarmBooks.php';
requireAccess(['medication']);

$user_id = !empty($_SESSION['user']['USER_ID']) ? $_SESSION['user']['USER_ID'] : null;
$username = $_SESSION['user']['FULL_NAME'] ?? 'System';
$ip_address = $_SERVER['REMOTE_ADDR'] ?? 'Unknown';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    echo json_encode(['success' => false, 'message' => 'Invalid request method.']);
    exit;
}

$edit = null;
try {
    $tt_id        = (int)($_POST['tt_id'] ?? 0);
    $animal_id    = (int)($_POST['animal_id'] ?? 0);
    $supply_id    = (int)($_POST['item_id'] ?? 0);   // inventory item (accounting)
    $dosage       = trim((string)($_POST['dosage'] ?? ''));
    $new_qty_used = farm_use_qty('medication', $_POST['quantity_used'] ?? 0);
    $trans_date   = str_replace('T', ' ', trim((string)($_POST['transaction_date'] ?? '')));
    if ($trans_date === '') $trans_date = date('Y-m-d H:i:s');
    if (strlen($trans_date) == 16) $trans_date .= ':00';
    $remarks      = trim((string)($_POST['remarks'] ?? ''));

    if (!$tt_id || !$animal_id || !$supply_id || $new_qty_used <= 0) {
        throw new Exception('Invalid input details. All fields are required and quantity must be positive.');
    }
    if (strtotime($trans_date) === false) {
        throw new Exception('Invalid transaction date.');
    }

    $conn->beginTransaction();

    // 1. The treatment as it is now (locked)
    $st = $conn->prepare("SELECT * FROM treatment_transactions WHERE TT_ID = ? FOR UPDATE");
    $st->execute([$tt_id]);
    $old = $st->fetch(PDO::FETCH_ASSOC);
    if (!$old) {
        throw new Exception('Transaction record not found.');
    }
    $tag = $conn->prepare("SELECT TAG_NO FROM animal_records WHERE ANIMAL_ID = ?");
    $tag->execute([$animal_id]);
    $animal_tag = $tag->fetchColumn();
    if ($animal_tag === false) {
        throw new Exception('Animal not found.');
    }

    // 2. The books: old quantity back into stock, new quantity out
    $ref = $old['BATCH_ID'] ?: ('TT-' . $tt_id);
    $edit = FarmBooks::editUse($conn, 'medication', $old,
        ['animal_id' => $animal_id, 'item_id' => $supply_id, 'qty' => $new_qty_used, 'date' => $trans_date],
        "Treatment (edited): Tag $animal_tag", $ref);
    $u = $edit['row'];
    $medicine_name = $u['item_name'];
    $new_txn_cost = (float)$u['cost'];

    // 3. The treatment
    $conn->prepare("UPDATE treatment_transactions
                       SET ANIMAL_ID = ?, ITEM_ID = ?, DOSAGE = ?, QUANTITY_USED = ?, TOTAL_COST = ?, TRANSACTION_DATE = ?,
                           REMARKS = ?, DATE_UPDATED = NOW(), ACCT_TXN_ID = ?, LOCATION_ID = ?, LEGACY_ITEM_ID = NULL
                     WHERE TT_ID = ?")
         ->execute([$animal_id, $supply_id, $dosage, $new_qty_used, $new_txn_cost, $trans_date, $remarks,
                    $edit['post']['txn_id'], $u['location_id'], $tt_id]);

    // 4. Operational cost: records already edited carry "... Ref: TT-[ID]"; the others are found by the old animal
    //    and date ("Treatment: [Name] (Qty: [Qty])", datetime_created = transaction date)
    $checkOp = $conn->prepare("SELECT op_cost_id FROM operational_cost WHERE description LIKE ? LIMIT 1");
    $checkOp->execute(["% Ref: TT-" . $tt_id]);
    $op_id = $checkOp->fetchColumn();
    if (!$op_id && (float)$old['TOTAL_COST'] > 0) {
        $findOp = $conn->prepare("SELECT op_cost_id FROM operational_cost
                                  WHERE animal_id = ? AND datetime_created = ? AND description LIKE 'Treatment:%'
                                    AND description NOT LIKE '%Ref: TT-%'
                                  ORDER BY (operation_cost = ?) DESC, op_cost_id ASC LIMIT 1");
        $findOp->execute([$old['ANIMAL_ID'], $old['TRANSACTION_DATE'], $old['TOTAL_COST']]);
        $op_id = $findOp->fetchColumn();
    }
    $new_op_desc = "Treatment: " . $medicine_name . " (Qty: " . $new_qty_used . ") Ref: TT-" . $tt_id;
    if ($op_id) {
        $conn->prepare("UPDATE operational_cost SET animal_id = ?, operation_cost = ?, description = ?, datetime_created = ? WHERE op_cost_id = ?")
             ->execute([$animal_id, $new_txn_cost, $new_op_desc, $trans_date, $op_id]);
    } elseif ($new_txn_cost > 0) {
        $conn->prepare("INSERT INTO operational_cost (animal_id, operation_cost, description, datetime_created) VALUES (?, ?, ?, ?)")
             ->execute([$animal_id, $new_txn_cost, $new_op_desc, $trans_date]);
    }

    // 5. Book values: the old cost off the old animal, the new cost on the new one
    FarmBooks::addBookEntries($conn, [
        ['animal_id' => (int)$old['ANIMAL_ID'], 'date' => null, 'type' => 'reversal', 'amount' => -$edit['old_amount'],
         'txn_id' => $edit['returned']['txn_id'], 'source_table' => 'treatment_transactions', 'source_id' => $ref, 'notes' => 'Treatment edited (TT-' . $tt_id . ')'],
        ['animal_id' => $animal_id, 'date' => $trans_date, 'type' => 'medication', 'amount' => $new_txn_cost,
         'txn_id' => $edit['post']['txn_id'], 'source_table' => 'treatment_transactions', 'source_id' => $ref, 'notes' => $new_op_desc],
    ]);

    // 6. Audit log
    $cost_display = number_format($new_txn_cost, 2);
    $logDetails = "Edited Treatment (ID: $tt_id). Animal: $animal_tag. Item: $medicine_name. Qty: " . (float)$old['QUANTITY_USED'] . " -> $new_qty_used. Cost: ₱$cost_display"
                . " ({$edit['post']['txn_no']}" . ($edit['returned']['txn_no'] ? ", returned {$edit['returned']['txn_no']}" : '') . ")";
    $conn->prepare("INSERT INTO audit_logs (USER_ID, USERNAME, ACTION_TYPE, TABLE_NAME, ACTION_DETAILS, IP_ADDRESS)
                    VALUES (?, ?, 'EDIT_TREATMENT_TXN', 'TREATMENT_TRANSACTIONS', ?, ?)")
         ->execute([$user_id, $username, $logDetails, $ip_address]);

    $conn->commit();
    echo json_encode(['success' => true, 'message' => 'Transaction updated successfully. Cost: ₱' . $cost_display]);

} catch (Throwable $e) {
    if (isset($conn) && $conn->inTransaction()) {
        $conn->rollBack();
    }
    if ($edit) {
        FarmBooks::undoQuietly([$edit['post']['txn_id'], $edit['returned']['txn_id']], $e->getMessage());
    }
    if ($e instanceof PDOException) {
        error_log('[FarmSystem] editTreatmentTransaction: ' . $e->getMessage());
    }
    echo json_encode(['success' => false, 'message' => 'Error: ' . ($e instanceof PDOException ? 'A database error occurred.' : $e->getMessage())]);
}
