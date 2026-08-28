<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    exit(0);
}

include __DIR__ . "/../db.php";

// Accept both JSON and Form Data
$data = json_decode(file_get_contents("php://input"), true);

$id = isset($_POST['id']) ? $_POST['id'] : (isset($data['id']) ? $data['id'] : null);
$username = isset($_POST['username']) ? $_POST['username'] : (isset($data['username']) ? $data['username'] : null);

if ($id === null || $username === null) {
    echo json_encode(["status" => "error", "message" => "Missing required fields: id and username"]);
    exit();
}

$username = trim($username);

if (empty($username)) {
    echo json_encode(["status" => "error", "message" => "Name cannot be empty"]);
    exit();
}

$stmt = $conn->prepare("UPDATE users SET username = ? WHERE id = ?");
$stmt->bind_param("ss", $username, $id);

if ($stmt->execute()) {
    echo json_encode(["status" => "success", "message" => "Profile updated successfully"]);
} else {
    echo json_encode(["status" => "error", "message" => "Failed to update profile: " . $stmt->error]);
}
$stmt->close();
?>
