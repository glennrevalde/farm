<?php
// process/searchSuppliers.php
//
// Supplier names for autocomplete (the active vendors of the farm's books).
require_once '../config/Connection.php';
require_once __DIR__ . '/../security/checkAccess.php';
requireAccess(['purchases']);
header('Content-Type: application/json');

$term = trim((string)($_GET['term'] ?? ''));
if ($term === '') {
    echo json_encode([]);
    exit;
}
try {
    $stmt = $conn->prepare("SELECT name FROM vendors WHERE is_active = 1 AND name LIKE ? ORDER BY name ASC LIMIT 10");
    $stmt->execute(['%' . $term . '%']);
    echo json_encode($stmt->fetchAll(PDO::FETCH_COLUMN));
} catch (Exception $e) {
    echo json_encode([]);
}
