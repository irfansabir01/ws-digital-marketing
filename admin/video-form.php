<?php
require_once __DIR__ . '/includes/auth.php';
require_role(['admin']);
require_once __DIR__ . '/../includes/video-testimonials.php';
$pdo = get_db();
video_testimonials_ensure_table($pdo);

$id = isset($_GET['id']) ? (int) $_GET['id'] : (isset($_POST['id']) ? (int) $_POST['id'] : 0);
$video = ['client_name' => '', 'client_role' => '', 'video_path' => '', 'video_url' => '', 'poster_path' => '', 'display_order' => 0, 'is_active' => 1];
$error = '';

if ($id) {
    $stmt = $pdo->prepare('SELECT * FROM video_testimonials WHERE id = ?');
    $stmt->execute([$id]);
    $existing = $stmt->fetch();
    if (!$existing) {
        header('Location: video-list.php');
        exit;
    }
    $video = $existing;
}

$page_title = $id ? 'Edit Video' : 'Add Video';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    // A video bigger than the server's post limit arrives with an empty form,
    // which would otherwise look like an expired session.
    if (!$_POST && !empty($_SERVER['CONTENT_LENGTH'])) {
        $error = 'The file is larger than this server allows (' . upload_limit_text() . '), so nothing was saved. Compress the video, or paste a YouTube / Vimeo link instead.';
    } else {
        csrf_check();
        $video['client_name'] = trim($_POST['client_name'] ?? '');
        $video['client_role'] = trim($_POST['client_role'] ?? '');
        $video['video_url'] = trim($_POST['video_url'] ?? '');
        $video['display_order'] = (int) ($_POST['display_order'] ?? 0);
        $video['is_active'] = isset($_POST['is_active']) ? 1 : 0;
        $oldVideo = $video['video_path'];
        $oldPoster = $video['poster_path'];

        if ($video['client_name'] === '') {
            $error = 'Client name is required.';
        } elseif ($video['video_url'] !== '' && !video_embed_url($video['video_url'])) {
            $error = 'That link is not a YouTube or Vimeo video link. Paste the normal address of the video (for example https://www.youtube.com/watch?v=...).';
        } else {
            try {
                if (!empty($_POST['remove_video'])) {
                    $video['video_path'] = '';
                }
                if (!empty($_POST['remove_poster'])) {
                    $video['poster_path'] = '';
                }
                $newVideo = handle_video_upload('video_file', 'images/videos', $video['client_name']);
                if ($newVideo) {
                    $video['video_path'] = $newVideo;
                }
                $newPoster = handle_image_upload('poster_file', 'images/videos', $video['client_name'] . '-poster');
                if ($newPoster) {
                    $video['poster_path'] = $newPoster;
                }
                if ($video['video_path'] === '' && $video['video_url'] === '') {
                    throw new RuntimeException('Upload a video file or paste a YouTube / Vimeo link.');
                }

                if ($id) {
                    $pdo->prepare('UPDATE video_testimonials SET client_name=?, client_role=?, video_path=?, video_url=?, poster_path=?, display_order=?, is_active=? WHERE id=?')
                        ->execute([$video['client_name'], $video['client_role'], $video['video_path'], $video['video_url'], $video['poster_path'], $video['display_order'], $video['is_active'], $id]);
                } else {
                    $pdo->prepare('INSERT INTO video_testimonials (client_name, client_role, video_path, video_url, poster_path, display_order, is_active) VALUES (?,?,?,?,?,?,?)')
                        ->execute([$video['client_name'], $video['client_role'], $video['video_path'], $video['video_url'], $video['poster_path'], $video['display_order'], $video['is_active']]);
                }
                // Tidy up replaced / removed uploads (only ever inside /images/videos/).
                foreach ([[$oldVideo, $video['video_path']], [$oldPoster, $video['poster_path']]] as [$before, $after]) {
                    if ($before && $before !== $after && str_starts_with($before, '/images/videos/') && !str_contains($before, '..') && is_file(__DIR__ . '/..' . $before)) {
                        @unlink(__DIR__ . '/..' . $before);
                    }
                }
                header('Location: video-list.php?saved=1');
                exit;
            } catch (RuntimeException $e) {
                $error = $e->getMessage();
            }
        }
    }
}

