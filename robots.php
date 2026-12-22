<?php
// Served at /robots.txt (see the .htaccess rewrite). The rules live in code
// (seo_default_robots() in includes/seo.php) so every deploy serves the same
// reviewed Google + AI/GEO file. The text saved in admin -> SEO -> Robots.txt is
// no longer used.
require_once __DIR__ . '/includes/seo.php';

// Only ONE URL exists for this file: /robots.txt. Reached any other way (/robots, /robots.php) it 301s there.
$reqPath = parse_url($_SERVER['REQUEST_URI'] ?? '', PHP_URL_PATH);
if (PHP_SAPI !== 'cli' && is_string($reqPath) && $reqPath !== '/robots.txt') {
    header('Location: https://wsdigitalmarketing.com.au/robots.txt', true, 301);
    exit;
}

header('Content-Type: text/plain; charset=UTF-8');
echo seo_default_robots();
