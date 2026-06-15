<?php

include "db.php";

$username = trim($_POST['username']);
$email = trim($_POST['email']);
$password = trim($_POST['password']);

$sql = "INSERT INTO users(username,email,password)
VALUES('$username','$email','$password')";

if($conn->query($sql)==TRUE){

?>

<!DOCTYPE html>
<html lang="te">

<head>

<meta charset="UTF-8">

<title>Registration Success</title>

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

    color:#333;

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
✅ Registration Successful
</h1>

<div class="telugu">
నమోదు విజయవంతమైంది
</div>

<button onclick="goLogin()">
Go To Login
</button>

</div>

<script>

function goLogin(){

    window.location.href="login.html";
}

</script>

</body>
</html>

<?php

}else{

    echo "Error: " . $conn->error;

}

?>