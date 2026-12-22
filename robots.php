<?php
// Served at /robots.txt (see the .htaccess rewrite). The rules live in code
// (seo_default_robots() in includes/seo.php) so every deploy serves the same
// reviewed Google + AI/GEO file. The text saved in admin -> SEO -> Robots.txt is
// no longer used.
require_once __DIR__ . '/includes/seo.php';

header('Content-Type: text/plain; charset=UTF-8');
echo seo_default_robots();
