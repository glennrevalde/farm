<?php
// process/undoFeedTransaction.php
//
// "Undo last feeding": removes the latest feeding (the whole batch it belongs to, or one record without a
// batch) at the user's location (all locations for a user who is not restricted to one). The feed goes back into
// the accounting inventory and the cost comes off the animals' book values. Undoing an older record by its id
// (ft_id) is a reversal, kept for the farm's Super Admins like the batch reversal page.
if (session_status() === PHP_SESSION_NONE) session_start();
header('Content-Type: application/json');
require_once '../config/Connection.php';
require_once __DIR__ . '/../security/checkAccess.php';
require_once __DIR__ . '/../config/FarmBooks.php';
requireAccess(['feeding']);
require_once __DIR__ . '/../functions/getUsersLocation.php';

$user_id = $_SESSION['user']['USER_ID'] ?? null;
$username = $_SESSION['user']['FULL_NAME'] ?? 'System';
$ip = $_SERVER['REMOTE_ADDR'] ?? '';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    echo json_encode(['success' => false, 'message' => 'Invalid Request Method']);
    exit;
}

try {
    $conn->beginTransaction();

    $action = $_POST['action'] ?? null;
    $ft_id = (int)($_POST['ft_id'] ?? 0);
    $target_batch_id = null;
    $target_single_id = null;

    // 1. What to undo
    if ($action === 'undo_last') {
        $loc = (int)($USER_LOCATION_ ?? 0);
        if ($loc !== 1000) {
            // a user restricted to one location undoes the latest feeding there (none assigned: nothing to undo)
            $st = $conn->prepare("SELECT ft.FT_ID, ft.BATCH_ID FROM feed_transactions ft
                                    LEFT JOIN animal_records a ON a.ANIMAL_ID = ft.ANIMAL_ID
                                   WHERE COALESCE(ft.LOCATION_ID, a.LOCATION_ID) = ? ORDER BY ft.FT_ID DESC LIMIT 1");
            $st->execute([$loc]);
            $latest = $st->fetch(PDO::FETCH_ASSOC);
        } else {
            $latest = $conn->query("SELECT FT_ID, BATCH_ID FROM feed_transactions ORDER BY FT_ID DESC LIMIT 1")->fetch(PDO::FETCH_ASSOC);
        }
        if (!$latest) {
            throw new Exception("No feeding records found to undo.");
        }
        if (!empty($latest['BATCH_ID'])) {
            $target_batch_id = $latest['BATCH_ID'];
        } else {
            $target_single_id = (int)$latest['FT_ID'];
        }
    } elseif ($ft_id) {
        if ((int)($_SESSION['user']['USER_TYPE'] ?? 0) !== 4) {
            throw new Exception('Only a farm Super Admin can undo an earlier feeding. Use Undo Last Feeding, or ask a Super Admin to reverse the batch.');
        }
        $stmt = $conn->prepare("SELECT BATCH_ID FROM feed_transactions WHERE FT_ID = ?");
        $stmt->execute([$ft_id]);
        $row = $stmt->fetch(PDO::FETCH_ASSOC);
        if ($row && !empty($row['BATCH_ID'])) {
            $target_batch_id = $row['BATCH_ID'];
        } else {
            $target_single_id = $ft_id;
        }
    } else {
        throw new Exception("Invalid parameters.");
    }

    // 2. Lock the records
    if ($target_batch_id) {
        $stmt = $conn->prepare("SELECT * FROM feed_transactions WHERE BATCH_ID = ? FOR UPDATE");
        $stmt->execute([$target_batch_id]);
    } else {
        $stmt = $conn->prepare("SELECT * FROM feed_transactions WHERE FT_ID = ? FOR UPDATE");
        $stmt->execute([$target_single_id]);
    }
    $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);
    if (!$rows) {
        throw new Exception("Transaction record not found.");
    }
    $total_qty_restored = array_sum(array_map(fn($r) => (float)$r['QUANTITY_KG'], $rows));

    // 3. Remove the feeding cost booked on each animal, then the records
    $delOp = $conn->prepare("DELETE FROM operational_cost
                             WHERE animal_id = ? AND datetime_created = ? AND operation_cost = ? AND description LIKE 'Feed:%'
                             ORDER BY op_cost_id DESC LIMIT 1");
    foreach ($rows as $r) {
        if ((float)$r['TRANSACTION_COST'] > 0) {
            $delOp->execute([$r['ANIMAL_ID'], $r['TRANSACTION_DATE'], $r['TRANSACTION_COST']]);
        }
    }
    if ($target_batch_id) {
        $conn->prepare("DELETE FROM feed_transactions WHERE BATCH_ID = ?")->execute([$target_batch_id]);
    } else {
        $conn->prepare("DELETE FROM feed_transactions WHERE FT_ID = ?")->execute([$target_single_id]);
    }

    // 4. Feed back into stock in the books; the animals' book values follow
    $ref = $target_batch_id ?: ('FT-' . $target_single_id);
    $res = farm_reverse_usage($conn, 'feed', $rows, "Feeding undone ($ref)", $ref);

    $audit_msg = $target_batch_id
        ? "Undid Last Bulk Feed (Batch: $target_batch_id). Restored " . farm_qty($total_qty_restored, 'kg') . " (Removed " . count($rows) . " records)."
        : "Undid Feed Transaction (ID: $target_single_id). Restored " . farm_qty($total_qty_restored, 'kg') . ".";
    if ($res['txns']) {
        $audit_msg .= ' Books: ' . implode(', ', array_map([FarmBooks::class, 'txnNo'], $res['txns'])) . '.';
    }
    $audit = $conn->prepare("INSERT INTO audit_logs (USER_ID, USERNAME, ACTION_TYPE, TABLE_NAME, ACTION_DETAILS, IP_ADDRESS)
                             VALUES (?, ?, 'UNDO_FEED', 'FEED_TRANSACTIONS', ?, ?)");
    $audit->execute([$user_id, $username, $audit_msg, $ip]);

    $conn->commit();
    $res = null;    // committed: nothing to undo in the books
    echo json_encode([
        'success' => true,
        'message' => "Undo Successful. " . farm_qty($total_qty_restored, 'kg') . " restored to inventory."
    ]);

} catch (Throwable $e) {
    // the farm side did not save: the stock put back in the books comes out again
    farm_undo_reversal($res ?? null, $e->getMessage());
    if ($conn->inTransaction()) {
        $conn->rollBack();
    }
    if ($e instanceof PDOException) {
        error_log('[FarmSystem] undoFeedTransaction: ' . $e->getMessage());
    }
    echo json_encode(['success' => false, 'message' => $e instanceof PDOException ? 'A database error occurred.' : $e->getMessage()]);
}