include __DIR__ . '/includes/layout-header.php';
$h = fn($v) => htmlspecialchars((string) $v, ENT_QUOTES, 'UTF-8');
?>
<?php if ($error): ?>
    <div class="alert alert-error"><?php echo $h($error); ?></div>
<?php endif; ?>

<div class="admin-card">
    <form method="post" enctype="multipart/form-data" class="admin-form">
        <?php echo csrf_field(); ?>
        <input type="hidden" name="id" value="<?php echo (int) $id; ?>">

        <label for="client_name">Client Name</label>
        <input type="text" id="client_name" name="client_name" required value="<?php echo $h($video['client_name']); ?>">

        <label for="client_role">Role / Company (e.g. "Owner, Apex Plumbing")</label>
        <input type="text" id="client_role" name="client_role" value="<?php echo $h($video['client_role']); ?>">

        <div class="section-title" style="margin-top:22px;">The video &mdash; upload a file OR paste a link</div>

        <label for="video_file">Upload video (MP4 or WebM)</label>
        <input type="file" id="video_file" name="video_file" accept="video/mp4,video/webm">
        <div class="hint">This server accepts files up to <strong><?php echo $h(upload_limit_text()); ?></strong>. Keep testimonials short (30-90 seconds) and compress them first (1080p or less, H.264 MP4) so they play quickly on phones. For anything larger, use a link below.</div>
        <?php if ($video['video_path']): ?>
            <div class="current-image">
                <div class="hint">Current file: <?php echo $h(basename($video['video_path'])); ?></div>
                <video src="<?php echo $h($video['video_path']); ?>" controls preload="none" style="max-width:320px; border-radius:8px;"></video>
                <label class="check"><input type="checkbox" name="remove_video" value="1"> Remove this uploaded video (use the link instead)</label>
            </div>
        <?php endif; ?>

        <label for="video_url">...or paste a YouTube / Vimeo link</label>
        <input type="url" id="video_url" name="video_url" placeholder="https://www.youtube.com/watch?v=..." value="<?php echo $h($video['video_url']); ?>">
        <div class="hint">Best for longer videos. On YouTube, set the video to Public or Unlisted. If you fill in both, the uploaded file is used.</div>

        <label for="poster_file">Poster image (optional)</label>
        <input type="file" id="poster_file" name="poster_file" accept="image/jpeg,image/png,image/webp">
        <div class="hint">Shown before the video plays (16:9 works best, JPG/PNG/WEBP up to 5MB). Leave it empty to show the W&amp;S logo instead.</div>
        <?php if ($video['poster_path']): ?>
            <div class="current-image">
                <div class="hint">Current poster:</div>
                <img src="<?php echo $h($video['poster_path']); ?>" alt="" onerror="this.style.display='none'">
                <label class="check"><input type="checkbox" name="remove_poster" value="1"> Remove the poster (show the logo)</label>
            </div>
        <?php endif; ?>

        <label for="display_order">Display Order (lower numbers appear first)</label>
        <input type="number" id="display_order" name="display_order" value="<?php echo (int) $video['display_order']; ?>">

        <label class="check"><input type="checkbox" name="is_active" value="1" <?php echo (int) $video['is_active'] ? 'checked' : ''; ?>> Show on the homepage</label>

        <button type="submit" class="btn btn-primary" style="margin-top:20px;">Save Video</button>
        <a href="video-list.php" class="btn btn-secondary" style="margin-top:20px;">Cancel</a>
    </form>
</div>

<?php include __DIR__ . '/includes/layout-footer.php'; ?>
