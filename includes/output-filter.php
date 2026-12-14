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

const SEO_SINGLETON_LD_TYPES = [
    'FAQPage', 'BreadcrumbList', 'Organization', 'LocalBusiness',
    'ProfessionalService', 'WebSite', 'Service', 'ItemList',
    'Article', 'BlogPosting', 'NewsArticle', 'Blog',
];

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
    $identity = ['Organization', 'LocalBusiness', 'ProfessionalService', 'WebSite'];
    $dropNodes = [];
    foreach ($identity as $t) {
        $group = array_values(array_filter($adminNodes, function ($x) use ($t) { return in_array($t, $x['types'], true); }));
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
            }
        }
    }
    if ($dropNodes) {
        $bi = -1;
        $html = preg_replace_callback($re, function (array $m) use (&$bi, $dropNodes) {
            $bi++;
            if (stripos($m[1], 'data-origin="code"') !== false) {
                return $m[0];
            }
            $data = json_decode(trim($m[2]), true);
            $nodes = seo_ld_nodes($data);
            $keep = [];
            foreach ($nodes as $ni => $node) {
                if (!isset($dropNodes[$bi . ':' . $ni])) {
                    $keep[] = $node;
                }
            }
            if (count($keep) === count($nodes)) {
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
        $out = seo_fix_contact_anchor($out);
        $out = seo_fix_null_urls($out);
        $out = seo_add_image_dimensions($out);
        return $out !== '' ? $out : $html;
    } catch (Throwable $e) {
        return $html;
    }
}
