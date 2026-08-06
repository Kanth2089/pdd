<?php
// Disable throwing exception to handle connection error gracefully
mysqli_report(MYSQLI_REPORT_OFF);

$conn = @new mysqli("localhost", "root", "", "pdd");

if ($conn->connect_error) {
    // If it's an API request (URL contains /api/), return JSON response
    if (isset($_SERVER['REQUEST_URI']) && strpos($_SERVER['REQUEST_URI'], '/api/') !== false) {
        header("Content-Type: application/json");
        header("Access-Control-Allow-Origin: *");
        header("Access-Control-Allow-Headers: *");
        header("Access-Control-Allow-Methods: POST, GET, OPTIONS");
        echo json_encode(["status" => "error", "message" => "Database Connection Failed. Please make sure MySQL is started in XAMPP."]);
        exit();
    }
    
    // For standard web browser/HTML pages
    die("<h2 style='color:red; text-align:center; margin-top:50px;'>Database Connection Failed. Please start MySQL in XAMPP.</h2>");
}
?>