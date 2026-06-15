<?php
session_start();

if(!isset($_SESSION['language'])){
    $_SESSION['language']="English";
}

$language = $_SESSION['language'];

$category = "";

if(isset($_GET['category'])){
    $category = $_GET['category'];
}
?>

<!DOCTYPE html>
<html>
<head>

<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>Exams</title>

<style>

body{
    margin:0;
    font-family:Arial;
    background:#f1f5f9;
}

.top{
    background:#1e293b;
    color:white;
    padding:20px;
    text-align:center;
    font-size:30px;
    font-weight:bold;
}

.container{
    width:90%;
    max-width:1000px;
    margin:auto;
    margin-top:30px;
}

select{
    width:100%;
    padding:15px;
    border-radius:10px;
    font-size:18px;
}

button{
    width:100%;
    padding:15px;
    margin-top:15px;
    border:none;
    border-radius:10px;
    background:#2563eb;
    color:white;
    font-size:18px;
    cursor:pointer;
}

.question-card{
    background:white;
    padding:25px;
    margin-top:25px;
    border-radius:20px;
    box-shadow:0 0 10px rgba(0,0,0,0.1);
}

.question{
    font-size:22px;
    font-weight:bold;
    margin-bottom:20px;
}

.option{
    display:block;
    padding:15px;
    border:2px solid #cbd5e1;
    border-radius:10px;
    margin-bottom:15px;
    cursor:pointer;
    font-size:18px;
}

.option:hover{
    background:#dbeafe;
}

.correct{
    background:#dcfce7 !important;
    border-color:green !important;
}

.wrong{
    background:#fee2e2 !important;
    border-color:red !important;
}

.explanation{
    margin-top:15px;
    padding:15px;
    border-radius:10px;
    background:#f8fafc;
    line-height:28px;
    font-size:17px;
}

.back{
    display:inline-block;
    margin-top:30px;
    padding:15px 25px;
    background:red;
    color:white;
    text-decoration:none;
    border-radius:10px;
}

</style>

</head>

<body>

<div class="top">

<?php
if($language=="Telugu"){
    echo "📝 పరీక్షలు";
}
else{
    echo "📝 Exams";
}
?>

</div>

<div class="container">

<form method="GET">

<select name="category">

<option value="">Select Category</option>

<option value="Police SI">Police SI</option>

<option value="Groups">Groups</option>

<option value="Banking">Banking</option>

<option value="Railway">Railway</option>

</select>

<button type="submit">

<?php
if($language=="Telugu"){
    echo "పరీక్ష ప్రారంభించండి";
}
else{
    echo "Start Exam";
}
?>

</button>

</form>

<?php

/* POLICE SI */

if($category=="Police SI"){

?>

<div class="question-card">

<div class="question">
1. Indian Constitution came into force in?
</div>

<label class="option" onclick="wrong(this,'q1')">
<input type="radio">1947
</label>

<label class="option" onclick="correct(this,'q1',
'Indian Constitution came into force on 26 January 1950.')">
<input type="radio">1950
</label>

<label class="option" onclick="wrong(this,'q1')">
<input type="radio">1945
</label>

<label class="option" onclick="wrong(this,'q1')">
<input type="radio">1960
</label>

<div id="q1"></div>

</div>

<div class="question-card">

<div class="question">
2. SI Full Form?
</div>

<label class="option" onclick="correct(this,'q2',
'SI means Sub Inspector.')">
<input type="radio">Sub Inspector
</label>

<label class="option" onclick="wrong(this,'q2')">
<input type="radio">Senior Inspector
</label>

<label class="option" onclick="wrong(this,'q2')">
<input type="radio">State Inspector
</label>

<label class="option" onclick="wrong(this,'q2')">
<input type="radio">Security Inspector
</label>

<div id="q2"></div>

</div>

<?php
}

/* GROUPS */

else if($category=="Groups"){
?>

<div class="question-card">

<div class="question">
1. Who discovered sea route to India?
</div>

<label class="option" onclick="correct(this,'g1',
'Vasco da Gama discovered sea route to India.')">
<input type="radio">Vasco da Gama
</label>

<label class="option" onclick="wrong(this,'g1')">
<input type="radio">Newton
</label>

<label class="option" onclick="wrong(this,'g1')">
<input type="radio">Einstein
</label>

<label class="option" onclick="wrong(this,'g1')">
<input type="radio">Galileo
</label>

<div id="g1"></div>

</div>

<?php
}

/* BANKING */

else if($category=="Banking"){
?>

<div class="question-card">

<div class="question">
1. RBI Headquarters located at?
</div>

<label class="option" onclick="correct(this,'b1',
'RBI headquarters is located in Mumbai.')">
<input type="radio">Mumbai
</label>

<label class="option" onclick="wrong(this,'b1')">
<input type="radio">Delhi
</label>

<label class="option" onclick="wrong(this,'b1')">
<input type="radio">Hyderabad
</label>

<label class="option" onclick="wrong(this,'b1')">
<input type="radio">Chennai
</label>

<div id="b1"></div>

</div>

<?php
}

/* RAILWAY */

else if($category=="Railway"){
?>

<div class="question-card">

<div class="question">
1. Fastest train in India?
</div>

<label class="option" onclick="correct(this,'r1',
'Vande Bharat is one of the fastest trains in India.')">
<input type="radio">Vande Bharat
</label>

<label class="option" onclick="wrong(this,'r1')">
<input type="radio">Rajdhani
</label>

<label class="option" onclick="wrong(this,'r1')">
<input type="radio">Shatabdi
</label>

<label class="option" onclick="wrong(this,'r1')">
<input type="radio">Garib Rath
</label>

<div id="r1"></div>

</div>

<?php
}
?>

<a href="dashboard.php" class="back">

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

<script>

function correct(element,id,exp){

let parent = element.parentElement.parentElement;

let options = parent.querySelectorAll('.option');

options.forEach(opt=>{
    opt.classList.remove('correct');
    opt.classList.remove('wrong');
});

element.parentElement.classList.add('correct');

document.getElementById(id).innerHTML = `

<div class="explanation">

✅ Correct Answer

<br><br>

${exp}

</div>

`;

}

function wrong(element,id){

let parent = element.parentElement.parentElement;

let options = parent.querySelectorAll('.option');

options.forEach(opt=>{
    opt.classList.remove('correct');
    opt.classList.remove('wrong');
});

element.parentElement.classList.add('wrong');

document.getElementById(id).innerHTML = `

<div class="explanation">

❌ Wrong Answer

<br><br>

Please revise this topic.

</div>

`;

}

</script>

</body>
</html>