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

$username = "";
$email = "";
$password = "";
$language = "English";

if (isset($data['username'])) {
    $username = trim($data['username']);
    $email = trim($data['email']);
    $password = trim($data['password']);
    if (isset($data['language'])) {
        $language = trim($data['language']);
    }
} else {
    if (isset($_POST['username'])) $username = trim($_POST['username']);
    if (isset($_POST['email'])) $email = trim($_POST['email']);
    if (isset($_POST['password'])) $password = trim($_POST['password']);
    if (isset($_POST['language'])) $language = trim($_POST['language']);
}

if (empty($username) || empty($email) || empty($password)) {
    echo json_encode(["status" => "error", "message" => "All fields (username, email, password) are required"]);
    exit();
}

$username = $conn->real_escape_string($username);
$email = $conn->real_escape_string($email);
$password = $conn->real_escape_string($password);
$language = $conn->real_escape_string($language);

// Check if user already exists
$checkSql = "SELECT id FROM users WHERE email='$email'";
$checkResult = $conn->query($checkSql);
if ($checkResult && $checkResult->num_rows > 0) {
    echo json_encode(["status" => "error", "message" => "Email is already registered"]);
    exit();
}

$sql = "INSERT INTO users (username, email, password, language) VALUES ('$username', '$email', '$password', '$language')";

if ($conn->query($sql) === TRUE) {
    $newId = $conn->insert_id;
    echo json_encode([
        "status" => "success",
        "message" => "Registration successful",
        "user" => [
            "id" => $newId,
            "username" => $username,
            "email" => $email,
            "language" => $language
        ]
    ]);
} else {
    echo json_encode(["status" => "error", "message" => "Failed to register user: " . $conn->error]);
}
?>
