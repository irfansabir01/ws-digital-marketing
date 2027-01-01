<?php
// Site-wide search for the website chat (includes/chatbot-kb.php calls chatbot_kb_match() first;
// when that has no answer, chat-answer.php asks this file). It looks through the text of the
// whole website -- the pages, the Sydney service and suburb pages, the blog posts and the case
// studies -- and returns the passage that answers the question, word for word, with a link to
// its page. It never writes text of its own, and it returns nothing unless the passage really
// covers what was asked, so the chat hands over to the team instead of guessing.

require_once __DIR__ . '/chatbot-kb.php';

const CHATBOT_SEARCH_CACHE_VERSION = 5;

// ------------------------------------------------------------------ text helpers

// Readable text of a PHP/HTML page file: PHP blocks, scripts, styles and tags removed, one
// block (heading / paragraph / list item) per line.
function chatbot_search_file_lines(string $path): array
{
    $src = @file_get_contents($path);
    if ($src === false || $src === '') {
        return [];
    }
    $src = preg_replace('/<\?(?:php|=).*?\?>/s', "\n", $src);
    $src = preg_replace('#<(script|style|noscript|svg|form|select|head)\b.*?</\1>#is', "\n", (string) $src);
    $src = preg_replace('/<!--.*?-->/s', ' ', (string) $src);
    $src = preg_replace('#</?(?:p|div|section|article|li|ul|ol|h[1-6]|br|tr|td|th|table|details|summary|figcaption|blockquote|header|footer|main|nav|a)\b[^>]*>#i', "\n", (string) $src);
    return chatbot_search_clean_lines(html_entity_decode(strip_tags((string) $src), ENT_QUOTES | ENT_HTML5, 'UTF-8'));
}

function chatbot_search_clean_lines(string $text): array
{
    $out = [];
    foreach (preg_split('/\R+/u', $text) as $line) {
        $line = trim((string) preg_replace('/\s+/u', ' ', $line));
        if ($line !== '') {
            $out[] = $line;
        }
    }
    return $out;
}

// HTML or plain text -> lines.
function chatbot_search_html_lines(string $html): array
{
    $html = preg_replace('#</?(?:p|div|li|ul|ol|h[1-6]|br|tr|td|th|table|blockquote|figcaption)\b[^>]*>#i', "\n", $html);
    return chatbot_search_clean_lines(html_entity_decode(strip_tags((string) $html), ENT_QUOTES | ENT_HTML5, 'UTF-8'));
}

// Every readable string inside a page array (Sydney pages), skipping data that is not copy.
function chatbot_search_array_strings($data, int $depth = 0): array
{
    static $skip = ['reg', 'images', 'key', 'path', 'parent_path', 'parent_label', 'nav_label', 'service', 'short', 'primary_keyword',
        'secondary_keywords', 'meta_title', 'meta_description', 'og_description', 'cta_label', 'cta_service', 'blog', 'siblings',
        'neighbors', 'nearby', 'type', 'area_key', 'id', 'href', 'url', 'image', 'img', 'alt', 'icon', 'faqs'];
    $out = [];
    if ($depth > 6) {
        return $out;
    }
    if (is_string($data)) {
        foreach (chatbot_search_html_lines($data) as $l) {
            if (mb_strlen($l, 'UTF-8') >= 12) {   // markers such as "prose" are not copy
                $out[] = $l;
            }
        }
    } elseif (is_array($data)) {
        foreach ($data as $k => $v) {
            if (is_string($k) && in_array($k, $skip, true)) {
                continue;
            }
            $out = array_merge($out, chatbot_search_array_strings($v, $depth + 1));
        }
    }
    return $out;
}

// ------------------------------------------------------------------ building the passage list

// One passage: text, page title, url. Consecutive short lines (a heading and the lines under it)
// are joined so a passage reads on its own.
function chatbot_search_add(array &$passages, array $lines, string $title, string $url): void
{
    $buffer = '';
    $flush = static function () use (&$buffer, &$passages, $title, $url): void {
        $b = trim($buffer);
        if (mb_strlen($b, 'UTF-8') >= 60) {
            $passages[] = ['t' => $b, 'title' => $title, 'url' => $url];
        }
        $buffer = '';
    };
    foreach ($lines as $line) {
        $len = mb_strlen($line, 'UTF-8');
        // navigation, buttons and one-word labels are not content
        // ALL-CAPS eyebrow labels ("HOW WE CAN HELP") are not content
        if ($len < 60 && $line === mb_strtoupper($line, 'UTF-8') && preg_match('/[A-Z]/', $line)) {
            continue;
        }
        if ($len < 3 || preg_match('/^(learn more|read more|get started|contact us|book now|view all|see all|explore w|tell us|request |call us|get in touch|visit |ready to|let.s )\b/i', $line)) {
            continue;
        }
        if ($len < 90) {
            $buffer .= ($buffer === '' ? '' : ' ') . $line . (preg_match('/[.!?:]$/', $line) ? '' : '.');
            if (mb_strlen($buffer, 'UTF-8') > 200) {
                $flush();
            }
            continue;
        }
        $buffer .= ($buffer === '' ? '' : ' ') . $line;
        $flush();
    }
    $flush();
}

