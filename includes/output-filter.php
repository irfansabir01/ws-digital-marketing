<?php
// Final-HTML safety net, registered once from header.php with ob_start().
//
//  1. Structured data de-duplication. Pages ship some JSON-LD from code
//     (marked data-origin="code"), and admin -> SEO adds more (site-wide
//     schema, per-page schema, custom head code). Two Organization / FAQPage /
//     BreadcrumbList nodes on one URL make Google ignore or warn about the
//     markup, so any code-made node whose type the admin already supplies is
//     dropped. Admin-entered markup is never touched.
//  2. Image dimensions. <img> tags without width/height get the real pixel
//     size of the local file so the browser reserves the space before the
//     image loads (no layout shift). css/style.css keeps height:auto for
//     these, so nothing renders at a different size.
//
// Everything is best-effort: on any error the original HTML is returned.

require_once __DIR__ . '/blog-slugs.php';

const SEO_SINGLETON_LD_TYPES = [
    'FAQPage', 'BreadcrumbList', 'Organization', 'LocalBusiness',
    'ProfessionalService', 'WebSite', 'Service', 'ItemList',
    'Article', 'BlogPosting', 'NewsArticle', 'Blog',
    'WebPage', 'AboutPage', 'ContactPage', 'CollectionPage',
];

// One business entity, however many of these types it carries.
const SEO_BUSINESS_LD_TYPES = ['Organization', 'LocalBusiness', 'ProfessionalService'];

function seo_ld_node_types($node): array
{
    if (!is_array($node) || !isset($node['@type'])) {
        return [];
    }
    $types = is_array($node['@type']) ? $node['@type'] : [$node['@type']];
    return array_values(array_filter($types, 'is_string'));
}

// Splits decoded JSON-LD into its nodes, whichever shape it has.
function seo_ld_nodes($data): array
{
    if (!is_array($data)) {
        return [];
    }
    if (isset($data['@graph']) && is_array($data['@graph'])) {
        return $data['@graph'];
    }
    if (array_keys($data) === range(0, count($data) - 1) && $data !== []) {
        return $data;
    }
    return [$data];
}

