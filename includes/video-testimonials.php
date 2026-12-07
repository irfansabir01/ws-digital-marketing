<?php
// Video testimonials shown on the homepage (managed in Admin -> Video
// Testimonials). Each one is either an uploaded MP4/WebM file or a YouTube /
// Vimeo link, with an optional poster image; without a poster the W&S logo is
// shown until the visitor presses play. The table is created automatically
// the first time the admin page is opened; until then the section is simply
// not shown.

function video_testimonials_ensure_table(PDO $pdo): void
{
    $pdo->exec('CREATE TABLE IF NOT EXISTS video_testimonials (
        id INT AUTO_INCREMENT PRIMARY KEY,
        client_name VARCHAR(150) NOT NULL,
        client_role VARCHAR(200) NOT NULL DEFAULT \'\',
        video_path VARCHAR(255) NOT NULL DEFAULT \'\',
        video_url VARCHAR(500) NOT NULL DEFAULT \'\',
        poster_path VARCHAR(255) NOT NULL DEFAULT \'\',
        display_order INT NOT NULL DEFAULT 0,
        is_active TINYINT(1) NOT NULL DEFAULT 1,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4');
}

// Active videos in display order; [] when the table does not exist yet.
function fetch_video_testimonials(): array
{
    try {
        $rows = get_db()->query('SELECT id, client_name, client_role, video_path, video_url, poster_path FROM video_testimonials WHERE is_active = 1 ORDER BY display_order ASC, id ASC')->fetchAll();
    } catch (Throwable $e) {
        return [];
    }
    $out = [];
    foreach ($rows as $row) {
        $source = video_testimonial_source($row);
        if ($source) {
            $out[] = $row + ['source' => $source];
        }
    }
    return $out;
}

// What actually plays for a row: ['kind' => 'file', 'src' => ...] for an
// uploaded video (preferred when both are set) or ['kind' => 'embed',
// 'src' => embed url] for a YouTube / Vimeo link. null when neither is usable.
function video_testimonial_source(array $row): ?array
{
    $path = trim((string) ($row['video_path'] ?? ''));
    if ($path !== '') {
        return ['kind' => 'file', 'src' => $path];
    }
    $embed = video_embed_url((string) ($row['video_url'] ?? ''));
    return $embed ? ['kind' => 'embed', 'src' => $embed] : null;
}

// Turns a pasted YouTube / Vimeo link (watch, youtu.be, shorts, embed, vimeo
// page or player links) into its privacy-friendly embed URL, or null.
function video_embed_url(string $url): ?string
{
    $url = trim($url);
    if ($url === '' || !preg_match('#^https?://#i', $url)) {
        return null;
    }
    $parts = parse_url($url);
    $host = strtolower(preg_replace('/^www\./', '', $parts['host'] ?? ''));
    $path = $parts['path'] ?? '';
    parse_str($parts['query'] ?? '', $query);

    $id = null;
    if (in_array($host, ['youtube.com', 'm.youtube.com', 'music.youtube.com', 'youtube-nocookie.com'], true)) {
        if (($query['v'] ?? '') !== '') {
            $id = $query['v'];
        } elseif (preg_match('#^/(?:embed|shorts|live|v)/([A-Za-z0-9_-]{6,})#', $path, $m)) {
            $id = $m[1];
        }
    } elseif ($host === 'youtu.be' && preg_match('#^/([A-Za-z0-9_-]{6,})#', $path, $m)) {
        $id = $m[1];
    }
    if ($id !== null && preg_match('/^[A-Za-z0-9_-]{6,20}$/', $id)) {
        return 'https://www.youtube-nocookie.com/embed/' . $id . '?rel=0&modestbranding=1';
    }

    if ($host === 'vimeo.com' || $host === 'player.vimeo.com') {
        if (preg_match('#^/(?:video/)?(\d{5,})(?:/([A-Za-z0-9]+))?#', $path, $m)) {
            $hash = $m[2] ?? ($query['h'] ?? '');
            return 'https://player.vimeo.com/video/' . $m[1] . ($hash !== '' && preg_match('/^[A-Za-z0-9]+$/', $hash) ? '?h=' . $hash : '');
        }
    }
    return null;
}
