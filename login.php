<?php

include "db.php";

$email = trim($_POST['email']);
$password = isset($_POST['password']) ? trim($_POST['password']) : '';
$role = isset($_POST['role']) ? $_POST['role'] : 'student';
$google_login = isset($_POST['google_login']) && $_POST['google_login'] === 'true';

$login_success = false;
$username = "";
$redirect_page = "dashboard.php";

if ($role === 'admin') {
    if ($email === 'siriyalasrikanth20@gmail.com' && ($google_login || $password === 'Kanth20')) {
        $login_success = true;
        $username = "Admin";
        $redirect_page = "admin.html";
    }
} else {
    if ($google_login) {
        $sql = "SELECT * FROM users WHERE email='$email'";
    } else {
        $sql = "SELECT * FROM users WHERE email='$email' AND password='$password'";
    }
    $result = $conn->query($sql);
    $userId = 0;
    if($result && $result->num_rows > 0){
        $row = $result->fetch_assoc();
        $login_success = true;
        $username = $row['username'];
        $userId = $row['id'];
    } else if ($google_login) {
        // Auto register on Google Login
        $username = explode('@', $email)[0];
        $sqlInsert = "INSERT INTO users (username, email, password) VALUES ('$username', '$email', 'google_auth_placeholder')";
        if ($conn->query($sqlInsert) === TRUE) {
            $login_success = true;
            $userId = $conn->insert_id;
        }
    }
}

if($login_success){
    session_start();
    $_SESSION['username'] = $username;
    $_SESSION['role'] = $role;
    $_SESSION['user_id'] = isset($userId) ? $userId : 0;
    if ($google_login) {
        header("Location: " . $redirect_page);
        exit();
    }
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login Success</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="css/style.css">
    <style>
        .success-icon {
            font-size: 48px;
            color: #10b981;
            margin-bottom: 20px;
        }
    </style>
</head>
<body>
    <div class="box">
        <div class="success-icon">✅</div>
        <h1>Login Successful</h1>
        <p class="subtitle">లాగిన్ విజయవంతమైంది</p>
        <button onclick="goDashboard()">Go To Dashboard</button>
    </div>

    <script>
    function goDashboard(){
        window.location.href = "<?php echo $redirect_page; ?>";
    }
    // Auto redirect after 1.5 seconds
    setTimeout(goDashboard, 1500);
    </script>
</body>
</html>
<?php
} else {
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Error</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="css/style.css">
    <style>
        .error-icon {
            font-size: 48px;
            color: #ef4444;
            margin-bottom: 20px;
        }
    </style>
</head>
<body>
    <div class="box">
        <div class="error-icon">❌</div>
        <h1>Invalid Credentials</h1>
        <p class="subtitle">తప్పు ఈమెయిల్ లేదా పాస్‌వర్డ్</p>
        <button onclick="history.back()">Try Again</button>
    </div>
</body>
</html>
<?php
}
?>