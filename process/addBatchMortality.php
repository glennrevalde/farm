<?php
// process/addBatchMortality.php
//
// Group mortality: the selected animals died on one date, as one batch. In the books: each animal's book value out
// of Livestock into Livestock Mortality Loss (one journal entry) and, when something was recovered (carcass sold),
// a sales receipt to the buyer (FarmBooks::recordDeaths).
if (session_status() === PHP_SESSION_NONE) session_start();
header('Content-Type: application/json');
include '../config/Connection.php';
require_once __DIR__ . '/../security/checkAccess.php';
require_once __DIR__ . '/../config/FarmBooks.php';
requireAccess(['group_mortality']);

$data = json_decode(file_get_contents('php://input'), true);
if (!$data || empty($data['records']) || !is_array($data['records'])) {
    echo json_encode(['success' => false, 'message' => 'No records provided.']);
    exit;
}

$date       = trim((string)($data['date'] ?? ''));
$buyer      = trim((string)($data['customer_name'] ?? ''));
$customer   = $buyer !== '' ? $buyer : 'N/A';
$records    = $data['records'];
$created_by = $_SESSION['user']['USER_ID'] ?? 0;

$post = null;
try {
    if ($date === '' || strtotime($date) === false) {
        throw new Exception('Enter the date of death.');
    }
    $batch_id = uniqid('MORT-');
    $conn->beginTransaction();

    // 1. The animals (locked) and what the farm knows of their costs
    $animal_stmt = $conn->prepare("SELECT TAG_NO, ACQUISITION_COST, CURRENT_ACTUAL_WEIGHT, IS_ACTIVE FROM animal_records WHERE ANIMAL_ID = ? FOR UPDATE");
    $feed = $conn->prepare("SELECT COALESCE(SUM(TRANSACTION_COST), 0) FROM feed_transactions WHERE ANIMAL_ID = ?");
    $med  = $conn->prepare("SELECT COALESCE(SUM(TOTAL_COST), 0) FROM treatment_transactions WHERE ANIMAL_ID = ?");
    $vac  = $conn->prepare("SELECT COALESCE(SUM(VACCINATION_COST + VACCINE_COST), 0) FROM vaccination_records WHERE ANIMAL_ID = ?");
    $vit  = $conn->prepare("SELECT COALESCE(SUM(TOTAL_COST), 0) FROM vitamins_supplements_transactions WHERE ANIMAL_ID = ?");
    $chk  = $conn->prepare("SELECT COALESCE(SUM(COST), 0) FROM check_ups WHERE ANIMAL_ID = ?");
    $rows = [];
    $deaths = [];
    foreach ($records as $rec) {
        $animal_id = (int)($rec['animal_id'] ?? 0);
        $recovered_cost = round(max(0, (float)($rec['recovered_cost'] ?? 0)), 2);
        $animal_stmt->execute([$animal_id]);
        $animal = $animal_stmt->fetch(PDO::FETCH_ASSOC);
        // Stale page / double submit: never record a death twice or for a sold animal
        if (!$animal || (int)$animal['IS_ACTIVE'] !== 1) {
            throw new Exception('Animal ' . ($animal['TAG_NO'] ?? "#$animal_id") . ' is no longer active. Refresh the page and try again.');
        }
        foreach ([$feed, $med, $vac, $vit, $chk] as $q) {
            $q->execute([$animal_id]);
        }
        // Split combined "Reason - Notes" string back into parts
        $parts = explode(' - ', (string)($rec['remarks'] ?? ''), 2);
        $rows[$animal_id] = [
            'tag' => $animal['TAG_NO'], 'recovered' => $recovered_cost, 'weight' => (float)($animal['CURRENT_ACTUAL_WEIGHT'] ?? 0),
            'acq' => (float)($animal['ACQUISITION_COST'] ?? 0), 'feed' => (float)$feed->fetchColumn(), 'med' => (float)$med->fetchColumn(),
            'vac' => (float)$vac->fetchColumn(), 'vit' => (float)$vit->fetchColumn(), 'chk' => (float)$chk->fetchColumn(),
            'reason' => ($parts[0] ?? '') !== '' ? $parts[0] : 'Deceased', 'notes' => $parts[1] ?? '',
        ];
        $deaths[$animal_id] = ['tag' => $animal['TAG_NO'], 'recovered' => $recovered_cost];
    }

    // 2. The books: mortality loss and, when something was recovered, the sale of the carcass
    $customer_id = $buyer !== '' ? FarmBooks::nameId('buyer', $buyer) : null;
    $post = FarmBooks::recordDeaths($conn, $deaths, [
        'customer_id' => $customer_id, 'date' => $date, 'ref' => $batch_id,
        'memo' => 'Mortality of ' . count($deaths) . ' head' . ($buyer !== '' ? "; carcass to $buyer" : ''),
    ]);

    // 3. Mortality rows, animals archived, book values relieved
    $insertStmt = $conn->prepare("
        INSERT INTO mortality_records
            (animal_id, mortality_date, recipient_buyer, weight_at_death, recovered_cost,
             cost_acquisition, cost_feed_total, cost_medication_total, cost_vaccination_total,
             cost_checkup_total, cost_vitamins_total, cost_overhead, total_net_worth,
             net_profit_loss, loss_reason, notes, created_by, batch_id, customer_id, acct_txn_id, recovery_txn_id, book_value)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 0, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)");
    $updateStmt = $conn->prepare("UPDATE animal_records SET CURRENT_STATUS = 'Deceased', IS_ACTIVE = 0, DATE_OF_DEATH = ? WHERE ANIMAL_ID = ?");
    foreach ($rows as $animal_id => $r) {
        $total_net_worth = $r['acq'] + $r['feed'] + $r['med'] + $r['vac'] + $r['vit'] + $r['chk'];
        $insertStmt->execute([$animal_id, $date, $customer, $r['weight'], $r['recovered'],
            $r['acq'], $r['feed'], $r['med'], $r['vac'], $r['chk'], $r['vit'], $total_net_worth,
            $r['recovered'] - $total_net_worth, $r['reason'], $r['notes'], $created_by, $batch_id, $customer_id,
            $post['loss_txn_id'], $post['recovery_txn_id'], $post['book_values'][$animal_id] ?? 0]);
        $updateStmt->execute([$date, $animal_id]);
    }
    FarmBooks::addBookEntries($conn, $post['entries']);

    // 4. Audit log
    $refs = trim($post['loss_txn_no'] . ($post['recovery_txn_no'] ? ', ' . $post['recovery_txn_no'] : ''), ', ');
    $conn->prepare("INSERT INTO audit_logs (USER_ID, USERNAME, ACTION_TYPE, TABLE_NAME, ACTION_DETAILS, IP_ADDRESS)
                    VALUES (?, ?, 'BATCH_MORTALITY', 'MORTALITY_RECORDS', ?, ?)")
         ->execute([$created_by, $_SESSION['user']['FULL_NAME'] ?? 'System',
                    "Mortality recorded for " . count($rows) . " animals ($batch_id): " . implode(', ', array_column($rows, 'tag')) . ($refs !== '' ? ". Books: $refs" : ''),
                    $_SERVER['REMOTE_ADDR'] ?? 'Unknown']);

    $conn->commit();
    echo json_encode(['success' => true]);

} catch (Throwable $e) {
    if ($conn->inTransaction()) $conn->rollBack();
    if ($post) {
        FarmBooks::undoQuietly([$post['recovery_txn_id'], $post['loss_txn_id']], $e->getMessage());
    }
    if ($e instanceof PDOException) {
        error_log('[FarmSystem] addBatchMortality: ' . $e->getMessage());
    }
    echo json_encode(['success' => false, 'message' => $e instanceof PDOException ? 'A database error occurred.' : $e->getMessage()]);
}
