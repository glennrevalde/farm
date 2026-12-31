<?php
// process/saveAnimalPurchase.php
//
// Animal purchase: registers the animals bought (one animal record each, cost = acquisition cost and book value)
// and records the purchase in the books: a bill to the supplier (paid later in Accounting), a check or a cash
// voucher, with one line per animal to Livestock (FarmBooks::buyAnimals).
if (session_status() === PHP_SESSION_NONE) session_start();
header('Content-Type: application/json');
error_reporting(0);
ini_set('display_errors', 0);
require_once '../config/Connection.php';
require_once __DIR__ . '/../security/checkAccess.php';
require_once __DIR__ . '/../config/FarmBooks.php';
requireAccess(['purchases']);

$user_id = $_SESSION['user']['USER_ID'] ?? null;
$username = $_SESSION['user']['FULL_NAME'] ?? 'System';
$ip = $_SERVER['REMOTE_ADDR'] ?? '';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    echo json_encode(['success' => false, 'message' => 'Invalid request method.']);
    exit;
}

$post = null;
try {
    $in = json_decode(file_get_contents('php://input'), true);
    if (!is_array($in)) {
        throw new Exception('Invalid data received.');
    }
    $supplier = trim((string)($in['supplier'] ?? ''));
    $date = trim((string)($in['purchase_date'] ?? ''));
    $ref = trim((string)($in['reference_no'] ?? ''));
    $mode = (string)($in['payment_mode'] ?? 'bill');
    $payAccount = (int)($in['pay_account_id'] ?? 0);
    $memo = trim((string)($in['memo'] ?? ''));
    $locationId = (int)($in['location_id'] ?? 0);
    $buildingId = (int)($in['building_id'] ?? 0) ?: null;
    $penId = (int)($in['pen_id'] ?? 0) ?: null;
    $typeId = (int)($in['animal_type_id'] ?? 0) ?: null;
    $breedId = (int)($in['breed_id'] ?? 0) ?: null;
    $animals = is_array($in['animals'] ?? null) ? $in['animals'] : [];

    if ($supplier === '') throw new Exception('Enter the supplier.');
    $day = DateTime::createFromFormat('Y-m-d', $date);
    if (!$day || $day->format('Y-m-d') !== $date) throw new Exception('Enter the date of purchase.');
    if (!in_array($mode, ['bill', 'check', 'cash'], true)) throw new Exception('Choose how the animals are paid for.');
    if ($mode !== 'bill' && !$payAccount) throw new Exception('Choose the cash or bank account the animals are paid from.');
    if (!$locationId) throw new Exception('Choose the location the animals go to.');
    if (!$typeId) throw new Exception('Choose the animal type.');
    if (!$animals) throw new Exception('Add the animals bought.');

    // 1. The animals as entered
    $rows = [];
    $tags = [];
    foreach (array_values($animals) as $i => $a) {
        $tag = trim((string)($a['tag_no'] ?? ''));
        $sex = strtoupper(trim((string)($a['sex'] ?? '')));
        $birth = trim((string)($a['birth_date'] ?? ''));
        $weight = (float)($a['weight'] ?? 0);
        $cost = round((float)($a['cost'] ?? 0), 2);
        $line = 'Row ' . ($i + 1) . ': ';
        if ($tag === '') throw new Exception($line . 'enter the tag number.');
        if (!in_array($sex, ['M', 'F'], true)) throw new Exception($line . 'choose the sex of Tag ' . $tag . '.');
        if ($birth !== '') {
            $b = DateTime::createFromFormat('Y-m-d', $birth);
            if (!$b || $b->format('Y-m-d') !== $birth) throw new Exception($line . 'the birth date of Tag ' . $tag . ' is not a valid date.');
        }
        if ($weight < 0 || $cost < 0) throw new Exception($line . 'the weight and the cost cannot be negative.');
        $key = strtolower($tag);
        if (isset($tags[$key])) throw new Exception('Tag ' . $tag . ' is entered twice.');
        $tags[$key] = true;
        $rows[] = ['tag' => $tag, 'sex' => $sex, 'birth' => $birth !== '' ? $birth : null, 'weight' => $weight, 'cost' => $cost];
    }

    $conn->beginTransaction();

    // 2. Tags already on the farm
    $ph = implode(',', array_fill(0, count($rows), '?'));
    $dup = $conn->prepare("SELECT TAG_NO FROM animal_records WHERE IS_ACTIVE = 1 AND TAG_NO IN ($ph)");
    $dup->execute(array_column($rows, 'tag'));
    $taken = $dup->fetchAll(PDO::FETCH_COLUMN);
    if ($taken) {
        throw new Exception('These tag numbers are already used by animals on the farm: ' . implode(', ', $taken) . '.');
    }

    // 3. The books: the supplier and the bill / check / cash voucher
    $vendorId = FarmBooks::nameId('supplier', $supplier);
    $batch = uniqid('PUR-');
    $post = FarmBooks::buyAnimals(array_map(fn($r) => ['tag' => $r['tag'], 'cost' => $r['cost']], $rows), [
        'vendor_id' => $vendorId, 'date' => $date, 'ref' => $ref, 'mode' => $mode, 'pay_account_id' => $payAccount,
        'memo' => $memo !== '' ? $memo : 'Animals bought: ' . count($rows) . ' head', 'farm_ref' => 'purchase:' . $batch,
    ]);

    // 4. The animal records (classified by age and sex like the animals added on Animal Records) and book values
    $insert = $conn->prepare("INSERT INTO animal_records
        (TAG_NO, ANIMAL_TYPE_ID, BREED_ID, BIRTH_DATE, SEX, CURRENT_STATUS, LOCATION_ID, BUILDING_ID, PEN_ID, IS_ACTIVE, CREATED_AT,
         ACQUISITION_COST, IS_PURCHASED, CURRENT_ACTUAL_WEIGHT, PURCHASE_TXN_ID)
        VALUES (?, ?, ?, ?, ?, 'Active', ?, ?, ?, 1, NOW(), ?, 1, ?, ?)");
    $classify = $conn->prepare("UPDATE animal_records SET CLASS_ID = (
            SELECT IFNULL(
                (SELECT CLASS_ID FROM animal_classifications WHERE DATEDIFF(NOW(), ?) BETWEEN MIN_DAYS AND MAX_DAYS
                    AND (REQUIRED_SEX IS NULL OR REQUIRED_SEX = ?) LIMIT 1),
                (SELECT CLASS_ID FROM animal_classifications WHERE STAGE_NAME = 'Unknown Stage' LIMIT 1)))
        WHERE ANIMAL_ID = ?");
    $unknown = $conn->prepare("UPDATE animal_records SET CLASS_ID = (SELECT CLASS_ID FROM animal_classifications WHERE STAGE_NAME = 'Unknown Stage' LIMIT 1) WHERE ANIMAL_ID = ?");
    $entries = [];
    foreach ($rows as $r) {
        $insert->execute([$r['tag'], $typeId, $breedId, $r['birth'], $r['sex'], $locationId, $buildingId, $penId, $r['cost'], $r['weight'] ?: null, $post['txn_id']]);
        $aid = (int)$conn->lastInsertId();
        if ($r['birth']) {
            $classify->execute([$r['birth'], $r['sex'], $aid]);
        } else {
            $unknown->execute([$aid]);
        }
        $entries[] = ['animal_id' => $aid, 'date' => $date, 'type' => 'purchase', 'amount' => $r['cost'], 'txn_id' => $post['txn_id'],
            'source_table' => 'animal_records', 'source_id' => $batch, 'notes' => "Bought from $supplier" . ($ref !== '' ? " ($ref)" : '')];
    }
    FarmBooks::addBookEntries($conn, $entries);

    // 5. Audit log
    $how = ['bill' => 'bill (pay later)', 'check' => 'check', 'cash' => 'cash voucher'][$mode];
    $details = "Animal purchase from $supplier: " . count($rows) . " head (" . implode(', ', array_column($rows, 'tag')) . "), total ₱"
             . number_format($post['total'], 2) . ($post['txn_no'] ? ", recorded as $how {$post['txn_no']}" : '') . '.';
    $conn->prepare("INSERT INTO audit_logs (USER_ID, USERNAME, ACTION_TYPE, TABLE_NAME, ACTION_DETAILS, IP_ADDRESS) VALUES (?, ?, 'ANIMAL_PURCHASE', 'ANIMAL_RECORDS', ?, ?)")
         ->execute([$user_id, $username, $details, $ip]);

    $conn->commit();
    echo json_encode(['success' => true, 'message' => count($rows) . ' animal(s) registered.' . ($post['txn_no'] ? " Recorded in Accounting as {$post['txn_no']}." : '')]);

} catch (Throwable $e) {
    if (isset($conn) && $conn->inTransaction()) {
        $conn->rollBack();
    }
    if ($post && $post['txn_id']) {
        FarmBooks::undoQuietly([$post['txn_id']], $e->getMessage());
    }
    if ($e instanceof PDOException) {
        error_log('[FarmSystem] saveAnimalPurchase: ' . $e->getMessage());
    }
    echo json_encode(['success' => false, 'message' => $e instanceof PDOException ? 'A database error occurred.' : $e->getMessage()]);
}
