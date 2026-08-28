<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Access-Control-Allow-Methods: GET, OPTIONS");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    exit(0);
}

include __DIR__ . "/../db.php";

$sql = "SELECT id, name, description FROM exam_categories ORDER BY id ASC";
$result = $conn->query($sql);

$categories = [];
if ($result && $result->num_rows > 0) {
    while ($row = $result->fetch_assoc()) {
        $categories[] = [
            "id" => $row['id'],
            "name" => $row['name'],
            "description" => $row['description']
        ];
    }
}

echo json_encode([
    "status" => "success", 
    "categories" => $categories
]);
?>
