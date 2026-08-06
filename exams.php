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

<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
<link rel="stylesheet" href="css/style.css?v=1.2">
<style>
body {
    display: block;
    padding: 0;
    background: radial-gradient(circle at top right, rgba(99, 102, 241, 0.12), transparent 600px),
                radial-gradient(circle at bottom left, rgba(139, 92, 246, 0.12), transparent 600px),
                #090d16;
}
.top {
    background: rgba(17, 24, 39, 0.75);
    backdrop-filter: blur(20px);
    -webkit-backdrop-filter: blur(20px);
    border-bottom: 1px solid rgba(255, 255, 255, 0.08);
    color: white;
    padding: 24px;
    text-align: center;
    font-size: 32px;
    font-weight: 800;
    box-shadow: 0 4px 20px rgba(0, 0, 0, 0.25);
    background: linear-gradient(135deg, #ffffff 40%, #a5b4fc 100%);
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
}
.container {
    width: 90%;
    max-width: 900px;
    margin: 40px auto;
}
select {
    max-width: 100%;
}
.question-card {
    background: rgba(17, 24, 39, 0.65);
    backdrop-filter: blur(16px);
    -webkit-backdrop-filter: blur(16px);
    border: 1px solid rgba(255, 255, 255, 0.06);
    padding: 36px;
    margin-top: 28px;
    border-radius: 24px;
    box-shadow: 0 15px 30px rgba(0, 0, 0, 0.3);
}
.question {
    font-size: 20px;
    font-weight: 700;
    margin-bottom: 24px;
    color: #ffffff;
}
.option {
    display: block;
    padding: 16px 20px;
    border: 1px solid rgba(255, 255, 255, 0.08);
    border-radius: 14px;
    margin-bottom: 16px;
    cursor: pointer;
    font-size: 16px;
    color: #cbd5e1;
    background: rgba(15, 23, 42, 0.4);
    transition: all 0.25s cubic-bezier(0.4, 0, 0.2, 1);
}
.option:hover {
    background: rgba(99, 102, 241, 0.15);
    border-color: rgba(99, 102, 241, 0.4);
    color: #ffffff;
    transform: translateX(4px);
}
.option input[type="radio"] {
    margin-right: 12px;
    accent-color: #6366f1;
}
.correct {
    background: rgba(16, 185, 129, 0.12) !important;
    border-color: #10b981 !important;
    color: #34d399 !important;
    box-shadow: 0 0 12px rgba(16, 185, 129, 0.2);
}
.wrong {
    background: rgba(244, 63, 94, 0.12) !important;
    border-color: #f43f5e !important;
    color: #fda4af !important;
    box-shadow: 0 0 12px rgba(244, 63, 94, 0.2);
}
.explanation {
    margin-top: 24px;
    padding: 18px;
    border-radius: 14px;
    background: rgba(15, 23, 42, 0.7);
    line-height: 28px;
    font-size: 15px;
    color: #94a3b8;
    border: 1px solid rgba(255, 255, 255, 0.06);
    animation: slideUp 0.4s ease;
}
.back {
    display: inline-flex;
    align-items: center;
    justify-content: center;
    padding: 14px 28px;
    background: rgba(255, 255, 255, 0.06);
    color: white;
    text-decoration: none;
    border-radius: 14px;
    margin-top: 32px;
    border: 1px solid rgba(255, 255, 255, 0.08);
    font-weight: 600;
    transition: all 0.3s;
}
.back:hover {
    background: rgba(255, 255, 255, 0.12);
    border-color: rgba(255, 255, 255, 0.15);
    transform: translateY(-2px);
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