<?php
/**
 * Activity Logger API
 * POST /api/log_activity.php
 * 
 * Body: {
 *   user_id: int,
 *   activity_type: string  (login|logout|book|timetable|exam|profile|question),
 *   activity_action: string (opened|created|updated|deleted|started|completed|downloaded),
 *   reference_id: int|null,
 *   reference_name: string|null,
 *   metadata: object|null   (any extra JSON data)
 * }
 */
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { exit(0); }
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    echo json_encode(["status" => "error", "message" => "Only POST allowed"]);
    exit();
}

include __DIR__ . "/../db.php";

$data = json_decode(file_get_contents("php://input"), true);
if (!$data) {
    echo json_encode(["status" => "error", "message" => "Invalid JSON body"]);
    exit();
}

$user_id       = isset($data['user_id'])       ? intval($data['user_id'])       : 0;
$activity_type = isset($data['activity_type'])  ? trim($data['activity_type'])   : '';
$activity_action = isset($data['activity_action']) ? trim($data['activity_action']) : '';
$reference_id  = isset($data['reference_id'])  ? intval($data['reference_id'])  : null;
$reference_name = isset($data['reference_name']) ? trim($data['reference_name']) : null;
$metadata      = isset($data['metadata'])      ? json_encode($data['metadata'])  : null;

// Validate required fields
if ($user_id <= 0) {
    echo json_encode(["status" => "error", "message" => "Invalid user_id"]);
    exit();
}
if (empty($activity_type) || empty($activity_action)) {
    echo json_encode(["status" => "error", "message" => "activity_type and activity_action are required"]);
    exit();
}

// Insert into user_activity_logs
$stmt = $conn->prepare(
    "INSERT INTO user_activity_logs 
     (user_id, activity_type, activity_action, reference_id, reference_name, metadata) 
     VALUES (?, ?, ?, ?, ?, ?)"
);
$stmt->bind_param("ississ", $user_id, $activity_type, $activity_action, $reference_id, $reference_name, $metadata);

if ($stmt->execute()) {
    echo json_encode([
        "status"  => "success",
        "message" => "Activity logged",
        "log_id"  => $stmt->insert_id
    ]);
} else {
    echo json_encode(["status" => "error", "message" => "DB error: " . $stmt->error]);
}
$stmt->close();
?>
