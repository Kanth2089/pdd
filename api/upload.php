<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    exit(0);
}

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    if (!isset($_FILES['file'])) {
        echo json_encode(["status" => "error", "message" => "No file uploaded"]);
        exit();
    }

    $file = $_FILES['file'];
    $folder = isset($_POST['folder']) ? $_POST['folder'] : 'general';
    
    // Create target directory in studyapp root
    $targetDir = __DIR__ . "/../uploads/" . $folder . "/";
    if (!file_exists($targetDir)) {
        mkdir($targetDir, 0777, true);
    }

    $fileName = time() . "_" . preg_replace("/[^a-zA-Z0-9.\-_]/", "_", basename($file["name"]));
    $targetFilePath = $targetDir . $fileName;

    if (move_uploaded_file($file["tmp_name"], $targetFilePath)) {
        $fileUrl = "uploads/" . $folder . "/" . $fileName;
        echo json_encode(["status" => "success", "url" => $fileUrl]);
    } else {
        echo json_encode(["status" => "error", "message" => "Failed to save uploaded file on server"]);
    }
} else {
    echo json_encode(["status" => "error", "message" => "Invalid request method"]);
}
?>
