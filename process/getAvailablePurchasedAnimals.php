<?php
// process/getAvailablePurchasedAnimals.php
//
// Animal purchases recorded before the farm had its books that are not registered as animals yet (the farm's
// old purchase records, kept in legacy_items). New purchases register their animals on the Animal Purchases
// page, so this list only empties over time.
error_reporting(0);
ini_set('display_errors', 0);
header('Content-Type: application/json');

include '../config/Connection.php';
require_once __DIR__ . '/../security/checkAccess.php';
require_once __DIR__ . '/../config/FarmBooks.php';
requireAccess(['animal_record']);

try {
    if (!farm_has_table($conn, 'legacy_items')) {
        echo json_encode(['success' => true, 'items' => []]);
        exit;
    }
    $sql = "SELECT i.ITEM_ID, i.ITEM_NAME, i.UNIT_COST, i.ITEM_DESCRIPTION, i.ITEM_NET_WEIGHT, i.TOTAL_COST,
                   i.LOCATION_ID, i.BUILDING_ID, i.PEN_ID, l.LOCATION_NAME, b.BUILDING_NAME, p.PEN_NAME
              FROM legacy_items i
              LEFT JOIN locations l ON i.LOCATION_ID = l.LOCATION_ID
              LEFT JOIN buildings b ON i.BUILDING_ID = b.BUILDING_ID
              LEFT JOIN pens p ON i.PEN_ID = p.PEN_ID
             WHERE i.ITEM_TYPE_ID = 13 AND i.STATUS = 1
               AND NOT EXISTS (SELECT 1 FROM animal_records ar WHERE ar.ANIMAL_ITEM_ID = i.ITEM_ID)
             ORDER BY i.CREATED_AT DESC";
    echo json_encode(['success' => true, 'items' => $conn->query($sql)->fetchAll(PDO::FETCH_ASSOC)]);
} catch (Exception $e) {
    error_log('[FarmSystem] getAvailablePurchasedAnimals: ' . $e->getMessage());
    echo json_encode(['success' => false, 'message' => 'Failed to fetch purchase records.']);
}
