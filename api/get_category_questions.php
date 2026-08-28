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
$page = isset($_GET['page']) ? max(1, intval($_GET['page'])) : 1;
$limit = isset($_GET['limit']) ? max(1, intval($_GET['limit'])) : 50;
$random = isset($_GET['random']) ? filter_var($_GET['random'], FILTER_VALIDATE_BOOLEAN) : false;

if (empty($category)) {
    echo json_encode(["status" => "error", "message" => "Category is required"]);
    exit();
}

$category = $conn->real_escape_string($category);
$offset = ($page - 1) * $limit;

// Count total questions for pagination
$countSql = "SELECT COUNT(*) as total FROM question_bank WHERE exam_category = '$category'";
$countResult = $conn->query($countSql);
$total = 0;
if ($countResult && $row = $countResult->fetch_assoc()) {
    $total = intval($row['total']);
}

// Fetch questions
$orderBy = $random ? "ORDER BY RAND()" : "ORDER BY id ASC";
$sql = "SELECT * FROM question_bank WHERE exam_category = '$category' $orderBy LIMIT $limit OFFSET $offset";
$result = $conn->query($sql);

$questions = [];
if ($result && $result->num_rows > 0) {
    while ($row = $result->fetch_assoc()) {
        $questions[] = [
            "id" => $row['id'],
            "category" => $row['exam_category'],
            "subject" => $row['subject'],
            "topic" => $row['topic'],
            "difficulty" => $row['difficulty'],
            "question" => $row['question'],
            "option1" => $row['option_a'],
            "option2" => $row['option_b'],
            "option3" => $row['option_c'],
            "option4" => $row['option_d'],
            "answer" => $row['correct_answer'],
            "explanation" => $row['explanation']
        ];
    }
}

echo json_encode([
    "status" => "success", 
    "category" => $category,
    "total" => $total,
    "page" => $page,
    "limit" => $limit,
    "questions" => $questions
]);
?>
