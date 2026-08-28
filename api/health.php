<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");

require_once __DIR__ . '/../db.php';

$db_status = false;
if (isset($conn) && $conn->ping()) {
    $db_status = true;
}

echo json_encode([
    'status' => 'ok',
    'timestamp' => time(),
    'database_connected' => $db_status
]);
?>
