<?php
include "db.php";

if(isset($_POST['add'])) {
    $name = $conn->real_escape_string($_POST['name']);
    $pdf = $conn->real_escape_string($_POST['pdf']);
    $goal = $conn->real_escape_string($_POST['goal']);

    $conn->query("INSERT INTO books (book_name, book_link, category) VALUES ('$name','$pdf','$goal')");
    echo "Book Added Successfully!";
}
?>

<h2>📚 Add Book</h2>

<form method="POST">
    <input name="name" placeholder="Book Name"><br><br>

    <input name="pdf" placeholder="PDF Path (books/reasoning.pdf)"><br><br>

    <select name="goal">
        <option>Competitive</option>
        <option>School</option>
        <option>College</option>
    </select>

    <br><br>
    <button name="add">Add Book</button>
</form>