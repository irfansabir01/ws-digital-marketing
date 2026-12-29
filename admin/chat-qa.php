<?php
require_once __DIR__ . '/includes/auth.php';
require_role(['admin']);
require_once __DIR__ . '/../includes/chatbot-kb.php';
$page_title = 'Chatbot Q&A';
$pdo = get_db();
chatbot_kb_ensure_tables($pdo);

// Unanswered questions: mark one as handled / remove it.
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    csrf_check();
    $uid = (int) ($_POST['id'] ?? 0);
    $act = $_POST['action'] ?? '';
    if ($act === 'dismiss' && $uid) {
        $pdo->prepare("UPDATE chat_unanswered SET status = 'done' WHERE id = ?")->execute([$uid]);
    } elseif ($act === 'delete' && $uid) {
        $pdo->prepare('DELETE FROM chat_unanswered WHERE id = ?')->execute([$uid]);
    } elseif ($act === 'clear_done') {
        $pdo->exec("DELETE FROM chat_unanswered WHERE status = 'done'");
    }
    header('Location: chat-qa.php#unanswered');
    exit;
}

$qas = $pdo->query('SELECT id, question, keywords, show_in_menu, is_active, display_order FROM chat_qa ORDER BY display_order ASC, id ASC')->fetchAll();
$open = $pdo->query("SELECT id, question, hits, last_seen_at FROM chat_unanswered WHERE status = 'open' ORDER BY hits DESC, last_seen_at DESC LIMIT 200")->fetchAll();
$doneCount = (int) $pdo->query("SELECT COUNT(*) FROM chat_unanswered WHERE status = 'done'")->fetchColumn();
$h = fn($v) => htmlspecialchars((string) $v, ENT_QUOTES, 'UTF-8');

include __DIR__ . '/includes/layout-header.php';
?>
<?php if (!empty($_GET['saved'])): ?>
    <div class="alert alert-success">Saved. The chat uses it straight away.</div>
<?php endif; ?>
<?php if (!empty($_GET['deleted'])): ?>
    <div class="alert alert-success">Deleted.</div>
<?php endif; ?>

<div class="help-box">
    The website chat answers typed questions from: the Q&amp;As below (they come first), the <a href="/faq" target="_blank">FAQ page</a>, and the FAQ of each service and suburb page.
    Add a question and answer here to teach it something new. <strong>Keywords</strong> are words or short phrases people might type (comma separated); a question that contains all the words of a keyword gets this answer.
    Questions it could not answer are listed under <a href="#unanswered">Unanswered questions</a> so you can add an answer for them.
</div>

<div class="page-actions">
    <span></span>
    <a href="chat-qa-form.php" class="btn btn-primary">+ Add Q&amp;A</a>
</div>

<table class="admin-table">
    <thead>
        <tr><th>Question</th><th>Keywords</th><th>Order</th><th>Button</th><th>Status</th><th></th></tr>
    </thead>
    <tbody>
        <?php if (!$qas): ?>
            <tr><td colspan="6">No Q&amp;As yet. The chat only uses the FAQ page and service pages until you add some.</td></tr>
        <?php endif; ?>
        <?php foreach ($qas as $r): ?>
            <tr>
                <td><strong><?php echo $h($r['question']); ?></strong></td>
                <td><span class="muted"><?php echo $h($r['keywords']); ?></span></td>
                <td><?php echo (int) $r['display_order']; ?></td>
                <td><?php echo (int) $r['show_in_menu'] ? '<span class="badge badge-info">In "Common questions"</span>' : '<span class="muted">-</span>'; ?></td>
                <td><?php echo (int) $r['is_active'] ? '<span class="badge badge-ok">On</span>' : '<span class="badge">Off</span>'; ?></td>
                <td>
                    <a href="chat-qa-form.php?id=<?php echo (int) $r['id']; ?>" class="btn btn-secondary btn-sm">Edit</a>
                    <form method="post" action="chat-qa-delete.php" style="display:inline;" onsubmit="return confirm('Delete this Q&amp;A?');">
                        <?php echo csrf_field(); ?>
                        <input type="hidden" name="id" value="<?php echo (int) $r['id']; ?>">
                        <button type="submit" class="btn btn-danger btn-sm">Delete</button>
                    </form>
                </td>
            </tr>
        <?php endforeach; ?>
    </tbody>
</table>

<h2 id="unanswered" style="margin:40px 0 10px; font-size:1.2rem;">Unanswered questions</h2>
<div class="help-box">
    Questions visitors typed that the chat could not answer, most asked first. Press <strong>Add answer</strong> to write one (it is marked done when you save it), or <strong>Dismiss</strong> if it needs no answer.
    Questions that look like an email address or phone number are never stored.
</div>
<table class="admin-table">
    <thead><tr><th>Question</th><th>Times asked</th><th>Last asked</th><th></th></tr></thead>
    <tbody>
        <?php if (!$open): ?>
            <tr><td colspan="4">Nothing waiting. Every question visitors typed so far had an answer.</td></tr>
        <?php endif; ?>
        <?php foreach ($open as $u): ?>
            <tr>
                <td><?php echo $h($u['question']); ?></td>
                <td><?php echo (int) $u['hits']; ?></td>
                <td><span class="muted"><?php echo $h($u['last_seen_at']); ?></span></td>
                <td>
                    <a href="chat-qa-form.php?question=<?php echo rawurlencode($u['question']); ?>&amp;from=<?php echo (int) $u['id']; ?>" class="btn btn-primary btn-sm">Add answer</a>
                    <form method="post" style="display:inline;">
                        <?php echo csrf_field(); ?>
                        <input type="hidden" name="id" value="<?php echo (int) $u['id']; ?>">
                        <button type="submit" name="action" value="dismiss" class="btn btn-secondary btn-sm">Dismiss</button>
                    </form>
                </td>
            </tr>
        <?php endforeach; ?>
    </tbody>
</table>
<?php if ($doneCount): ?>
    <form method="post" style="margin-top:12px;" onsubmit="return confirm('Remove all handled questions from the list?');">
        <?php echo csrf_field(); ?>
        <button type="submit" name="action" value="clear_done" class="btn btn-secondary btn-sm">Clear <?php echo $doneCount; ?> handled question<?php echo $doneCount === 1 ? '' : 's'; ?></button>
    </form>
<?php endif; ?>

<?php include __DIR__ . '/includes/layout-footer.php'; ?>
