<?php
// SEO helpers shared by the public site (header.php, footer.php, sitemap.php,
// robots.php, not-found.php) and the admin SEO screens.
//
// Everything here is fail-safe: if config.php or any of the SEO tables don't
// exist yet (the migration hasn't been run), or the database is unreachable,
// every function quietly returns "nothing configured" and the site renders
// exactly as it did before this feature existed.

const SEO_SITE_BASE = 'https://wsdigitalmarketing.com.au';
const SEO_DEFAULT_TITLE_SUFFIX = ' | W&S Digital Marketing';

function seo_db(): ?PDO
{
    static $pdo = false;
    if ($pdo !== false) {
        return $pdo;
    }
    try {
        if (!function_exists('get_db')) {
            $config = __DIR__ . '/../config.php';
            if (!is_file($config)) {
                return $pdo = null;
            }
            require_once $config;
        }
        return $pdo = get_db();
    } catch (Throwable $e) {
        return $pdo = null;
    }
}

// ----------------------------------------------------------------- URL paths

// A request URI -> the canonical comparison form: decoded path, no query,
// single slashes, no trailing slash (except "/").
function seo_normalize_path(string $uri): string
{
    $path = parse_url($uri, PHP_URL_PATH);
    $path = rawurldecode(is_string($path) && $path !== '' ? $path : '/');
    $path = preg_replace('#/+#', '/', $path);
    if ($path === '' || $path[0] !== '/') {
        $path = '/' . $path;
    }
    return $path === '/' ? '/' : rtrim($path, '/');
}

// Validates a path typed (or pasted as a full URL) into an admin form.
// Returns the normalised path, or null when it isn't a usable site path.
function seo_clean_path(string $input): ?string
{
    $p = trim($input);
    if ($p === '') {
        return null;
    }
    if (preg_match('#^https?://([^/]+)(/.*)?$#i', $p, $m)) {
        $host = strtolower($m[1]);
        if ($host !== 'wsdigitalmarketing.com.au' && $host !== 'www.wsdigitalmarketing.com.au') {
            return null;
        }
        $p = $m[2] ?? '/';
    }
    if ($p[0] !== '/') {
        $p = '/' . $p;
    }
    $path = seo_normalize_path($p);
    if (strlen($path) > 191 || preg_match('/[\x00-\x1f\s<>"\']/', $path)) {
        return null;
    }
    return $path;
}

// Validates a redirect destination: a site path ("/seo") or an absolute
// http(s) URL. Returns it unchanged when valid, otherwise null.
function seo_clean_target(string $input): ?string
{
    $t = trim($input);
    if ($t === '' || strlen($t) > 500 || preg_match('/[\x00-\x1f\s<>"\']/', $t)) {
        return null;
    }
    if ($t[0] === '/' && substr($t, 0, 2) !== '//') {
        return $t;
    }
    if (preg_match('#^https?://#i', $t) && filter_var($t, FILTER_VALIDATE_URL)) {
        return $t;
    }
    return null;
}

function seo_abs_url(string $url): string
{
    $url = trim($url);
    if ($url === '') {
        return '';
    }
    if ($url[0] === '/' && substr($url, 0, 2) !== '//') {
        return SEO_SITE_BASE . $url;
    }
    return $url;
}

// ------------------------------------------------------------------ settings

function seo_settings(): array
{
    static $settings = null;
    if ($settings !== null) {
        return $settings;
    }
    $settings = [];
    $pdo = seo_db();
    if ($pdo) {
        try {
            foreach ($pdo->query('SELECT setting_key, setting_value FROM site_settings') as $row) {
                $settings[$row['setting_key']] = (string) $row['setting_value'];
            }
        } catch (Throwable $e) {
            $settings = [];
        }
    }
    return $settings;
}

function seo_setting(string $key, ?string $default = null): ?string
{
    $all = seo_settings();
    return array_key_exists($key, $all) ? $all[$key] : $default;
}

// Cache-busting token for /css and /js files: a hash of the file's CONTENT, so
// the ?v= value only changes when the file really changes (not on every
// deploy, which is what the old modified-time value did and what kept making
// crawlers fetch "new" /js/...?v=... URLs).
function asset_version(string $relPath): string
{
    static $cache = [];
    if (isset($cache[$relPath])) {
        return $cache[$relPath];
    }
    $file = dirname(__DIR__) . '/' . ltrim($relPath, '/');
    $hash = is_file($file) ? @md5_file($file) : false;
    return $cache[$relPath] = $hash ? substr($hash, 0, 10) : '1';
}

