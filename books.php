<?php
include "db.php";
?>

<!DOCTYPE html>
<html lang="en">

<head>

<meta charset="UTF-8">

<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>Books</title>

<style>

*{
    margin:0;
    padding:0;
    box-sizing:border-box;
}

body{

    font-family: Arial, "Noto Sans Telugu", sans-serif;

    background-image:url('https://images.unsplash.com/photo-1524995997946-a1c2e315a42f');

    background-size:cover;

    background-position:center;

    background-repeat:no-repeat;

    min-height:100vh;
}

.overlay{

    width:100%;

    min-height:100vh;

    background:rgba(0,0,0,0.75);

    padding:40px;

    text-align:center;
}

h1{

    color:white;

    font-size:50px;

    margin-bottom:35px;
}

select{

    width:420px;

    padding:18px;

    border:none;

    border-radius:12px;

    font-size:22px;

    margin-bottom:25px;
}

button{

    padding:16px 35px;

    margin:12px;

    border:none;

    border-radius:12px;

    background:#4facfe;

    color:white;

    font-size:22px;

    cursor:pointer;
}

button:hover{

    background:#007bff;
}

.book-container{

    display:flex;

    flex-wrap:wrap;

    justify-content:center;

    gap:30px;

    margin-top:40px;
}

.book{

    background:white;

    width:320px;

    padding:25px;

    border-radius:15px;

    box-shadow:0 0 20px rgba(0,0,0,0.5);
}

.book h2{

    color:#007bff;

    margin-bottom:15px;

    font-size:28px;
}

.book p{

    font-size:20px;

    margin:10px 0;
}

.book a{

    display:inline-block;

    margin-top:15px;

    padding:12px 20px;

    background:#007bff;

    color:white;

    text-decoration:none;

    border-radius:10px;

    font-size:18px;
}

.book a:hover{

    background:#0056b3;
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

$category = $_GET['category'];

$sql = "SELECT * FROM books WHERE category='$category'";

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