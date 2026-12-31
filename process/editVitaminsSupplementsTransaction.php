<?php
// process/editVitaminsSupplementsTransaction.php
//
// Edits one vitamin / supplement record. In the books the old quantity goes back into stock at the cost it
// carried and the new quantity is taken out at the animal's location (FarmBooks::editUse); the record, its
// operational cost and the book values of the animals follow.
if (session_status() === PHP_SESSION_NONE) session_start();
header('Content-Type: application/json');
error_reporting(0);
ini_set('display_errors', 0);
require_once '../config/Connection.php';
require_once __DIR__ . '/../security/checkAccess.php';
require_once __DIR__ . '/../config/FarmBooks.php';
requireAccess(['vitamins_supplements']);

$user_id = !empty($_SESSION['user']['USER_ID']) ? $_SESSION['user']['USER_ID'] : null;
$username = $_SESSION['user']['FULL_NAME'] ?? 'System';
$ip_address = $_SERVER['REMOTE_ADDR'] ?? 'Unknown';

if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    echo json_encode(['success' => false, 'message' => 'Invalid request method.']);
    exit;
}

$edit = null;
try {
    $vst_id    = (int)($_POST['vst_id'] ?? 0);
    $item_id   = (int)($_POST['item_id'] ?? 0);   // inventory item (accounting)
    $qty       = farm_use_qty('vitamins', $_POST['quantity_used'] ?? 0);
    $animal_id = (int)($_POST['animal_id'] ?? 0);
    $date      = str_replace('T', ' ', trim((string)($_POST['transaction_date'] ?? '')));
    if ($date === '') $date = date('Y-m-d H:i:s');
    if (strlen($date) == 16) $date .= ':00';
    $dosage    = trim((string)($_POST['dosage'] ?? ''));
    $remarks   = trim((string)($_POST['remarks'] ?? ''));

    if (!$vst_id || !$item_id || !$animal_id || $qty <= 0) {
        throw new Exception('Missing required fields or invalid quantity.');
    }
    if (strtotime($date) === false) {
        throw new Exception('Invalid transaction date.');
    }

    $conn->beginTransaction();

    // 1. The record as it is now (locked)
    $st = $conn->prepare("SELECT * FROM vitamins_supplements_transactions WHERE VST_ID = ? FOR UPDATE");
    $st->execute([$vst_id]);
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
    $ref = $old['BATCH_ID'] ?: ('VST-' . $vst_id);
    $edit = FarmBooks::editUse($conn, 'vitamins', $old,
        ['animal_id' => $animal_id, 'item_id' => $item_id, 'qty' => $qty, 'date' => $date],
        "Vitamins (edited): Tag $animal_tag", $ref);
    $u = $edit['row'];
    $supply_name = $u['item_name'];
    $new_txn_cost = (float)$u['cost'];

    // 3. The record
    $conn->prepare("UPDATE vitamins_supplements_transactions
                       SET ANIMAL_ID = ?, ITEM_ID = ?, DOSAGE = ?, QUANTITY_USED = ?, TOTAL_COST = ?, TRANSACTION_DATE = ?, REMARKS = ?,
                           DATE_UPDATED = NOW(), ACCT_TXN_ID = ?, LOCATION_ID = ?, LEGACY_ITEM_ID = NULL
                     WHERE VST_ID = ?")
         ->execute([$animal_id, $item_id, $dosage, $qty, $new_txn_cost, $date, $remarks, $edit['post']['txn_id'], $u['location_id'], $vst_id]);

    // 4. Operational cost: records already edited end with "Ref: VST-[ID]"; the others ("Vitamin: [Name] (Qty: [Qty])")
    //    are found by the old animal and date
    $new_op_desc = "Vitamin: " . $supply_name . " (Qty: " . $qty . ") Ref: VST-" . $vst_id;
    $checkRef = $conn->prepare("SELECT op_cost_id FROM operational_cost WHERE description LIKE ? LIMIT 1");
    $checkRef->execute(["% Ref: VST-" . $vst_id]);
    $op_id = $checkRef->fetchColumn();
    if (!$op_id && (float)$old['TOTAL_COST'] > 0) {
        $checkOp = $conn->prepare("SELECT op_cost_id FROM operational_cost
                                   WHERE animal_id = ? AND datetime_created = ? AND description LIKE 'Vitamin:%'
                                     AND description NOT LIKE '%Ref: VST-%'
                                   ORDER BY (operation_cost = ?) DESC, op_cost_id ASC LIMIT 1");
        $checkOp->execute([$old['ANIMAL_ID'], $old['TRANSACTION_DATE'], $old['TOTAL_COST']]);
        $op_id = $checkOp->fetchColumn();
    }
    if ($op_id) {
        $conn->prepare("UPDATE operational_cost SET animal_id = ?, operation_cost = ?, description = ?, datetime_created = ? WHERE op_cost_id = ?")
             ->execute([$animal_id, $new_txn_cost, $new_op_desc, $date, $op_id]);
    } elseif ($new_txn_cost > 0) {
        $conn->prepare("INSERT INTO operational_cost (animal_id, operation_cost, description, datetime_created) VALUES (?, ?, ?, ?)")
             ->execute([$animal_id, $new_txn_cost, $new_op_desc, $date]);
    }

    // 5. Book values: the old cost off the old animal, the new cost on the new one
    FarmBooks::addBookEntries($conn, [
        ['animal_id' => (int)$old['ANIMAL_ID'], 'date' => null, 'type' => 'reversal', 'amount' => -$edit['old_amount'],
         'txn_id' => $edit['returned']['txn_id'], 'source_table' => 'vitamins_supplements_transactions', 'source_id' => $ref, 'notes' => 'Vitamins edited (VST-' . $vst_id . ')'],
        ['animal_id' => $animal_id, 'date' => $date, 'type' => 'vitamins', 'amount' => $new_txn_cost,
         'txn_id' => $edit['post']['txn_id'], 'source_table' => 'vitamins_supplements_transactions', 'source_id' => $ref, 'notes' => $new_op_desc],
    ]);

    // 6. Audit log
    $cost_display = number_format($new_txn_cost, 2);
    $logDetails = "Edited V/S Transaction (ID: $vst_id) for Animal $animal_tag. Item: $supply_name. Qty: " . (float)$old['QUANTITY_USED'] . " -> $qty. Cost: ₱$cost_display"
                . " ({$edit['post']['txn_no']}" . ($edit['returned']['txn_no'] ? ", returned {$edit['returned']['txn_no']}" : '') . ")";
    $conn->prepare("INSERT INTO audit_logs (USER_ID, USERNAME, ACTION_TYPE, TABLE_NAME, ACTION_DETAILS, IP_ADDRESS)
                    VALUES (?, ?, 'EDIT_VST_TXN', 'VITAMINS_SUPPLEMENTS_TRANSACTIONS', ?, ?)")
         ->execute([$user_id, $username, $logDetails, $ip_address]);

    $conn->commit();
    echo json_encode(['success' => true, 'message' => "Record Updated. Cost: ₱$cost_display"]);

} catch (Throwable $e) {
    if (isset($conn) && $conn->inTransaction()) {
        $conn->rollBack();
    }
    if ($edit) {
        FarmBooks::undoQuietly([$edit['post']['txn_id'], $edit['returned']['txn_id']], $e->getMessage());
    }
    if ($e instanceof PDOException) {
        error_log('[FarmSystem] editVitaminsSupplementsTransaction: ' . $e->getMessage());
    }
    echo json_encode(['success' => false, 'message' => $e instanceof PDOException ? 'A database error occurred.' : $e->getMessage()]);
}