function chatbot_search_build(): array
{
    $root = dirname(__DIR__);
    $passages = [];

    // static pages listed in the site catalogue (their own copy)
    require_once __DIR__ . '/site-pages.php';
    $seen = [];
    $pages = [];
    foreach (function_exists('site_static_pages') ? site_static_pages() : [] as $row) {
        $pages[] = [(string) $row['path'], (string) $row['label']];
    }
    $pages[] = ['/terms-of-service', 'Terms of Service'];
    $pages[] = ['/privacy-policy', 'Privacy Policy'];
    $pages[] = ['/faq', 'FAQ'];
    $pages[] = ['/contact', 'Contact'];
    foreach ($pages as $pg) {
        $path = (string) $pg[0];
        $label = (string) ($pg[1] ?? trim($path, '/'));
        // the Sydney service/suburb pages have their copy in data files (below); blog and case study
        // index pages only list items that are searched on their own
        if (isset($seen[$path]) || strpos($path, '/sydney') !== false || in_array($path, ['/blog', '/case-studies', '/sitemap'], true)) {
            continue;
        }
        $seen[$path] = true;
        $file = $root . ($path === '/' ? '/index.php' : $path . '.php');
        if (!is_file($file)) {
            continue;
        }
        chatbot_search_add($passages, chatbot_search_file_lines($file), $label, $path);
    }

    // the FAQs of every service/industry page and of the homepage
    try {
        $pageFaqs = require __DIR__ . '/page-faqs.php';
        $labels = [];
        foreach ($pages as $pg) {
            $labels[(string) $pg[0]] = (string) ($pg[1] ?? '');
        }
        foreach ($pageFaqs as $path => $faqs) {
            foreach ($faqs as $f) {
                $passages[] = ['t' => trim($f['q'] . ' ' . implode(' ', chatbot_search_html_lines((string) $f['a']))), 'title' => ($labels[$path] ?? 'FAQ'), 'url' => (string) $path];
            }
        }
        $homeFaqs = (function () {
            require __DIR__ . '/home-content.php';
            return $homeFaqs ?? [];
        })();
        foreach ($homeFaqs as $f) {
            $passages[] = ['t' => trim($f[0] . ' ' . implode(' ', chatbot_search_html_lines((string) $f[1]))), 'title' => 'W&S Digital Marketing', 'url' => '/'];
        }
    } catch (Throwable $e) {
        // fewer passages
    }

    // Sydney service, suburb and web design pages
    try {
        require_once __DIR__ . '/sydney-pages.php';
        foreach (sydney_registry() as $key => $reg) {
            $page = sydney_page($key);
            if ($page) {
                chatbot_search_add($passages, chatbot_search_array_strings($page), (string) ($reg['label'] ?? $page['nav_label'] ?? 'Sydney'), (string) $reg['path']);
                foreach (($page['faqs'] ?? []) as $f) {
                    $passages[] = ['t' => trim($f['q'] . ' ' . implode(' ', chatbot_search_html_lines((string) $f['a']))), 'title' => (string) ($reg['label'] ?? 'Sydney'), 'url' => (string) $reg['path']];
                }
            }
        }
        foreach ([['sydney_area_registry', 'sydney_area_page'], ['webdesign_area_registry', 'webdesign_area_page']] as [$regFn, $pageFn]) {
            foreach ($regFn() as $key => $reg) {
                $page = $pageFn($key);
                if ($page) {
                    chatbot_search_add($passages, chatbot_search_array_strings($page), (string) ($reg['label'] ?? 'Sydney'), (string) $reg['path']);
                    foreach (($page['faqs'] ?? []) as $f) {
                        $passages[] = ['t' => trim($f['q'] . ' ' . implode(' ', chatbot_search_html_lines((string) $f['a']))), 'title' => (string) ($reg['label'] ?? 'Sydney'), 'url' => (string) $reg['path']];
                    }
                }
            }
        }
    } catch (Throwable $e) {
        // fewer passages
    }

    // blog posts and case studies
    $pdo = seo_db();
    if ($pdo) {
        try {
            foreach ($pdo->query('SELECT title, slug, excerpt, content FROM blog_posts WHERE is_published = 1') as $r) {
                $lines = array_merge(chatbot_search_html_lines((string) $r['excerpt']), chatbot_search_html_lines((string) $r['content']));
                chatbot_search_add($passages, $lines, (string) $r['title'], '/blog/' . $r['slug']);
            }
        } catch (Throwable $e) {
            // no blog table yet
        }
        try {
            foreach ($pdo->query('SELECT name, slug, summary, services FROM case_studies') as $r) {
                $lines = array_merge(chatbot_search_html_lines((string) $r['summary']), chatbot_search_clean_lines((string) $r['services']));
                chatbot_search_add($passages, $lines, (string) $r['name'] . ' case study', '/case-studies/' . $r['slug']);
            }
        } catch (Throwable $e) {
            // no case study table yet
        }
    }

    // tokens, and the document frequency of every token
    $df = [];
    foreach ($passages as $i => $p) {
        $tokens = chatbot_tokens($p['title'] . ' ' . $p['t']);
        $passages[$i]['k'] = array_values($tokens);
        foreach ($tokens as $t) {
            $df[$t] = ($df[$t] ?? 0) + 1;
        }
    }
    return ['v' => CHATBOT_SEARCH_CACHE_VERSION, 'n' => count($passages), 'df' => $df, 'p' => $passages];
}

