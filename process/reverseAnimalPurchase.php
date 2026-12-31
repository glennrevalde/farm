<?php
// process/reverseAnimalPurchase.php
//
// Reverses an animal purchase entered by mistake (Super Admin): the animals it registered are removed and the
// bill / check / cash voucher is voided in the books. Only while none of the animals has any other record yet
// (feeding, health, sale, transfers, offspring, ...) and the bill has no payment applied.
if (session_status() === PHP_SESSION_NONE) session_start();
header('Content-Type: application/json');
require_once '../config/Connection.php';
require_once __DIR__ . '/../security/checkAccess.php';
require_once __DIR__ . '/../config/FarmBooks.php';
requireSuperAdmin();

$user_id = $_SESSION['user']['USER_ID'] ?? null;
$username = $_SESSION['user']['FULL_NAME'] ?? 'System';
$ip = $_SERVER['REMOTE_ADDR'] ?? '';

try {
    if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
        throw new Exception('Invalid request method.');
    }
    $txnId = (int)($_POST['txn_id'] ?? 0);
    if (!$txnId) {
        throw new Exception('No purchase selected.');
    }

    $conn->beginTransaction();

    $st = $conn->prepare('SELECT ANIMAL_ID, TAG_NO, IS_ACTIVE, CURRENT_STATUS FROM animal_records WHERE PURCHASE_TXN_ID = ? FOR UPDATE');
    $st->execute([$txnId]);
    $animals = $st->fetchAll(PDO::FETCH_ASSOC);
    if (!$animals) {
        throw new Exception('The purchase was not found or was already reversed.');
    }
    $ids = array_map('intval', array_column($animals, 'ANIMAL_ID'));
    $ph = implode(',', array_fill(0, count($ids), '?'));

    // 1. Nothing else may have happened to these animals yet
    foreach ($animals as $a) {
        if ((int)$a['IS_ACTIVE'] !== 1) {
            throw new Exception("Tag {$a['TAG_NO']} is no longer active ({$a['CURRENT_STATUS']}). Reverse that first.");
        }
    }
    $checks = [
        'feed_transactions' => 'ANIMAL_ID', 'treatment_transactions' => 'ANIMAL_ID', 'vaccination_records' => 'ANIMAL_ID',
        'vitamins_supplements_transactions' => 'ANIMAL_ID', 'check_ups' => 'ANIMAL_ID', 'animal_misc_fees' => 'ANIMAL_ID',
        'disease_treatments' => 'ANIMAL_ID', 'animal_sales' => 'animal_id', 'mortality_records' => 'animal_id',
        'sow_birthing_records' => 'ANIMAL_ID', 'sow_service_history' => 'ANIMAL_ID', 'animal_fcr_logs' => 'ANIMAL_ID',
        'operational_cost' => 'animal_id',
    ];
    foreach ($checks as $table => $col) {
        $q = $conn->prepare("SELECT COUNT(*) FROM `$table` WHERE `$col` IN ($ph)");
        $q->execute($ids);
        if ((int)$q->fetchColumn() > 0) {
            throw new Exception('Some of these animals already have records (' . str_replace('_', ' ', $table) . '). The purchase can no longer be reversed; correct it in Accounting instead.');
        }
    }
    foreach (["SELECT COUNT(*) FROM animal_records WHERE MOTHER_ID IN ($ph) OR FATHER_ID IN ($ph)",
              "SELECT COUNT(*) FROM cost_transfers WHERE SOW_ID IN ($ph) OR BOAR_ID IN ($ph)",
              "SELECT COUNT(*) FROM livestock_book_entries WHERE ANIMAL_ID IN ($ph) AND ENTRY_TYPE <> 'purchase'"] as $sql) {
        $q = $conn->prepare($sql);
        $q->execute(substr_count($sql, 'IN (') === 2 ? array_merge($ids, $ids) : $ids);
        if ((int)$q->fetchColumn() > 0) {
            throw new Exception('Some of these animals already have offspring, cost transfers or costs in the books. The purchase can no longer be reversed.');
        }
    }

    // 2. The animals and their book-value lines go; scheduled events for them too
    $conn->prepare("DELETE FROM event_schedules WHERE ANIMAL_ID IN ($ph)")->execute($ids);
    $conn->prepare("DELETE FROM fcr_configurations WHERE ANIMAL_ID IN ($ph)")->execute($ids);
    $conn->prepare("DELETE FROM sow_status_history WHERE ANIMAL_ID IN ($ph)")->execute($ids);
    $conn->prepare("DELETE FROM livestock_book_entries WHERE ANIMAL_ID IN ($ph)")->execute($ids);
    $conn->prepare("DELETE FROM animal_records WHERE ANIMAL_ID IN ($ph)")->execute($ids);

    // 3. The books: the bill / check / cash voucher voided (refused, and nothing changed, when a payment was applied)
    $txnNo = FarmBooks::txnNo($txnId);
    FarmBooks::reverseAll([$txnId], 'Animal purchase reversed on the farm');

    $details = "Reversed animal purchase $txnNo: removed " . count($ids) . ' animal(s) (' . implode(', ', array_column($animals, 'TAG_NO')) . ').';
    $conn->prepare("INSERT INTO audit_logs (USER_ID, USERNAME, ACTION_TYPE, TABLE_NAME, ACTION_DETAILS, IP_ADDRESS) VALUES (?, ?, 'REVERSE_ANIMAL_PURCHASE', 'ANIMAL_RECORDS', ?, ?)")
         ->execute([$user_id, $username, $details, $ip]);

    $conn->commit();
    echo json_encode(['success' => true, 'message' => "Purchase $txnNo reversed: " . count($ids) . ' animal(s) removed and the entry voided in Accounting.']);

} catch (Throwable $e) {
    if (isset($conn) && $conn->inTransaction()) {
        $conn->rollBack();
    }
    if ($e instanceof PDOException) {
        error_log('[FarmSystem] reverseAnimalPurchase: ' . $e->getMessage());
    }
    echo json_encode(['success' => false, 'message' => $e instanceof PDOException ? 'A database error occurred.' : $e->getMessage()]);
}
