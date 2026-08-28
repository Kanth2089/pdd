<?php
/**
 * Admin User Activity API
 * GET /api/admin_user_activity.php?user_id=X[&type=all|book|timetable|exam|login][&date=YYYY-MM-DD]
 *
 * Returns complete profile + activity history for a specific user.
 * Admin-only: caller must pass ?admin_key=admin_uid_20
 */
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Access-Control-Allow-Methods: GET, OPTIONS");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { exit(0); }

include __DIR__ . "/../db.php";

// ---------- Admin auth check ----------
$admin_key = isset($_GET['admin_key']) ? trim($_GET['admin_key']) : '';
if ($admin_key !== 'admin_uid_20') {
    http_response_code(403);
    echo json_encode(["status" => "error", "message" => "Admin access required"]);
    exit();
}

$user_id = isset($_GET['user_id']) ? intval($_GET['user_id']) : 0;
if ($user_id <= 0) {
    echo json_encode(["status" => "error", "message" => "Invalid user_id"]);
    exit();
}

$filter_type = isset($_GET['type']) ? trim($_GET['type']) : 'all';
$filter_date = isset($_GET['date']) ? trim($_GET['date']) : '';

// ---------- 1. User Profile ----------
$profileStmt = $conn->prepare(
    "SELECT id, username, email, phone, language, created_at FROM users WHERE id = ?"
);
$profileStmt->bind_param("i", $user_id);
$profileStmt->execute();
$profileResult = $profileStmt->get_result();
if (!$profileResult || $profileResult->num_rows === 0) {
    echo json_encode(["status" => "error", "message" => "User not found"]);
    exit();
}
$profile = $profileResult->fetch_assoc();
$profileStmt->close();

// ---------- 2. Login stats ----------
$loginStmt = $conn->prepare(
    "SELECT COUNT(*) as count, MAX(created_at) as last_login 
     FROM user_records WHERE user_id = ? AND event_type = 'login'"
);
$loginStmt->bind_param("i", $user_id);
$loginStmt->execute();
$loginRow = $loginStmt->get_result()->fetch_assoc();
$loginStmt->close();

// ---------- 3. Activity Timeline from user_activity_logs ----------
$typeFilter = "";
$params = [$user_id];
$types  = "i";

if ($filter_type !== 'all') {
    $typeFilter .= " AND activity_type = ?";
    $params[] = $filter_type;
    $types   .= "s";
}
if (!empty($filter_date)) {
    $typeFilter .= " AND DATE(created_at) = ?";
    $params[] = $filter_date;
    $types   .= "s";
}

$actStmt = $conn->prepare(
    "SELECT id, activity_type, activity_action, reference_id, reference_name, metadata, created_at
     FROM user_activity_logs 
     WHERE user_id = ? $typeFilter 
     ORDER BY created_at DESC 
     LIMIT 200"
);
$actStmt->bind_param($types, ...$params);
$actStmt->execute();
$actResult = $actStmt->get_result();
$activityLogs = [];
while ($row = $actResult->fetch_assoc()) {
    $row['metadata'] = $row['metadata'] ? json_decode($row['metadata'], true) : null;
    $activityLogs[] = $row;
}
$actStmt->close();

// ---------- 4. Timetable Activity ----------
$ttStmt = $conn->prepare(
    "SELECT timetable_data, created_at, updated_at FROM timetables WHERE user_id = ?"
);
$ttStmt->bind_param("i", $user_id);
$ttStmt->execute();
$ttResult = $ttStmt->get_result();
$timetableInfo = null;
if ($ttResult && $ttResult->num_rows > 0) {
    $ttRow = $ttResult->fetch_assoc();
    $ttData = json_decode($ttRow['timetable_data'], true);
    $dayCount = isset($ttData['days']) ? count($ttData['days']) : 0;
    $timetableInfo = [
        'has_timetable' => true,
        'days_count'    => $dayCount,
        'created_at'    => $ttRow['created_at'],
        'updated_at'    => $ttRow['updated_at'],
        'days'          => $ttData['days'] ?? []
    ];
} else {
    $timetableInfo = ['has_timetable' => false];
}
$ttStmt->close();

// Timetable activity from logs
$ttLogStmt = $conn->prepare(
    "SELECT activity_action, reference_name, metadata, created_at 
     FROM user_activity_logs 
     WHERE user_id = ? AND activity_type = 'timetable' 
     ORDER BY created_at DESC 
     LIMIT 100"
);
$ttLogStmt->bind_param("i", $user_id);
$ttLogStmt->execute();
$ttLogs = [];
$ttLogResult = $ttLogStmt->get_result();
while ($r = $ttLogResult->fetch_assoc()) {
    $r['metadata'] = $r['metadata'] ? json_decode($r['metadata'], true) : null;
    $ttLogs[] = $r;
}
$ttLogStmt->close();

// ---------- 5. Books Activity ----------
// From user_activity_logs
$bookLogStmt = $conn->prepare(
    "SELECT activity_action, reference_id, reference_name, metadata, created_at 
     FROM user_activity_logs 
     WHERE user_id = ? AND activity_type = 'book' 
     ORDER BY created_at DESC 
     LIMIT 100"
);
$bookLogStmt->bind_param("i", $user_id);
$bookLogStmt->execute();
$bookLogs = [];
$bookLogResult = $bookLogStmt->get_result();
while ($r = $bookLogResult->fetch_assoc()) {
    $r['metadata'] = $r['metadata'] ? json_decode($r['metadata'], true) : null;
    $bookLogs[] = $r;
}
$bookLogStmt->close();

