<?php
// Short, primary-keyword blog URLs.
//
// The posts are stored in the database under their long, title-style slugs
// (e.g. "how-much-does-seo-cost-australia"). The public URL of each of them is
// the short primary-keyword form below (/blog/seo-cost-australia). Doing it
// here, rather than by editing the slug column, means the new URLs work the
// moment this deploys -- with no SQL to run first -- and keep working if a
// post is later re-saved in the admin.
//
//   * blog_public_slug()      database slug  -> public slug
//   * blog_db_slug()          public slug    -> database slug (to find the post)
//   * blog_slug_rewrite_*()   point every link / canonical / redirect at the
//                             public slug, so old URLs are never linked to and
//                             a redirect is always ONE hop (never a chain)
//   * blog-post.php           301s any old slug (or old alias) to the public one

// database slug => public (primary keyword) slug
const BLOG_SLUG_PUBLIC = [
    '5-local-seo-wins-every-small-business-should-make' => 'local-seo-tips',
    'how-much-does-seo-cost-australia' => 'seo-cost-australia',
    'how-ndis-providers-can-generate-relevant-enquiries-online' => 'ndis-marketing',
    'how-to-choose-an-seo-agency' => 'choose-seo-agency',
    'how-to-stop-wasting-ad-spend-on-google-ads' => 'google-ads-wasted-spend',
    'is-seo-worth-it-for-small-business' => 'is-seo-worth-it',
    'seo-vs-google-ads-which-should-your-small-business-start-with' => 'seo-vs-google-ads',
    'shopify-vs-woocommerce-a-practical-comparison-for-australian-businesses' => 'shopify-vs-woocommerce',
    'why-your-website-isn-t-converting-traffic-into-leads' => 'website-not-converting',
];

// older alias URLs (not database slugs) that must also land on the public slug
const BLOG_SLUG_ALIASES = [
    'local-seo-wins-for-small-business' => 'local-seo-tips',
    'seo-vs-google-ads-small-business' => 'seo-vs-google-ads',
    'shopify-vs-woocommerce-australia' => 'shopify-vs-woocommerce',
    'website-not-converting-traffic-into-leads' => 'website-not-converting',
    'how-much-does-seo-cost-in-australia' => 'seo-cost-australia',
    'stop-wasting-ad-spend-google-ads' => 'google-ads-wasted-spend',
];

function blog_old_to_public(): array
{
    return BLOG_SLUG_PUBLIC + BLOG_SLUG_ALIASES;
}

function blog_public_slug(string $slug): string
{
    return BLOG_SLUG_PUBLIC[$slug] ?? $slug;
}

function blog_db_slug(string $publicSlug): string
{
    $flip = array_flip(BLOG_SLUG_PUBLIC);
    return $flip[$publicSlug] ?? $publicSlug;
}

// "/blog/<old>" or "https://host/blog/<old>" (optionally followed by ?/#) -> public form.
function blog_slug_rewrite_url(string $url): string
{
    if (strpos($url, '/blog/') === false) {
        return $url;
    }
    return preg_replace_callback('#(/blog/)([a-z0-9-]+)(?![a-z0-9-])#i', function ($m) {
        $map = blog_old_to_public();
        return $m[1] . ($map[$m[2]] ?? $m[2]);
    }, $url, 1);
}

// Every "/blog/<old>" in a finished HTML page (links, canonical, og:url, JSON-LD,
// links typed inside post content in the admin) -> the public slug.
function blog_slug_rewrite_html(string $html): string
{
    if (strpos($html, '/blog/') === false) {
        return $html;
    }
    $map = blog_old_to_public();
    $alt = implode('|', array_map(function ($s) { return preg_quote($s, '#'); }, array_keys($map)));
    // Never touch image paths: /images/blog/is-seo-worth-it-for-small-business.webp is a
    // real file and must keep its name (the slug there is part of a file name, not a URL).
    return preg_replace_callback('#(?<!/images)(/blog/)(' . $alt . ')(?![a-z0-9-]|\.(?:webp|jpe?g|png|gif|svg|avif))#', function ($m) use ($map) {
        return $m[1] . $map[$m[2]];
    }, $html) ?? $html;
}