// The index is rebuilt only when a source changed (page files, or the number/latest edit of
// blog posts and case studies); otherwise it is read from one cache file.
function chatbot_search_index(): array
{
    static $index = null;
    if ($index !== null) {
        return $index;
    }
    $root = dirname(__DIR__);
    $sig = [CHATBOT_SEARCH_CACHE_VERSION];
    foreach (array_merge(glob($root . '/*.php') ?: [], glob($root . '/includes/*.php') ?: [], glob($root . '/includes/sydney*/*.php') ?: [], glob($root . '/includes/webdesign-areas/*.php') ?: []) as $f) {
        $sig[] = basename($f) . ':' . @filemtime($f);
    }
    $pdo = seo_db();
    if ($pdo) {
        foreach (['blog_posts' => 'updated_at', 'case_studies' => 'updated_at'] as $table => $col) {
            try {
                $sig[] = $table . ':' . implode('/', (array) $pdo->query("SELECT COUNT(*), MAX($col) FROM $table")->fetch(PDO::FETCH_NUM));
            } catch (Throwable $e) {
                $sig[] = $table . ':none';
            }
        }
    }
    $key = md5(implode('|', $sig));
    $file = rtrim(sys_get_temp_dir(), '/\\') . '/ws-chat-index-' . md5($root) . '.json';
    $raw = @file_get_contents($file);
    if ($raw !== false) {
        $cached = json_decode($raw, true);
        if (is_array($cached) && ($cached['key'] ?? '') === $key && isset($cached['data']['p'])) {
            return $index = $cached['data'];
        }
    }
    $index = chatbot_search_build();
    $tmp = $file . '.' . getmypid();
    if (@file_put_contents($tmp, json_encode(['key' => $key, 'data' => $index], JSON_UNESCAPED_UNICODE)) !== false) {
        @rename($tmp, $file);
    }
    return $index;
}

// ------------------------------------------------------------------ searching

// Words of the question that the site never uses (not even with one typing mistake): "podcast",
// "sun", "france". A question with such a word is about something the site does not cover, so
// the chat should not stretch a loosely related answer over it. Words of the answers and
// keywords typed in admin count as known.
function chatbot_unknown_tokens(array $qTokens): array
{
    static $vocab = null;
    if ($vocab === null) {
        $vocab = chatbot_search_index()['df'];
        foreach (chatbot_kb_entries() as $e) {
            foreach (chatbot_tokens($e['q'] . ' ' . $e['a'] . ' ' . implode(' ', $e['kw'])) as $t) {
                $vocab[$t] = ($vocab[$t] ?? 0) + 1;
            }
        }
    }
    $out = [];
    foreach ($qTokens as $t) {
        $len = strlen((string) $t);
        if ($len < 4 || ctype_digit((string) $t) || isset($vocab[$t])) {
            continue;
        }
        $max = $len >= 6 ? 2 : 1;
        $near = false;
        foreach ($vocab as $w => $_) {
            $w = (string) $w;
            if (abs(strlen($w) - $len) <= $max && levenshtein((string) $t, $w) <= $max) {
                $near = true;
                break;
            }
        }
        if (!$near) {
            $out[] = $t;
        }
    }
    return $out;
}

// Words that only make the sentence polite or conversational and say nothing about the topic.
const CHATBOT_SEARCH_FILLER = ['need', 'want', 'look', 'help', 'tell', 'know', 'wonder', 'pleas', 'offer', 'provid', 'give', 'make', 'take', 'like', 'abl', 'possibl', 'try', 'find', 'show', 'explain', 'mean', 'question', 'ask', 'say', 'doe', 'doing', 'thing', 'kind', 'good', 'best', 'great'];

