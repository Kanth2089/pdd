<?php
error_reporting(E_ALL);
ini_set('display_errors', '1');

// Setup environment
$_SERVER['REQUEST_METHOD'] = 'POST';

// Mock input
$input = json_encode([
    'admin_key' => 'admin_uid_20',
    'question' => 'test question',
    'option_a' => 'A',
    'option_b' => 'B',
    'option_c' => 'C',
    'option_d' => 'D',
    'correct_answer' => 'A',
    'category' => 'General',
    'subject' => 'Math',
    'topic' => 'Algebra',
    'difficulty' => 'Easy',
    'explanation' => '',
    'language' => 'English'
]);

// Write mock input to a temporary file, and point php://input to it via a stream wrapper, or just replace the file_get_contents inside the script...
// Wait, we can't easily mock php://input if the script uses it. 
// A better way is to do an HTTP POST locally.

$ch = curl_init('http://localhost/studyapp/api/admin_add_question.php');
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
curl_setopt($ch, CURLOPT_POST, true);
curl_setopt($ch, CURLOPT_POSTFIELDS, $input);
curl_setopt($ch, CURLOPT_HTTPHEADER, [
    'Content-Type: application/json',
    'Content-Length: ' . strlen($input)
]);

$response = curl_exec($ch);
$httpcode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
curl_close($ch);

echo "HTTP Code: $httpcode\n";
echo "Response: $response\n";
