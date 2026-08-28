<?php
$conn = new mysqli("127.0.0.1", "root", "", "pdd");

if ($conn->connect_error) {
    die("Connection failed: " . $conn->connect_error);
}

$sql = "SELECT category, COUNT(*) as count FROM exam_questions GROUP BY category";
$result = $conn->query($sql);

if ($result->num_rows > 0) {
    echo "Database question counts:\n";
    while($row = $result->fetch_assoc()) {
        echo str_pad($row["category"], 20) . " : " . $row["count"] . "\n";
    }
} else {
    echo "0 results in exam_questions\n";
}
$conn->close();
?>
