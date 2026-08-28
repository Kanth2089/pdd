<?php
require 'db.php';
if ($conn->query("ALTER TABLE exam_questions MODIFY exam_id int(11) DEFAULT 0")) {
    echo "Successfully updated exam_id to have default 0\n";
} else {
    echo "Error: " . $conn->error;
}
?>
