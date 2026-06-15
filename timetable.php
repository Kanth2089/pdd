<?php

session_start();

if(!isset($_SESSION['language'])){

$_SESSION['language'] = "English";

}

$language = $_SESSION['language'];

?>

<!DOCTYPE html>

<html>

<head>

<meta charset="UTF-8">

<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>Timetable</title>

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

.container{

padding:30px;

text-align:center;
}

h1{

font-size:42px;

margin-bottom:30px;
}

select,input{

padding:15px;

width:300px;

margin:10px;

border:none;

border-radius:10px;

font-size:18px;
}

button{

padding:15px 30px;

background:#2563eb;

color:white;

border:none;

border-radius:10px;

font-size:18px;

cursor:pointer;

margin-top:15px;
}

button:hover{

background:#1d4ed8;
}

/* TABLE */

table{

width:100%;

margin-top:40px;

border-collapse:collapse;

background:white;

color:black;

border-radius:15px;

overflow:hidden;
}

th{

background:#2563eb;

color:white;

padding:15px;

font-size:18px;
}

td{

padding:12px;

border:1px solid #ddd;

font-size:16px;
}

/* BACK BUTTON */

.back-btn{

display:inline-block;

margin-top:30px;

padding:15px 30px;

background:red;

color:white;

text-decoration:none;

border-radius:10px;

font-size:18px;
}

.back-btn:hover{

background:darkred;
}

</style>

</head>

<body>

<div class="container">

<h1>

<?php

if($language=="Telugu"){

echo "📅 టైమ్‌టేబుల్";

}

else{

echo "📅 Timetable";

}

?>

</h1>

<!-- CATEGORY -->

<select id="category">

<option value="">

<?php

if($language=="Telugu"){

echo "కేటగిరీ ఎంచుకోండి";

}

else{

echo "Select Category";

}

?>

</option>

<option value="police">Police</option>

<option value="groups">Groups</option>

<option value="banking">Banking</option>

<option value="railway">Railway</option>

<option value="school">School</option>

<option value="college">College</option>

</select>

<br>

<!-- DATE RANGE -->

<input type="date" id="startDate">

<input type="date" id="endDate">

<br>

<button onclick="generateTable()">

<?php

if($language=="Telugu"){

echo "టైమ్‌టేబుల్ చూపించు";

}

else{

echo "Generate Timetable";

}

?>

</button>

<!-- OUTPUT -->

<div id="output"></div>

<!-- BACK BUTTON -->

<br><br>

<a href="dashboard.php" class="back-btn">

<?php

if($language=="Telugu"){

echo "⬅ డాష్‌బోర్డ్ కు వెళ్ళండి";

}

else{

echo "⬅ Back To Dashboard";

}

?>

</a>

</div>

<script>

function generateTable(){

let category = document.getElementById("category").value;

let startDate = document.getElementById("startDate").value;

let endDate = document.getElementById("endDate").value;

let output = document.getElementById("output");

if(category=="" || startDate=="" || endDate==""){

output.innerHTML = "<h2 style='color:red;'>Please Select All Fields</h2>";

return;

}

let subjects = [];

/* POLICE */

if(category=="police"){

subjects = [

["Reasoning","రీజనింగ్"],

["Arithmetic","అంకగణితం"],

["General Studies","జనరల్ స్టడీస్"],

["Polity","పాలిటీ"],

["History","చరిత్ర"],

["Geography","భూగోళశాస్త్రం"],

["Science","సైన్స్"],

["Current Affairs","కరెంట్ అఫైర్స్"],

["Mock Tests","మాక్ టెస్టులు"]

];

}

/* GROUPS */

else if(category=="groups"){

subjects = [

["History","చరిత్ర"],

["Economy","ఆర్థిక వ్యవస్థ"],

["Polity","పాలిటీ"],

["Geography","భూగోళశాస్త్రం"],

["Science","సైన్స్"],

["Current Affairs","కరెంట్ అఫైర్స్"],

["Reasoning","రీజనింగ్"],

["Aptitude","ఆప్టిట్యూడ్"]

];

}

/* BANKING */

else if(category=="banking"){

subjects = [

["Quantitative Aptitude","గణిత సామర్థ్యం"],

["Reasoning","రీజనింగ్"],

["English","ఆంగ్లం"],

["Computer Knowledge","కంప్యూటర్ జ్ఞానం"],

["Banking Awareness","బ్యాంకింగ్ అవగాహన"],

["Current Affairs","కరెంట్ అఫైర్స్"],

["Mock Tests","మాక్ టెస్టులు"]

];

}

/* RAILWAY */

else if(category=="railway"){

subjects = [

["Maths","గణితం"],

["Reasoning","రీజనింగ్"],

["General Science","సాధారణ సైన్స్"],

["Current Affairs","కరెంట్ అఫైర్స్"],

["Previous Papers","పాత ప్రశ్నలు"],

["Mock Tests","మాక్ టెస్టులు"]

];

}

/* SCHOOL */

else if(category=="school"){

subjects = [

["Telugu","తెలుగు"],

["English","ఆంగ్లం"],

["Hindi","హిందీ"],

["Maths","గణితం"],

["Science","సైన్స్"],

["Social","సోషల్"],

["Computer","కంప్యూటర్"],

["PT","పీటీ"]

];

}

/* COLLEGE */

else if(category=="college"){

subjects = [

["C Programming","సి ప్రోగ్రామింగ్"],

["C++","సి ప్లస్ ప్లస్"],

["Python","పైథాన్"],

["Java","జావా"],

["DBMS","డీబీఎంఎస్"],

["Web Technology","వెబ్ టెక్నాలజీ"],

["Lab","ల్యాబ్"],

["Tests","టెస్టులు"]

];

}

let start = new Date(startDate);

let end = new Date(endDate);

let html = `

<table>

<tr>

<th>Date</th>

<th>Time</th>

<th>Subject</th>

<th>Topic</th>

</tr>

`;

let subjectIndex = 0;

while(start <= end){

let day = start.toISOString().split('T')[0];

let sub = subjects[subjectIndex % subjects.length];

html += `

<tr>

<td>${day}</td>

<td>6:00 AM - 8:00 AM</td>

<td>${sub[0]} / ${sub[1]}</td>

<td>Important Topics / ముఖ్యమైన టాపిక్స్</td>

</tr>

<tr>

<td>${day}</td>

<td>10:00 AM - 12:00 PM</td>

<td>${sub[0]} / ${sub[1]}</td>

<td>Practice Questions / ప్రాక్టీస్ ప్రశ్నలు</td>

</tr>

<tr>

<td>${day}</td>

<td>2:00 PM - 4:00 PM</td>

<td>${sub[0]} / ${sub[1]}</td>

<td>Revision / పునశ్చరణ</td>

</tr>

<tr>

<td>${day}</td>

<td>6:00 PM - 8:00 PM</td>

<td>${sub[0]} / ${sub[1]}</td>

<td>Mock Test / మాక్ టెస్ట్</td>

</tr>

`;

start.setDate(start.getDate()+1);

subjectIndex++;

}

html += "</table>";

output.innerHTML = html;

}

</script>

</body>

</html>