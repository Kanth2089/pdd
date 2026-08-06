<?php

include "db.php";

$username = trim($_POST['username']);
$email = trim($_POST['email']);
$password = trim($_POST['password']);

$sql = "INSERT INTO users(username,email,password) VALUES('$username','$email','$password')";

if($conn->query($sql) == TRUE){
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Registration Success</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="css/style.css?v=1.2">
    <style>
        .success-icon {
            font-size: 56px;
            margin-bottom: 24px;
            display: inline-block;
            animation: bounce 1.5s infinite;
        }
        h1 {
            background: linear-gradient(135deg, #ffffff 40%, #a5b4fc 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            font-weight: 800;
        }
        @keyframes bounce {
            0%, 100% { transform: translateY(0); }
            50% { transform: translateY(-10px); }
        }
    </style>
</head>
<body>
    <div class="box">
        <div class="success-icon">✅</div>
        <h1>Registration Successful</h1>
        <p class="subtitle">నమోదు విజయవంతమైంది</p>
        <button onclick="goLogin()">Go To Login</button>
    </div>

    <script>
    function goLogin(){
        window.location.href="login.html";
    }
    setTimeout(goLogin, 1500);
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
    <link rel="stylesheet" href="css/style.css?v=1.2">
    <style>
        .error-icon {
            font-size: 56px;
            margin-bottom: 24px;
            display: inline-block;
            animation: shake 0.5s ease-in-out;
        }
        h1 {
            background: linear-gradient(135deg, #ffffff 40%, #f43f5e 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            font-weight: 800;
        }
        @keyframes shake {
            0%, 100% { transform: translateX(0); }
            20%, 60% { transform: translateX(-6px); }
            40%, 80% { transform: translateX(6px); }
        }
    </style>
</head>
<body>
    <div class="box">
        <div class="error-icon">❌</div>
        <h1>Registration Failed</h1>
        <p class="subtitle">నమోదు విఫలమైంది: <?php echo htmlspecialchars($conn->error); ?></p>
        <button onclick="history.back()">Try Again</button>
    </div>
</body>
</html>
<?php
}
?>