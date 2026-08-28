<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");

include_once __DIR__ . "/../db.php";

$page     = isset($_GET['page'])     ? max(1, (int)$_GET['page'])               : 1;
$limit    = isset($_GET['limit'])    ? min(100, max(1, (int)$_GET['limit']))     : 20;
$search   = isset($_GET['search'])   ? $conn->real_escape_string($_GET['search']) : '';
$category = isset($_GET['category']) ? $conn->real_escape_string($_GET['category']) : '';
$subject  = isset($_GET['subject'])  ? $conn->real_escape_string($_GET['subject'])  : '';
$offset   = ($page - 1) * $limit;

$conditions = [];
if (!empty($search)) {
    $conditions[] = "(question LIKE '%$search%' OR explanation LIKE '%$search%' OR category LIKE '%$search%')";
}
if (!empty($category) && strtolower($category) !== 'all') {
    $conditions[] = "category LIKE '%$category%'";
}
if (!empty($subject) && strtolower($subject) !== 'all') {
    $conditions[] = "subject LIKE '%$subject%'";
}

$whereClause = count($conditions) > 0 ? "WHERE " . implode(" AND ", $conditions) : "";

try {
    $countResult = $conn->query("SELECT COUNT(*) as total FROM exam_questions $whereClause");
    $total = $countResult ? (int)$countResult->fetch_assoc()['total'] : 0;

    $result = $conn->query("SELECT * FROM exam_questions $whereClause ORDER BY id DESC LIMIT $limit OFFSET $offset");
    $questions = [];
    if ($result) {
        while ($row = $result->fetch_assoc()) {
            $questions[] = $row;
        }
    }

    echo json_encode([
        "success"     => true,
        "total"       => $total,
        "page"        => $page,
        "limit"       => $limit,
        "total_pages" => (int)ceil($total / $limit),
        "data"        => $questions
    ]);
} catch (Exception $e) {
    echo json_encode(["success" => false, "message" => "Database error: " . $e->getMessage()]);
}
?>
