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

$user_id = isset($_SESSION['user_id']) ? intval($_SESSION['user_id']) : 0;
// If user_id is 0 but we want to allow uploads for demo purposes, we can bypass. 
// But ideally require login. We'll allow it for now and tie to session_id.
$session_id = session_id();

if (!isset($_FILES['file']) || $_FILES['file']['error'] !== UPLOAD_ERR_OK) {
    echo json_encode(["success" => false, "error" => "No file uploaded or upload error."]);
    exit();
}

$file = $_FILES['file'];
$fileName = basename($file['name']);
$fileExt = strtolower(pathinfo($fileName, PATHINFO_EXTENSION));
$fileSize = $file['size'];
$tmpName = $file['tmp_name'];

// Allowed extensions
$allowedImageExt = ['jpg', 'jpeg', 'png', 'webp', 'gif'];
$allowedFileExt = ['pdf', 'txt', 'csv', 'md'];

if (!in_array($fileExt, $allowedImageExt) && !in_array($fileExt, $allowedFileExt)) {
    echo json_encode(["success" => false, "error" => "File type not supported."]);
    exit();
}

// Max 10MB
if ($fileSize > 10 * 1024 * 1024) {
    echo json_encode(["success" => false, "error" => "File exceeds 10MB limit."]);
    exit();
}

$uploadDir = __DIR__ . "/../uploads/chat/";
if (!is_dir($uploadDir)) {
    mkdir($uploadDir, 0777, true);
}

$newFileName = uniqid('chat_', true) . '.' . $fileExt;
$dest = $uploadDir . $newFileName;

if (!move_uploaded_file($tmpName, $dest)) {
    echo json_encode(["success" => false, "error" => "Failed to save file."]);
    exit();
}

// Return data
$response = ["success" => true];

if (in_array($fileExt, $allowedImageExt)) {
    // Generate full URL
    $protocol = isset($_SERVER['HTTPS']) && $_SERVER['HTTPS'] === 'on' ? "https" : "http";
    $host = $_SERVER['HTTP_HOST'];
    $path = "/studyapp/uploads/chat/" . $newFileName;
    $response["type"] = "image";
    $response["url"] = $protocol . "://" . $host . $path;
    $response["local_path"] = $dest;
} else {
    // It's a document, try to extract text
    $response["type"] = "document";
    $extracted_text = "";
    
    if ($fileExt === 'txt' || $fileExt === 'csv' || $fileExt === 'md') {
        $extracted_text = file_get_contents($dest);
    } else if ($fileExt === 'pdf') {
        // use the python script to extract pdf text
        $python_script = realpath(__DIR__ . "/../nlp/extract_pdf.py");
        $cmd = escapeshellcmd("python") . " " . escapeshellarg($python_script) . " " . escapeshellarg($dest);
        $output = shell_exec($cmd);
        $extracted_text = $output ? trim($output) : "";
        if (strpos($extracted_text, "ERROR:") === 0) {
            $extracted_text = "Failed to parse PDF content.";
        }
    }
    
    // limit extracted text to prevent blowing up the context window (e.g., 20000 chars)
    if (strlen($extracted_text) > 20000) {
        $extracted_text = substr($extracted_text, 0, 20000) . "\n\n...[Content truncated due to length]...";
    }
    
    $response["extracted_text"] = $extracted_text;
}

echo json_encode($response);
