<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Access-Control-Allow-Methods: GET, OPTIONS");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    exit(0);
}

include __DIR__ . "/../db.php";

$exam_id = isset($_GET['exam_id']) ? intval($_GET['exam_id']) : 0;
$page = isset($_GET['page']) ? max(1, intval($_GET['page'])) : 1;
$limit = isset($_GET['limit']) ? max(1, intval($_GET['limit'])) : 50;
$random = isset($_GET['random']) ? filter_var($_GET['random'], FILTER_VALIDATE_BOOLEAN) : false;

if ($exam_id <= 0) {
    echo json_encode(["status" => "error", "message" => "Valid Exam ID is required"]);
    exit();
}

$offset = ($page - 1) * $limit;

// Count total questions for pagination
$countSql = "SELECT COUNT(*) as total FROM exam_questions WHERE exam_id = $exam_id";
$countResult = $conn->query($countSql);
$total = 0;
if ($countResult && $row = $countResult->fetch_assoc()) {
    $total = intval($row['total']);
}

// Fetch questions
$orderBy = $random ? "ORDER BY RAND()" : "ORDER BY id ASC";
$sql = "SELECT eq.*, e.category_name, e.exam_name 
        FROM exam_questions eq 
        JOIN exams e ON eq.exam_id = e.id 
        WHERE eq.exam_id = $exam_id 
        $orderBy LIMIT $limit OFFSET $offset";
$result = $conn->query($sql);

$questions = [];
if ($result && $result->num_rows > 0) {
    while ($row = $result->fetch_assoc()) {
        $questions[] = [
            "id" => $row['id'],
            "exam_id" => $row['exam_id'],
            "category" => $row['category_name'],
            "exam_name" => $row['exam_name'],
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
    "exam_id" => $exam_id,
    "total" => $total,
    "page" => $page,
    "limit" => $limit,
    "questions" => $questions
]);
?>
