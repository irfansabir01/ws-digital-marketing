<?php
require_once __DIR__ . '/includes/auth.php';
require_role(['admin']);

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header('Location: chat-qa.php');
    exit;
}
csrf_check();

$id = (int) ($_POST['id'] ?? 0);
if ($id) {
    try {
        get_db()->prepare('DELETE FROM chat_qa WHERE id = ?')->execute([$id]);
    } catch (PDOException $e) {
        // table not created yet: nothing to delete
    }
}
header('Location: chat-qa.php?deleted=1');
exit;
