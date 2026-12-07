<?php
require_once __DIR__ . '/includes/auth.php';
require_role(['admin']);
require_once __DIR__ . '/../includes/video-testimonials.php';
$page_title = 'Video Testimonials';
$pdo = get_db();
video_testimonials_ensure_table($pdo);
$videos = $pdo->query('SELECT id, client_name, client_role, video_path, video_url, poster_path, display_order, is_active FROM video_testimonials ORDER BY display_order ASC, id ASC')->fetchAll();

include __DIR__ . '/includes/layout-header.php';
?>
<?php if (!empty($_GET['deleted'])): ?>
    <div class="alert alert-success">Video deleted.</div>
<?php endif; ?>
<?php if (!empty($_GET['saved'])): ?>
    <div class="alert alert-success">Video saved. It is on the homepage now (if it is set to Show).</div>
<?php endif; ?>

<div class="help-box">
    Client video testimonials shown on the homepage, under the Google reviews. Upload an MP4 or paste a YouTube / Vimeo link. Until a visitor presses play, the card shows your poster image, or the W&amp;S logo if you don't add one. If there are no videos, the section is hidden.
</div>

<div class="page-actions">
    <span></span>
    <a href="video-form.php" class="btn btn-primary">+ Add Video</a>
</div>

<table class="admin-table">
    <thead>
        <tr>
            <th></th>
            <th>Client</th>
            <th>Video</th>
            <th>Order</th>
            <th>Shown</th>
            <th></th>
        </tr>
    </thead>
    <tbody>
        <?php if (!$videos): ?>
            <tr><td colspan="6">No videos yet.</td></tr>
        <?php endif; ?>
        <?php foreach ($videos as $v): ?>
            <tr>
                <td><?php if ($v['poster_path']): ?><img src="<?php echo htmlspecialchars($v['poster_path'], ENT_QUOTES, 'UTF-8'); ?>" alt=""><?php endif; ?></td>
                <td><strong><?php echo htmlspecialchars($v['client_name'], ENT_QUOTES, 'UTF-8'); ?></strong><br><span class="muted"><?php echo htmlspecialchars($v['client_role'], ENT_QUOTES, 'UTF-8'); ?></span></td>
                <td><?php
                    if ($v['video_path'] !== '') { echo '<span class="badge badge-info">Uploaded file</span>'; }
                    elseif (video_embed_url($v['video_url'])) { echo '<span class="badge badge-info">YouTube / Vimeo</span>'; }
                    else { echo '<span class="badge badge-bad">No video</span>'; }
                ?></td>
                <td><?php echo (int) $v['display_order']; ?></td>
                <td><?php echo (int) $v['is_active'] ? '<span class="badge badge-ok">Shown</span>' : '<span class="badge">Hidden</span>'; ?></td>
                <td>
                    <a href="video-form.php?id=<?php echo (int) $v['id']; ?>" class="btn btn-secondary btn-sm">Edit</a>
                    <form method="post" action="video-delete.php" style="display:inline;" onsubmit="return confirm('Delete this video? This cannot be undone.');">
                        <?php echo csrf_field(); ?>
                        <input type="hidden" name="id" value="<?php echo (int) $v['id']; ?>">
                        <button type="submit" class="btn btn-danger btn-sm">Delete</button>
                    </form>
                </td>
            </tr>
        <?php endforeach; ?>
    </tbody>
</table>

<?php include __DIR__ . '/includes/layout-footer.php'; ?>
