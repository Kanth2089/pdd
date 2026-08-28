<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

include_once __DIR__ . "/../db.php";

$page = isset($_GET['page']) ? (int)$_GET['page'] : 1;
$limit = isset($_GET['limit']) ? (int)$_GET['limit'] : 20;
$search = isset($_GET['search']) ? $conn->real_escape_string($_GET['search']) : '';

if ($page < 1) $page = 1;
if ($limit < 1 || $limit > 100) $limit = 20;

$offset = ($page - 1) * $limit;

$whereClause = "";
if (!empty($search)) {
    $whereClause = "WHERE username LIKE '%$search%' OR email LIKE '%$search%'";
}

try {
    // Get total count
    $countQuery = "SELECT COUNT(*) as total FROM users $whereClause";
    $countResult = $conn->query($countQuery);
    $total = 0;
    if ($countResult && $row = $countResult->fetch_assoc()) {
        $total = (int)$row['total'];
    }

    // Get paginated data
    $query = "SELECT id, username, email FROM users $whereClause ORDER BY id DESC LIMIT $limit OFFSET $offset";
    $result = $conn->query($query);
    
    $users = [];
    if ($result) {
        while ($row = $result->fetch_assoc()) {
            $users[] = $row;
        }
    }

    echo json_encode([
        "success" => true,
        "total" => $total,
        "page" => $page,
        "limit" => $limit,
        "total_pages" => ceil($total / $limit),
        "data" => $users
    ]);
} catch (Exception $e) {
    echo json_encode([
        "success" => false,
        "message" => "Database error: " . $e->getMessage()
    ]);
}
?>
