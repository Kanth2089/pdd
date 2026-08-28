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

    // Backend validation for new entries
    $stmt = $conn->prepare("SELECT timetable_data FROM timetables WHERE user_id = ?");
    $stmt->bind_param("i", $userId);
    $stmt->execute();
    $res = $stmt->get_result();
    $existingData = null;
    if ($res && $res->num_rows > 0) {
        $row = $res->fetch_assoc();
        $existingData = json_decode($row['timetable_data'], true);
    }
    $stmt->close();

    $existingDays = [];
    if ($existingData && isset($existingData['days'])) {
        foreach ($existingData['days'] as $ed) {
            $key = ($ed['date'] ?? '') . '|' . ($ed['time'] ?? '') . '|' . ($ed['subject'] ?? '') . '|' . ($ed['topic'] ?? '');
            $existingDays[$key] = true;
        }
    }

    $currentDate = new DateTime();
    $todayStr = $currentDate->format('Y-m-d');

    if (isset($data['days'])) {
        foreach ($data['days'] as $day) {
            $key = ($day['date'] ?? '') . '|' . ($day['time'] ?? '') . '|' . ($day['subject'] ?? '') . '|' . ($day['topic'] ?? '');
            if (!isset($existingDays[$key])) {
                // This is a NEW or modified entry. Validate it.
                $entryDateStr = $day['date'] ?? '';
                if ($entryDateStr < $todayStr) {
                    echo json_encode(["status" => "error", "message" => "Cannot schedule tasks in the past."]);
                    exit();
                }
                
                if ($entryDateStr === $todayStr && isset($day['time'])) {
                    // Extract start time, e.g., "09:30 PM - 10:30 PM" -> "09:30 PM"
                    $parts = explode(" - ", $day['time']);
                    if (count($parts) > 0) {
                        $startTimeStr = trim($parts[0]);
                        $entryTime = DateTime::createFromFormat('Y-m-d h:i A', $entryDateStr . " " . $startTimeStr);
                        if ($entryTime !== false) {
                            if ($entryTime <= $currentDate) {
                                echo json_encode(["status" => "error", "message" => "Selected time slot has already passed."]);
                                exit();
                            }
                        }
                    }
                }
            }
        }
    }

    $stmt = $conn->prepare("INSERT INTO timetables (user_id, timetable_data) VALUES (?, ?) ON DUPLICATE KEY UPDATE timetable_data = ?, updated_at = CURRENT_TIMESTAMP");
    $stmt->bind_param("iss", $userId, $timetableDataJson, $timetableDataJson);

    if ($stmt->execute()) {
        // Log timetable activity
        $action = ($res && $res->num_rows > 0) ? 'updated' : 'created';
        $dayCount = isset($data['days']) ? count($data['days']) : 0;
        $meta = json_encode(['days_count' => $dayCount]);
        $logStmt = $conn->prepare(
            "INSERT INTO user_activity_logs (user_id, activity_type, activity_action, reference_name, metadata) VALUES (?, 'timetable', ?, 'Timetable', ?)"
        );
        $logStmt->bind_param("iss", $userId, $action, $meta);
        $logStmt->execute();
        $logStmt->close();

        echo json_encode([
            "status"  => "success",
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
