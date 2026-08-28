<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Access-Control-Allow-Methods: GET, OPTIONS");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    exit(0);
}

include __DIR__ . "/../db.php";

$category = isset($_GET['category']) ? trim($_GET['category']) : '';

if (empty($category)) {
    echo json_encode(["status" => "error", "message" => "Category is required"]);
    exit();
}

$category = $conn->real_escape_string($category);

$sql = "SELECT id, category_name, exam_name, description FROM exams WHERE category_name = '$category' ORDER BY id ASC";
$result = $conn->query($sql);

$exams = [];
if ($result && $result->num_rows > 0) {
    while ($row = $result->fetch_assoc()) {
        $exams[] = [
            "id" => $row['id'],
            "category" => $row['category_name'],
            "exam_name" => $row['exam_name'],
            "description" => $row['description']
        ];
    }
}

echo json_encode([
    "status" => "success", 
    "category" => $category,
    "exams" => $exams
]);
?>
