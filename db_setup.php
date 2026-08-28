<?php
include "db.php";

$sql = "CREATE TABLE IF NOT EXISTS timetables (
    user_id INT PRIMARY KEY,
    timetable_data LONGTEXT NOT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
)";

if ($conn->query($sql) === TRUE) {
    echo "Table timetables created successfully\n";
} else {
    echo "Error creating table: " . $conn->error . "\n";
}

$sql_support = "CREATE TABLE IF NOT EXISTS support_issues (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id VARCHAR(100),
    username VARCHAR(100),
    email VARCHAR(100),
    message TEXT,
    status VARCHAR(20) DEFAULT 'Pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
)";

if ($conn->query($sql_support) === TRUE) {
    echo "Table support_issues created successfully\n";
} else {
    echo "Error creating support_issues table: " . $conn->error . "\n";
}

$sql_records = "CREATE TABLE IF NOT EXISTS user_records (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    event_type VARCHAR(100),
    detail TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
)";

if ($conn->query($sql_records) === TRUE) {
    echo "Table user_records created successfully\n";
} else {
    echo "Error creating user_records table: " . $conn->error . "\n";
}

// 1. generated_question_bank table (with language column)
$sql_ai_questions = "CREATE TABLE IF NOT EXISTS generated_question_bank (
    id INT AUTO_INCREMENT PRIMARY KEY,
    category VARCHAR(255) NOT NULL,
    subject VARCHAR(255) NOT NULL,
    topic VARCHAR(255) NOT NULL,
    difficulty VARCHAR(50) NOT NULL,
    question TEXT NOT NULL,
    option_a TEXT NOT NULL,
    option_b TEXT NOT NULL,
    option_c TEXT NOT NULL,
    option_d TEXT NOT NULL,
    correct_answer VARCHAR(10) NOT NULL,
    explanation TEXT,
    language VARCHAR(50) DEFAULT 'English',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
)";
if ($conn->query($sql_ai_questions) === TRUE) {
    echo "Table generated_question_bank created successfully\n";
} else {
    echo "Error creating generated_question_bank table: " . $conn->error . "\n";
}

// Add language column if it doesn't exist yet
$col_check = $conn->query("SHOW COLUMNS FROM generated_question_bank LIKE 'language'");
if ($col_check && $col_check->num_rows == 0) {
    $conn->query("ALTER TABLE generated_question_bank ADD COLUMN language VARCHAR(50) DEFAULT 'English' AFTER explanation");
    echo "Added language column to generated_question_bank\n";
}

// 2. exam_attempts table
$sql_exam_attempts = "CREATE TABLE IF NOT EXISTS exam_attempts (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    category VARCHAR(255) NOT NULL,
    subject VARCHAR(255) NOT NULL,
    topic VARCHAR(255) NOT NULL,
    score INT NOT NULL,
    total_questions INT NOT NULL,
    attempt_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
)";
if ($conn->query($sql_exam_attempts) === TRUE) {
    echo "Table exam_attempts created successfully\n";
} else {
    echo "Error creating exam_attempts table: " . $conn->error . "\n";
}

// 3. generation_logs table
$sql_ai_logs = "CREATE TABLE IF NOT EXISTS generation_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    category VARCHAR(255) NOT NULL,
    subject VARCHAR(255) NOT NULL,
    topic VARCHAR(255) NOT NULL,
    difficulty VARCHAR(50) NOT NULL,
    number_of_questions INT NOT NULL,
    generated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
)";
if ($conn->query($sql_ai_logs) === TRUE) {
    echo "Table generation_logs created successfully\n";
} else {
    echo "Error creating generation_logs table: " . $conn->error . "\n";
}

// 4. chat_history — stores conversation turns for context memory
$sql_chat_history = "CREATE TABLE IF NOT EXISTS chat_history (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    session_id VARCHAR(100) NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'user',
    content TEXT NOT NULL,
    intent VARCHAR(50),
    context_json TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_user_session (user_id, session_id),
    INDEX idx_created (created_at)
)";
if ($conn->query($sql_chat_history) === TRUE) {
    echo "Table chat_history created successfully\n";
} else {
    echo "Error creating chat_history table: " . $conn->error . "\n";
}

