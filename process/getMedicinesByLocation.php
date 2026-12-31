<?php
// process/getMedicinesByLocation.php
//
// Medicines in stock at a farm location (inventory of the books), in the shape the farm pages use.
error_reporting(0);
include '../config/Connection.php';
require_once __DIR__ . '/../security/checkAccess.php';
require_once __DIR__ . '/../config/FarmBooks.php';
requireFarmMember();

header('Content-Type: application/json');
$location_id = (int)($_GET['location_id'] ?? 0);
if (!$location_id) {
    echo json_encode([]);
    exit;
}
echo json_encode(farm_stock_shape($conn, 'medication', $location_id,
    ['item_id' => 'SUPPLY_ID', 'name' => 'SUPPLY_NAME', 'qty' => 'TOTAL_STOCK', 'unit' => 'UNIT_ABBR', 'unit_cost' => 'UNIT_COST']));