function seo_dedupe_json_ld(string $html): string
{
    $re = '#<script\b([^>]*type\s*=\s*["\']application/ld\+json["\'][^>]*)>(.*?)</script>#is';
    if (!preg_match_all($re, $html, $all, PREG_SET_ORDER)) {
        return $html;
    }

    // Pass 0: the admin can add the same business node twice (site-wide schema
    // plus a per-page one, e.g. two ProfessionalService nodes on the homepage).
    // Per identity type keep only the fullest admin node (the earliest on a tie).
    $s = 0;
    $adminNodes = [];
    foreach ($all as $bi => $m) {
        if (stripos($m[1], 'data-origin="code"') !== false) {
            continue;
        }
        $data = json_decode(trim($m[2]), true);
        foreach (seo_ld_nodes($data) as $ni => $node) {
            $adminNodes[] = ['b' => $bi, 'n' => $ni, 'types' => seo_ld_node_types($node), 'size' => is_array($node) ? strlen(json_encode($node)) : 0];
        }
    }
    // Organization, LocalBusiness and ProfessionalService are one family (a
    // ProfessionalService IS a LocalBusiness IS an Organization): Search Console
    // counts every such node, so one business = one node. WebSite is its own group.
    $families = [SEO_BUSINESS_LD_TYPES, ['WebSite']];
    $dropNodes = [];
    $absorb = [];
    foreach ($families as $fam) {
        $group = array_values(array_filter($adminNodes, function ($x) use ($fam) { return array_intersect($fam, $x['types']) !== []; }));
        if (count($group) < 2) {
            continue;
        }
        $best = $group[0];
        foreach ($group as $x) {
            if ($x['size'] > $best['size']) {
                $best = $x;
            }
        }
        foreach ($group as $x) {
            if ($x !== $best) {
                $dropNodes[$x['b'] . ':' . $x['n']] = true;
                $absorb[$best['b'] . ':' . $best['n']][] = [$x['b'], $x['n']];
            }
        }
    }
    if ($dropNodes) {
        // Types and missing properties of the dropped duplicates are merged into the kept node.
        $allNodes = [];
        foreach ($all as $bi2 => $m2) {
            if (stripos($m2[1], 'data-origin="code"') === false) {
                $allNodes[$bi2] = seo_ld_nodes(json_decode(trim($m2[2]), true));
            }
        }
        $merged = [];
        foreach ($absorb as $key => $list) {
            [$kb, $kn] = array_map('intval', explode(':', $key));
            $node = $allNodes[$kb][$kn];
            $types = seo_ld_node_types($node);
            foreach ($list as [$db, $dn]) {
                $dup = $allNodes[$db][$dn];
                $types = array_merge($types, seo_ld_node_types($dup));
                foreach ($dup as $k => $v) {
                    if ($k !== '@type' && $k !== '@id' && !isset($node[$k])) {
                        $node[$k] = $v;
                    }
                }
            }
            $types = array_values(array_unique($types));
            $node['@type'] = count($types) === 1 ? $types[0] : $types;
            $merged[$key] = $node;
        }
        $bi = -1;
        $html = preg_replace_callback($re, function (array $m) use (&$bi, $dropNodes, $merged) {
            $bi++;
            if (stripos($m[1], 'data-origin="code"') !== false) {
                return $m[0];
            }
            $data = json_decode(trim($m[2]), true);
            $nodes = seo_ld_nodes($data);
            $keep = [];
            $changed = false;
            foreach ($nodes as $ni => $node) {
                if (isset($dropNodes[$bi . ':' . $ni])) {
                    $changed = true;
                    continue;
                }
                if (isset($merged[$bi . ':' . $ni])) {
                    $node = $merged[$bi . ':' . $ni];
                    $changed = true;
                }
                $keep[] = $node;
            }
            if (!$changed) {
                return $m[0];
            }
            if ($keep === []) {
                return '';
            }
            if (isset($data['@graph'])) {
                $data['@graph'] = $keep;
            } elseif (array_keys($data) === range(0, count($data) - 1)) {
                $data = $keep;
            } else {
                $data = $keep[0];
            }
            $json = str_replace('</', '<\\/', (string) json_encode($data, JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE));
            return '<script' . $m[1] . '>' . $json . '</script>';
        }, $html) ?? $html;
        if (!preg_match_all($re, $html, $all, PREG_SET_ORDER)) {
            return $html;
        }
    }

    // Pass 1: every singleton type the admin (unmarked blocks) already supplies.
    $taken = [];
    foreach ($all as $m) {
        if (stripos($m[1], 'data-origin="code"') !== false) {
            continue;
        }
        $data = json_decode(trim($m[2]), true);
        foreach (seo_ld_nodes($data) as $node) {
            foreach (seo_ld_node_types($node) as $t) {
                if (in_array($t, SEO_SINGLETON_LD_TYPES, true)) {
                    $taken[$t] = true;
                }
            }
        }
    }

    if (isset($taken['Organization']) || isset($taken['LocalBusiness']) || isset($taken['ProfessionalService'])) {
        foreach (SEO_BUSINESS_LD_TYPES as $t) {
            $taken[$t] = true;
        }
    }

    // Pass 2: filter the code-made blocks (also de-duplicating among themselves).
    return preg_replace_callback($re, function (array $m) use (&$taken) {
        $isCode = stripos($m[1], 'data-origin="code"') !== false;
        if (!$isCode) {
            return $m[0];
        }
        $attrs = str_ireplace(' data-origin="code"', '', $m[1]);
        $data = json_decode(trim($m[2]), true);
        if (!is_array($data)) {
            return '<script' . $attrs . '>' . $m[2] . '</script>';
        }
        $keep = [];
        $dropped = false;
        foreach (seo_ld_nodes($data) as $node) {
            $singles = array_intersect(seo_ld_node_types($node), SEO_SINGLETON_LD_TYPES);
            $clash = false;
            foreach ($singles as $t) {
                if (isset($taken[$t])) {
                    $clash = true;
                }
            }
            if ($clash) {
                $dropped = true;
                continue;
            }
            foreach ($singles as $t) {
                $taken[$t] = true;
                if (in_array($t, SEO_BUSINESS_LD_TYPES, true)) {
                    foreach (SEO_BUSINESS_LD_TYPES as $bt) {
                        $taken[$bt] = true;
                    }
                }
            }
            $keep[] = $node;
        }
        if (!$dropped) {
            return '<script' . $attrs . '>' . $m[2] . '</script>';
        }
        if ($keep === []) {
            return '';
        }
        if (isset($data['@graph'])) {
            $data['@graph'] = $keep;
        } elseif (array_keys($data) === range(0, count($data) - 1)) {
            $data = $keep;
        } else {
            $data = $keep[0];
        }
        $json = str_replace('</', '<\\/', (string) json_encode($data, JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE));
        return '<script' . $attrs . '>' . $json . '</script>';
    }, $html) ?? $html;
}

