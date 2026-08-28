<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS, DELETE");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    exit(0);
}

include __DIR__ . "/../db.php";

$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
    $user_id = isset($_GET['user_id']) ? $conn->real_escape_string(trim($_GET['user_id'])) : '';
    
    if (!empty($user_id)) {
        $sql = "SELECT * FROM support_issues WHERE user_id = '$user_id' ORDER BY created_at DESC";
    } else {
        $sql = "SELECT * FROM support_issues ORDER BY created_at DESC";
    }
    
    $result = $conn->query($sql);
    $issues = [];
    
    if ($result && $result->num_rows > 0) {
        while ($row = $result->fetch_assoc()) {
            $issues[] = [
                "id" => $row['id'],
                "user_id" => $row['user_id'],
                "username" => $row['username'],
                "email" => $row['email'],
                "message" => $row['message'],
                "status" => $row['status'],
                "created_at" => $row['created_at']
            ];
        }
    }
    echo json_encode(["status" => "success", "issues" => $issues]);
    
} elseif ($method === 'POST') {
    $data = json_decode(file_get_contents("php://input"), true);
    
    if (isset($data['action'])) {
        $action = $data['action'];
        $id = intval($data['id']);
        
        if ($action === 'resolve' || $action === 'solved') {
            $sql = "UPDATE support_issues SET status = 'Solved' WHERE id = $id";
            if ($conn->query($sql) === TRUE) {
                echo json_encode(["status" => "success", "message" => "Issue marked as solved"]);
            } else {
                echo json_encode(["status" => "error", "message" => $conn->error]);
            }
        } elseif ($action === 'reject' || $action === 'rejected') {
            $sql = "UPDATE support_issues SET status = 'Rejected' WHERE id = $id";
            if ($conn->query($sql) === TRUE) {
                echo json_encode(["status" => "success", "message" => "Issue marked as rejected"]);
            } else {
                echo json_encode(["status" => "error", "message" => $conn->error]);
            }
        } elseif ($action === 'delete') {
            $sql = "DELETE FROM support_issues WHERE id = $id";
            if ($conn->query($sql) === TRUE) {
                echo json_encode(["status" => "success", "message" => "Issue deleted successfully"]);
            } else {
                echo json_encode(["status" => "error", "message" => $conn->error]);
            }
        }
    } else {
        $user_id = $conn->real_escape_string($data['user_id'] ?? 'guest');
        $username = $conn->real_escape_string($data['username'] ?? 'Student');
        $email = $conn->real_escape_string($data['email'] ?? 'anonymous');
        $message = $conn->real_escape_string($data['message'] ?? '');
        
        if (empty($message)) {
            echo json_encode(["status" => "error", "message" => "Message is required"]);
            exit();
        }
        
        $sql = "INSERT INTO support_issues (user_id, username, email, message, status) VALUES ('$user_id', '$username', '$email', '$message', 'Pending')";
        if ($conn->query($sql) === TRUE) {
            echo json_encode(["status" => "success", "message" => "Issue reported successfully! Our team will look into it."]);
        } else {
            echo json_encode(["status" => "error", "message" => $conn->error]);
        }
    }
}
?>
