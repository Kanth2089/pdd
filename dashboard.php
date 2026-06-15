<?php

session_start();

/* USERNAME */

if(!isset($_SESSION['username'])){

$_SESSION['username']="User";

}

/* DEFAULT LANGUAGE */

if(!isset($_SESSION['language'])){

$_SESSION['language']="English";

}

/* CHANGE LANGUAGE */

if(isset($_POST['change_language'])){

$_SESSION['language'] = $_POST['language'];

header("Location: dashboard.php");

exit();

}

$username = $_SESSION['username'];

$language = $_SESSION['language'];

?>

<!DOCTYPE html>

<html>

<head>

<meta charset="UTF-8">

<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>Dashboard</title>

<style>

*{
margin:0;
padding:0;
box-sizing:border-box;
}

body{

font-family:Arial, "Noto Sans Telugu", sans-serif;

background:#0f172a;

color:white;

min-height:100vh;
}

/* TOPBAR */

.topbar{

display:flex;

justify-content:space-between;

align-items:flex-start;

padding:20px;

background:#1e293b;
}

/* LEFT */

.left{

display:flex;

align-items:center;

gap:15px;
}

/* PROFILE */

.profile{

width:60px;

height:60px;

background:white;

border-radius:50%;

display:flex;

justify-content:center;

align-items:center;

font-size:30px;

text-decoration:none;
}

/* WELCOME */

.welcome{

font-size:30px;

font-weight:bold;
}

/* RIGHT */

.right{

display:flex;

flex-direction:column;

align-items:flex-end;

gap:10px;
}

/* LOGOUT */

.logout{

background:red;

padding:12px 20px;

border-radius:10px;

text-decoration:none;

color:white;

font-size:18px;
}

/* LANGUAGE SELECT */

select{

padding:10px;

border-radius:10px;

border:none;

font-size:16px;
}

/* CENTER */

.center{

text-align:center;

margin-top:60px;
}

/* BUTTONS */

.buttons{

display:flex;

justify-content:center;

gap:30px;

flex-wrap:wrap;

margin-top:50px;
}

/* CARD */

.card{

width:240px;

background:white;

color:black;

padding:30px;

border-radius:20px;

box-shadow:0 0 15px rgba(0,0,0,0.5);
}

.card h2{

margin-bottom:20px;
}

.card a{

display:inline-block;

padding:12px 25px;

background:#2563eb;

color:white;

text-decoration:none;

border-radius:10px;
}

.card a:hover{

background:#1d4ed8;
}

</style>

</head>

<body>

<!-- TOPBAR -->

<div class="topbar">

<!-- LEFT -->

<div class="left">

<a href="profile.php" class="profile">

👤

</a>

<div class="welcome">

<?php

if($language=="Telugu"){

echo "స్వాగతం ".$username;

}

else{

echo "Welcome ".$username;

}

?>

</div>

</div>

<!-- RIGHT -->

<div class="right">

<!-- LOGOUT -->

<a href="logout.php" class="logout">

<?php

if($language=="Telugu"){

echo "లాగౌట్";

}

else{

echo "Logout";

}

?>

</a>

<!-- LANGUAGE -->

<form method="POST">

<select name="language">

<option value="English">English</option>

<option value="Telugu">Telugu</option>

</select>

<button type="submit" name="change_language">

<?php

if($language=="Telugu"){

echo "మార్చు";

}

else{

echo "Change";

}

?>

</button>

</form>

</div>

</div>

<!-- CENTER -->

<div class="center">

<h1>

<?php

if($language=="Telugu"){

echo "స్టడీ టైమ్‌టేబుల్";

}

else{

echo "Study Timetable";

}

?>

</h1>

<br>

<h2>

📅 <?php echo date("d-m-Y"); ?>

</h2>

<!-- BUTTONS -->

<div class="buttons">

<!-- TIMETABLE -->

<div class="card">

<h2>

<?php

if($language=="Telugu"){

echo "📅 టైమ్‌టేబుల్";

}

else{

echo "📅 Timetable";

}

?>

</h2>

<a href="timetable.php">

<?php

if($language=="Telugu"){

echo "తెరవండి";

}

else{

echo "Open";

}

?>

</a>

</div>

<!-- BOOKS -->

<div class="card">

<h2>

<?php

if($language=="Telugu"){

echo "📚 పుస్తకాలు";

}

else{

echo "📚 Books";

}

?>

</h2>

<a href="books.php">

<?php

if($language=="Telugu"){

echo "తెరవండి";

}

else{

echo "Open";

}

?>

</a>

</div>

<!-- EXAMS -->

<div class="card">

<h2>

<?php

if($language=="Telugu"){

echo "📝 పరీక్షలు";

}

else{

echo "📝 Exams";

}

?>

</h2>

<a href="exams.php">

<?php

if($language=="Telugu"){

echo "తెరవండి";

}

else{

echo "Open";

}

?>

</a>

</div>

</div>

</div>

</body>

</html>