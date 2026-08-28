<?php
$conn = new mysqli("127.0.0.1", "root", "", "pdd");

if ($conn->connect_error) {
    die("Connection failed: " . $conn->connect_error);
}

$sql = "CREATE TABLE IF NOT EXISTS exam_questions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    category VARCHAR(100) NOT NULL,
    subject VARCHAR(100),
    question TEXT NOT NULL,
    option_a TEXT NOT NULL,
    option_b TEXT NOT NULL,
    option_c TEXT NOT NULL,
    option_d TEXT NOT NULL,
    correct_answer VARCHAR(255) NOT NULL,
    explanation TEXT,
    difficulty VARCHAR(50) DEFAULT 'medium',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_category (category),
    INDEX idx_subject (subject)
)";

if ($conn->query($sql) === TRUE) {
    echo "Table exam_questions created successfully\n";
} else {
    echo "Error creating table: " . $conn->error . "\n";
}

// Ensure the table is empty so we don't have duplicates
$conn->query("TRUNCATE TABLE exam_questions");
echo "Table exam_questions truncated\n";

$conn->close();
?>
