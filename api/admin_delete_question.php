<?php
/**
 * Admin Delete Question API
 * DELETE /api/admin_delete_question.php?id=X&admin_key=admin_uid_20
 */
ob_start(); // Buffer output to prevent HTML leak
header("Content-Type: application/json; charset=utf-8");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Access-Control-Allow-Methods: DELETE, POST, OPTIONS");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { exit(0); }

try {
    include __DIR__ . "/../db.php";

    // Accept via query param or body
    $raw_input = file_get_contents("php://input");
    $data = json_decode($raw_input, true) ?? [];
    
    $admin_key = $_GET['admin_key'] ?? $data['admin_key'] ?? '';
    if ($admin_key !== 'admin_uid_20') {
        ob_clean();
        http_response_code(403);
        echo json_encode(["success" => false, "message" => "Admin access required"]);
        exit();
    }

    $id = isset($_GET['id']) ? intval($_GET['id']) : (isset($data['id']) ? intval($data['id']) : 0);
    if ($id <= 0) {
        ob_clean();
        echo json_encode(["success" => false, "message" => "Valid question id required"]);
        exit();
    }

    $stmt = $conn->prepare("DELETE FROM exam_questions WHERE id = ?");
    if (!$stmt) {
        throw new Exception("Prepare failed: " . $conn->error);
    }
    
    $stmt->bind_param("i", $id);
    if ($stmt->execute()) {
        ob_clean();
        echo json_encode(["success" => true, "message" => "Question deleted successfully"]);
    } else {
        throw new Exception("Delete failed: " . $stmt->error);
    }
    $stmt->close();
} catch (Throwable $e) {
    ob_clean();
    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Server error. Please try again."
    ]);
}
?>
