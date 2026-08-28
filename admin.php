<?php
include "db.php";
$message = "";

if(isset($_POST['add'])) {
    $name = $conn->real_escape_string($_POST['name']);
    $pdf = $conn->real_escape_string($_POST['pdf']);
    $goal = $conn->real_escape_string($_POST['goal']);

    $conn->query("INSERT INTO books (book_name, book_link, category) VALUES ('$name','$pdf','$goal')");
    $message = "Book Added Successfully!";
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Add Book - Admin Portal</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="css/style.css">
    <style>
        .brand-icon {
            width: 56px; height: 56px;
            background: linear-gradient(135deg, #4f46e5 0%, #6366f1 100%);
            border-radius: 14px;
            display: inline-flex; justify-content: center; align-items: center;
            margin-bottom: 20px;
            box-shadow: 0 8px 16px rgba(79, 70, 229, 0.25);
            font-size: 24px; color: #ffffff;
        }
        .success-msg {
            color: #10b981; margin-bottom: 15px; font-weight: 600; font-size: 14px;
        }
    </style>
</head>
<body>
    <div class="box">
        <div class="brand-icon">📚</div>
        <h2>Add Book (Legacy)</h2>
        <?php if($message) echo "<p class='success-msg'>$message</p>"; ?>
        
        <form method="POST">
            <input type="text" name="name" placeholder="Book Name" required>
            <input type="text" name="pdf" placeholder="PDF Path (books/reasoning.pdf)" required>
            
            <select name="goal" required>
                <option value="Competitive">Competitive</option>
                <option value="School">School</option>
                <option value="College">College</option>
            </select>
            
            <div class="admin-btn-container" style="flex-direction: column; align-items: stretch;">
                <button type="submit" name="add" class="admin-btn">Add Book</button>
                <button type="button" class="btn-secondary admin-btn-compact" onclick="window.location.href='dashboard.php'">Back to Dashboard</button>
            </div>
        </form>
    </div>
</body>
</html>