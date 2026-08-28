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

if ($google_login) {
    $stmt = $conn->prepare("SELECT * FROM users WHERE email = ?");
    $stmt->bind_param("s", $email);
    $stmt->execute();
    $result = $stmt->get_result();

    if ($result && $result->num_rows > 0) {
        $row = $result->fetch_assoc();
        $userId = $row['id'];
        $logStmt = $conn->prepare("INSERT INTO user_records (user_id, event_type, detail) VALUES (?, 'login', '')");
        $logStmt->bind_param("i", $userId);
        $logStmt->execute();
        $logStmt->close();

        echo json_encode([
            "status" => "success",
            "message" => "Login successful",
            "user" => [
                "id" => $userId,
                "username" => $row['username'],
                "email" => $row['email'],
                "password" => "", // Do not return hashed password
                "language" => $row['language'] ?? 'English'
            ]
        ]);
    } else {
        // Register Google user automatically
        $username = isset($data['name']) ? trim($data['name']) : explode('@', $email)[0];
        $defaultPassword = "google_oauth_placeholder";
        
        $insertStmt = $conn->prepare("INSERT INTO users (username, email, password, language) VALUES (?, ?, ?, 'English')");
        $insertStmt->bind_param("sss", $username, $email, $defaultPassword);
        
        if ($insertStmt->execute()) {
            $newId = $insertStmt->insert_id;
            
            $logStmt = $conn->prepare("INSERT INTO user_records (user_id, event_type, detail) VALUES (?, 'login', '')");
            $logStmt->bind_param("i", $newId);
            $logStmt->execute();
            $logStmt->close();
            
            echo json_encode([
                "status" => "success",
                "message" => "Login successful",
                "user" => [
                    "id" => $newId,
                    "username" => $username,
                    "email" => $email,
                    "password" => "",
                    "language" => 'English'
                ]
            ]);
        } else {
            echo json_encode(["status" => "error", "message" => "Failed to create Google user: " . $insertStmt->error]);
        }
        $insertStmt->close();
    }
    $stmt->close();
} else {
    $stmt = $conn->prepare("SELECT * FROM users WHERE email = ?");
    $stmt->bind_param("s", $email);
    $stmt->execute();
    $result = $stmt->get_result();
    
    if ($result && $result->num_rows > 0) {
        $row = $result->fetch_assoc();
        
        // Backward compatibility: Check if it's a new hash or old plain text password
        $isPasswordValid = false;
        $needsRehash = false;

        if (password_verify($password, $row['password'])) {
            $isPasswordValid = true;
        } else if ($password === $row['password']) {
            $isPasswordValid = true;
            $needsRehash = true;
        }
        
        if ($isPasswordValid) {
            $userId = $row['id'];

            // Rehash password for legacy users
            if ($needsRehash) {
                $newHash = password_hash($password, PASSWORD_DEFAULT);
                $updateStmt = $conn->prepare("UPDATE users SET password = ? WHERE id = ?");
                $updateStmt->bind_param("si", $newHash, $userId);
                $updateStmt->execute();
                $updateStmt->close();
            }

            $logStmt = $conn->prepare("INSERT INTO user_records (user_id, event_type, detail) VALUES (?, 'login', '')");
            $logStmt->bind_param("i", $userId);
            $logStmt->execute();
            $logStmt->close();
            
            echo json_encode([
                "status" => "success",
                "message" => "Login successful",
                "user" => [
                    "id" => $userId,
                    "username" => $row['username'],
                    "email" => $row['email'],
                    "password" => "", // Do not return hash
                    "language" => $row['language'] ?? 'English'
                ]
            ]);
        } else {
            echo json_encode(["status" => "error", "message" => "Invalid email or password"]);
        }
    } else {
        echo json_encode(["status" => "error", "message" => "Invalid email or password"]);
    }
    $stmt->close();
}
?>
