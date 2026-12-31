<?php
if (session_status() === PHP_SESSION_NONE) session_start();
header('Content-Type: application/json');
require_once '../config/Connection.php';
require_once __DIR__ . '/../security/checkAccess.php';
requireAccess(['file_concerns', 'concerns']);

try {
    if ($_SERVER['REQUEST_METHOD'] !== 'POST') throw new Exception("Invalid request.");

    $id = (int)($_POST['id'] ?? 0);
    $category = $_POST['category'] ?? '';
    $priority = $_POST['priority'] ?? '';
    $status = $_POST['status'] ?? 'Pending';
    $subject = trim($_POST['subject'] ?? '');

    if (!$id || empty($subject)) throw new Exception("Invalid data provided.");
    if (!in_array($status, ['Pending', 'Read', 'Archived'], true)) throw new Exception("Invalid status.");

    // SECURITY CHECK: Verify the current status in the database before proceeding
    $stmt_check = $conn->prepare("SELECT USER_ID, STATUS FROM concerns WHERE CONCERN_ID = ?");
    $stmt_check->execute([$id]);
    $concern = $stmt_check->fetch(PDO::FETCH_ASSOC);
    if (!$concern) throw new Exception("Concern not found.");
    $current_status = $concern['STATUS'];

    // Only the user who filed the concern may edit it (farm Super Admins may edit any concern)
    if ((int)($_SESSION['user']['USER_TYPE'] ?? 0) !== 4 && (int)$concern['USER_ID'] !== (int)($_SESSION['user']['USER_ID'] ?? 0)) {
        throw new Exception("You can only edit concerns that you filed.");
    }

    if ($current_status !== 'Pending') {
        throw new Exception("Security Error: This concern has already been reviewed (marked as Read/Archived) and can no longer be edited.");
    }

    // Proceed with Update
    $stmt = $conn->prepare("UPDATE concerns SET CATEGORY = ?, PRIORITY = ?, STATUS = ?, SUBJECT = ? WHERE CONCERN_ID = ?");
    $stmt->execute([$category, $priority, $status, $subject, $id]);

    echo json_encode(['success' => true]);
} catch (Exception $e) {
    echo json_encode(['success' => false, 'message' => $e->getMessage()]);
}
?>