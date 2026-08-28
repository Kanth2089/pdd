<?php
/**
 * Admin Delete Book API
 * POST /api/admin_delete_book.php
 * Expects JSON: { "admin_key": "...", "id": "..." }
 */
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { exit(0); }

include __DIR__ . "/../db.php";

$data = json_decode(file_get_contents("php://input"), true);
if (!$data) $data = $_POST;

$admin_key = isset($data['admin_key']) ? trim($data['admin_key']) : '';
if ($admin_key !== 'admin_uid_20') {
    http_response_code(403);
    echo json_encode(["status" => "error", "message" => "Admin access required"]);
    exit();
}

$id = isset($data['id']) ? intval($data['id']) : 0;
if ($id <= 0) {
    echo json_encode(["status" => "error", "message" => "Invalid book ID"]);
    exit();
}

$stmt = $conn->prepare("DELETE FROM books WHERE id = ?");
$stmt->bind_param("i", $id);

if ($stmt->execute()) {
    echo json_encode(["status" => "success", "message" => "Book deleted successfully"]);
} else {
    echo json_encode(["status" => "error", "message" => "Failed to delete book: " . $stmt->error]);
}

$stmt->close();
?>
