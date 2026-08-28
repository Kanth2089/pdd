<?php
include 'db.php';
$sql = 'SELECT * FROM users';
$result = $conn->query($sql);
if(!$result) {
    echo 'Error: '.$conn->error;
} else {
    while($row = $result->fetch_assoc()) {
        print_r($row);
    }
}
?>
