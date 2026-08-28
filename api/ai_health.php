<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");

// Check the local NLP engine health (port 8001)
$ai_engine_url = defined('AI_ENGINE_URL') ? AI_ENGINE_URL : 'http://127.0.0.1:8001';
$ai_status = 'disconnected';
$ai_details = [];

$ch = curl_init("$ai_engine_url/api/health");
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
curl_setopt($ch, CURLOPT_TIMEOUT, 5);
$response = curl_exec($ch);
$http_code = curl_getinfo($ch, CURLINFO_HTTP_CODE);
curl_close($ch);

if ($http_code === 200 && $response) {
    $parsed = json_decode($response, true);
    if (isset($parsed['status']) && $parsed['status'] === 'ok') {
        $ai_status = 'connected';
        $ai_details = $parsed;
    }
}

echo json_encode([
    'status'      => 'ok',
    'timestamp'   => time(),
    'ai_provider' => 'Local NLP Engine',
    'ai_status'   => $ai_status,
    'ai_details'  => $ai_details,
]);
?>
