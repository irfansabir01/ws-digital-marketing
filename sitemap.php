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
// Format follows Google's guidance: only <loc> and an accurate ISO-8601 <lastmod>
// (<priority> and <changefreq> are ignored by Google, so they are not output).
require_once __DIR__ . '/config.php';
require_once __DIR__ . '/includes/site-pages.php';
require_once __DIR__ . '/includes/seo.php';
require_once __DIR__ . '/includes/blog-slugs.php';

// Only ONE sitemap URL exists: /sitemap.xml. Reached any other way (/sitemap,
// /sitemap.php), send a 301 there so crawlers never see two copies.
$sitemapReqPath = parse_url($_SERVER['REQUEST_URI'] ?? '', PHP_URL_PATH);
if (PHP_SAPI !== 'cli' && is_string($sitemapReqPath) && $sitemapReqPath !== '/sitemap.xml') {
    header('Location: https://wsdigitalmarketing.com.au/sitemap.xml', true, 301);
    exit;
}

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

// <lastmod> of a static page = when its own source file's content last changed.
// File times on the server are only the FTP upload time, so the content hash is
// compared with a git-derived baseline (includes/sitemap-lastmod-seed.php); a
// changed file gets the date it was first seen changed, remembered in a small
// cache file.
function sitemap_page_source(string $path): string
{
    $root = __DIR__;
    if ($path === '/') {
        return $root . '/index.php';
    }
    if ($path === '/llms.txt') {
        return $root . '/llms.php';
    }
    if (preg_match('#^/seo/sydney/([a-z-]+)$#', $path, $m)) {
        return $root . '/includes/sydney-areas/' . $m[1] . '.php';
    }
    if (preg_match('#^/website-development/sydney/([a-z-]+)$#', $path, $m)) {
        return $root . '/includes/webdesign-areas/' . $m[1] . '.php';
    }
    if (preg_match('#^/([a-z-]+)/sydney$#', $path, $m)) {
        return $root . '/includes/sydney/' . $m[1] . '.php';
    }
    return $root . $path . '.php';
}

function sitemap_page_mtime(string $path): int
{
    static $seed = null, $cache = null, $dirty = false;
    $cacheFile = rtrim(sys_get_temp_dir(), '/\\') . '/ws-sitemap-lastmod-' . md5(__DIR__) . '.json';
    if ($seed === null) {
        $seed = is_file(__DIR__ . '/includes/sitemap-lastmod-seed.php') ? (include __DIR__ . '/includes/sitemap-lastmod-seed.php') : [];
        $cache = is_file($cacheFile) ? (json_decode((string) @file_get_contents($cacheFile), true) ?: []) : [];
        register_shutdown_function(function () use (&$cache, &$dirty, $cacheFile) {
            if ($dirty) {
                @file_put_contents($cacheFile, json_encode($cache), LOCK_EX);
            }
        });
    }
    $file = sitemap_page_source($path);
    if (!is_file($file)) {
        return time();
    }
    $hash = md5_file($file);
    if (isset($seed[$path]) && $seed[$path][0] === $hash) {
        return strtotime($seed[$path][1]) ?: time();
    }
    if (!isset($cache[$path]) || $cache[$path][0] !== $hash) {
        $cache[$path] = [$hash, time()];
        $dirty = true;
    }
    return (int) $cache[$path][1];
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

$urls = [];   // [path, lastmod unix]
foreach (site_static_pages() as $page) {
    $path = $page['path'];
    if (isset($excluded[$path])) {
        continue;
    }
    $urls[] = [$path, sitemap_page_mtime($path)];
    if ($path === '/') {
        // the AI-assistant guide sits right after the homepage
        $urls[] = ['/llms.txt', sitemap_page_mtime('/llms.txt')];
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
    $urls[] = [$publicPath, $mod];
}
foreach ($caseStudies as $cs) {
    $csPath = '/case-studies/' . $cs['slug'];
    if (isset($excluded[$csPath])) {
        continue;
    }
    $urls[] = [$csPath, sitemap_stamp($cs['updated_at'] ?? null) ?: $now];
}

echo '<?xml version="1.0" encoding="UTF-8"?>' . "\n";
?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
<?php foreach ($urls as [$path, $mod]): ?>
  <url>
    <loc><?php echo htmlspecialchars($base . $path, ENT_QUOTES, 'UTF-8'); ?></loc>
    <lastmod><?php echo sitemap_iso($mod); ?></lastmod>
  </url>
<?php endforeach; ?>
</urlset>