// A blog post must carry ONE article node, a BlogPosting. Where a page has both an
// "Article" and a "BlogPosting" (a schema typed into admin -> SEO plus the one the
// page builds), the Article is dropped. A BlogPosting with no image gets the
// page's own og:image, which is the post's cover image (or the site default).
function seo_fix_article_ld(string $html): string
{
    $re = '#<script\b([^>]*type\s*=\s*["\']application/ld\+json["\'][^>]*)>(.*?)</script>#is';
    if (stripos($html, 'BlogPosting') === false || !preg_match_all($re, $html, $all, PREG_SET_ORDER)) {
        return $html;
    }
    $hasBlogPosting = false;
    foreach ($all as $m) {
        foreach (seo_ld_nodes(json_decode(trim($m[2]), true)) as $node) {
            if (in_array('BlogPosting', seo_ld_node_types($node), true)) {
                $hasBlogPosting = true;
            }
        }
    }
    if (!$hasBlogPosting) {
        return $html;
    }
    $og = '';
    if (preg_match('#<meta\b[^>]*\bproperty=["\']og:image["\'][^>]*\bcontent=["\']([^"\']+)["\']#i', $html, $om)
        || preg_match('#<meta\b[^>]*\bcontent=["\']([^"\']+)["\'][^>]*\bproperty=["\']og:image["\']#i', $html, $om)) {
        $og = html_entity_decode($om[1], ENT_QUOTES, 'UTF-8');
    }
    return preg_replace_callback($re, function (array $m) use ($og) {
        $data = json_decode(trim($m[2]), true);
        if (!is_array($data)) {
            return $m[0];
        }
        $keep = [];
        $changed = false;
        foreach (seo_ld_nodes($data) as $node) {
            $types = seo_ld_node_types($node);
            if (in_array('Article', $types, true)) {
                $rest = array_values(array_diff($types, ['Article']));
                if ($rest === []) {
                    $changed = true;
                    continue;          // a plain Article next to the BlogPosting: dropped
                }
                $node['@type'] = count($rest) === 1 ? $rest[0] : $rest;
                $types = $rest;
                $changed = true;
            }
            if (in_array('BlogPosting', $types, true) && $og !== ''
                && (!isset($node['image']) || $node['image'] === '' || $node['image'] === [] || $node['image'] === null)) {
                $node['image'] = [$og];
                $changed = true;
            }
            $keep[] = $node;
        }
        if (!$changed) {
            return $m[0];
        }
        if ($keep === []) {
            return '';
        }
        if (isset($data['@graph'])) {
            $data['@graph'] = $keep;
        } elseif (array_keys($data) === range(0, count($data) - 1)) {
            $data = $keep;
        } else {
            $data = $keep[0];
        }
        $json = str_replace('</', '<\\/', (string) json_encode($data, JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE));
        return '<script' . $m[1] . '>' . $json . '</script>';
    }, $html) ?? $html;
}

function seo_add_image_dimensions(string $html): string
{
    $root = realpath(__DIR__ . '/..');
    if ($root === false) {
        return $html;
    }
    $cache = [];
    return preg_replace_callback('#<img\b([^>]*)>#i', function (array $m) use ($root, &$cache) {
        $attrs = $m[1];
        if (preg_match('/\s(?:width|height)\s*=/i', $attrs)) {
            return $m[0];
        }
        if (!preg_match('/\ssrc\s*=\s*(["\'])(\/[^"\']*)\1/i', $attrs, $s) || substr($s[2], 0, 2) === '//') {
            return $m[0];
        }
        $rel = strtok($s[2], '?#');
        if (!array_key_exists($rel, $cache)) {
            $cache[$rel] = null;
            $file = realpath($root . $rel);
            if ($file !== false && strpos($file, $root . DIRECTORY_SEPARATOR) === 0 && is_file($file)
                && !preg_match('/\.svg$/i', $file)) {
                $size = @getimagesize($file);
                if ($size && $size[0] > 0 && $size[1] > 0) {
                    $cache[$rel] = [$size[0], $size[1]];
                }
            }
        }
        if ($cache[$rel] === null) {
            return $m[0];
        }
        return '<img width="' . $cache[$rel][0] . '" height="' . $cache[$rel][1] . '"' . $attrs . '>';
    }, $html) ?? $html;
}

// The header's "GET FREE PLAN" button points at #contact. On pages with no
// element of that id (privacy, terms...) it goes nowhere, so send it to the
// contact page instead.
function seo_fix_contact_anchor(string $html): string
{
    if (strpos($html, 'id="contact"') !== false || strpos($html, 'href="#contact"') === false) {
        return $html;
    }
    return str_replace('href="#contact"', 'href="/contact"', $html);
}

// A link or image whose URL came out as the literal word "null" / "undefined"
// (an unset value pasted into admin "extra content", for instance) resolves
// relative to the page and becomes a broken /seo/sydney/null style URL.
// Links are pointed at "#" (a no-op) and such images are dropped.
function seo_fix_null_urls(string $html): string
{
    if (stripos($html, '"null"') === false && stripos($html, '"undefined"') === false) {
        return $html;
    }
    $html = preg_replace('#(<a\b[^>]*?\bhref=)(["\'])(?:null|undefined)\2#i', '$1$2#$2', $html);
    $html = preg_replace('#<img\b[^>]*?\bsrc=(["\'])(?:null|undefined)\1[^>]*>#i', '', $html);
    return $html;
}

function seo_output_filter(string $html): string
{
    try {
        if (stripos($html, '<html') === false) {
            return $html;   // not a full page (redirect stub, JSON, fragment)
        }
        $out = seo_dedupe_json_ld($html);
        $out = seo_fix_article_ld($out);
        $out = seo_fix_contact_anchor($out);
        $out = seo_fix_null_urls($out);
        $out = blog_slug_rewrite_html($out);
        $out = seo_add_image_dimensions($out);
        return $out !== '' ? $out : $html;
    } catch (Throwable $e) {
        return $html;
    }
}
