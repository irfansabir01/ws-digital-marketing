<?php
// Receives the lead form of the website chat (js/chatbot.js). POST only, answers JSON.
// See includes/chatbot.php for what is saved and emailed.
require_once __DIR__ . '/config.php';
require_once __DIR__ . '/includes/chatbot.php';

header('Content-Type: application/json; charset=UTF-8');
header('Cache-Control: no-store');
header('X-Robots-Tag: noindex, nofollow');

$reply = static function (int $status, bool $ok, string $message): void {
    http_response_code($status);
    echo json_encode(['ok' => $ok, 'message' => $message], JSON_UNESCAPED_UNICODE);
    exit;
};

if (($_SERVER['REQUEST_METHOD'] ?? '') !== 'POST') {
    header('Allow: POST');
    $reply(405, false, 'POST only.');
}

// Spam traps: a hidden field real visitors never fill in, and a form that is submitted
// faster than a person can type (the widget sends how many ms it was open).
if (trim((string) ($_POST['company_site'] ?? '')) !== '') {
    $reply(200, true, 'Thank you!');   // pretend success, save nothing
}
$openMs = (int) ($_POST['t'] ?? 0);
if ($openMs < 2500) {
    $reply(200, true, 'Thank you!');
}

[$ok, $message] = chatbot_handle_lead($_POST);
$reply($ok ? 200 : 422, $ok, $message);