// 5. generated_questions — questions generated per user session
$sql_gen_questions = "CREATE TABLE IF NOT EXISTS generated_questions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    session_id VARCHAR(100),
    exam_category VARCHAR(255),
    subject VARCHAR(255),
    topic VARCHAR(255),
    difficulty VARCHAR(50),
    question TEXT NOT NULL,
    option_a TEXT,
    option_b TEXT,
    option_c TEXT,
    option_d TEXT,
    correct_answer VARCHAR(10),
    explanation TEXT,
    language VARCHAR(50) DEFAULT 'English',
    question_hash VARCHAR(64),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_user (user_id),
    INDEX idx_hash (question_hash)
)";
if ($conn->query($sql_gen_questions) === TRUE) {
    echo "Table generated_questions created successfully\n";
} else {
    echo "Error creating generated_questions table: " . $conn->error . "\n";
}

// 6. training_data — for admin-managed NLP training examples
$sql_training_data = "CREATE TABLE IF NOT EXISTS training_data (
    id INT AUTO_INCREMENT PRIMARY KEY,
    input_text TEXT NOT NULL,
    intent VARCHAR(100) NOT NULL,
    entities_json TEXT,
    added_by VARCHAR(100) DEFAULT 'admin',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_intent (intent)
)";
if ($conn->query($sql_training_data) === TRUE) {
    echo "Table training_data created successfully\n";
} else {
    echo "Error creating training_data table: " . $conn->error . "\n";
}

// 7. question_bank — curated question bank for fallback
$sql_question_bank = "CREATE TABLE IF NOT EXISTS question_bank (
    id INT AUTO_INCREMENT PRIMARY KEY,
    exam_category VARCHAR(255),
    subject VARCHAR(255),
    topic VARCHAR(255),
    difficulty VARCHAR(50) DEFAULT 'Medium',
    question TEXT NOT NULL,
    option_a TEXT NOT NULL,
    option_b TEXT NOT NULL,
    option_c TEXT NOT NULL,
    option_d TEXT NOT NULL,
    correct_answer VARCHAR(10) NOT NULL,
    explanation TEXT,
    language VARCHAR(50) DEFAULT 'English',
    source VARCHAR(100) DEFAULT 'manual',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_category (exam_category),
    INDEX idx_subject (subject),
    INDEX idx_topic (topic)
)";
if ($conn->query($sql_question_bank) === TRUE) {
    echo "Table question_bank created successfully\n";
} else {
    echo "Error creating question_bank table: " . $conn->error . "\n";
}

// 8. users table (ensure it exists)
$sql_users = "CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(100),
    email VARCHAR(200) UNIQUE,
    password VARCHAR(255),
    language VARCHAR(50) DEFAULT 'English',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
)";
if ($conn->query($sql_users) === TRUE) {
    echo "Table users created successfully\n";
} else {
    echo "Error creating users table: " . $conn->error . "\n";
}

// Add language column if it doesn't exist yet (for older databases)
$col_check_users = $conn->query("SHOW COLUMNS FROM users LIKE 'language'");
if ($col_check_users && $col_check_users->num_rows == 0) {
    $conn->query("ALTER TABLE users ADD COLUMN language VARCHAR(50) DEFAULT 'English' AFTER password");
    echo "Added language column to users table\n";
}

// Add AI study profile columns to users table
$ai_cols = [
    'exam_goal' => 'VARCHAR(255)',
    'target_exam' => 'VARCHAR(255)',
    'target_date' => 'DATE',
    'study_hours' => 'INT',
    'weak_subjects' => 'TEXT',
    'strong_subjects' => 'TEXT'
];

foreach ($ai_cols as $col => $type) {
    $col_check = $conn->query("SHOW COLUMNS FROM users LIKE '$col'");
    if ($col_check && $col_check->num_rows == 0) {
        $conn->query("ALTER TABLE users ADD COLUMN $col $type");
        echo "Added $col column to users table\n";
    }
}

echo "\n=== All tables created/verified successfully! ===\n";
?>
