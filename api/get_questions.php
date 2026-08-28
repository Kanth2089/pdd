<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET");
header("Access-Control-Allow-Headers: Content-Type");

require_once '../db.php'; // Include the database connection

// Check if category is provided
if (!isset($_GET['category']) || empty(trim($_GET['category']))) {
    echo json_encode([
        "success" => false,
        "message" => "Category is required"
    ]);
    exit();
}

$category = trim($_GET['category']);
$limit = isset($_GET['limit']) ? (int)$_GET['limit'] : 100;
$random = isset($_GET['random']) && $_GET['random'] === 'true';

// Validate limit
if ($limit <= 0) $limit = 100;

// Prepare the query
if ($random) {
    $sql = "SELECT * FROM exam_questions WHERE category = ? ORDER BY RAND() LIMIT ?";
} else {
    $sql = "SELECT * FROM exam_questions WHERE category = ? ORDER BY id ASC LIMIT ?";
}

$stmt = $conn->prepare($sql);

if (!$stmt) {
    echo json_encode([
        "success" => false,
        "message" => "Database query failed: " . $conn->error
    ]);
    exit();
}

$stmt->bind_param("si", $category, $limit);
$stmt->execute();
$result = $stmt->get_result();

$questions = [];
while ($row = $result->fetch_assoc()) {
    $questions[] = $row;
}

echo json_encode([
    "success" => true,
    "category" => $category,
    "total" => count($questions),
    "questions" => $questions
]);

$stmt->close();
$conn->close();
?>
