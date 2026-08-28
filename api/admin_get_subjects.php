<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");

include_once __DIR__ . "/../db.php";

$page = isset($_GET['page']) ? (int)$_GET['page'] : 1;
$limit = isset($_GET['limit']) ? (int)$_GET['limit'] : 20;
$search = isset($_GET['search']) ? $conn->real_escape_string($_GET['search']) : '';
$offset = ($page - 1) * $limit;

$whereClause = "";
if (!empty($search)) {
    $whereClause = "WHERE subject LIKE '%$search%'";
}

$countQuery = "SELECT COUNT(DISTINCT subject) as total FROM generated_question_bank $whereClause";
$countResult = $conn->query($countQuery);
$total = 0;
if ($countResult && $row = $countResult->fetch_assoc()) {
    $total = (int)$row['total'];
}
$totalPages = ceil($total / $limit);

$query = "SELECT DISTINCT subject FROM generated_question_bank $whereClause ORDER BY subject ASC LIMIT $limit OFFSET $offset";
$result = $conn->query($query);

$data = [];
if ($result) {
    while ($row = $result->fetch_assoc()) {
        $data[] = $row;
    }
}

echo json_encode([
    "success" => true,
    "data" => $data,
    "total" => $total,
    "page" => $page,
    "total_pages" => $totalPages
]);
?>
