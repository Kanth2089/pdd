<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    exit(0);
}

include __DIR__ . "/../db.php";

$data = json_decode(file_get_contents("php://input"), true) ?? $_POST;

$user_id = isset($data['user_id']) ? intval($data['user_id']) : 0;
if ($user_id <= 0) {
    session_start();
    $user_id = isset($_SESSION['user_id']) ? intval($_SESSION['user_id']) : 0;
}

$category = isset($data['category']) ? trim($data['category']) : '';
$subject = isset($data['subject']) ? trim($data['subject']) : '';
$topic = isset($data['topic']) ? trim($data['topic']) : '';
$score = isset($data['score']) ? intval($data['score']) : 0;
$total_questions = isset($data['total_questions']) ? intval($data['total_questions']) : 0;

$correct = isset($data['correct_answers']) ? intval($data['correct_answers']) : 0;
$wrong = isset($data['wrong_answers']) ? intval($data['wrong_answers']) : 0;
$started_at = isset($data['started_at']) ? trim($data['started_at']) : null;
$completed_at = isset($data['completed_at']) ? trim($data['completed_at']) : null;

if ($user_id <= 0) {
    echo json_encode(["success" => false, "message" => "User not authenticated or user_id missing"]);
    exit();
}

if (empty($category) || empty($subject) || empty($topic) || $total_questions <= 0) {
    echo json_encode(["success" => false, "message" => "Missing required fields"]);
    exit();
}

$stmt = $conn->prepare(
    "INSERT INTO exam_attempts 
     (user_id, category, subject, topic, score, total_questions, correct_answers, wrong_answers, started_at, completed_at) 
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
);
$stmt->bind_param("isssiiiiss", $user_id, $category, $subject, $topic, $score, $total_questions, $correct, $wrong, $started_at, $completed_at);

if ($stmt->execute()) {
    // Log activity
    $meta = json_encode([
        'score' => $score,
        'total' => $total_questions,
        'correct' => $correct,
        'wrong' => $wrong
    ]);
    
    $logStmt = $conn->prepare(
        "INSERT INTO user_activity_logs (user_id, activity_type, activity_action, reference_name, metadata) VALUES (?, 'exam', 'completed', ?, ?)"
    );
    $ref = "$category - $subject";
    $logStmt->bind_param("iss", $user_id, $ref, $meta);
    $logStmt->execute();
    $logStmt->close();

    echo json_encode(["success" => true, "message" => "Attempt saved successfully"]);
} else {
    echo json_encode(["success" => false, "message" => "Database error: " . $conn->error]);
}
$stmt->close();
?>
