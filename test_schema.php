<?php
include 'db.php';
$res = $conn->query("SHOW CREATE TABLE exam_questions");
if ($res) {
    $row = $res->fetch_assoc();
    echo $row['Create Table'];
} else {
    echo "Error: " . $conn->error;
}
?>
