<?php
// process/saveCostTransfer.php
if (session_status() === PHP_SESSION_NONE) session_start();
require_once '../config/Connection.php';
require_once __DIR__ . '/../security/checkAccess.php';
require_once __DIR__ . '/../config/FarmBooks.php';
requireAccess(['cost_transfer']);
header('Content-Type: application/json');

function getFloat($val) { return floatval($val ?: 0); }

// --- HELPER: Get Total Costs (Base + Ops) ---
function getTotalTransferableCosts($conn, $animal_id) {
    if (!$animal_id) return 0.00;

    // 1. Get Base Cost and Reset Date
    $stmt = $conn->prepare("SELECT LAST_COST_RESET_DATE, ACQUISITION_COST FROM animal_records WHERE ANIMAL_ID = ?");
    $stmt->execute([$animal_id]);
    $row = $stmt->fetch(PDO::FETCH_ASSOC);
    
    $resetDate = $row['LAST_COST_RESET_DATE'];
    $baseCost = getFloat($row['ACQUISITION_COST']);

    // 2. Query ONLY the operational_cost table
    $sql = "SELECT COALESCE(SUM(operation_cost), 0) FROM operational_cost WHERE animal_id = ?";
    $params = [$animal_id];

    if ($resetDate) {
        $sql .= " AND datetime_created > ?";
        $params[] = $resetDate;
    }

    $stmt = $conn->prepare($sql);
    $stmt->execute($params);
    $variableCost = getFloat($stmt->fetchColumn());
    
    // Return combined total
    return $baseCost + $variableCost;
}

// --- MAIN PROCESS ---
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    echo json_encode(['success' => false, 'message' => 'Invalid request method.']); exit;
}

// --- AUDIT LOG CONTEXT ---
$user_id = !empty($_SESSION['user']['USER_ID']) ? $_SESSION['user']['USER_ID'] : 1; 
$username = $_SESSION['user']['FULL_NAME'] ?? 'System';
$ip_address = $_SERVER['REMOTE_ADDR'] ?? 'Unknown';

