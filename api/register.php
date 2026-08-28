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

// Check if user already exists using prepared statement
$checkStmt = $conn->prepare("SELECT id FROM users WHERE email = ?");
$checkStmt->bind_param("s", $email);
$checkStmt->execute();
$checkResult = $checkStmt->get_result();

if ($checkResult && $checkResult->num_rows > 0) {
    echo json_encode(["status" => "error", "message" => "Email is already registered"]);
    $checkStmt->close();
    exit();
}
$checkStmt->close();

// Hash the password securely
$hashedPassword = password_hash($password, PASSWORD_DEFAULT);

// Insert user using prepared statement
$stmt = $conn->prepare("INSERT INTO users (username, email, password, language) VALUES (?, ?, ?, ?)");
$stmt->bind_param("ssss", $username, $email, $hashedPassword, $language);

if ($stmt->execute()) {
    $newId = $stmt->insert_id;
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
    echo json_encode(["status" => "error", "message" => "Failed to register user: " . $stmt->error]);
}

$stmt->close();
?>
