<?php
require_once __DIR__ . '/includes/auth.php';
require_role(['admin']);
require_once __DIR__ . '/../includes/chatbot-kb.php';
$pdo = get_db();
chatbot_kb_ensure_tables($pdo);

$id = isset($_GET['id']) ? (int) $_GET['id'] : (isset($_POST['id']) ? (int) $_POST['id'] : 0);
$from = isset($_GET['from']) ? (int) $_GET['from'] : (isset($_POST['from']) ? (int) $_POST['from'] : 0);
$qa = ['question' => trim((string) ($_GET['question'] ?? '')), 'answer' => '', 'keywords' => '', 'link_label' => '', 'link_url' => '', 'show_in_menu' => 0, 'is_active' => 1, 'display_order' => 0];
$error = '';

if ($id) {
    $stmt = $pdo->prepare('SELECT * FROM chat_qa WHERE id = ?');
    $stmt->execute([$id]);
    $existing = $stmt->fetch();
    if (!$existing) {
        header('Location: chat-qa.php');
        exit;
    }
    $qa = $existing;
}

$page_title = $id ? 'Edit Q&A' : 'Add Q&A';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    csrf_check();
    $qa['question'] = trim((string) ($_POST['question'] ?? ''));
    $qa['answer'] = trim((string) ($_POST['answer'] ?? ''));
    $qa['keywords'] = trim((string) ($_POST['keywords'] ?? ''));
    $qa['link_label'] = trim((string) ($_POST['link_label'] ?? ''));
    $qa['link_url'] = trim((string) ($_POST['link_url'] ?? ''));
    $qa['show_in_menu'] = isset($_POST['show_in_menu']) ? 1 : 0;
    $qa['is_active'] = isset($_POST['is_active']) ? 1 : 0;
    $qa['display_order'] = (int) ($_POST['display_order'] ?? 0);

    $urlOk = $qa['link_url'] === '' || preg_match('~^/(?!/)[A-Za-z0-9._/%?&=#-]*$~', $qa['link_url']) || preg_match('~^https://[^\s<>"\']+$~', $qa['link_url']);
    if ($qa['question'] === '' || mb_strlen($qa['question'], 'UTF-8') > 255) {
        $error = 'Write the question (up to 255 characters).';
    } elseif ($qa['answer'] === '') {
        $error = 'Write the answer.';
    } elseif (!$urlOk) {
        $error = 'The link must be a page on this site (starting with /, like /pricing) or a full https:// address.';
    } else {
        $vals = [mb_substr($qa['question'], 0, 255, 'UTF-8'), $qa['answer'], mb_substr($qa['keywords'], 0, 500, 'UTF-8'), mb_substr($qa['link_label'], 0, 100, 'UTF-8'), mb_substr($qa['link_url'], 0, 255, 'UTF-8'), $qa['show_in_menu'], $qa['is_active'], $qa['display_order']];
        if ($id) {
            $pdo->prepare('UPDATE chat_qa SET question=?, answer=?, keywords=?, link_label=?, link_url=?, show_in_menu=?, is_active=?, display_order=? WHERE id=?')->execute(array_merge($vals, [$id]));
        } else {
            $pdo->prepare('INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order) VALUES (?,?,?,?,?,?,?,?)')->execute($vals);
        }
        if ($from) {
            $pdo->prepare("UPDATE chat_unanswered SET status = 'done' WHERE id = ?")->execute([$from]);
        }
        header('Location: chat-qa.php?saved=1');
        exit;
    }
}

include __DIR__ . '/includes/layout-header.php';
$h = fn($v) => htmlspecialchars((string) $v, ENT_QUOTES, 'UTF-8');
?>
<?php if ($error): ?>
    <div class="alert alert-error"><?php echo $h($error); ?></div>
<?php endif; ?>

<div class="admin-card">
    <form method="post" class="admin-form">
        <?php echo csrf_field(); ?>
        <input type="hidden" name="id" value="<?php echo (int) $id; ?>">
        <input type="hidden" name="from" value="<?php echo (int) $from; ?>">

        <label for="question">Question</label>
        <input type="text" id="question" name="question" maxlength="255" required value="<?php echo $h($qa['question']); ?>">

        <label for="answer">Answer</label>
        <textarea id="answer" name="answer" rows="6" required><?php echo $h($qa['answer']); ?></textarea>
        <div class="hint">Plain text. Only write what is true and what you are happy to promise: the chat repeats this exactly. Avoid prices, guarantees and time promises unless they are already on the website.</div>

        <label for="keywords">Keywords (comma separated, optional)</label>
        <input type="text" id="keywords" name="keywords" maxlength="500" placeholder="plumber, plumbing, tradie" value="<?php echo $h($qa['keywords']); ?>">
        <div class="hint">Words people might type for this question. A typed question that contains all the words of one keyword gets this answer. The question itself is matched too, so keywords are for other ways of asking.</div>

        <label for="link_label">Link button text (optional)</label>
        <input type="text" id="link_label" name="link_label" maxlength="100" placeholder="See the pricing page" value="<?php echo $h($qa['link_label']); ?>">

        <label for="link_url">Link address (optional)</label>
        <input type="text" id="link_url" name="link_url" maxlength="255" placeholder="/pricing" value="<?php echo $h($qa['link_url']); ?>">

        <label for="display_order">Order (lower numbers first)</label>
        <input type="number" id="display_order" name="display_order" value="<?php echo (int) $qa['display_order']; ?>">

        <label class="check"><input type="checkbox" name="show_in_menu" value="1" <?php echo (int) $qa['show_in_menu'] ? 'checked' : ''; ?>> Also show this question as a button under &ldquo;Common questions&rdquo;</label>
        <label class="check"><input type="checkbox" name="is_active" value="1" <?php echo (int) $qa['is_active'] ? 'checked' : ''; ?>> On (the chat can use it)</label>

        <button type="submit" class="btn btn-primary" style="margin-top:20px;">Save Q&amp;A</button>
        <a href="chat-qa.php" class="btn btn-secondary" style="margin-top:20px;">Cancel</a>
    </form>
</div>

<?php include __DIR__ . '/includes/layout-footer.php'; ?>
