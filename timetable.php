<?php
session_start();

if (!isset($_SESSION['username'])) {
    header("Location: login.html");
    exit();
}

include "db.php";

$username = $_SESSION['username'];
$language = $_SESSION['language'] ?? 'English';

// Get the user ID from the session directly, or fallback to database query
$userId = $_SESSION['user_id'] ?? 0;
if ($userId <= 0) {
    $uname = $conn->real_escape_string($username);
    $resUser = $conn->query("SELECT id FROM users WHERE username='$uname'");
    if ($resUser && $resUser->num_rows > 0) {
        $rowU = $resUser->fetch_assoc();
        $userId = $rowU['id'];
    }
}
?>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Timetable</title>
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
<link rel="stylesheet" href="css/style.css">
<style>
.container {
    max-width: 1000px;
    margin: 40px auto;
}
select, input {
    width: calc(33% - 20px);
    display: inline-block;
    margin: 10px;
    min-width: 200px;
}
button {
    width: auto;
    padding: 14px 40px;
}
.back-btn {
    display: inline-block;
    padding: 12px 24px;
    background: rgba(255,255,255,0.08);
    color: white;
    text-decoration: none;
    border-radius: 12px;
    margin-top: 24px;
    border: 1px solid rgba(255,255,255,0.05);
    font-weight: 600;
    transition: background 0.2s;
}
.back-btn:hover {
    background: rgba(255,255,255,0.15);
}
/* Style for custom table with checkboxes */
table {
    width: 100%;
    border-collapse: collapse;
    margin-top: 20px;
}
th, td {
    padding: 12px;
    text-align: left;
    border-bottom: 1px solid rgba(255, 255, 255, 0.1);
}
th {
    background-color: rgba(255, 255, 255, 0.05);
}
input[type="checkbox"] {
    width: auto;
    min-width: auto;
    margin-right: 8px;
    cursor: pointer;
}
</style>
</head>

<body>
<div class="container">
<h1>
<?php
if($language=="Telugu"){
    echo "📅 టైమ్‌టేబుల్";
} else {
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
} else {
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
} else {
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
} else {
    echo "⬅ Back To Dashboard";
}
?>
</a>
</div>

<script>
const userId = <?php echo json_encode($userId); ?>;
const language = <?php echo json_encode($language); ?>;
let activeTimetable = null;

// Fetch and display active timetable on load
window.addEventListener('DOMContentLoaded', () => {
    loadTimetable();
});

function loadTimetable() {
    fetch(`api/timetable.php?user_id=${userId}`)
        .then(response => response.json())
        .then(res => {
            if (res.status === 'success' && res.data) {
                activeTimetable = res.data;
                renderTimetable(activeTimetable);
            }
        })
        .catch(err => console.error("Error loading timetable:", err));
}

function renderTimetable(timetable) {
    const output = document.getElementById("output");
    if (!timetable || !timetable.days || timetable.days.length === 0) {
        output.innerHTML = "";
        return;
    }

    let html = `
        <h3 style="margin-top: 30px;">
            ${language === 'Telugu' ? 'రూపొందించిన టైమ్‌టేబుల్' : 'Generated Timetable'} (${timetable.examCategory.toUpperCase()})
        </h3>
        <table>
            <tr>
                <th>${language === 'Telugu' ? 'తేదీ' : 'Date'}</th>
                <th>${language === 'Telugu' ? 'సమయం' : 'Time'}</th>
                <th>${language === 'Telugu' ? 'విషయం' : 'Subject'}</th>
                <th>${language === 'Telugu' ? 'టాపిక్' : 'Topic'}</th>
                <th>${language === 'Telugu' ? 'పూర్తయిందా' : 'Status'}</th>
            </tr>
    `;

    timetable.days.forEach((day, index) => {
        const isCompleted = day.isCompleted;
        const checked = isCompleted ? 'checked' : '';
        const rowStyle = isCompleted ? 'style="background-color: rgba(16, 185, 129, 0.15);"' : '';
        
        html += `
            <tr ${rowStyle}>
                <td>${day.date}</td>
                <td>${day.time}</td>
                <td>${day.subject}</td>
                <td>${day.topic}</td>
                <td>
                    <input type="checkbox" onchange="toggleDay(${index})" ${checked}>
                    ${language === 'Telugu' ? (isCompleted ? 'పూర్తయింది' : 'పెండింగ్') : (isCompleted ? 'Completed' : 'Pending')}
                </td>
            </tr>
        `;
    });

    html += `</table>`;
    output.innerHTML = html;
}