function seo_default_robots(): string
{
    // The approved robots.txt (Google + AI/GEO crawlers). Served by robots.php.
    // Old feed / ?replytocom= URLs are deliberately NOT disallowed: they answer 410,
    // and a crawler can only see that (and drop them) if it may fetch them.
    return <<<'TXT'
# robots.txt for https://wsdigitalmarketing.com.au
# One sitemap, and an AI-readable site guide at /llms.txt.

# ---------------------------------------------------------------
# Search engines and everyone else
# ---------------------------------------------------------------
User-agent: *
Allow: /
Disallow: /admin/
Disallow: /cache-reset.php

# ---------------------------------------------------------------
# AI search and answer engines (GEO): explicitly welcome, so the
# business can be cited in ChatGPT, Perplexity, Claude, Gemini,
# Copilot and Apple Intelligence answers. A bot-specific group
# replaces the group above, so the private paths are repeated.
# ---------------------------------------------------------------
User-agent: OAI-SearchBot
User-agent: ChatGPT-User
User-agent: GPTBot
User-agent: PerplexityBot
User-agent: Perplexity-User
User-agent: ClaudeBot
User-agent: Claude-SearchBot
User-agent: Claude-User
User-agent: Google-Extended
User-agent: Applebot
User-agent: Applebot-Extended
User-agent: Bingbot
User-agent: Amazonbot
User-agent: DuckAssistBot
Allow: /
Disallow: /admin/
Disallow: /cache-reset.php

# Aggressive scraper that ignores crawl etiquette
User-agent: Bytespider
Disallow: /

TXT
        . "\nSitemap: " . SEO_SITE_BASE . "/sitemap.xml\n";
}

// ----------------------------------------------------------- JSON-LD / HTML

// Validates a JSON-LD document. Returns it pretty-printed, or null if it
// isn't valid JSON (an object or an array of objects).
function seo_validate_json(string $json): ?string
{
    $json = trim($json);
    if ($json === '') {
        return '';
    }
    $decoded = json_decode($json, true);
    if (json_last_error() !== JSON_ERROR_NONE || !is_array($decoded)) {
        return null;
    }
    return json_encode($decoded, JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);
}

// A <script type="application/ld+json"> tag for stored JSON-LD, re-encoded on
// the way out so it can never close the script element early.
function seo_json_ld_tag(?string $json, bool $fromCode = false): string
{
    if ($json === null || trim($json) === '') {
        return '';
    }
    $decoded = json_decode($json, true);
    if (json_last_error() !== JSON_ERROR_NONE || !is_array($decoded)) {
        return '';
    }
    $safe = json_encode($decoded, JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE);
    $safe = str_replace('</', '<\\/', (string) $safe);
    $origin = $fromCode ? ' data-origin="code"' : '';
    return '    <script type="application/ld+json"' . $origin . '>' . $safe . "</script>\n";
}

// Defence in depth for the per-page "extra content" HTML: scripts and inline
// event handlers have no place in a copy block, so they're stripped.
function seo_clean_extra_html(string $html): string
{
    $html = preg_replace('#<script\b[^>]*>.*?</script>#is', '', $html) ?? '';
    $html = preg_replace('#</?script\b[^>]*>#i', '', $html) ?? '';
    $html = preg_replace('/\son[a-z]+\s*=\s*("[^"]*"|\'[^\']*\'|[^\s>]+)/i', '', $html) ?? '';
    $html = preg_replace('/(href|src)\s*=\s*(["\'])\s*javascript:[^"\']*\2/i', '$1=$2#$2', $html) ?? '';
    return trim($html);
}

// ----------------------------------------------------------------- redirects

function seo_redirect_destination(string $to): string
{
    require_once __DIR__ . '/blog-slugs.php';
    return blog_slug_rewrite_url(seo_abs_url($to));
}

