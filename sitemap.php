<?php
// Served at /sitemap.xml (see the .htaccess rewrite) and the ONLY sitemap this
// site offers: every other sitemap URL an old platform or crawler might ask
// for (/wp-sitemap.xml, /sitemap_index.xml, /fr/sitemap.xml ...) is 301ed here.
//
// It is generated live, so anything published later shows up on the next
// request with nothing to edit or re-upload:
//   * static pages        -- the catalogue in includes/site-pages.php (a new page,
//                            service page or suburb page only has to be added there)
//   * blog posts          -- straight from the database (published ones), using the
//                            short public /blog/<slug> URL
//   * case studies        -- straight from the database
// Format: xmlns + xhtml namespace, <loc>, an ISO-8601 <lastmod> and a
// four-decimal <priority> (no <changefreq>, which Google ignores).
require_once __DIR__ . '/config.php';
require_once __DIR__ . '/includes/site-pages.php';
require_once __DIR__ . '/includes/seo.php';
require_once __DIR__ . '/includes/blog-slugs.php';

header('Content-Type: application/xml; charset=UTF-8');
// Always built fresh: stop the web server's page cache (LiteSpeed on Hostinger),
// a CDN or a browser from serving an old copy.
header('Cache-Control: no-cache, must-revalidate, max-age=0');
header('X-LiteSpeed-Cache-Control: no-cache');

$base = 'https://wsdigitalmarketing.com.au';
$now = time();

// Separate try blocks: a problem reading one table must not drop the other's URLs.
$caseStudies = [];
$blogPosts = [];
try {
    $caseStudies = get_db()->query('SELECT slug, updated_at FROM case_studies ORDER BY display_order ASC')->fetchAll();
} catch (PDOException $e) {
    $caseStudies = [];
}
try {
    $blogPosts = get_db()->query('SELECT slug, updated_at FROM blog_posts WHERE is_published = 1 ORDER BY created_at DESC')->fetchAll();
} catch (PDOException $e) {
    $blogPosts = [];
}

// A page the admin has set to noindex, or taken out of the sitemap, is not listed.
$excluded = [];
try {
    foreach (get_db()->query('SELECT path, in_sitemap, noindex FROM page_seo') as $row) {
        if ((int) $row['in_sitemap'] !== 1 || (int) $row['noindex'] === 1) {
            $excluded[$row['path']] = true;
        }
    }
} catch (PDOException $e) {
    $excluded = [];
}

// <lastmod> of a static page = when its own source file last changed.
function sitemap_page_mtime(string $path): int
{
    $root = __DIR__;
    if ($path === '/') {
        $file = $root . '/index.php';
    } elseif ($path === '/llms.txt') {
        $file = $root . '/llms.php';
    } elseif (preg_match('#^/seo/sydney/([a-z-]+)$#', $path, $m)) {
        $file = $root . '/includes/sydney-areas/' . $m[1] . '.php';
    } elseif (preg_match('#^/website-development/sydney/([a-z-]+)$#', $path, $m)) {
        $file = $root . '/includes/webdesign-areas/' . $m[1] . '.php';
    } elseif (preg_match('#^/([a-z-]+)/sydney$#', $path, $m)) {
        $file = $root . '/includes/sydney/' . $m[1] . '.php';
    } else {
        $file = $root . $path . '.php';
    }
    $t = is_file($file) ? @filemtime($file) : false;
    return $t ?: time();
}

function sitemap_iso(?int $time): string
{
    return gmdate('Y-m-d\TH:i:sP', $time ?: time());
}

function sitemap_stamp($timestamp): ?int
{
    $t = $timestamp ? strtotime((string) $timestamp) : false;
    return $t ?: null;
}

$urls = [];   // [path, lastmod unix, priority]
foreach (site_static_pages() as $page) {
    $path = $page['path'];
    if (isset($excluded[$path])) {
        continue;
    }
    $urls[] = [$path, sitemap_page_mtime($path), $path === '/' ? '1.0000' : '0.8000'];
    if ($path === '/') {
        // the AI-assistant guide sits right after the homepage
        $urls[] = ['/llms.txt', sitemap_page_mtime('/llms.txt'), '0.8000'];
    }
}
foreach ($blogPosts as $post) {
    if (isset(BLOG_SLUG_ALIASES[$post['slug']])) {
        continue;   // an old alias that redirects: never list a redirecting URL
    }
    $publicPath = '/blog/' . blog_public_slug($post['slug']);
    if (isset($excluded[$publicPath]) || isset($excluded['/blog/' . $post['slug']])) {
        continue;
    }
    $mod = sitemap_stamp($post['updated_at'] ?? null) ?: $now;
    // posts touched in the last two weeks are the freshest content: higher priority
    $urls[] = [$publicPath, $mod, ($now - $mod) <= 14 * 86400 ? '0.8000' : '0.6400'];
}
foreach ($caseStudies as $cs) {
    $csPath = '/case-studies/' . $cs['slug'];
    if (isset($excluded[$csPath])) {
        continue;
    }
    $urls[] = [$csPath, sitemap_stamp($cs['updated_at'] ?? null) ?: $now, '0.6400'];
}

echo '<?xml version="1.0" encoding="UTF-8"?>' . "\n";
?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" xmlns:xhtml="http://www.w3.org/1999/xhtml">
<?php foreach ($urls as [$path, $mod, $priority]): ?>
  <url>
    <loc><?php echo htmlspecialchars($base . $path, ENT_QUOTES, 'UTF-8'); ?></loc>
    <lastmod><?php echo sitemap_iso($mod); ?></lastmod>
    <priority><?php echo $priority; ?></priority>
  </url>
<?php endforeach; ?>
</urlset>
