<?php
// process/addGroupAnimalSell.php
//
// Group sale: the selected animals to one buyer on one date, as one batch. In the books: a sales receipt (paid
// now) or an invoice (on account) to the buyer with one line per animal, and the animals' book values out of
// Livestock into Cost of Livestock Sold (FarmBooks::sellAnimals).
if (session_status() === PHP_SESSION_NONE) session_start();
header('Content-Type: application/json');
include '../config/Connection.php';
require_once __DIR__ . '/../security/checkAccess.php';
require_once __DIR__ . '/../config/FarmBooks.php';
requireAccess(['group_sell_animals']);

// Force JSON response
ob_start();

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    ob_end_clean();
    echo json_encode(['success' => false, 'message' => 'Invalid Request Method.']); exit;
}

$post = null;
try {
    $animal_ids = array_values(array_unique(array_filter(array_map('intval', (array)($_POST['animal_ids'] ?? [])))));
    $costs = $_POST['costs'] ?? [];
    if (!is_array($costs)) $costs = [];
    $buyer_name = trim((string)($_POST['customer_name'] ?? ''));
    $notes = trim((string)($_POST['notes'] ?? ''));
    $payment_mode = ($_POST['payment_mode'] ?? 'receipt') === 'invoice' ? 'invoice' : 'receipt';
    $deposit_account_id = (int)($_POST['deposit_account_id'] ?? 0);

    // Date of Sale picked on the page (Y-m-d). The current time is added once so the whole batch shares
    // one timestamp (reverse_sale_transaction.php groups and reverses batches by sale_date).
    $sale_date_in = trim((string)($_POST['sale_date'] ?? ''));
    if ($sale_date_in === '') {
        $sale_date = date('Y-m-d H:i:s');
    } else {
        $sale_day = DateTime::createFromFormat('Y-m-d', $sale_date_in);
        if (!$sale_day || $sale_day->format('Y-m-d') !== $sale_date_in) {
            throw new Exception("Invalid Date of Sale.");
        }
        $sale_date = $sale_date_in . ' ' . date('H:i:s');
    }

    // Optional Lump Sum Override
    $exact_lump_sum_total = isset($_POST['exact_lump_sum_total']) ? floatval($_POST['exact_lump_sum_total']) : 0;
    $current_user = $_SESSION['user']['USER_ID'] ?? 0;

    if (empty($animal_ids)) {
        throw new Exception("No animals selected for sale.");
    }
    if ($buyer_name === '') {
        throw new Exception("Buyer name is required.");
    }

    // Only animals that came with a cost row are processed (keeps the lump-sum remainder on the last processed one)
    $animal_ids = array_values(array_filter($animal_ids, function ($aid) use ($costs) {
        return isset($costs[$aid]) && is_array($costs[$aid]);
    }));
    if (!$animal_ids) {
        throw new Exception("Invalid cost mapping sent to server.");
    }

    $batch_id = uniqid('SALE-');
    $conn->beginTransaction();

    // 1. Lock the animals and make sure they are still on the farm (stale page / double submit must not sell one twice)
    $lockStmt = $conn->prepare("SELECT ANIMAL_ID, TAG_NO FROM animal_records WHERE ANIMAL_ID = ? AND IS_ACTIVE = 1 AND CURRENT_STATUS != 'Sold' FOR UPDATE");
    $count = count($animal_ids);
    $running_total_revenue = 0;
    $rows = [];
    $sales = [];
    foreach ($animal_ids as $i => $id) {
        $lockStmt->execute([$id]);
        $tag = $lockStmt->fetchColumn(1);
        if ($tag === false) {
            throw new Exception("Animal ID $id is no longer active or was already sold. Please reload the page.");
        }
        $data = $costs[$id];
        $sale_price = floatval($data['sale_price'] ?? 0);
        if ($exact_lump_sum_total > 0) {
            if ($i === $count - 1) {
                $sale_price = round($exact_lump_sum_total - $running_total_revenue, 2);   // last one takes the exact remainder
            }
            $running_total_revenue += $sale_price;
        }
        if ($sale_price < 0) {
            throw new Exception("The price of Tag $tag cannot be negative.");
        }
        $weight = floatval($data['weight'] ?? 0);
        $rows[$id] = ['tag' => $tag, 'price' => $sale_price, 'weight' => $weight, 'overhead' => floatval($data['overhead'] ?? 0),
            'acq' => floatval($data['acq'] ?? 0), 'feed' => floatval($data['feed'] ?? 0), 'med' => floatval($data['med'] ?? 0),
            'vac' => floatval($data['vac'] ?? 0), 'chk' => floatval($data['chk'] ?? 0), 'vit' => floatval($data['vit'] ?? 0)];
        $sales[$id] = ['tag' => $tag, 'price' => $sale_price, 'weight' => $weight];
    }

    // 2. The books: the buyer, the sales receipt / invoice and the cost of the animals sold
    $customer_id = FarmBooks::nameId('buyer', $buyer_name);
    $post = FarmBooks::sellAnimals($conn, $sales, [
        'customer_id' => $customer_id, 'date' => $sale_date, 'ref' => $batch_id, 'mode' => $payment_mode,
        'deposit_account_id' => $deposit_account_id, 'memo' => "Sale of $count head to $buyer_name" . ($notes !== '' ? " - $notes" : ''),
    ]);

    // 3. Sale rows, animals archived, book values relieved
    $stmt = $conn->prepare("INSERT INTO animal_sales
            (animal_id, sale_date, customer_name, weight_at_sale, price_per_kg, final_sale_price,
             cost_acquisition, cost_feed_total, cost_medication_total, cost_vaccination_total,
             cost_checkup_total, cost_vitamins_total, cost_overhead, total_net_worth, gross_profit, notes, created_by, batch_id,
             customer_id, acct_txn_id, cost_txn_id, book_value)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)");
    $updateStmt = $conn->prepare("UPDATE animal_records SET CURRENT_STATUS = 'Sold', IS_ACTIVE = 0, CURRENT_ACTUAL_WEIGHT = ? WHERE ANIMAL_ID = ?");
    foreach ($rows as $id => $r) {
        $net_worth = $r['acq'] + $r['feed'] + $r['med'] + $r['vac'] + $r['chk'] + $r['vit'] + $r['overhead'];
        $profit = $r['price'] - $net_worth;
        $price_per_kg = ($r['weight'] > 0) ? ($r['price'] / $r['weight']) : 0;
        $stmt->execute([$id, $sale_date, $buyer_name, $r['weight'], $price_per_kg, $r['price'],
            $r['acq'], $r['feed'], $r['med'], $r['vac'], $r['chk'], $r['vit'], $r['overhead'], $net_worth, $profit,
            $notes, $current_user, $batch_id, $customer_id, $post['sale_txn_id'], $post['cost_txn_id'], $post['book_values'][$id] ?? 0]);
        $updateStmt->execute([$r['weight'], $id]);
    }
    FarmBooks::addBookEntries($conn, $post['entries']);

    // 4. Audit log
    $refs = trim($post['sale_txn_no'] . ($post['cost_txn_no'] ? ', ' . $post['cost_txn_no'] : ''), ', ');
    $audit_msg = "Group Sale (Batch: $batch_id) processed for $count animals to Buyer: $buyer_name." . ($refs !== '' ? " Books: $refs." : '');
    $conn->prepare("INSERT INTO audit_logs (USER_ID, USERNAME, ACTION_TYPE, TABLE_NAME, ACTION_DETAILS, IP_ADDRESS) VALUES (?, ?, 'GROUP_SALE', 'ANIMAL_SALES', ?, ?)")
         ->execute([$current_user, $_SESSION['user']['FULL_NAME'] ?? 'System', $audit_msg, $_SERVER['REMOTE_ADDR'] ?? 'Unknown']);

    $conn->commit();
    ob_end_clean();
    echo json_encode([
        'success'  => true,
        'message'  => "Successfully processed sale for $count animals." . ($post['sale_txn_no'] ? " Recorded in Accounting as {$post['sale_txn_no']}." : ''),
        'batch_id' => $batch_id,
    ]);

} catch (Throwable $e) {
    if ($conn->inTransaction()) $conn->rollBack();
    if ($post) {
        FarmBooks::undoQuietly([$post['sale_txn_id'], $post['cost_txn_id']], $e->getMessage());
    }
    if ($e instanceof PDOException) {
        error_log('[FarmSystem] addGroupAnimalSell: ' . $e->getMessage());
    }
    ob_end_clean();
    echo json_encode(['success' => false, 'message' => $e instanceof PDOException ? 'A database error occurred.' : $e->getMessage()]);
}
