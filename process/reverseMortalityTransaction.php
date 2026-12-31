<?php
// process/reverseMortalityTransaction.php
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

    // The batch: a group mortality by its batch id, or older rows by their date and time ('date:...');
    // batch_date alone (older callers) still means every record of that date and time
    $source = $_POST['source'] ?? 'sales';
    $batch_key = trim((string)($_POST['batch_key'] ?? ''));
    $target_date = trim((string)($_POST['batch_date'] ?? ''));
    $mortWhere = 'mortality_date = ?';
    $mortParams = [$target_date];
    if ($batch_key !== '') {
        if (strpos($batch_key, 'date:') === 0) {
            $target_date = substr($batch_key, 5);
            $mortWhere = 'batch_id IS NULL AND mortality_date = ?';
            $mortParams = [$target_date];
        } elseif ($source === 'mortality') {
            $mortWhere = 'batch_id = ?';
            $mortParams = [$batch_key];
        } else {
            throw new Exception('Unknown batch.');
        }
    } elseif ($target_date === '') {
        throw new Exception("No batch selected for reversal.");
    }

    $conn->beginTransaction();

    // Group mortality (mortality_records) — one batch = one mortality_date
    if ($source === 'mortality') {
        $stmt = $conn->prepare("SELECT * FROM mortality_records WHERE $mortWhere FOR UPDATE");
        $stmt->execute($mortParams);
        $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);
        $tagOf = $conn->prepare("SELECT TAG_NO FROM animal_records WHERE ANIMAL_ID = ?");
        foreach ($rows as &$rw) {
            $tagOf->execute([$rw['animal_id']]);
            $rw['TAG_NO'] = $tagOf->fetchColumn();
        }
        unset($rw);
        if (empty($rows)) {
            throw new Exception("Batch mortality records not found or already reversed.");
        }
        $target_date = (string)$rows[0]['mortality_date'];

        $restore = $conn->prepare("UPDATE animal_records
                                   SET CURRENT_STATUS = 'Active', IS_ACTIVE = 1, DATE_OF_DEATH = NULL, UPDATED_AT = NOW()
                                   WHERE ANIMAL_ID = ?");
        $tags = [];
        foreach ($rows as $r) {
            $restore->execute([$r['animal_id']]);
            $tags[] = $r['TAG_NO'];
        }
        $conn->prepare("DELETE FROM mortality_records WHERE $mortWhere")->execute($mortParams);

        // The books: the animals' book values back on Livestock, then the loss entry and the carcass sale voided
        FarmBooks::reverseBookEntries($conn, 'mortality_records', array_values(array_unique(array_filter(array_column($rows, 'batch_id')))), null,
            "Mortality reversed ($target_date)");
        FarmBooks::reverseAll(array_merge(array_column($rows, 'recovery_txn_id'), array_column($rows, 'acct_txn_id')),
            "Farm mortality of $target_date reversed");

        $count   = count($rows);
        $details = "Batch Mortality Reversal at $target_date. Restored $count animals to Active status. Animals Resurrected: " . implode(', ', array_unique($tags));
        $conn->prepare("INSERT INTO audit_logs (USER_ID, USERNAME, ACTION_TYPE, TABLE_NAME, ACTION_DETAILS, IP_ADDRESS)
                        VALUES (?, ?, 'REVERSE_BATCH_MORTALITY', 'MORTALITY_RECORDS', ?, ?)")
             ->execute([$user_id, $username, $details, $ip]);

        $conn->commit();
        echo json_encode(['success' => true, 'message' => "Reversal Successful! Restored $count animals back to active inventory."]);
        exit;
    }

    // 1. Fetch ALL transactions that occurred at this exact timestamp (single mortality records, kept in
    //    animal_sales with transaction_type 0)
    $stmt = $conn->prepare("SELECT * FROM animal_sales WHERE sale_date = ? AND transaction_type = 0 FOR UPDATE");
    $stmt->execute([$target_date]);
    $batch_transactions = $stmt->fetchAll(PDO::FETCH_ASSOC);
    $tagOf = $conn->prepare("SELECT TAG_NO FROM animal_records WHERE ANIMAL_ID = ?");
    foreach ($batch_transactions as &$bt) {
        $tagOf->execute([$bt['animal_id']]);
        $bt['TAG_NO'] = $tagOf->fetchColumn();
    }
    unset($bt);

    if (empty($batch_transactions)) {
        throw new Exception("Batch mortality records not found or already reversed.");
    }

    $total_restored_count = count($batch_transactions);
    $animal_tags = [];

    // Prepared statement to restore the animal's status in the farm
    $updateAnimal = $conn->prepare("UPDATE animal_records 
                                    SET CURRENT_STATUS = 'Active',
                                        IS_ACTIVE = 1,
                                        DATE_OF_DEATH = NULL,
                                        UPDATED_AT = NOW()
                                    WHERE ANIMAL_ID = ?");

    // 2. Process each transaction in the batch
    foreach ($batch_transactions as $trans) {
        $animal_id = $trans['animal_id'];
        
        // A. Resurrect Animal (Set to Active)
        $updateAnimal->execute([$animal_id]);

        // Track for logs
        $animal_tags[] = $trans['TAG_NO'];
    }

    // 3. Delete the Mortality Records for this batch
    $deleteTrans = $conn->prepare("DELETE FROM animal_sales WHERE sale_date = ? AND transaction_type = 0");
    $deleteTrans->execute([$target_date]);

    // The books: the animals' book values back on Livestock, then the loss entry (cost_txn_id) and the carcass sale
    // (acct_txn_id) voided
    FarmBooks::reverseBookEntries($conn, 'animal_sales', array_values(array_unique(array_filter(array_column($batch_transactions, 'batch_id')))), null,
        "Mortality reversed ($target_date)");
    FarmBooks::reverseAll(array_merge(array_column($batch_transactions, 'acct_txn_id'), array_column($batch_transactions, 'cost_txn_id')),
        "Farm mortality of $target_date reversed");

    // 4. Audit Log
    $summary = "Animals Resurrected: " . implode(', ', array_unique($animal_tags));
    $details = "Batch Mortality Reversal at $target_date. Restored $total_restored_count animals to Active status. $summary";
    
    $audit = $conn->prepare("INSERT INTO audit_logs (USER_ID, USERNAME, ACTION_TYPE, TABLE_NAME, ACTION_DETAILS, IP_ADDRESS) 
                             VALUES (?, ?, 'REVERSE_BATCH_MORTALITY', 'ANIMAL_SALES', ?, ?)");
    $audit->execute([$user_id, $username, $details, $ip]);

    $conn->commit();

    echo json_encode([
        'success' => true, 
        'message' => "Reversal Successful! Restored $total_restored_count animals back to active inventory."
    ]);

} catch (Throwable $e) {
    if (isset($conn) && $conn->inTransaction()) {
        $conn->rollBack();
    }
    if ($e instanceof PDOException) {
        error_log('[FarmSystem] reverseMortalityTransaction: ' . $e->getMessage());
    }
    echo json_encode([
        'success' => false,
        'message' => $e instanceof PDOException ? 'A database error occurred.' : $e->getMessage()
    ]);
}