// If an active redirect matches $path, sends it (or a 410) and exits.
// Returns normally when nothing matches. Only GET/HEAD requests redirect.
function seo_try_redirect(string $path): void
{
    $method = $_SERVER['REQUEST_METHOD'] ?? 'GET';
    if ($method !== 'GET' && $method !== 'HEAD') {
        return;
    }
    $pdo = seo_db();
    if (!$pdo) {
        return;
    }
    try {
        $stmt = $pdo->prepare('SELECT id, to_url, status_code FROM redirects WHERE from_path = ? AND is_active = 1 LIMIT 1');
        $stmt->execute([$path]);
        $row = $stmt->fetch();
    } catch (Throwable $e) {
        return;
    }
    if (!$row) {
        return;
    }
    try {
        $pdo->prepare('UPDATE redirects SET hits = hits + 1, last_hit_at = NOW() WHERE id = ?')->execute([$row['id']]);
    } catch (Throwable $e) {
        // hit counting is best-effort
    }

    $code = (int) $row['status_code'];
    if ($code === 410) {
        http_response_code(410);
        header('Content-Type: text/html; charset=UTF-8');
        echo '<!DOCTYPE html><html lang="en-AU"><head><meta charset="UTF-8"><meta name="robots" content="noindex"><title>Gone</title></head>'
            . '<body style="font-family:sans-serif;text-align:center;padding:80px 20px"><h1>This page has been removed</h1>'
            . '<p><a href="/">Back to the W&amp;S Digital Marketing homepage</a></p></body></html>';
        exit;
    }
    $dest = seo_redirect_destination((string) $row['to_url']);
    if ($dest === '') {
        return;
    }
    // A redirect pointing at its own URL would loop forever.
    if (strpos($dest, SEO_SITE_BASE) === 0 && seo_normalize_path($dest) === $path) {
        return;
    }
    if (!in_array($code, [301, 302, 307, 308], true)) {
        $code = 301;
    }
    header('Location: ' . $dest, true, $code);
    exit;
}

// Paths only scanners ask for (this site never had them).
function seo_is_scanner_path(string $path): bool
{
    if (preg_match('#^/(?:\.well-known|apple-app-site-association|assetlinks\.json|api|apis|h5|wap|mobile|app|im|kdata|user|home/index|s1|msg_gateway|checkcode|fepublicinfo|ccb|chatgoofish|cgi-bin|xmlrpc|phpmyadmin|vendor/phpunit|\.env|\.git)(?:[/.?]|$)#i', $path)) {
        return true;
    }
    return (bool) preg_match('#\.(?:php\d?|aspx?|jsp|cgi|env|sql|bak|zip|tar|gz|ini|yml|yaml)$#i', $path);
}

// Paths of the previous WordPress site (wp-content uploads, wp-json, feeds,
// category/tag/author/date archives, ?p= style posts...). Search engines and old
// backlinks keep asking for them for months; they are expected, not broken links.
function seo_is_legacy_wp_path(string $path): bool
{
    return (bool) preg_match('#^/(?:wp-[a-z-]+|xmlrpc|feed|comments/feed|category|tag|author|page/\d+|\d{4}/\d{2}(?:/|$)|\d{4}/?$|product-category|product-tag|attachment|embed|trackback)(?:[/.?]|$)|/(?:feed|trackback|embed)/?$#i', $path);
}

// Hits that must never reach the admin 404 report:
//  - opened from the admin panel itself (someone clicking "Open" on a row in
//    admin -> SEO -> 404 Errors counts the same URL again, so the list fed itself);
//  - automated scanner probes for things this site never had (/api/..., /h5/,
//    .well-known/..., apple-app-site-association, *.php/.asp, wp-admin ...), which
//    are noise, not broken links, and often "refer" to their own URL.
function seo_is_ignorable_404(string $path): bool
{
    $ref = (string) ($_SERVER['HTTP_REFERER'] ?? '');
    if ($ref !== '') {
        $refPath = (string) parse_url($ref, PHP_URL_PATH);
        $refHost = strtolower((string) parse_url($ref, PHP_URL_HOST));
        $own = ($refHost === 'wsdigitalmarketing.com.au' || $refHost === 'www.wsdigitalmarketing.com.au');
        if ($own && strpos($refPath, '/admin') === 0) {
            return true;
        }
        if ($own && seo_normalize_path($refPath) === $path) {
            return true;   // scanner "referring" to the URL it is requesting
        }
    }
    // Browser dev tools asking for source maps (.map) and bots guessing config files or
    // mis-reading tel:/mailto: links are noise, not broken links.
    if (preg_match('#\.map$#i', $path)
        || preg_match('#/(?:tel|mailto):#i', $path)
        || preg_match('#^/(?:\.[a-z]+/)?(?:config|env|env-config|runtime-config|appsettings|settings|manifest|asset-manifest|firebase-config|swagger|openapi|package|composer|meta|products)\.(?:js|json)$#i', $path)
        || preg_match('#^/(?:error_log|ipfs/)#i', $path)) {
        return true;
    }
    return seo_is_scanner_path($path) || seo_is_legacy_wp_path($path);
}

