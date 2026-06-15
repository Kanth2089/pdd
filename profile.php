<?php

session_start();

/* USERNAME */

if(!isset($_SESSION['username'])){

$_SESSION['username']="User";

}

/* LANGUAGE */

if(!isset($_SESSION['language'])){

$_SESSION['language']="English";

}

$username = $_SESSION['username'];

$language = $_SESSION['language'];

/* GOAL */

if(!isset($_SESSION['goal'])){

$_SESSION['goal']="Police SI";

}

$goal = $_SESSION['goal'];

/* SAVE GOAL */

if(isset($_POST['save_goal'])){

$_SESSION['goal'] = $_POST['goal'];

header("Location: profile.php");

exit();

}

/* WEEK */

if(!isset($_SESSION['week'])){

$_SESSION['week']="Week 1";

}

if(isset($_POST['save_week'])){

$_SESSION['week'] = $_POST['week'];

header("Location: profile.php");

exit();

}

$week = $_SESSION['week'];

/* EXAM RESULT LINK */

if(isset($_SESSION['exam_marks'])){

$marks = $_SESSION['exam_marks'];

}

else{

$marks = 0;

}

/* PERFORMANCE BASED ON MARKS */

if($marks >= 90){

$performance = "Excellent";

}

else if($marks >= 75){

$performance = "Very Good";

}

else if($marks >= 60){

$performance = "Good";

}

else if($marks >= 40){

$performance = "Average";

}

else{

$performance = "Poor";

}

?>

<!DOCTYPE html>

<html>

<head>

<meta charset="UTF-8">

<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>Profile</title>

<style>

body{

margin:0;

font-family:Arial, "Noto Sans Telugu", sans-serif;

background:#0f172a;
}

/* PROFILE */

.profile-box{

width:320px;

background:white;

padding:20px;

border-radius:20px;

margin:20px;

box-shadow:0 0 15px rgba(0,0,0,0.5);
}

/* IMAGE */

.profile-img{

width:80px;

height:80px;

border-radius:50%;

background:#2563eb;

display:flex;

justify-content:center;

align-items:center;

font-size:40px;

color:white;

margin:auto;
}

/* TITLE */

h2{

text-align:center;

margin-top:15px;

color:#2563eb;
}

/* DETAILS */

.detail{

margin-top:15px;

font-size:16px;

color:#333;
}

/* SELECT */

select{

width:100%;

padding:12px;

margin-top:15px;

border-radius:10px;

border:1px solid #ccc;

font-size:16px;
}

/* BUTTON */

button{

width:100%;

padding:12px;

margin-top:15px;

background:#2563eb;

color:white;

border:none;

border-radius:10px;

font-size:16px;

cursor:pointer;
}

button:hover{

background:#1d4ed8;
}

/* BACK */

.back-btn{

display:block;

margin-top:15px;

padding:12px;

background:red;

color:white;

text-align:center;

text-decoration:none;

border-radius:10px;
}

</style>

</head>

<body>

<div class="profile-box">

<!-- IMAGE -->

<div class="profile-img">

👤

</div>

<!-- TITLE -->

<h2>

<?php

if($language=="Telugu"){

echo "యూజర్ ప్రొఫైల్";

}

else{

echo "User Profile";

}

?>

</h2>

<!-- NAME -->

<div class="detail">

<b>

<?php

if($language=="Telugu"){

echo "పేరు";

}

else{

echo "Name";

}

?>

:</b>

<?php echo $username; ?>

</div>

<!-- LANGUAGE -->

<div class="detail">

<b>

<?php

if($language=="Telugu"){

echo "భాష";

}

else{

echo "Language";

}

?>

:</b>

<?php echo $language; ?>

</div>

<!-- GOAL -->

<div class="detail">

<b>

<?php

if($language=="Telugu"){

echo "లక్ష్యం";

}

else{

echo "Goal";

}

?>

:</b>

<?php echo $goal; ?>

</div>

<!-- GOAL SELECT -->

<form method="POST">

<select name="goal">

<option value="Police SI">Police SI</option>

<option value="Groups">Groups</option>

<option value="Banking">Banking</option>

<option value="Railway">Railway</option>

</select>

<button type="submit" name="save_goal">

<?php

if($language=="Telugu"){

echo "లక్ష్యం సేవ్ చేయండి";

}

else{

echo "Save Goal";

}

?>

</button>

</form>

<!-- WEEK -->

<div class="detail">

<b>

<?php

if($language=="Telugu"){

echo "వారము";

}

else{

echo "Week";

}

?>

:</b>

<?php echo $week; ?>

</div>

<!-- WEEK SELECT -->

<form method="POST">

<select name="week">

<option value="Week 1">Week 1</option>

<option value="Week 2">Week 2</option>

<option value="Week 3">Week 3</option>

<option value="Week 4">Week 4</option>

</select>

<button type="submit" name="save_week">

<?php

if($language=="Telugu"){

echo "వారాన్ని సేవ్ చేయండి";

}

else{

echo "Save Week";

}

?>

</button>

</form>

<!-- EXAM RESULT -->

<div class="detail">

<b>

<?php

if($language=="Telugu"){

echo "పరీక్ష మార్కులు";

}

else{

echo "Exam Marks";

}

?>

:</b>

<?php echo $marks; ?> %

</div>

<!-- PERFORMANCE -->

<div class="detail">

<b>

<?php

if($language=="Telugu"){

echo "పర్ఫార్మెన్స్";

}

else{

echo "Performance";

}

?>

:</b>

<?php echo $performance; ?>

</div>

<!-- STREAK -->

<div class="detail">

<b>

<?php

if($language=="Telugu"){

echo "స్టడీ స్ట్రీక్";

}

else{

echo "Study Streak";

}

?>

:</b>

25 Days

</div>

<!-- BACK -->

<a href="dashboard.php" class="back-btn">

<?php

if($language=="Telugu"){

echo "⬅ డాష్‌బోర్డ్";

}

else{

echo "⬅ Back Dashboard";

}

?>

</a>

</div>

</body>

</html>