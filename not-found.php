<?php
// Handles every URL the web server couldn't match to a file or route (wired
// up in .htaccess with "ErrorDocument 404 /not-found.php" and "ErrorDocument 410
// /not-found.php"). In order:
//   1. old WordPress / shop URLs answer 410 Gone (see seo_is_gone_path()), even if an
//      admin redirect exists for them;
//   2. an active redirect from admin -> SEO -> Redirects, if one matches;
//   3. the few retired URLs that still 301 to a live page (see
//      seo_fixed_redirect_target() in includes/seo.php);
//   4. everything else is a real 404 with the "Page Not Found" page. Nothing is
//      redirected to the homepage or to a "similar" page, and the miss is logged
//      for admin -> SEO -> 404 Errors.
//      Missing images/CSS/JS and scanner probes get a plain-text 404.
require_once __DIR__ . '/includes/seo.php';

seo_trailing_slash_redirect();
$requested = (string) ($_SERVER['REQUEST_URI'] ?? '/');
$path = seo_normalize_path($requested);
$requestedDirectly = !in_array($_SERVER['REDIRECT_STATUS'] ?? '', ['404', '410'], true);

if (!$requestedDirectly) {
    // The previous WordPress / shop site's URLs are gone for good: 410 Gone, so
    // search engines drop them quickly. Checked BEFORE the admin redirects on
    // purpose: a redirect saved in admin -> SEO -> Redirects (for example an old
    // /wp-login -> homepage) must not turn a Gone URL back into a redirect.
    // Never logged (see seo_is_legacy_wp_path()).
    if (($_SERVER['REDIRECT_STATUS'] ?? '') === '410' || seo_is_gone_path($path)) {
        http_response_code(410);
        header('Content-Type: text/plain; charset=UTF-8');
        echo 'Gone';
        exit;
    }

    seo_try_redirect($path);

    $fixed = seo_fixed_redirect_target($path);
    if ($fixed !== null) {
        header('Cache-Control: no-cache, must-revalidate');
        header('Location: ' . SEO_SITE_BASE . $fixed, true, 301);
        exit;
    }

    // Scanner probes (/api/..., /.well-known/..., *.php ...) and missing images /
    // CSS / JS / files get a plain 404.
    $isAsset = (bool) preg_match('/\.(?:jpe?g|png|gif|webp|avif|svg|ico|css|js|map|woff2?|ttf|eot|mp4|webm|pdf|xml|txt)$/i', $path);
    if (seo_is_scanner_path($path)) {
        http_response_code(404);
        header('Content-Type: text/plain; charset=UTF-8');
        echo 'Not found';
        exit;
    }
    if ($isAsset) {
        seo_log_404($path);
        http_response_code(404);
        header('Content-Type: text/plain; charset=UTF-8');
        echo 'Not found';
        exit;
    }
    seo_log_404($path);
}

http_response_code(404);
$seo_skip_redirect = true;
$page_title = 'Page Not Found';
$page_description = 'The page you were looking for could not be found.';
$extra_head = '    <meta name="robots" content="noindex, follow">' . "\n";
include __DIR__ . '/header.php';
?>
    <section class="hero">
        <div class="container hero-content">
            <h1>Page Not Found</h1>
            <p class="hero-subtitle">The page you were looking for may have been moved or no longer exists.</p>
            <div class="hero-buttons">
                <a href="/" class="btn-primary">Back To Homepage</a>
                <a href="/services" class="btn-secondary">View Our Services</a>
            </div>
        </div>
    </section>
<?php include __DIR__ . '/footer.php'; ?>