// Also from legacy user_records
$legacyBookStmt = $conn->prepare(
    "SELECT detail, created_at FROM user_records 
     WHERE user_id = ? AND event_type = 'book_open' 
     ORDER BY created_at DESC LIMIT 50"
);
$legacyBookStmt->bind_param("i", $user_id);
$legacyBookStmt->execute();
$legacyBooksResult = $legacyBookStmt->get_result();
$legacyBooks = [];
while ($r = $legacyBooksResult->fetch_assoc()) {
    $legacyBooks[] = ['title' => $r['detail'], 'opened_at' => $r['created_at']];
}
$legacyBookStmt->close();

// ---------- 6. Exams Activity ----------
$examStmt = $conn->prepare(
    "SELECT id, category, subject, topic, score, total_questions, 
            correct_answers, wrong_answers, started_at, completed_at, attempt_date
     FROM exam_attempts 
     WHERE user_id = ? 
     ORDER BY attempt_date DESC 
     LIMIT 100"
);
$examStmt->bind_param("i", $user_id);
$examStmt->execute();
$examResult = $examStmt->get_result();
$examAttempts = [];
while ($r = $examResult->fetch_assoc()) {
    $examAttempts[] = $r;
}
$examStmt->close();

// Also from legacy user_records exam_score
$legacyExamStmt = $conn->prepare(
    "SELECT detail, created_at FROM user_records 
     WHERE user_id = ? AND event_type = 'exam_score' 
     ORDER BY created_at DESC LIMIT 50"
);
$legacyExamStmt->bind_param("i", $user_id);
$legacyExamStmt->execute();
$legacyExamResult = $legacyExamStmt->get_result();
$legacyExams = [];
while ($r = $legacyExamResult->fetch_assoc()) {
    $detail = json_decode($r['detail'], true) ?? [];
    $detail['date'] = $r['created_at'];
    $legacyExams[] = $detail;
}
$legacyExamStmt->close();

// ---------- 7. Last activity time ----------
$lastActStmt = $conn->prepare(
    "SELECT created_at FROM user_activity_logs WHERE user_id = ? ORDER BY created_at DESC LIMIT 1"
);
$lastActStmt->bind_param("i", $user_id);
$lastActStmt->execute();
$lastActRow = $lastActStmt->get_result()->fetch_assoc();
$lastActStmt->close();

// Fallback to user_records for last activity
if (!$lastActRow) {
    $fallbackStmt = $conn->prepare(
        "SELECT created_at FROM user_records WHERE user_id = ? ORDER BY created_at DESC LIMIT 1"
    );
    $fallbackStmt->bind_param("i", $user_id);
    $fallbackStmt->execute();
    $lastActRow = $fallbackStmt->get_result()->fetch_assoc();
    $fallbackStmt->close();
}

// ---------- 8. Subject Performance ----------
$subjectPerf = [];
if (!empty($examAttempts)) {
    $subjectScores = [];
    foreach ($examAttempts as $ex) {
        $sub = $ex['subject'];
        if (!isset($subjectScores[$sub])) {
            $subjectScores[$sub] = ['total_score' => 0, 'total_questions' => 0];
        }
        $subjectScores[$sub]['total_score'] += $ex['score'];
        $subjectScores[$sub]['total_questions'] += $ex['total_questions'];
    }
    
    $strongSubjects = [];
    $weakSubjects = [];
    foreach ($subjectScores as $sub => $data) {
        if ($data['total_questions'] > 0) {
            $percentage = ($data['total_score'] / $data['total_questions']) * 100;
            if ($percentage >= 70) {
                $strongSubjects[] = $sub;
            } elseif ($percentage < 50) {
                $weakSubjects[] = $sub;
            }
        }
    }
    $subjectPerf = [
        'has_exams' => true,
        'strong' => $strongSubjects,
        'weak' => $weakSubjects
    ];
} else {
    $subjectPerf = ['has_exams' => false];
}

// Estimate time spent (e.g. 30 mins per login + 10 mins per exam + 15 mins per book opened)
$estimatedMinutes = ((int)($loginRow['count'] ?? 0)) * 30;
$estimatedMinutes += count($examAttempts) * 10;
$estimatedMinutes += count($bookLogs) * 15;
$estimatedMinutes += count($legacyBooks) * 15;

if ($estimatedMinutes > 60) {
    $hours = floor($estimatedMinutes / 60);
    $mins = $estimatedMinutes % 60;
    $timeSpentStr = "{$hours}h {$mins}m";
} else {
    $timeSpentStr = "{$estimatedMinutes}m";
}


// ---------- Build response ----------
echo json_encode([
    "status"  => "success",
    "profile" => [
        "id"              => (int)$profile['id'],
        "username"        => $profile['username'],
        "email"           => $profile['email'],
        "phone"           => $profile['phone'] ?? null,
        "language"        => $profile['language'],
        "registered_at"   => $profile['created_at'],
        "total_logins"    => (int)($loginRow['count'] ?? 0),
        "last_login"      => $loginRow['last_login'] ?? null,
        "last_active"     => $lastActRow['created_at'] ?? $loginRow['last_login'] ?? null,
        "time_spent"      => $timeSpentStr,
    ],
    "activity_logs"  => $activityLogs,
    "timetable"      => $timetableInfo,
    "timetable_logs" => $ttLogs,
    "book_logs"      => $bookLogs,
    "legacy_books"   => $legacyBooks,
    "exam_attempts"  => $examAttempts,
    "legacy_exams"   => $legacyExams,
    "subject_performance" => $subjectPerf
]);
?>
