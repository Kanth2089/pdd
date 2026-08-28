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
    // If request has all=true, return all users (for Admin dashboard)
    $all = isset($_GET['all']) && $_GET['all'] === 'true';
    if ($all) {
        // Return 360 view of all users
        $sql = "SELECT id, username, email FROM users";
        $users_res = $conn->query($sql);
        $users_data = [];
        if ($users_res && $users_res->num_rows > 0) {
            while ($u = $users_res->fetch_assoc()) {
                $uid = $u['id'];
                
                // Fetch logins
                $logins_res = $conn->query("SELECT COUNT(*) as count FROM user_records WHERE user_id=$uid AND event_type='login'");
                $logins_count = $logins_res ? intval($logins_res->fetch_assoc()['count']) : 0;

                // Fetch books opened
                $books_res = $conn->query("SELECT DISTINCT detail, created_at FROM user_records WHERE user_id=$uid AND event_type='book_open'");
                $books = [];
                if ($books_res) {
                    while ($b = $books_res->fetch_assoc()) {
                        $books[] = [
                            'title' => $b['detail'],
                            'date' => $b['created_at']
                        ];
                    }
                }

                // Fetch timetables
                $timetable_res = $conn->query("SELECT created_at FROM user_records WHERE user_id=$uid AND event_type='timetable_scheduled' ORDER BY created_at DESC");
                $timetables = [];
                if ($timetable_res) {
                    while ($t = $timetable_res->fetch_assoc()) {
                        $timetables[] = $t['created_at'];
                    }
                }

                // Fetch exam scores
                $exams_res = $conn->query("SELECT detail, created_at FROM user_records WHERE user_id=$uid AND event_type='exam_score' ORDER BY created_at DESC");
                $exams = [];
                $weak_subjects = [];
                if ($exams_res) {
                    while ($e = $exams_res->fetch_assoc()) {
                        $detail = json_decode($e['detail'], true);
                        $exams[] = [
                            'score' => $detail['score'] ?? 0,
                            'total' => $detail['total'] ?? 0,
                            'subject' => $detail['subject'] ?? 'General',
                            'date' => $e['created_at']
                        ];
                        if (isset($detail['subject']) && isset($detail['score']) && isset($detail['total'])) {
                            if ($detail['score'] / $detail['total'] < 0.6) {
                                $weak_subjects[] = $detail['subject'];
                            }
                        }
                    }
                }

                $users_data[] = [
                    'id' => $uid,
                    'username' => $u['username'],
                    'email' => $u['email'],
                    'logins_count' => $logins_count,
                    'opened_books' => $books,
                    'timetables' => $timetables,
                    'exams' => $exams,
                    'weak_subjects' => array_values(array_unique($weak_subjects))
                ];
            }
        }
        echo json_encode(["status" => "success", "users" => $users_data]);
        exit();
    }

    $user_id = isset($_GET['user_id']) ? intval($_GET['user_id']) : 0;
    if ($user_id <= 0) {
        echo json_encode(["status" => "error", "message" => "Invalid User ID"]);
        exit();
    }

    // Fetch logins count
    $logins_res = $conn->query("SELECT COUNT(*) as count FROM user_records WHERE user_id=$user_id AND event_type='login'");
    $logins_count = $logins_res ? intval($logins_res->fetch_assoc()['count']) : 0;

    // Fetch books opened
    $books_res = $conn->query("SELECT DISTINCT detail, created_at FROM user_records WHERE user_id=$user_id AND event_type='book_open'");
    $books = [];
    if ($books_res) {
        while ($row = $books_res->fetch_assoc()) {
            $books[] = [
                'title' => $row['detail'],
                'date' => $row['created_at']
            ];
        }
    }

    // Fetch timetables scheduled
    $timetable_res = $conn->query("SELECT created_at FROM user_records WHERE user_id=$user_id AND event_type='timetable_scheduled' ORDER BY created_at DESC");
    $timetables = [];
    if ($timetable_res) {
        while ($row = $timetable_res->fetch_assoc()) {
            $timetables[] = $row['created_at'];
        }
    }

    // Fetch exam scores
    $exams_res = $conn->query("SELECT detail, created_at FROM user_records WHERE user_id=$user_id AND event_type='exam_score' ORDER BY created_at DESC");
    $exams = [];
    $weak_subjects = [];
    if ($exams_res) {
        while ($row = $exams_res->fetch_assoc()) {
            $detail = json_decode($row['detail'], true);
            $exams[] = [
                'score' => $detail['score'] ?? 0,
                'total' => $detail['total'] ?? 0,
                'subject' => $detail['subject'] ?? 'General',
                'date' => $row['created_at']
            ];
            if (isset($detail['subject']) && isset($detail['score']) && isset($detail['total'])) {
                if ($detail['score'] / $detail['total'] < 0.6) {
                    $weak_subjects[] = $detail['subject'];
                }
            }
        }
    }

    echo json_encode([
        "status" => "success",
        "logins_count" => $logins_count,
        "opened_books" => $books,
        "timetables" => $timetables,
        "exams" => $exams,
        "weak_subjects" => array_values(array_unique($weak_subjects))
    ]);

} elseif ($method === 'POST') {
    $data = json_decode(file_get_contents("php://input"), true);
    $user_id = isset($data['user_id']) ? intval($data['user_id']) : 0;
    $event_type = isset($data['event_type']) ? $conn->real_escape_string($data['event_type']) : '';
    $detail = isset($data['detail']) ? $conn->real_escape_string($data['detail']) : '';

    if ($user_id <= 0 || empty($event_type)) {
        echo json_encode(["status" => "error", "message" => "Required fields missing"]);
        exit();
    }

    $sql = "INSERT INTO user_records (user_id, event_type, detail) VALUES ($user_id, '$event_type', '$detail')";
    if ($conn->query($sql) === TRUE) {
        echo json_encode(["status" => "success", "message" => "Record logged successfully"]);
    } else {
        echo json_encode(["status" => "error", "message" => "Database error: " . $conn->error]);
    }
}
?>
