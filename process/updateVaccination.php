<?php
// process/updateVaccination.php
//
// Edits one vaccination. In the books the old quantity goes back into stock at the cost it carried and the new
// quantity is taken out at the animal's location (FarmBooks::editUse); the record, its operational cost and the
// book values of the animals follow. The service fee stays a farm record only.
if (session_status() === PHP_SESSION_NONE) session_start();
header('Content-Type: application/json');
error_reporting(0);
ini_set('display_errors', 0);
require_once '../config/Connection.php';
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

$edit = null;
try {
    $vaccination_id   = (int)($_POST['vaccination_id'] ?? 0);
    $animal_id        = (int)($_POST['animal_id'] ?? 0);
    $vaccine_item_id  = (int)($_POST['vaccine_item_id'] ?? 0);   // inventory item (accounting)
    $quantity         = farm_use_qty('vaccination', $_POST['quantity'] ?? 0);
    $vet_name         = trim((string)($_POST['vet_name'] ?? ''));
    $remarks          = trim((string)($_POST['remarks'] ?? ''));
    $vaccination_date = str_replace('T', ' ', trim((string)($_POST['vaccination_date'] ?? '')));
    if ($vaccination_date === '') $vaccination_date = date('Y-m-d H:i:s');
    if (strlen($vaccination_date) == 16) $vaccination_date .= ':00';
    $service_cost     = !empty($_POST['cost']) ? floatval($_POST['cost']) : 0;

    if (!$vaccination_id || !$animal_id || !$vaccine_item_id || $quantity <= 0) {
        throw new Exception('Missing required fields or invalid quantity.');
    }
    if ($service_cost < 0) {
        throw new Exception('The vaccination cost cannot be negative.');
    }
    if (strtotime($vaccination_date) === false) {
        throw new Exception('Invalid vaccination date.');
    }

    $conn->beginTransaction();

    // 1. The record as it is now (locked)
    $old = farm_lock_usage($conn, 'vaccination', 'VACCINATION_ID = ?', [$vaccination_id])[0] ?? null;
    if (!$old) {
        throw new Exception("Record not found or already deleted.");
    }
    $tag = $conn->prepare("SELECT TAG_NO FROM animal_records WHERE ANIMAL_ID = ?");
    $tag->execute([$animal_id]);
    $animal_tag = $tag->fetchColumn();
    if ($animal_tag === false) {
        throw new Exception('Animal not found.');
    }

    // 2. The books: old quantity back into stock, new quantity out
    $ref = $old['BATCH_ID'] ?: ('VR-' . $vaccination_id);
    $edit = FarmBooks::editUse($conn, 'vaccination', $old,
        ['animal_id' => $animal_id, 'item_id' => $vaccine_item_id, 'qty' => $quantity, 'date' => $vaccination_date],
        "Vaccination (edited): Tag $animal_tag", $ref);
    $u = $edit['row'];
    $new_vaccine_name = $u['item_name'];
    $new_item_cost = (float)$u['cost'];

    // 3. The record
    $conn->prepare("UPDATE vaccination_records
                       SET ANIMAL_ID = ?, ITEM_ID = ?, VET_NAME = ?, QUANTITY = ?, UNIT_ID = NULL, VACCINATION_COST = ?, VACCINE_COST = ?,
                           REMARKS = ?, VACCINATION_DATE = ?, DATE_UPDATED = NOW(), ACCT_TXN_ID = ?, LOCATION_ID = ?, LEGACY_ITEM_ID = NULL
                     WHERE VACCINATION_ID = ?")
         ->execute([$animal_id, $vaccine_item_id, $vet_name, $quantity, $service_cost, $new_item_cost, $remarks, $vaccination_date,
                    $edit['post']['txn_id'], $u['location_id'], $vaccination_id]);

    // 4. Operational cost (service fee + vaccine): records already edited end with "Ref: VR-[ID]"; records written by
    //    addVaccination / addBatchVaccination ("Vaccine: [Name] (Qty: [Qty])") are found by the old animal and date.
    $total_new_op_cost = round($service_cost + $new_item_cost, 2);
    $old_op_cost = round((float)$old['VACCINATION_COST'] + (float)$old['VACCINE_COST'], 2);
    $new_op_desc = "Vaccination: " . $new_vaccine_name . " (Qty: " . $quantity . ") Ref: VR-" . $vaccination_id;
    $checkOp = $conn->prepare("SELECT op_cost_id FROM operational_cost WHERE description LIKE ? LIMIT 1");
    $checkOp->execute(["% Ref: VR-" . $vaccination_id]);
    $op_id = $checkOp->fetchColumn();
    if (!$op_id && $old_op_cost > 0) {
        $findOp = $conn->prepare("SELECT op_cost_id FROM operational_cost
                                  WHERE animal_id = ? AND datetime_created = ? AND description LIKE 'Vaccin%'
                                    AND description NOT LIKE '%Ref: VR-%'
                                  ORDER BY (operation_cost = ?) DESC, op_cost_id ASC LIMIT 1");
        $findOp->execute([$old['ANIMAL_ID'], $old['VACCINATION_DATE'], $old_op_cost]);
        $op_id = $findOp->fetchColumn();
    }
    if ($total_new_op_cost > 0) {
        if ($op_id) {
            $conn->prepare("UPDATE operational_cost SET animal_id = ?, operation_cost = ?, description = ?, datetime_created = ? WHERE op_cost_id = ?")
                 ->execute([$animal_id, $total_new_op_cost, $new_op_desc, $vaccination_date, $op_id]);
        } else {
            $conn->prepare("INSERT INTO operational_cost (animal_id, operation_cost, description, datetime_created) VALUES (?, ?, ?, ?)")
                 ->execute([$animal_id, $total_new_op_cost, $new_op_desc, $vaccination_date]);
        }
    } elseif ($op_id) {
        $conn->prepare("DELETE FROM operational_cost WHERE op_cost_id = ?")->execute([$op_id]);
    }

    // 5. Book values: the old vaccine cost off the old animal, the new one on the new animal
    FarmBooks::addBookEntries($conn, [
        ['animal_id' => (int)$old['ANIMAL_ID'], 'date' => null, 'type' => 'reversal', 'amount' => -$edit['old_amount'],
         'txn_id' => $edit['returned']['txn_id'], 'source_table' => 'vaccination_records', 'source_id' => $ref, 'notes' => 'Vaccination edited (VR-' . $vaccination_id . ')'],
        ['animal_id' => $animal_id, 'date' => $vaccination_date, 'type' => 'vaccination', 'amount' => $new_item_cost,
         'txn_id' => $edit['post']['txn_id'], 'source_table' => 'vaccination_records', 'source_id' => $ref, 'notes' => $new_op_desc],
    ]);

    // 6. Audit log
    $logDetails = "Updated Vaccination (ID: $vaccination_id) for Animal $animal_tag. Vaccine: {$old['ITEM_NAME']} (" . (float)$old['QUANTITY'] . ") -> "
                . "{$new_vaccine_name} ({$quantity}). New Total Value: ₱" . number_format($total_new_op_cost, 2)
                . " ({$edit['post']['txn_no']}" . ($edit['returned']['txn_no'] ? ", returned {$edit['returned']['txn_no']}" : '') . ")";
    $conn->prepare("INSERT INTO audit_logs (USER_ID, USERNAME, ACTION_TYPE, TABLE_NAME, ACTION_DETAILS, IP_ADDRESS)
                    VALUES (?, ?, 'EDIT_VACCINATION', 'VACCINATION_RECORDS', ?, ?)")
         ->execute([$user_id, $username, $logDetails, $ip_address]);

    $conn->commit();
    echo json_encode(['success' => true, 'message' => 'Record updated and inventory adjusted.']);

} catch (Throwable $e) {
    if (isset($conn) && $conn->inTransaction()) {
        $conn->rollBack();
    }
    if ($edit) {
        FarmBooks::undoQuietly([$edit['post']['txn_id'], $edit['returned']['txn_id']], $e->getMessage());
    }
    if ($e instanceof PDOException) {
        error_log('[FarmSystem] updateVaccination: ' . $e->getMessage());
    }
    echo json_encode(['success' => false, 'message' => 'Update Failed: ' . ($e instanceof PDOException ? 'A database error occurred.' : $e->getMessage())]);
}
