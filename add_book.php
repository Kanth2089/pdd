<?php

include "db.php";

$category = isset($_POST['category']) ? $conn->real_escape_string($_POST['category']) : '';
$book_name = isset($_POST['book_name']) ? $conn->real_escape_string($_POST['book_name']) : '';
$book_link = isset($_POST['book_link']) ? $conn->real_escape_string($_POST['book_link']) : '';

if (empty($category) || empty($book_name) || empty($book_link)) {
    die("<h2>Error: All fields are required.</h2><a href='admin.html'>Go Back</a>");
}

$sql = "INSERT INTO books(category,book_name,book_link) VALUES('$category','$book_name','$book_link')";

if ($conn->query($sql) === TRUE) {
    echo "
    <h2>Book Added Successfully</h2>
    <a href='admin.html'>Go Back</a>
    ";
} else {
    echo "
    <h2>Failed to Add Book</h2>
    <p>Error: " . htmlspecialchars($conn->error) . "</p>
    <a href='admin.html'>Go Back</a>
    ";
}

?>