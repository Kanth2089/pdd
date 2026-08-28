<?php
include 'db.php';
if ($conn->query("ALTER TABLE exam_questions DROP FOREIGN KEY exam_questions_ibfk_1")) {
    echo "Dropped FK successfully\n";
} else {
    echo "Error dropping FK: " . $conn->error . "\n";
}
?>
