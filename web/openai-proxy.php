<?php
// Enable error logging
error_reporting(E_ALL);
ini_set('display_errors', 1);

// Set CORS headers to allow requests from your domain
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');
header('Content-Type: application/json'); // Always return JSON

// Handle preflight OPTIONS request
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit();
}

// Only allow POST requests
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(['error' => 'Method not allowed. Use POST.']);
    exit();
}

// Get the request body
$requestBody = file_get_contents('php://input');

// Log the incoming request (for debugging)
$logFile = fopen('openai_proxy_log.txt', 'a');
fwrite($logFile, "\n\n" . date('Y-m-d H:i:s') . " - New Request:\n");
fwrite($logFile, "Request Body: " . substr($requestBody, 0, 500) . "...\n");

// Parse JSON
$requestData = json_decode($requestBody, true);
if (json_last_error() !== JSON_ERROR_NONE) {
    http_response_code(400);
    echo json_encode(['error' => 'Invalid JSON: ' . json_last_error_msg()]);
    fwrite($logFile, "Error: Invalid JSON - " . json_last_error_msg() . "\n");
    fclose($logFile);
    exit();
}

// Validate required fields
if (!isset($requestData['model']) || !isset($requestData['messages'])) {
    http_response_code(400);
    echo json_encode(['error' => 'Missing required fields: model or messages']);
    fwrite($logFile, "Error: Missing required fields\n");
    fclose($logFile);
    exit();
}

// OpenAI API key - this is safe in a server-side script
$apiKey = '***REMOVED***';

// Set up the cURL request to OpenAI API
$ch = curl_init('https://api.openai.com/v1/chat/completions');
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
curl_setopt($ch, CURLOPT_POST, true);
curl_setopt($ch, CURLOPT_POSTFIELDS, $requestBody);
curl_setopt($ch, CURLOPT_HTTPHEADER, [
    'Content-Type: application/json',
    'Authorization: Bearer ' . $apiKey
]);

// Set timeout to avoid hanging requests
curl_setopt($ch, CURLOPT_TIMEOUT, 30);
curl_setopt($ch, CURLOPT_CONNECTTIMEOUT, 5);

// Execute the request
$response = curl_exec($ch);
$httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
$curlError = curl_error($ch);
curl_close($ch);

// Log the response
fwrite($logFile, "Response Status: $httpCode\n");
if (!empty($curlError)) {
    fwrite($logFile, "cURL Error: $curlError\n");
}
if ($response) {
    fwrite($logFile, "Response Body: " . substr($response, 0, 500) . "...\n");
}
fclose($logFile);

// Handle cURL errors
if ($response === false) {
    http_response_code(500);
    echo json_encode([
        'error' => 'Failed to connect to OpenAI API',
        'details' => $curlError
    ]);
    exit();
}

// Return the OpenAI response with the same status code
http_response_code($httpCode);
echo $response;
?>
