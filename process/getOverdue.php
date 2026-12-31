<?php
// process/getOverdue.php
require_once '../config/Connection.php';
header('Content-Type: application/json');

try {
    // Extends your original query to include LOCATION / BUILDING / PEN IDs
    // so urgent_blocker.php can group batches by type + pen + item.
    $sql = "
        SELECT
            e.EVENT_ID,
            e.EVENT_TYPE,
            e.ITEM_ID,
            e.START_DATE,
            e.END_DATE,
            a.ANIMAL_ID,
            a.TAG_NO,
            p.PEN_ID,
            p.PEN_NAME,
            b.BUILDING_ID,
            b.BUILDING_NAME,
            b.LOCATION_ID,
            l.LOCATION_NAME,
            CASE
                WHEN e.EVENT_TYPE = 'Medication'  THEN m.name
                WHEN e.EVENT_TYPE = 'Vitamins'    THEN vs.name
                WHEN e.EVENT_TYPE = 'Vaccination' THEN v.name
                ELSE 'Checkup'
            END AS ITEM_NAME
        FROM event_schedules e
        JOIN  animal_records        a  ON e.ANIMAL_ID   = a.ANIMAL_ID
        LEFT JOIN pens              p  ON a.PEN_ID       = p.PEN_ID
        LEFT JOIN buildings         b  ON p.BUILDING_ID  = b.BUILDING_ID
        LEFT JOIN locations         l  ON b.LOCATION_ID  = l.LOCATION_ID
        LEFT JOIN items m ON m.id = e.ITEM_ID  AND e.EVENT_TYPE = 'Medication'
        LEFT JOIN items vs ON vs.id = e.ITEM_ID AND e.EVENT_TYPE = 'Vitamins'
        LEFT JOIN items v ON v.id = e.ITEM_ID  AND e.EVENT_TYPE = 'Vaccination'
        WHERE e.IS_ACTIVE  = 1
          AND e.STATUS     = 'Pending'
          AND e.START_DATE <= NOW()
          AND a.IS_ACTIVE  = 1
          {LOCATION_FILTER}
        ORDER BY e.START_DATE ASC
    ";

    // Only tasks the user can actually resolve: animals still on the farm, in the user's location
    // (1000 = all locations, same rule as functions/getUsersLocation.php)
    $params  = [];
    $userLoc = $_SESSION['user']['LOCATION_ID'] ?? null;
    if ((string)$userLoc !== '1000') {
        $sql = str_replace('{LOCATION_FILTER}', 'AND a.LOCATION_ID = ?', $sql);
        $params[] = $userLoc;
    } else {
        $sql = str_replace('{LOCATION_FILTER}', '', $sql);
    }

    $stmt = $conn->prepare($sql);
    $stmt->execute($params);
    $events = $stmt->fetchAll(PDO::FETCH_ASSOC);

    echo json_encode($events);

} catch (Exception $e) {
    echo json_encode([]);
}
?>