<?php
// Answers a typed question for the website chat (js/chatbot.js). POST only, JSON.
//   action=ask  q=<question>   -> {found, answer, linkLabel, linkUrl}  (nothing is stored)
//   action=log  q=<question>   -> remembers a question the chat could not answer, so it
//                                 shows in admin -> Chatbot Q&A -> Unanswered
// See includes/chatbot-kb.php for where the answers come from.
require_once __DIR__ . '/config.php';
require_once __DIR__ . '/includes/chatbot.php';

header('Content-Type: application/json; charset=UTF-8');
header('Cache-Control: no-store');
header('X-Robots-Tag: noindex, nofollow');

$out = static function (int $status, array $body): void {
    http_response_code($status);
    echo json_encode($body, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    exit;
};

if (($_SERVER['REQUEST_METHOD'] ?? '') !== 'POST') {
    header('Allow: POST');
    $out(405, ['found' => false]);
}

$q = trim((string) ($_POST['q'] ?? ''));
if ($q === '' || mb_strlen($q, 'UTF-8') > 200) {
    $out(200, ['found' => false]);
}

if (($_POST['action'] ?? 'ask') === 'log') {
    chatbot_log_unanswered($q);
    $out(200, ['ok' => true]);
}

$hit = chatbot_kb_match($q);
if (!$hit) {
    // nothing prepared for it: look through the whole site's text for the passage that covers it
    require_once __DIR__ . '/includes/chatbot-search.php';
    $found = chatbot_site_search($q);
    if ($found) {
        $out(200, [
            'found' => true,
            'source' => 'site',
            'exact' => (bool) ($found[3] ?? false),
            'question' => '',
            'answer' => $found[0],
            'linkLabel' => $found[1],
            'linkUrl' => $found[2],
        ]);
    }
    $out(200, ['found' => false]);
}
$out(200, [
    'found' => true,
    'question' => $hit['q'],
    'answer' => $hit['a'],
    'linkLabel' => $hit['link'][0] ?? '',
    'linkUrl' => $hit['link'][1] ?? '',
]);
