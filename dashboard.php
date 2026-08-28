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
$displayName = $username;
if (strpos($displayName, '@') !== false) {
    $parts = explode('@', $displayName);
    $displayName = $parts[0];
}
$language = $_SESSION['language'];
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard - StudyApp</title>
    <!-- Link Google Font -->
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="css/style.css?v=1.2">
</head>
<body class="dashboard-body">

    <!-- TOPBAR -->
    <div class="topbar">
        <div class="left">
            <a href="profile.php" class="profile">👤</a>
            <div class="welcome">
                <?php echo ($language == "Telugu") ? "స్వాగతం " . htmlspecialchars($displayName) : "Welcome " . htmlspecialchars($displayName); ?>
            </div>
        </div>

        <div class="right">
            <!-- LANGUAGE SELECTOR -->
            <form method="POST">
                <select name="language">
                    <option value="English" <?php if($language == "English") echo "selected"; ?>>English</option>
                    <option value="Telugu" <?php if($language == "Telugu") echo "selected"; ?>>Telugu</option>
                </select>
                <button type="submit" name="change_language">
                    <?php echo ($language == "Telugu") ? "మార్చు" : "Change"; ?>
                </button>
            </form>
            <!-- LOGOUT -->
            <a href="logout.php" class="logout">
                <?php echo ($language == "Telugu") ? "లాగౌట్" : "Logout"; ?>
            </a>
        </div>
    </div>

    <!-- MAIN DASHBOARD CONTENT -->
    <div class="dashboard-content">
        <h1>
            <?php echo ($language == "Telugu") ? "స్టడీ టైమ్‌టేబుల్" : "Study Timetable"; ?>
        </h1>
        <h2>
            📅 <?php echo date("d-m-Y"); ?>
        </h2>

        <!-- CARDS GRID -->
        <div class="card-grid">
            <!-- TIMETABLE CARD -->
            <div class="dashboard-card">
                <h3>
                    <?php echo ($language == "Telugu") ? "📅 టైమ్‌టేబుల్" : "📅 Timetable"; ?>
                </h3>
                <a href="timetable.php" class="btn-open">
                    <?php echo ($language == "Telugu") ? "తెరవండి" : "Open"; ?>
                </a>
            </div>

            <!-- BOOKS CARD -->
            <div class="dashboard-card">
                <h3>
                    <?php echo ($language == "Telugu") ? "📚 పుస్తకాలు" : "📚 Books"; ?>
                </h3>
                <a href="books.php" class="btn-open">
                    <?php echo ($language == "Telugu") ? "తెరవండి" : "Open"; ?>
                </a>
            </div>

            <!-- EXAMS CARD -->
            <div class="dashboard-card">
                <h3>
                    <?php echo ($language == "Telugu") ? "📝 परीक्षाలు" : "📝 Exams"; ?>
                </h3>
                <a href="exams.php" class="btn-open">
                    <?php echo ($language == "Telugu") ? "తెరవండి" : "Open"; ?>
                </a>
            </div>

            <!-- AI CHATBOT CARD -->
            <div class="dashboard-card" style="border: 1px solid rgba(99, 102, 241, 0.4); background: rgba(99, 102, 241, 0.05);">
                <h3>
                    <?php echo ($language == "Telugu") ? "🤖 AI చాట్‌బాట్" : "🤖 AI Chatbot"; ?>
                </h3>
                <a href="ai_chatbot.php" class="btn-open" style="background: linear-gradient(135deg, #4f46e5 0%, #7c3aed 100%);">
                    <?php echo ($language == "Telugu") ? "తెరవండి" : "Open"; ?>
                </a>
            </div>
        </div>
    </div>

</body>
</html>