function toggleDay(index) {
    if (!activeTimetable) return;
    
    const day = activeTimetable.days[index];
    const isCompleted = !day.isCompleted;
    activeTimetable.days[index] = {
        ...day,
        isCompleted: isCompleted,
        status: isCompleted ? 'Completed' : 'Pending'
    };

    saveTimetable(activeTimetable);
}

function saveTimetable(timetable) {
    fetch('api/timetable.php', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify(timetable)
    })
    .then(response => response.json())
    .then(res => {
        if (res.status === 'success') {
            renderTimetable(timetable);
        } else {
            alert("Error saving: " + res.message);
        }
    })
    .catch(err => console.error("Error saving timetable:", err));
}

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
    } else if(category=="groups"){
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
    } else if(category=="banking"){
        subjects = [
            ["Quantitative Aptitude","గణిత సామర్థ్యం"],
            ["Reasoning","రీజనింగ్"],
            ["English","ఆంగ్లం"],
            ["Computer Knowledge","కంప్యూటర్ జ్ఞానం"],
            ["Banking Awareness","బ్యాంకింగ్ అవగాహన"],
            ["Current Affairs","కరెంట్ అఫైర్స్"],
            ["Mock Tests","మాక్ టెస్టులు"]
        ];
    } else if(category=="railway"){
        subjects = [
            ["Maths","గణితం"],
            ["Reasoning","రీజనింగ్"],
            ["General Science","సాధారణ సైన్స్"],
            ["Current Affairs","కరెంట్ అఫైర్స్"],
            ["Previous Papers","పాత ప్రశ్నలు"],
            ["Mock Tests","మాక్ టెస్టులు"]
        ];
    } else if(category=="school"){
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
    } else if(category=="college"){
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
    let days = [];
    let subjectIndex = 0;

    while(start <= end){
        let dayStr = start.toISOString().split('T')[0];
        let sub = subjects[subjectIndex % subjects.length];
        
        const sessions = [
            { time: "6:00 AM - 8:00 AM", topic: language === 'Telugu' ? "ముఖ్యమైన టాపిక్స్" : "Important Topics", activity: "Concept Reading" },
            { time: "10:00 AM - 12:00 PM", topic: language === 'Telugu' ? "ప్రాక్టీస్ ప్రశ్నలు" : "Practice Questions", activity: "Solve Practice Exercises" },
            { time: "2:00 PM - 4:00 PM", topic: language === 'Telugu' ? "పునశ్చరణ" : "Revision", activity: "Revision" },
            { time: "6:00 PM - 8:00 PM", topic: language === 'Telugu' ? "మాక్ టెస్ట్" : "Mock Test", activity: "Mock Test" }
        ];

        sessions.forEach(s => {
            days.push({
                date: dayStr,
                time: s.time,
                subject: language === 'Telugu' ? sub[1] : sub[0],
                topic: s.topic,
                chapter: 'Chapter 1',
                activity: s.activity,
                durationMinutes: 120,
                status: 'Pending',
                isCompleted: false
            });
        });

        start.setDate(start.getDate()+1);
        subjectIndex++;
    }

    activeTimetable = {
        id: "timetable_" + userId + "_" + Date.now(),
        userId: userId.toString(),
        examCategory: category,
        startDate: startDate,
        endDate: endDate,
        days: days
    };

    saveTimetable(activeTimetable);
}
</script>
</body>
</html>