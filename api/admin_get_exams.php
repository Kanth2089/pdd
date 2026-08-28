<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");

include_once __DIR__ . "/../db.php";

try {
    $page = isset($_GET['page']) ? (int)$_GET['page'] : 1;
    $limit = isset($_GET['limit']) ? (int)$_GET['limit'] : 20;
    $search = isset($_GET['search']) ? $conn->real_escape_string($_GET['search']) : '';
    
    $offset = ($page - 1) * $limit;
    
    $whereClause = "";
    if (!empty($search)) {
        $whereClause = "WHERE exam_name LIKE '%$search%' OR category_name LIKE '%$search%'";
    }
    
    $countQuery = "SELECT COUNT(*) as total FROM exams $whereClause";
    $countResult = $conn->query($countQuery);
    $total = 0;
    if ($countResult) {
        $row = $countResult->fetch_assoc();
        $total = (int)$row['total'];
    }
    
    $query = "SELECT * FROM exams $whereClause ORDER BY id DESC LIMIT $limit OFFSET $offset";
    $result = $conn->query($query);
    
    $exams = [];
    if ($result) {
        while ($row = $result->fetch_assoc()) {
            $exams[] = $row;
        }
    }

    echo json_encode([
        "success" => true,
        "total" => $total,
        "page" => $page,
        "limit" => $limit,
        "total_pages" => ceil($total / $limit),
        "data" => $exams
    ]);
} catch (Exception $e) {
    echo json_encode([
        "success" => false,
        "message" => "Database error: " . $e->getMessage()
    ]);
}
?>
