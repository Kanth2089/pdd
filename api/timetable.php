<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    exit(0);
}

include __DIR__ . "/../db.php";

$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
    // Fetch timetable
    $userId = isset($_GET['user_id']) ? intval($_GET['user_id']) : 0;
    if ($userId <= 0) {
        echo json_encode(["status" => "error", "message" => "Invalid user_id"]);
        exit();
    }

    $stmt = $conn->prepare("SELECT timetable_data FROM timetables WHERE user_id = ?");
    $stmt->bind_param("i", $userId);
    $stmt->execute();
    $result = $stmt->get_result();

    if ($result && $result->num_rows > 0) {
        $row = $result->fetch_assoc();
        // The data is stored as a JSON string, so we decode it to return as a proper JSON object
        echo json_encode([
            "status" => "success",
            "data" => json_decode($row['timetable_data'], true)
        ]);
    } else {
        echo json_encode([
            "status" => "success",
            "data" => null
        ]);
    }
    $stmt->close();
} elseif ($method === 'POST') {
    // Save/Update timetable
    $input = file_get_contents("php://input");
    $data = json_decode($input, true);

    if (!$data) {
        // Fallback for form-data POST
        $data = $_POST;
    }

    // Extract user_id. Flutter uses 'userId' in TimetableModel, Web might use 'user_id' or 'userId'
    $userId = 0;
    if (isset($data['userId'])) {
        $userId = intval($data['userId']);
    } elseif (isset($data['user_id'])) {
        $userId = intval($data['user_id']);
    }

    if ($userId <= 0) {
        echo json_encode(["status" => "error", "message" => "Invalid user_id in request payload"]);
        exit();
    }

    // We store the full JSON payload
    $timetableDataJson = json_encode($data);

    $stmt = $conn->prepare("INSERT INTO timetables (user_id, timetable_data) VALUES (?, ?) ON DUPLICATE KEY UPDATE timetable_data = ?, updated_at = CURRENT_TIMESTAMP");
    $stmt->bind_param("iss", $userId, $timetableDataJson, $timetableDataJson);

    if ($stmt->execute()) {
        echo json_encode([
            "status" => "success",
            "message" => "Timetable saved successfully"
        ]);
    } else {
        echo json_encode([
            "status" => "error",
            "message" => "Failed to save timetable: " . $stmt->error
        ]);
    }
    $stmt->close();
} else {
    echo json_encode(["status" => "error", "message" => "Method not allowed"]);
}
?>
