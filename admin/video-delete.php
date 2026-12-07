<?php
require_once __DIR__ . '/includes/auth.php';
require_role(['admin']);

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header('Location: video-list.php');
    exit;
}
csrf_check();

$id = (int) ($_POST['id'] ?? 0);
$pdo = get_db();

$stmt = $pdo->prepare('SELECT video_path, poster_path FROM video_testimonials WHERE id = ?');
$stmt->execute([$id]);
$video = $stmt->fetch();

if ($video) {
    $pdo->prepare('DELETE FROM video_testimonials WHERE id = ?')->execute([$id]);
    // Only remove files this admin uploaded into /images/videos/, never an
    // external URL or anything outside that folder.
    foreach (['video_path', 'poster_path'] as $col) {
        if ($video[$col] && str_starts_with($video[$col], '/images/videos/') && !str_contains($video[$col], '..')) {
            $fullPath = __DIR__ . '/..' . $video[$col];
            if (is_file($fullPath)) {
                @unlink($fullPath);
            }
        }
    }
}

header('Location: video-list.php?deleted=1');
exit;
