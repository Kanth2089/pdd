<?php
/**
 * Activity Logging Tables Setup
 * Run once: http://localhost/studyapp/db_activity_setup.php
 */
include "db.php";

$results = [];

// 1. user_activity_logs — rich structured activity log
$sql = "CREATE TABLE IF NOT EXISTS user_activity_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    activity_type VARCHAR(50) NOT NULL COMMENT 'login, logout, book, timetable, exam, profile',
    activity_action VARCHAR(50) NOT NULL COMMENT 'opened, created, updated, deleted, started, completed, downloaded',
    reference_id INT DEFAULT NULL COMMENT 'book id, exam id, timetable id, etc.',
    reference_name VARCHAR(255) DEFAULT NULL COMMENT 'book title, exam name, subject, etc.',
    metadata TEXT DEFAULT NULL COMMENT 'JSON string with extra data: score, total, duration, etc.',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_user_id (user_id),
    INDEX idx_type (activity_type),
    INDEX idx_created (created_at)
)";
if ($conn->query($sql) === TRUE) {
    $results[] = "✅ Table user_activity_logs created/verified";
} else {
    $results[] = "❌ user_activity_logs error: " . $conn->error;
}

// 2. Alter exam_attempts to add correct_answers, wrong_answers if not present
$alterChecks = [
    "correct_answers" => "ALTER TABLE exam_attempts ADD COLUMN correct_answers INT NOT NULL DEFAULT 0 AFTER score",
    "wrong_answers"   => "ALTER TABLE exam_attempts ADD COLUMN wrong_answers INT NOT NULL DEFAULT 0 AFTER correct_answers",
    "started_at"      => "ALTER TABLE exam_attempts ADD COLUMN started_at TIMESTAMP NULL DEFAULT NULL AFTER wrong_answers",
    "completed_at"    => "ALTER TABLE exam_attempts ADD COLUMN completed_at TIMESTAMP NULL DEFAULT NULL AFTER started_at",
];
foreach ($alterChecks as $col => $alterSql) {
    $check = $conn->query("SHOW COLUMNS FROM exam_attempts LIKE '$col'");
    if ($check && $check->num_rows == 0) {
        if ($conn->query($alterSql)) {
            $results[] = "✅ exam_attempts: Added column '$col'";
        } else {
            $results[] = "⚠️  exam_attempts: Could not add '$col': " . $conn->error;
        }
    } else {
        $results[] = "✅ exam_attempts: Column '$col' already exists";
    }
}

// 3. Alter timetables to add created_at if missing
$ttCheck = $conn->query("SHOW COLUMNS FROM timetables LIKE 'created_at'");
if ($ttCheck && $ttCheck->num_rows == 0) {
    if ($conn->query("ALTER TABLE timetables ADD COLUMN created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP")) {
        $results[] = "✅ timetables: Added 'created_at' column";
    } else {
        $results[] = "⚠️  timetables: Could not add created_at: " . $conn->error;
    }
} else {
    $results[] = "✅ timetables: 'created_at' already exists";
}

// 4. Ensure exam_questions table has all needed columns
$eqExists = $conn->query("SHOW TABLES LIKE 'exam_questions'");
if ($eqExists && $eqExists->num_rows == 0) {
    $sqlEq = "CREATE TABLE IF NOT EXISTS exam_questions (
        id INT AUTO_INCREMENT PRIMARY KEY,
        category VARCHAR(255) NOT NULL DEFAULT 'General',
        subject VARCHAR(255) DEFAULT 'General',
        topic VARCHAR(255) DEFAULT 'General',
        difficulty VARCHAR(50) DEFAULT 'Medium',
        question TEXT NOT NULL,
        option_a TEXT NOT NULL,
        option_b TEXT NOT NULL,
        option_c TEXT NOT NULL,
        option_d TEXT NOT NULL,
        correct_answer VARCHAR(10) NOT NULL,
        explanation TEXT,
        language VARCHAR(50) DEFAULT 'English',
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        INDEX idx_category (category),
        INDEX idx_subject (subject)
    )";
    if ($conn->query($sqlEq)) {
        $results[] = "✅ Table exam_questions created";
    } else {
        $results[] = "❌ exam_questions error: " . $conn->error;
    }
} else {
    $results[] = "✅ Table exam_questions already exists";
}

// 5. Ensure users table has phone column (optional)
$phoneCheck = $conn->query("SHOW COLUMNS FROM users LIKE 'phone'");
if ($phoneCheck && $phoneCheck->num_rows == 0) {
    if ($conn->query("ALTER TABLE users ADD COLUMN phone VARCHAR(20) DEFAULT NULL AFTER email")) {
        $results[] = "✅ users: Added 'phone' column";
    } else {
        $results[] = "⚠️  users: Could not add phone: " . $conn->error;
    }
} else {
    $results[] = "✅ users: 'phone' already exists";
}

echo "<pre style='font-family:monospace; padding:20px; background:#1a1a2e; color:#e0e0e0; font-size:14px;'>\n";
echo "=== Activity Logging Database Setup ===\n\n";
foreach ($results as $r) {
    echo $r . "\n";
}
echo "\n✅ Setup complete!\n";
echo "</pre>";
?>