// Records a 404 hit (best-effort) for the dashboard's 404 report. Pass
// $handled = true when the visitor is being sent to a relevant live page
// anyway (an admin redirect or a smart 301): that is not a problem to chase.
function seo_log_404(string $path, bool $handled = false): void
{
    if ($handled || seo_is_ignorable_404($path)) {
        return;
    }
    $pdo = seo_db();
    if (!$pdo || strlen($path) > 191) {
        return;
    }
    $referrer = substr((string) ($_SERVER['HTTP_REFERER'] ?? ''), 0, 500);
    try {
        $pdo->prepare(
            'INSERT INTO not_found_log (path, hits, first_seen_at, last_seen_at, last_referrer) VALUES (?, 1, NOW(), NOW(), ?)
             ON DUPLICATE KEY UPDATE hits = hits + 1, last_seen_at = NOW(),
             last_referrer = IF(VALUES(last_referrer) <> \'\', VALUES(last_referrer), last_referrer)'
        )->execute([$path, $referrer]);
        // Keep the log from growing without bound under bot traffic.
        if (mt_rand(1, 200) === 1) {
            $pdo->exec(
                'DELETE FROM not_found_log WHERE status = \'open\' AND id NOT IN (
                    SELECT id FROM (SELECT id FROM not_found_log WHERE status = \'open\' ORDER BY last_seen_at DESC LIMIT 3000) keep_rows
                 )'
            );
        }
    } catch (Throwable $e) {
        // logging must never break the 404 response
    }
}

// Every URL on the site is canonical WITHOUT a trailing slash. .htaccess rule 0.9
// already 301s /faq/ -> /faq; this is the same rule in PHP so a slash URL can
// never land on a 404 or a duplicate page even if the web server skips the
// rewrite. The homepage "/" and the admin panel are left alone; the query
// string is kept.
function seo_trailing_slash_redirect(): void
{
    if (PHP_SAPI === 'cli' || headers_sent() || ($_SERVER['REQUEST_METHOD'] ?? 'GET') !== 'GET') {
        return;
    }
    $uri = (string) ($_SERVER['REQUEST_URI'] ?? '/');
    $rawPath = (string) parse_url($uri, PHP_URL_PATH);
    $trimmed = rtrim($rawPath, '/');
    if ($trimmed === '' || $trimmed === $rawPath || strpos($trimmed, '/admin') === 0) {
        return;
    }
    $trimmed = '/' . ltrim(preg_replace('#/+#', '/', $trimmed), '/');
    $query = (string) parse_url($uri, PHP_URL_QUERY);
    header('Cache-Control: no-cache, must-revalidate');
    header('Location: ' . SEO_SITE_BASE . $trimmed . ($query !== '' ? '?' . $query : ''), true, 301);
    exit;
}

// ------------------------------------------------------------ page context

// Everything the SEO dashboard has configured for the current request: the
// matching page_seo row (or null) and the site settings. Also applies any
// active redirect for the current URL first (pass $skipRedirect = true from
// pages that have already handled redirects, like the 404 page).
function seo_context(bool $skipRedirect = false): array
{
    static $ctx = null;
    if ($ctx !== null) {
        return $ctx;
    }
    seo_trailing_slash_redirect();
    $path = seo_normalize_path($_SERVER['REQUEST_URI'] ?? '/');
    $ctx = ['path' => $path, 'page' => null, 'settings' => []];

    if (!$skipRedirect) {
        seo_try_redirect($path);
    }
    $pdo = seo_db();
    if ($pdo) {
        try {
            $stmt = $pdo->prepare('SELECT * FROM page_seo WHERE path = ? LIMIT 1');
            $stmt->execute([$path]);
            $row = $stmt->fetch();
            // Title/meta/schema an admin saved for a post under its long URL still apply
            // to the short /blog/<public-slug> URL.
            if (!$row && strpos($path, '/blog/') === 0) {
                require_once __DIR__ . '/blog-slugs.php';
                $dbPath = '/blog/' . blog_db_slug(substr($path, 6));
                if ($dbPath !== $path) {
                    $stmt->execute([$dbPath]);
                    $row = $stmt->fetch();
                }
            }
            $ctx['page'] = $row ?: null;
        } catch (Throwable $e) {
            $ctx['page'] = null;
        }
    }
    $ctx['settings'] = seo_settings();
    return $ctx;
}

// The "extra content" block an SEO manager attached to the current page,
// printed in the same container style as the rest of the page content.
function seo_render_extra_content(): void
{
    $ctx = seo_context(true);
    $html = trim((string) ($ctx['page']['extra_content'] ?? ''));
    if ($html === '') {
        return;
    }
    echo "\n    <section class=\"agency-section seo-extra-content\">\n        <div class=\"container\">\n            <div class=\"agency-summary\">\n"
        . seo_clean_extra_html($html)
        . "\n            </div>\n        </div>\n    </section>\n";
}

// ----------------------------------------------------- retired URLs (301 / 410)

// A missing page is a real 404 -- nothing is guessed or sent to a "similar" page.
// Only these retired URLs are answered differently, and they are listed exactly:
//   * seo_fixed_redirect_target()  the few old URLs that still 301 to a live page;
//   * seo_is_gone_path()           old WordPress / shop URLs that answer 410 Gone.
// (An admin -> SEO -> Redirects entry always wins first, see seo_try_redirect().)

// Exact old URL => live page. /ppc and /web-design are handled in .htaccess.
// Old sitemap URLs (sitemap_index.xml, wp-sitemap.xml, post-sitemap.xml ...) go to
// the one sitemap, /sitemap.xml. Returns null when the path has no fixed redirect.
function seo_fixed_redirect_target(string $path): ?string
{
    $path = strtolower(seo_normalize_path($path));
    static $fixed = [
        '/about-us' => '/about',
        '/contact-us' => '/contact',
        '/shop' => '/ecommerce',
        '/shopify-development-sydney' => '/ecommerce',
        '/social-media-marketing' => '/social-media',
        '/industries/real-estate' => '/real-estate',
        '/sitemap.html' => '/sitemap.xml',
        '/robot.txt' => '/robots.txt',
        '/index.html' => '/',
        '/blog' => '/blog',   // reached only for /Blog and similar capitals
    ];
    if (isset($fixed[$path])) {
        return $fixed[$path];
    }
    // sitemap_index.xml, wp-sitemap.xml, post-sitemap.xml, /fr/sitemap.xml, /blog/sitemap_index.xml ...
    if ($path !== '/sitemap.xml' && preg_match('#sitemap[^/]*\.xml$|^/sitemaps?/[^/]+\.xml$#', $path)) {
        return '/sitemap.xml';
    }
    return null;
}

// Old WordPress / WooCommerce URLs this site never had and will not have again.
function seo_is_gone_path(string $path): bool
{
    $path = strtolower(seo_normalize_path($path));
    if (preg_match('#^/wp-sitemap[^/]*\.xml$#', $path)) {
        return false;   // an old sitemap: 301 to /sitemap.xml instead
    }
    if (preg_match(
        '#^/(?:wp-[a-z-]+|xmlrpc|feed|comments/feed|product|cart|my-account|hello-world|sample-page|tag|category|how-to-increase-your-roi-through-scientific-sem(?:-2)?)(?:[/.?]|$)|/(?:feed|trackback|embed)/?$#',
        $path
    )) {
        return true;
    }
    // Pages of the old site (and its theme demo) that this site never had and will not
    // have: careers / jobs, the old portfolio, "write for us", theme sample pages.
    return (bool) preg_match(
        '#^/(?:about/)?(?:careers?|jobs?|employment|hiring|join-us|write-for-us|contribute|leadership|portfolio|portfolio-tag|services-old|standart-post|image-post|home-\d+)(?:[/.?]|$)#',
        $path
    );
}

// Structured-data builders for pages that define their own JSON-LD in code.
// FAQ answers may contain inline links for the visible accordion; the schema
// gets the same text with the tags stripped so the two always match.
function seo_faq_schema(array $faqs): array
{
    $items = [];
    foreach ($faqs as $f) {
        $items[] = [
            '@type' => 'Question',
            'name' => $f['q'],
            'acceptedAnswer' => ['@type' => 'Answer', 'text' => trim(html_entity_decode(strip_tags($f['a']), ENT_QUOTES, 'UTF-8'))],
        ];
    }
    return ['@type' => 'FAQPage', 'mainEntity' => $items];
}

// $crumbs: [['Home', '/'], ['Services', '/services'], ...]
function seo_breadcrumb_schema(array $crumbs): array
{
    $items = [];
    foreach (array_values($crumbs) as $i => [$name, $path]) {
        $items[] = ['@type' => 'ListItem', 'position' => $i + 1, 'name' => $name, 'item' => SEO_SITE_BASE . $path];
    }
    return ['@type' => 'BreadcrumbList', 'itemListElement' => $items];
}

function seo_graph_tag(array $nodes): string
{
    return seo_json_ld_tag(json_encode(
        ['@context' => 'https://schema.org', '@graph' => $nodes],
        JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE
    ), true);
}

// FAQs of a service/industry page (includes/page-faqs.php); [] when it has none.
function seo_page_faqs(string $path): array
{
    static $all = null;
    $all ??= require __DIR__ . '/page-faqs.php';
    return $all[$path] ?? [];
}

// Schema for the static pages that don't build their own: the right WebPage type,
// the Service offered (service + industry pages) and the FAQPage behind the visible
// accordion. Returns '' for every other path.
function seo_page_schema_tag(string $path, string $title, string $description, string $image): string
{
    // path => [name, serviceType, description, audience ('' = general)]
    static $services = [
        '/seo' => ['SEO Services', 'Search engine optimisation', 'Technical SEO, on-page optimisation, content, ecommerce SEO and AI search visibility for Australian businesses.', ''],
        '/ppc-advertising' => ['Google Ads & PPC Management', 'Pay-per-click advertising', 'Google Ads management, paid social campaigns, landing page improvements, conversion tracking and reporting.', ''],
        '/ecommerce' => ['Ecommerce Website Development', 'Ecommerce development', 'Online store development and migration, product and catalogue structure, checkout improvements, shopping ads and product feeds.', ''],
        '/website-development' => ['Website Design & Development', 'Website design and development', 'Website design, responsive development, speed and technical setup, enquiry forms and analytics for Australian businesses.', ''],
        '/social-media' => ['Social Media Management', 'Social media marketing', 'Social media planning, content, community management and paid social campaigns for Australian businesses.', ''],
        '/graphic-design' => ['Graphic Design Services', 'Graphic design', 'Logo design, brand identity, social media graphics and print design for Australian businesses.', ''],
        '/ndis' => ['NDIS Provider Marketing', 'Digital marketing', 'Websites, local SEO, coordinator information and enquiry pathways for NDIS providers.', 'NDIS providers'],
        '/automotive' => ['Automotive Digital Marketing', 'Digital marketing', 'SEO, Google Ads and websites for mechanics, workshops, dealers and detailers.', 'Automotive businesses'],
        '/dental' => ['Dental Marketing', 'Digital marketing', 'Local SEO, Google Ads and websites for dental practices.', 'Dental practices'],
        '/trades' => ['Digital Marketing for Trades', 'Digital marketing', 'Local SEO, Google Ads and websites for plumbers, electricians and other trade businesses.', 'Trade businesses'],
        '/construction-building' => ['Construction & Building Marketing', 'Digital marketing', 'Local SEO, project portfolio websites and advertising for builders and construction companies.', 'Builders and construction companies'],
        '/healthcare-medical' => ['Healthcare & Medical Marketing', 'Digital marketing', 'Local SEO and websites for medical, allied health and other healthcare practices.', 'Healthcare and medical practices'],
        '/legal-law' => ['Law Firm Marketing', 'Digital marketing', 'Local SEO, practice area pages and websites for law firms.', 'Law firms'],
        '/real-estate' => ['Real Estate Marketing', 'Digital marketing', 'SEO, websites and advertising for real estate agencies and property managers.', 'Real estate agencies'],
        '/accounting-finance' => ['Accounting & Finance Marketing', 'Digital marketing', 'SEO, content and websites for accounting firms and finance businesses.', 'Accounting and finance businesses'],
        '/hospitality-tourism' => ['Hospitality & Tourism Marketing', 'Digital marketing', 'Local SEO, Google Ads and websites for restaurants, cafes, venues and tourism operators.', 'Hospitality and tourism businesses'],
        '/hotel-motel' => ['Hotel & Motel Marketing', 'Digital marketing', 'Local SEO, websites and advertising that support direct bookings for hotels and motels.', 'Hotels and motels'],
        '/franchise' => ['Franchise Digital Marketing', 'Digital marketing', 'Location pages, local SEO and coordinated campaigns for franchise networks.', 'Franchise networks'],
        '/ecommerce-industry' => ['Digital Marketing for Online Stores', 'Digital marketing', 'SEO, shopping ads and store improvements for ecommerce and retail brands.', 'Ecommerce and retail businesses'],
        '/small-business-digital-marketing' => ['Small Business Digital Marketing', 'Digital marketing', 'SEO, Google Ads, websites and social media for Australian small businesses.', 'Small businesses'],
    ];
    static $pageTypes = [
        '/about' => 'AboutPage',
        '/our-team' => 'AboutPage',
        '/contact' => 'ContactPage',
        '/case-studies' => 'CollectionPage',
        '/reviews' => 'WebPage',
        '/pricing' => 'WebPage',
        '/privacy-policy' => 'WebPage',
        '/terms-of-service' => 'WebPage',
    ];
    if (!isset($services[$path]) && !isset($pageTypes[$path])) {
        return '';
    }
    $url = SEO_SITE_BASE . $path;
    $org = [
        '@type' => 'Organization',
        '@id' => SEO_SITE_BASE . '/#organization',
        'name' => 'W&S Digital Marketing',
        'url' => SEO_SITE_BASE . '/',
    ];
    $page = [
        '@type' => $pageTypes[$path] ?? 'WebPage',
        '@id' => $url . '#webpage',
        'url' => $url,
        'name' => $title,
        'description' => $description,
        'inLanguage' => 'en-AU',
        'isPartOf' => ['@id' => SEO_SITE_BASE . '/#website'],
        'primaryImageOfPage' => ['@type' => 'ImageObject', 'url' => $image],
    ];
    if ($path === '/contact') {
        $page['mainEntity'] = [
            '@type' => ['Organization', 'ProfessionalService'],
            'image' => SEO_SITE_BASE . '/images/og-default.jpg',
            'telephone' => '+61403889630',
            'email' => 'info@wsdigitalmarketing.com.au',
            'address' => [
                '@type' => 'PostalAddress',
                'streetAddress' => '3 Weebill St',
                'addressLocality' => 'Melonba',
                'addressRegion' => 'NSW',
                'postalCode' => '2765',
                'addressCountry' => 'AU',
            ],
        ] + $org;
    } elseif ($path === '/about' || $path === '/our-team') {
        $page['mainEntity'] = $org;
    } elseif (isset($services[$path])) {
        $page['mainEntity'] = ['@id' => $url . '#service'];
    } else {
        $page['publisher'] = $org;
    }
    $nodes = [$page];
    if (isset($services[$path])) {
        [$name, $type, $text, $audience] = $services[$path];
        $service = [
            '@type' => 'Service',
            '@id' => $url . '#service',
            'name' => $name,
            'serviceType' => $type,
            'description' => $text,
            'url' => $url,
            'image' => $image,
            'areaServed' => ['@type' => 'Country', 'name' => 'Australia'],
            'provider' => $org,
        ];
        if ($audience !== '') {
            $service['audience'] = ['@type' => 'BusinessAudience', 'audienceType' => $audience];
        }
        $nodes[] = $service;
    }
    if ($faqs = seo_page_faqs($path)) {
        $nodes[] = seo_faq_schema($faqs);
    }
    return seo_graph_tag($nodes);
}

// BreadcrumbList for a static page, derived from the page catalogue (hub
// pages: Services / Industries). Returns '' for the homepage and for paths
// that aren't catalogue pages (blog posts, case studies, 404s).
function seo_auto_breadcrumb_tag(string $path): string
{
    if ($path === '/') {
        return '';
    }
    require_once __DIR__ . '/site-pages.php';
    foreach (site_static_pages() as $p) {
        if ($p['path'] !== $path) {
            continue;
        }
        $label = html_entity_decode($p['label'], ENT_QUOTES, 'UTF-8');
        $label = preg_replace('/\s*\((?:listing|Industry)\)$/', '', $label);
        $crumbs = [['Home', '/']];
        if ($p['group'] === 'Services' && $path !== '/services') {
            $crumbs[] = ['Services', '/services'];
        } elseif ($p['group'] === 'Industries' && $path !== '/industries') {
            $crumbs[] = ['Industries', '/industries'];
        }
        $crumbs[] = [$label, $path];
        return seo_graph_tag([seo_breadcrumb_schema($crumbs)]);
    }
    return '';
}
