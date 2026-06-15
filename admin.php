<?php
$conn = new mysqli("localhost", "root", "", "study_app");

if(isset($_POST['add'])) {
    $name = $_POST['name'];
    $pdf = $_POST['pdf'];
    $goal = $_POST['goal'];

    $conn->query("INSERT INTO books (name, pdf, goal) VALUES ('$name','$pdf','$goal')");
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