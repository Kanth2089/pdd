<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    exit(0);
}

include __DIR__ . "/../db.php";

$data = json_decode(file_get_contents("php://input"), true);

$email = "";
$password = "";

if (isset($data['email'])) {
    $email = trim($data['email']);
} else if (isset($_POST['email'])) {
    $email = trim($_POST['email']);
}

if (isset($data['password'])) {
    $password = trim($data['password']);
} else if (isset($_POST['password'])) {
    $password = trim($_POST['password']);
}

$google_login = isset($data['google_login']) && $data['google_login'] === true;

if (!$google_login && (empty($email) || empty($password))) {
    echo json_encode(["status" => "error", "message" => "Email and password are required"]);
    exit();
}

$email = $conn->real_escape_string($email);
if (!$google_login) {
    $password = $conn->real_escape_string($password);
}

if ($google_login) {
    $sql = "SELECT * FROM users WHERE email='$email'";
} else {
    $sql = "SELECT * FROM users WHERE email='$email' AND password='$password'";
}
$result = $conn->query($sql);

if ($result && $result->num_rows > 0) {
    $row = $result->fetch_assoc();
    echo json_encode([
        "status" => "success",
        "message" => "Login successful",
        "user" => [
            "id" => $row['id'],
            "username" => $row['username'],
            "email" => $row['email'],
            "language" => $row['language'] ?? 'English'
        ]
    ]);
} else if ($google_login) {
    // Register Google user automatically
    $username = explode('@', $email)[0];
    $sqlInsert = "INSERT INTO users (username, email, password, language) VALUES ('$username', '$email', 'google_auth_placeholder', 'English')";
    if ($conn->query($sqlInsert) === TRUE) {
        $newId = $conn->insert_id;
        echo json_encode([
            "status" => "success",
            "message" => "Login successful",
            "user" => [
                "id" => $newId,
                "username" => $username,
                "email" => $email,
                "language" => 'English'
            ]
        ]);
    } else {
        echo json_encode(["status" => "error", "message" => "Failed to create Google user: " . $conn->error]);
    }
} else {
    echo json_encode(["status" => "error", "message" => "Invalid email or password"]);
}
?>
