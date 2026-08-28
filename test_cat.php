<?php
include 'db.php';
$res = $conn->query("SELECT category, COUNT(*) as c FROM exam_questions GROUP BY category");
while($row = $res->fetch_assoc()) {
    echo ($row['category'] ?: "NULL_OR_EMPTY") . ' : ' . $row['c'] . "\n";
}
?>
