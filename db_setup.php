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
?>