try {
    $sow_id = !empty($_POST['sow_id']) ? (int)$_POST['sow_id'] : null;
    $boar_id = !empty($_POST['boar_id']) ? (int)$_POST['boar_id'] : null;
    $piglet_ids = json_decode($_POST['piglet_ids'] ?? '[]', true);
    // each piglet once, and never a parent of this transfer
    $piglet_ids = is_array($piglet_ids) ? array_values(array_unique(array_filter(array_map('intval', $piglet_ids)))) : [];
    $piglet_ids = array_values(array_diff($piglet_ids, array_filter([$sow_id, $boar_id])));

    $input_sow_cost = round(getFloat($_POST['sow_cost'] ?? 0), 2);
    $input_boar_cost = round(getFloat($_POST['boar_cost'] ?? 0), 2);
    if ($input_sow_cost < 0 || $input_boar_cost < 0) {
        throw new Exception('The amounts to transfer cannot be negative.');
    }
    if ($input_sow_cost > 0 && !$sow_id) {
        throw new Exception('Choose the sow the cost comes from.');
    }
    if ($input_boar_cost > 0 && !$boar_id) {
        throw new Exception('Choose the boar the cost comes from.');
    }

    $conn->beginTransaction();

    // Lock the parent rows before reading their cost ledgers so two concurrent
    // transfers cannot both pass the availability check and over-draw a parent
    $lockStmt = $conn->prepare("SELECT ANIMAL_ID FROM animal_records WHERE ANIMAL_ID = ? FOR UPDATE");
    foreach ([$sow_id, $boar_id] as $lock_id) {
        if ($lock_id) $lockStmt->execute([$lock_id]);
    }

    // 1. Calculate Available Total Costs
    $avail_sow_total = getTotalTransferableCosts($conn, $sow_id);
    $avail_boar_total = getTotalTransferableCosts($conn, $boar_id);

    // 2. Strict Check (With tolerance)
    if ($input_sow_cost > ($avail_sow_total + 0.01)) {
       throw new Exception("STRICT ERROR: Sow Transfer (₱$input_sow_cost) exceeds available total costs (₱$avail_sow_total).");
    }
    if ($input_boar_cost > ($avail_boar_total + 0.01)) {
       throw new Exception("STRICT ERROR: Boar Transfer (₱$input_boar_cost) exceeds available total costs (₱$avail_boar_total).");
    }

    $total_amount = $input_sow_cost + $input_boar_cost;

    if (empty($piglet_ids)) throw new Exception("No piglets selected.");
    if ($total_amount <= 0) throw new Exception("Total amount must be greater than zero.");
    // the piglets must be on the farm (a sold or dead piglet's cost has already left the books)
    farm_lock_active_animals($conn, $piglet_ids, 'The transfer');

    $count = count($piglet_ids);
    $cost_per_head = round($total_amount / $count, 2);
    // to the cent: the piglets' shares add up to the amount transferred
    $shares = FarmBooks::split(round($total_amount, 2), array_fill_keys($piglet_ids, 1));

    // A. Log Transfer (Historical Record)
    $logStmt = $conn->prepare("INSERT INTO cost_transfers (SOW_ID, BOAR_ID, SOW_COST, BOAR_COST, TOTAL_AMOUNT, PIGLET_COUNT, COST_PER_HEAD, CREATED_BY) VALUES (?, ?, ?, ?, ?, ?, ?, ?)");
    $logStmt->execute([$sow_id, $boar_id, $input_sow_cost, $input_boar_cost, $total_amount, $count, $cost_per_head, $user_id]);
    $transfer_id = $conn->lastInsertId();

    // B. Distribute to Piglets
    $updateStmt = $conn->prepare("UPDATE animal_records SET ACQUISITION_COST = ACQUISITION_COST + ? WHERE ANIMAL_ID = ?");
    foreach ($piglet_ids as $pid) {
        $updateStmt->execute([$shares[$pid] ?? 0, $pid]);
    }

    // --------------------------------------------------------
    // C. LEDGER UPDATE (Save Negative Cost)
    // --------------------------------------------------------
    $opStmt = $conn->prepare("INSERT INTO operational_cost (animal_id, operation_cost, description, datetime_created) VALUES (?, ?, ?, NOW())");
    
    $ref = "Ref: TRF-" . $transfer_id;

    // Deduct from Sow
    if ($input_sow_cost > 0) {
        $neg_sow = $input_sow_cost * -1;
        $desc_sow = "Transfer: Cost to Piglets ($ref)";
        $opStmt->execute([$sow_id, $neg_sow, $desc_sow]);
    }

    // Deduct from Boar
    if ($input_boar_cost > 0) {
        $neg_boar = $input_boar_cost * -1;
        $desc_boar = "Transfer: Cost to Piglets ($ref)";
        $opStmt->execute([$boar_id, $neg_boar, $desc_boar]);
    }

    // --------------------------------------------------------
    // C2. BOOK VALUES: the same share of each parent's book value (what the books carry for it under Livestock)
    //     moves to the piglets. Livestock as a whole does not change, so nothing is posted to the books.
    // --------------------------------------------------------
    $entries = [];
    $moved = 0.0;
    foreach ([[$sow_id, $input_sow_cost, $avail_sow_total, 'Sow'], [$boar_id, $input_boar_cost, $avail_boar_total, 'Boar']] as [$pid0, $amt, $avail, $who]) {
        if (!$pid0 || $amt <= 0 || $avail <= 0) continue;
        $bv = FarmBooks::bookValue($conn, (int)$pid0);
        if ($bv <= 0) continue;
        $share = round(min($bv, $bv * $amt / $avail), 2);
        if ($share < 0.01) continue;
        $entries[] = ['animal_id' => (int)$pid0, 'date' => null, 'type' => 'transfer_out', 'amount' => -$share, 'txn_id' => null,
                      'source_table' => 'cost_transfers', 'source_id' => $transfer_id, 'notes' => "$who cost to piglets ($ref)"];
        $moved += $share;
    }
    if ($moved > 0) {
        $weights = array_fill_keys(array_map('intval', $piglet_ids), 1);
        foreach (FarmBooks::split(round($moved, 2), $weights) as $pid => $part) {
            $entries[] = ['animal_id' => (int)$pid, 'date' => null, 'type' => 'transfer_in', 'amount' => $part, 'txn_id' => null,
                          'source_table' => 'cost_transfers', 'source_id' => $transfer_id, 'notes' => "Cost from parents ($ref)"];
        }
    }
    FarmBooks::addBookEntries($conn, $entries);

    // D. Insert Audit Log (Inside Transaction)
    $audit_action = "COST_TRANSFER";
    $audit_details = "Transferred Cost: ₱" . number_format($total_amount, 2) . 
                     " (Sow: ₱" . number_format($input_sow_cost, 2) . ", Boar: ₱" . number_format($input_boar_cost, 2) . ") " .
                     "to $count piglets.";

    $audit_sql = "INSERT INTO audit_logs (USER_ID, USERNAME, ACTION_TYPE, TABLE_NAME, ACTION_DETAILS, IP_ADDRESS) 
                  VALUES (?, ?, ?, 'COST_TRANSFERS', ?, ?)";
    $audit_stmt = $conn->prepare($audit_sql);
    $audit_stmt->execute([$user_id, $username, $audit_action, $audit_details, $ip_address]);

    $conn->commit();
    echo json_encode(['success' => true, 'message' => "Transfer successful. Costs deducted from parents."]);

} catch (Exception $e) {
    if (isset($conn) && $conn->inTransaction()) $conn->rollBack();
    echo json_encode(['success' => false, 'message' => $e->getMessage()]);
}
?>