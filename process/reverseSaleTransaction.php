<?php
// process/reverseSaleTransaction.php
if (session_status() === PHP_SESSION_NONE) session_start();
header('Content-Type: application/json');
require_once '../config/Connection.php';
require_once __DIR__ . '/../security/checkAccess.php';
require_once __DIR__ . '/../config/FarmBooks.php';
requireSuperAdmin();

// User Context
$user_id = $_SESSION['user']['USER_ID'] ?? 1;
$username = $_SESSION['user']['FULL_NAME'] ?? 'System';
$ip = $_SERVER['REMOTE_ADDR'] ?? '';

try {
    if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
        throw new Exception("Invalid Request Method.");
    }

    // --- THE FIX: Get the target batch date sent from the frontend ---
    $target_date = $_POST['batch_date'] ?? null;
    if (empty($target_date)) {
        throw new Exception("No target batch timestamp provided for reversal.");
    }

    $conn->beginTransaction();

    // 1. Fetch ALL sale transactions that occurred at this exact timestamp (rows locked; mortality rows,
    //    transaction_type = 0, belong to reverseMortalityTransaction.php)
    $stmt = $conn->prepare("SELECT * FROM animal_sales WHERE sale_date = ? AND COALESCE(transaction_type, 1) <> 0 FOR UPDATE");
    $stmt->execute([$target_date]);
    $batch_transactions = $stmt->fetchAll(PDO::FETCH_ASSOC);
    $tagOf = $conn->prepare("SELECT TAG_NO FROM animal_records WHERE ANIMAL_ID = ?");
    foreach ($batch_transactions as &$bt) {
        $tagOf->execute([$bt['animal_id']]);
        $bt['TAG_NO'] = $tagOf->fetchColumn();
    }
    unset($bt);

    if (empty($batch_transactions)) {
        throw new Exception("Batch sale records not found or already reversed.");
    }

    $total_restored_count = count($batch_transactions);
    $total_revenue_removed = 0;
    $animal_tags = [];

    // Prepared statement to restore the animal's status in the farm
    // Assuming CURRENT_STATUS goes back to 'Active' and IS_ACTIVE is 1
    $restoreAnimal = $conn->prepare("UPDATE animal_records 
                                     SET CURRENT_STATUS = 'Active', 
                                         IS_ACTIVE = 1 
                                     WHERE ANIMAL_ID = ?");

    // 2. Process each transaction in the batch
    foreach ($batch_transactions as $trans) {
        $animal_id = $trans['animal_id'];
        $total_revenue_removed += $trans['final_sale_price'];
        
        // A. Restore Animal Status
        $restoreAnimal->execute([$animal_id]);

        // Track for logs
        $animal_tags[] = $trans['TAG_NO'];
    }

    // 3. Delete the sales records for this batch
    $deleteTrans = $conn->prepare("DELETE FROM animal_sales WHERE sale_date = ? AND COALESCE(transaction_type, 1) <> 0");
    $deleteTrans->execute([$target_date]);

    // 3b. The books: the animals' book values back on Livestock, then the sales receipt / invoice and the cost
    //     entry voided (refused, and nothing changed, when the money was already deposited or collected)
    $batches = array_values(array_unique(array_filter(array_column($batch_transactions, 'batch_id'))));
    $txns = array_merge(array_column($batch_transactions, 'acct_txn_id'), array_column($batch_transactions, 'cost_txn_id'));
    FarmBooks::reverseBookEntries($conn, 'animal_sales', $batches, null, "Sale reversed ($target_date)");
    FarmBooks::reverseAll($txns, "Farm sale of $target_date reversed");

    // 4. Audit Log
    $summary = "Animals Restored: " . implode(', ', array_unique($animal_tags));
    $details = "Batch Sale Reversal at $target_date. Reversed $total_restored_count sales. Removed Revenue: ₱" . number_format($total_revenue_removed, 2) . ". $summary";
    
    $audit = $conn->prepare("INSERT INTO audit_logs (USER_ID, USERNAME, ACTION_TYPE, TABLE_NAME, ACTION_DETAILS, IP_ADDRESS) 
                             VALUES (?, ?, 'REVERSE_BATCH_SALE', 'ANIMAL_SALES', ?, ?)");
    $audit->execute([$user_id, $username, $details, $ip]);

    $conn->commit();

    echo json_encode([
        'success' => true, 
        'message' => "Sale Reversal Successful! Restored $total_restored_count animals back to Active inventory."
    ]);

} catch (Throwable $e) {
    if (isset($conn) && $conn->inTransaction()) {
        $conn->rollBack();
    }
    if ($e instanceof PDOException) {
        error_log('[FarmSystem] reverseSaleTransaction: ' . $e->getMessage());
    }
    echo json_encode([
        'success' => false,
        'message' => $e instanceof PDOException ? 'A database error occurred.' : $e->getMessage()
    ]);
}