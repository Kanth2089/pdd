<?php

include "db.php";

$email = trim($_POST['email']);
$password = trim($_POST['password']);

$sql = "SELECT * FROM users 
WHERE email='$email' 
AND password='$password'";

$result = $conn->query($sql);

if($result->num_rows > 0){

session_start();
$row = $result->fetch_assoc();
$_SESSION['username'] = $row['username'];

?>

<!DOCTYPE html>
<html lang="te">

<head>

<meta charset="UTF-8">

<title>Login Success</title>

<style>

body{

    margin:0;
    padding:0;

    font-family: Arial, "Noto Sans Telugu", sans-serif;

    background:#f4f6ff;

    display:flex;
    justify-content:center;
    align-items:center;

    height:100vh;
}

.box{

    width:420px;

    background:white;

    padding:40px;

    border-radius:15px;

    text-align:center;

    box-shadow:0 0 15px rgba(0,0,0,0.2);
}

h1{

    color:green;

    margin-bottom:20px;
}

.telugu{

    font-size:28px;

    font-weight:bold;

    margin-bottom:25px;
}

button{

    padding:12px 25px;

    background:#4facfe;

    color:white;

    border:none;

    border-radius:8px;

    cursor:pointer;

    font-size:16px;
}

button:hover{

    background:#007bff;
}

</style>

</head>

<body>

<div class="box">

<h1>
✅ Login Successful
</h1>

<div class="telugu">
లాగిన్ విజయవంతమైంది
</div>

<button onclick="goDashboard()">
Go To Dashboard
</button>

</div>

<script>

function goDashboard(){

    window.location.href="dashboard.php";
}

</script>

</body>
</html>

<?php

}else{

?>

<!DOCTYPE html>
<html>

<head>

<meta charset="UTF-8">

<title>Error</title>

<style>

body{

    font-family:Arial;

    background:#f4f6ff;

    text-align:center;

    padding-top:100px;
}

.box{

    width:400px;

    margin:auto;

    background:white;

    padding:40px;

    border-radius:10px;
}

a{

    text-decoration:none;

    color:white;
}

button{

    padding:12px 25px;

    background:red;

    color:white;

    border:none;

    border-radius:8px;

    cursor:pointer;
}

</style>

</head>

<body>

<div class="box">

<h1>
❌ Invalid Email or Password
</h1>

<h2>
తప్పు ఈమెయిల్ లేదా పాస్‌వర్డ్
</h2>

<br>

<button>

<a href="login.html">

Try Again

</a>

</button>

</div>

</body>
</html>

<?php

}

?>