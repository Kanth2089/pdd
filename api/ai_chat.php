<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Credentials: true");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    exit(0);
}

session_start();
include_once __DIR__ . "/../db.php";

// ─── INPUT PARSING ───────────────────────────────────────────────────────────
$data = json_decode(file_get_contents("php://input"), true);
if (!$data) $data = $_POST;

$user_id = isset($_SESSION['user_id']) ? intval($_SESSION['user_id']) : (isset($data['userId']) ? intval($data['userId']) : 0);
$session_id = isset($data['sessionId']) ? $data['sessionId'] : session_id();

// Clear action
if (isset($data['action']) && $data['action'] === 'clear') {
    if ($user_id > 0) {
        $conn->query("DELETE FROM chat_history WHERE user_id = $user_id AND session_id = '$session_id'");
    }
    echo json_encode(["success" => true, "reply" => "Memory cleared! Let's start fresh. 🧠"]);
    exit();
}

$message = isset($data['message']) ? trim($data['message']) : '';

if (empty($message)) {
    echo json_encode(["success" => false, "reply" => "Please type something!"]);
    exit();
}

// ─── PROXY TO OFFLINE PYTHON AI ENGINE ─────────────────────────────────
// We have completely replaced Groq/OpenAI with our local, 100% offline model.
$url = "http://127.0.0.1:8001/api/chat";
$ch = curl_init($url);
$body = [
    "userId" => $user_id,
    "sessionId" => $session_id,
    "message" => $message
];

curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
curl_setopt($ch, CURLOPT_POST, true);
curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($body));
curl_setopt($ch, CURLOPT_HTTPHEADER, [
    "Content-Type: application/json"
]);
curl_setopt($ch, CURLOPT_TIMEOUT, 30);
$response  = curl_exec($ch);
$http_code = curl_getinfo($ch, CURLINFO_HTTP_CODE);
$curl_error = curl_error($ch);
curl_close($ch);

if ($response === false || $http_code !== 200) {
    error_log("Offline AI Engine Error: $http_code - $curl_error");
    echo json_encode([
        "success" => false, 
        "reply" => "AI service is temporarily unavailable. Please make sure the Python AI engine is running (start_ai_engine.bat).",
        "intent" => "ERROR"
    ]);
    exit();
}

// The Python engine returns "answer". The legacy web dashboard expects "reply".
// Let's decode and add "reply" to support all clients.
$ai_data = json_decode($response, true);
if (is_array($ai_data) && (isset($ai_data['response']) || isset($ai_data['answer']))) {
    $ai_data['reply'] = isset($ai_data['answer']) ? $ai_data['answer'] : $ai_data['response']; // backward compatibility
} else {
    $ai_data = [
        "success" => false,
        "reply" => "Offline AI Engine returned an invalid format: " . $response,
        "intent" => "ERROR"
    ];
}

// Database logging is now handled directly by the Python backend via BackgroundTasks.
// So we don't need to insert into chat_history here in PHP anymore!

echo json_encode($ai_data);
