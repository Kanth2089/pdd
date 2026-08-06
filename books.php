<?php
include "db.php";
?>

<!DOCTYPE html>
<html lang="en">

<head>

<meta charset="UTF-8">

<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>Books</title>

<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
<link rel="stylesheet" href="css/style.css?v=1.2">
<style>
body {
    background-image: linear-gradient(rgba(11, 15, 25, 0.92), rgba(11, 15, 25, 0.92)), url('https://images.unsplash.com/photo-1524995997946-a1c2e315a42f');
    background-size: cover;
    background-position: center;
    background-repeat: no-repeat;
    background-attachment: fixed;
    display: block;
    padding: 60px 24px;
}
.overlay {
    max-width: 1040px;
    margin: 0 auto;
    text-align: center;
}
h1 {
    font-size: 40px;
    margin-bottom: 24px;
    color: #ffffff;
}
select {
    max-width: 400px;
    margin: 0 auto 20px auto;
}
button {
    width: auto;
    padding: 14px 32px;
    margin: 8px;
}
.book-container {
    display: grid;
    grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
    gap: 28px;
    margin-top: 48px;
}
.book {
    background: rgba(17, 24, 39, 0.65);
    backdrop-filter: blur(16px);
    -webkit-backdrop-filter: blur(16px);
    border: 1px solid rgba(255, 255, 255, 0.06);
    padding: 32px 24px;
    border-radius: 20px;
    box-shadow: 0 10px 25px rgba(0, 0, 0, 0.3);
    text-align: left;
    transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
    display: flex;
    flex-direction: column;
    justify-content: space-between;
    min-height: 180px;
}
.book:hover {
    transform: translateY(-6px);
    border-color: rgba(99, 102, 241, 0.35);
    box-shadow: 0 15px 30px rgba(99, 102, 241, 0.15);
}
.book h2 {
    color: #ffffff;
    font-size: 20px;
    font-weight: 700;
    margin-bottom: 8px;
}
.book p {
    font-size: 14px;
    color: #94a3b8;
    margin-bottom: 20px;
}
.book a {
    display: inline-block;
    width: 100%;
    margin-top: auto;
    padding: 12px;
    background: linear-gradient(135deg, #4f46e5 0%, #6366f1 100%);
    color: white;
    text-decoration: none;
    border-radius: 12px;
    text-align: center;
    font-weight: 600;
    font-size: 14px;
    box-shadow: 0 4px 10px rgba(79, 70, 229, 0.25);
    transition: all 0.3s;
}
.book a:hover {
    box-shadow: 0 6px 16px rgba(79, 70, 229, 0.45);
    filter: brightness(1.15);
}
</style>

</head>

<body>

<div class="overlay">

<h1>
📚 Books / పుస్తకాలు
</h1>

<form method="GET">

<select name="category">

<option value="">
Select Category / కేటగిరీ ఎంచుకోండి
</option>

<option value="police">
Police / పోలీస్
</option>

<option value="groups">
Groups / గ్రూప్స్
</option>

<option value="banking">
Banking / బ్యాంకింగ్
</option>

<option value="railway">
Railway / రైల్వే
</option>

</select>

<br>

<button type="submit">
Show Books / పుస్తకాలు చూపించు
</button>

<button type="button" onclick="goBack()">
⬅ Back / వెనుకకు
</button>

</form>

<div class="book-container">

<?php

if(isset($_GET['category'])){

$category = $conn->real_escape_string($_GET['category']);

$sql = "SELECT * FROM books WHERE category LIKE '%$category%'";

$result = $conn->query($sql);

if($result->num_rows > 0){

while($row = $result->fetch_assoc()){

?>

<div class="book">

<h2>

<?php echo $row['book_name']; ?>

</h2>

<p>

Category:
<?php echo $row['category']; ?>

</p>

<a href="<?php echo $row['book_link']; ?>" target="_blank">

Open Book / పుస్తకం తెరువు

</a>

</div>

<?php

}

}else{

echo "

<h2 style='color:white; margin-top:30px;'>

No Books Found / పుస్తకాలు లభించలేదు

</h2>

";

}

}

?>

</div>

</div>

<script>

function goBack(){

window.location.href="dashboard.php";

}

</script>

</body>

</html>