// The best passage for a question, or null when nothing covers it. Returns [answer, title, url, exact].
// Strict on purpose: every meaningful word of the question has to be in the passage, close together,
// otherwise the chat says it is not sure instead of showing something that is only loosely related.
function chatbot_site_search(string $question): ?array
{
    $qTokens = array_values(array_filter(chatbot_tokens($question), fn($t) => !in_array($t, CHATBOT_SEARCH_FILLER, true)));
    if (!$qTokens || count($qTokens) > 8) {
        return null;
    }
    $index = chatbot_search_index();
    $n = max(1, (int) $index['n']);
    $df = $index['df'];

    // idf weight of every word: a rare word says more than a common one, and a word the site never
    // uses weighs most, so it can only make the question impossible to cover
    $weights = [];
    foreach ($qTokens as $t) {
        $d = $df[$t] ?? 0;
        $weights[$t] = max(0.25, log(1 + ($n - $d + 0.5) / ($d + 0.5)));
    }
    $total = array_sum($weights);
    // one word on its own ("keyword") is too vague to pick a passage without guessing
    if (count($weights) < 2) {
        return null;
    }

    $candidates = [];
    foreach ($index['p'] as $i => $p) {
        $set = array_flip($p['k']);
        $matched = 0.0;
        foreach ($weights as $t => $w) {
            if (isset($set[$t]) || chatbot_token_in((string) $t, $set)) {
                $matched += $w;
            }
        }
        if ($matched / $total < 0.99) {
            continue;   // every word of the question must be in the passage
        }
        // shorter passages that say it are better than long ones that mention it in passing
        $candidates[$i] = $matched + min(1.0, 300 / max(60, mb_strlen($p['t'], 'UTF-8')));
    }
    if (!$candidates) {
        return null;
    }
    arsort($candidates);
    foreach (array_slice($candidates, 0, 8, true) as $i => $score) {
        $p = $index['p'][$i];
        $lower = mb_strtolower($p['t'], 'UTF-8');
        // the passage has to be ABOUT the question: at least half of its words are in the passage's
        // opening (its heading, or the question of an FAQ), and all of them sit close together
        $lead = mb_substr($lower, 0, 140, 'UTF-8');
        $inLead = 0;
        $positions = [];
        foreach (array_keys($weights) as $t) {
            $stem = mb_substr((string) $t, 0, max(3, min(6, mb_strlen((string) $t, 'UTF-8'))), 'UTF-8');
            $pos = mb_strpos($lower, $stem, 0, 'UTF-8');
            if ($pos === false) {
                continue 2;
            }
            $positions[] = $pos;
            if (mb_strpos($lead, $stem, 0, 'UTF-8') !== false) {
                $inLead++;
            }
        }
        if ($inLead < (int) ceil(count($weights) / 2) || (max($positions) - min($positions)) > 70 * count($weights)) {
            continue;
        }
        // "exact": all the words are in the FAQ question or heading the passage starts with
        $first = mb_strtolower((string) (preg_split('/(?<=[?.!])\s/u', $p['t'], 2)[0] ?? ''), 'UTF-8');
        $exact = mb_strlen($first, 'UTF-8') <= 160;
        foreach (array_keys($weights) as $t) {
            $stem = mb_substr((string) $t, 0, max(3, min(6, mb_strlen((string) $t, 'UTF-8'))), 'UTF-8');
            if (mb_strpos($first, $stem, 0, 'UTF-8') === false) {
                $exact = false;
                break;
            }
        }
        return [chatbot_search_excerpt($p['t'], array_keys($weights)), $p['title'], $p['url'], $exact];
    }
    return null;
}

// At most ~420 characters of the passage, cut at sentence ends, starting near the words that matched.
function chatbot_search_excerpt(string $text, array $words): string
{
    if (mb_strlen($text, 'UTF-8') <= 430) {
        return $text;
    }
    $sentences = preg_split('/(?<=[.!?])\s+/u', $text) ?: [$text];
    $hit = 0;
    $bestHits = -1;
    foreach ($sentences as $i => $s) {
        $l = mb_strtolower($s, 'UTF-8');
        $h = 0;
        foreach ($words as $w) {
            if (strpos($l, (string) $w) !== false) {
                $h++;
            }
        }
        if ($h > $bestHits) {
            $bestHits = $h;
            $hit = $i;
        }
    }
    $out = '';
    for ($i = max(0, $hit); $i < count($sentences); $i++) {
        if ($out !== '' && mb_strlen($out . ' ' . $sentences[$i], 'UTF-8') > 430) {
            break;
        }
        $out .= ($out === '' ? '' : ' ') . $sentences[$i];
    }
    if (mb_strlen($out, 'UTF-8') > 460) {
        $out = rtrim(mb_substr($out, 0, 440, 'UTF-8')) . '...';
    }
    return $out;
}
