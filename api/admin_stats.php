<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");

include_once __DIR__ . "/../db.php";

// Simple count helper
function getCount($conn, $table) {
    $query = "SELECT COUNT(*) as total FROM $table";
    $result = $conn->query($query);
    if ($result && $row = $result->fetch_assoc()) {
        return (int)$row['total'];
    }
    return 0;
}

// Count distinct subjects
function getDistinctCount($conn, $table, $column) {
    $query = "SELECT COUNT(DISTINCT $column) as total FROM $table";
    $result = $conn->query($query);
    if ($result && $row = $result->fetch_assoc()) {
        return (int)$row['total'];
    }
    return 0;
}

try {
    $counts = [
        "users" => getCount($conn, "users"),
        "questions" => getCount($conn, "generated_question_bank") + getCount($conn, "question_bank") + getCount($conn, "exam_questions"),
        "books" => getCount($conn, "books"),
        "exams" => getCount($conn, "exams"),
        "categories" => getCount($conn, "exam_categories"),
        "attempts" => getCount($conn, "exam_attempts"),
        "support_issues" => getCount($conn, "support_issues"),
        "timetables" => getCount($conn, "timetables"),
        "subjects" => getDistinctCount($conn, "generated_question_bank", "subject")
    ];

    echo json_encode([
        "success" => true,
        "counts" => $counts
    ]);
} catch (Exception $e) {
    echo json_encode([
        "success" => false,
        "message" => "Database error: " . $e->getMessage()
    ]);
}
?>
