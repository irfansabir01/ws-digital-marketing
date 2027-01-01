<?php
// Knowledge base of the website chat assistant: the answers it can give to a typed
// question, and the log of questions it could not answer.
//
// Where the answers come from (nothing is written by the code itself):
//   1. admin -> Chatbot Q&A   (questions and answers you type in, with keywords)
//   2. /faq                   (read from the page, so the two always match)
//   3. the FAQ of each service page, SEO suburb page and web design suburb page
//      (a suburb's FAQ is only offered when the question mentions that suburb)
//
// A question is matched by words (light stemming, small spelling mistakes allowed),
// never by guessing: if no entry is a clear match, nothing is answered and the question
// goes to the "Unanswered" list in admin so a real answer can be added.

require_once __DIR__ . '/seo.php';
require_once __DIR__ . '/sydney-pages.php';

// ------------------------------------------------------------------ tables

function chatbot_kb_ensure_tables(PDO $pdo): bool
{
    static $ok = null;
    if ($ok !== null) {
        return $ok;
    }
    try {
        $pdo->exec('CREATE TABLE IF NOT EXISTS chat_qa (
            id INT AUTO_INCREMENT PRIMARY KEY,
            question VARCHAR(255) NOT NULL,
            answer TEXT NOT NULL,
            keywords VARCHAR(500) NOT NULL DEFAULT \'\',
            link_label VARCHAR(100) NOT NULL DEFAULT \'\',
            link_url VARCHAR(255) NOT NULL DEFAULT \'\',
            show_in_menu TINYINT(1) NOT NULL DEFAULT 0,
            is_active TINYINT(1) NOT NULL DEFAULT 1,
            display_order INT NOT NULL DEFAULT 0,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4');
        $pdo->exec('CREATE TABLE IF NOT EXISTS chat_unanswered (
            id INT AUTO_INCREMENT PRIMARY KEY,
            question_norm VARCHAR(190) NOT NULL,
            question VARCHAR(255) NOT NULL,
            hits INT NOT NULL DEFAULT 1,
            status VARCHAR(10) NOT NULL DEFAULT \'open\',
            first_seen_at DATETIME NOT NULL,
            last_seen_at DATETIME NOT NULL,
            UNIQUE KEY uq_norm (question_norm),
            INDEX idx_status (status, last_seen_at)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4');
        return $ok = true;
    } catch (Throwable $e) {
        return $ok = false;
    }
}

// Active Q&As typed into admin, in the admin's order.
function chatbot_admin_qas(): array
{
    $pdo = seo_db();
    if (!$pdo || !chatbot_kb_ensure_tables($pdo)) {
        return [];
    }
    try {
        return $pdo->query('SELECT id, question, answer, keywords, link_label, link_url, show_in_menu FROM chat_qa WHERE is_active = 1 ORDER BY display_order ASC, id ASC')->fetchAll(PDO::FETCH_ASSOC);
    } catch (Throwable $e) {
        return [];
    }
}

// ------------------------------------------------------------------ text

function chatbot_plain(string $html, int $max = 900): string
{
    $text = str_ireplace(['</p>', '</li>', '<br>', '<br/>', '<br />'], "\n", $html);
    $text = html_entity_decode(strip_tags($text), ENT_QUOTES | ENT_HTML5, 'UTF-8');
    $text = preg_replace("/[ \t]+/u", ' ', $text);
    $text = trim((string) preg_replace("/\n\s*\n+/u", "\n", $text));
    if (mb_strlen($text, 'UTF-8') > $max) {
        $cut = mb_substr($text, 0, $max, 'UTF-8');
        $space = mb_strrpos($cut, ' ', 0, 'UTF-8');
        $text = rtrim($space !== false && $space > $max * 0.6 ? mb_substr($cut, 0, $space, 'UTF-8') : $cut, " ,;:.-") . '...';
    }
    return $text;
}

// Words that name one service or product; see chatbot_kb_match().
const CHATBOT_TOPIC_WORDS = ['seo', 'ppc', 'adwords', 'shopify', 'woocommerce', 'ecommerce', 'website', 'logo', 'blog', 'facebook', 'instagram', 'tiktok', 'linkedin', 'wordpress', 'branding', 'copywriting', 'aeo', 'geo', 'google', 'ads', 'ad', 'meta', 'social', 'shopping', 'hosting', 'email', 'cost'];

const CHATBOT_STOPWORDS = [
    'a', 'an', 'the', 'is', 'are', 'was', 'were', 'be', 'do', 'does', 'did', 'can', 'could', 'would', 'should', 'will', 'shall',
    'i', 'you', 'your', 'we', 'our', 'my', 'me', 'it', 'its', 'of', 'to', 'in', 'on', 'for', 'with', 'and', 'or', 'at', 'by',
    'from', 'as', 'that', 'this', 'what', 'how', 'why', 'when', 'where', 'which', 'who', 'about', 'any', 'have', 'has', 'get',
    'there', 'if', 'use', 'so', 'than', 'then', 'also', 'please', 'tell', 'need', 'want', 'know', 'much', 'many', 'some',
];

// Lower-cased words of a text, without filler words, lightly stemmed so that "ranking",
// "ranks" and "rank" meet and "optimisation" / "optimization" are the same word.
function chatbot_tokens(string $text): array
{
    $text = strtolower(str_replace(['z', "'"], ['s', ''], strtolower($text)));
    $text = preg_replace('/[^a-z0-9]+/', ' ', $text);
    $out = [];
    foreach (explode(' ', (string) $text) as $w) {
        if ($w === '' || in_array($w, CHATBOT_STOPWORDS, true)) {
            continue;
        }
        foreach (['ations', 'ation', 'ings', 'ing', 'ies', 'ied', 'es', 'ed', 's'] as $suffix) {
            if (strlen($w) > strlen($suffix) + 3 && substr($w, -strlen($suffix)) === $suffix) {
                $w = substr($w, 0, -strlen($suffix));
                break;
            }
        }
        // words that all mean "what does it cost"
        if (in_array($w, ['price', 'pricing', 'charge', 'fee', 'pay', 'afford'], true)) {
            $w = 'cost';
        }
        $out[$w] = true;
    }
    return array_keys($out);
}

// A token of the question matches a token of an entry when equal, or (for words of 5+
// letters) within one typing mistake.
function chatbot_token_in(string $t, array $set): bool
{
    if (isset($set[$t])) {
        return true;
    }
    if (strlen($t) >= 5) {
        foreach ($set as $s => $_) {
            if (strlen((string) $s) >= 5 && abs(strlen((string) $s) - strlen($t)) <= 1 && levenshtein($t, (string) $s) <= 1) {
                return true;
            }
        }
    }
    return false;
}

// Chat-only wording for a page FAQ whose answer could be misread when it stands alone in the chat
// (the page itself is not changed).
function chatbot_answer_overrides(): array
{
    return [
        'How much do SEO services cost in Australia?' => 'This is a typical market range, not a W&S price: most Australian businesses pay between A$1,000 and A$3,500 a month for SEO, excluding GST. A single-area local campaign can start lower, while ecommerce or national work often costs more. W&S quotes each project around your website, competition and goals.',
    ];
}

// ------------------------------------------------------------------ entries

// Every answer the chat can give. Each entry: q, a (plain text), link ([label, url] or
// null), scope (tokens that must ALL be in the question), kw (admin keyword phrases),
// weight (how much it is trusted when two entries match equally well).
function chatbot_kb_entries(): array
{
    static $cache = null;
    if ($cache !== null) {
        return $cache;
    }
    $entries = [];

    foreach (chatbot_admin_qas() as $r) {
        $link = ($r['link_url'] !== '') ? [$r['link_label'] !== '' ? $r['link_label'] : 'Read more', $r['link_url']] : null;
        $kw = array_values(array_filter(array_map('trim', explode(',', (string) $r['keywords'])), 'strlen'));
        $entries[] = ['q' => $r['question'], 'a' => chatbot_plain((string) $r['answer'], 1500), 'link' => $link, 'scope' => [], 'kw' => $kw, 'weight' => 1.3];
    }

    require_once __DIR__ . '/chatbot.php';
    foreach (chatbot_faqs() as [$q, $a]) {
        $entries[] = ['q' => $q, 'a' => chatbot_plain($a), 'link' => ['More questions and answers', '/faq'], 'scope' => [], 'kw' => [], 'weight' => 1.0];
    }

    // the FAQs on every service and industry page (includes/page-faqs.php): the same text as the
    // accordions on those pages, so the chat never says anything the pages do not
    try {
        $labels = [];
        foreach (chatbot_services() as [$name, , $page]) {
            $labels[$page] = $name;
        }
        $pageFaqs = require __DIR__ . '/page-faqs.php';
        $overrides = chatbot_answer_overrides();
        foreach ($pageFaqs as $path => $faqs) {
            $label = $labels[$path] ?? ucwords(str_replace('-', ' ', trim((string) $path, '/')));
            foreach ($faqs as $f) {
                $link = [$label, (string) $path];
                // an answer that names one of our blog guides ("Our SEO cost guide shows...") links to it
                if (preg_match('#<a\s[^>]*href="(/blog/[a-z0-9\-]+)"[^>]*>(.*?)</a>#i', (string) $f['a'], $g)) {
                    $link = [trim(html_entity_decode(strip_tags($g[2]), ENT_QUOTES | ENT_HTML5, 'UTF-8')), $g[1]];
                }
                $answer = $overrides[(string) $f['q']] ?? chatbot_plain((string) $f['a'], 1200);
                $entries[] = ['q' => (string) $f['q'], 'a' => $answer, 'link' => $link, 'scope' => [], 'kw' => [], 'weight' => 1.0];
            }
        }
    } catch (Throwable $e) {
        // fewer answers, nothing breaks
    }

    // the FAQs at the bottom of the homepage
    try {
        $homeFaqs = (function () {
            require __DIR__ . '/home-content.php';
            return $homeFaqs ?? [];
        })();
        foreach ($homeFaqs as $f) {
            $entries[] = ['q' => (string) $f[0], 'a' => chatbot_plain((string) $f[1], 1200), 'link' => ['W&S Digital Marketing', '/'], 'scope' => [], 'kw' => [], 'weight' => 1.0];
        }
    } catch (Throwable $e) {
        // fewer answers, nothing breaks
    }

    // service pages
    try {
        foreach (sydney_registry() as $key => $reg) {
            $page = sydney_page($key);
            foreach (($page['faqs'] ?? []) as $f) {
                $entries[] = ['q' => (string) $f['q'], 'a' => chatbot_plain((string) $f['a']), 'link' => [$reg['label'] ?? 'Read more', $reg['path']], 'scope' => [], 'kw' => [], 'weight' => 0.9];
            }
        }
        // suburb pages: only when the question names the suburb
        foreach (sydney_area_registry() as $key => $reg) {
            $page = sydney_area_page($key);
            $scope = chatbot_tokens((string) $reg['suburb']);
            foreach (($page['faqs'] ?? []) as $f) {
                $entries[] = ['q' => (string) $f['q'], 'a' => chatbot_plain((string) $f['a']), 'link' => [$reg['label'], $reg['path']], 'scope' => $scope, 'kw' => [], 'weight' => 0.9];
            }
        }
        foreach (webdesign_area_registry() as $key => $reg) {
            $page = webdesign_area_page($key);
            $scope = chatbot_tokens((string) $reg['suburb']);
            foreach (($page['faqs'] ?? []) as $f) {
                $entries[] = ['q' => (string) $f['q'], 'a' => chatbot_plain((string) $f['a']), 'link' => [$reg['label'], $reg['path']], 'scope' => $scope, 'kw' => [], 'weight' => 0.9];
            }
        }
    } catch (Throwable $e) {
        // a page file that cannot be read just means fewer answers
    }
    return $cache = $entries;
}

// True when every token occurs in at most 3 entries (question, answer and keywords together).
function chatbot_kb_rare(array $tokens): bool
{
    static $df = null;
    if ($df === null) {
        $df = [];
        foreach (chatbot_kb_entries() as $e) {
            foreach (chatbot_tokens($e['q'] . ' ' . $e['a'] . ' ' . implode(' ', $e['kw'])) as $t) {
                $df[$t] = ($df[$t] ?? 0) + 1;
            }
        }
    }
    foreach ($tokens as $t) {
        if (($df[$t] ?? 0) > 3) {
            return false;
        }
    }
    return true;
}

// One-word and short questions people type that no entry contains word for word ("rate",
// "refund", "audit", "best agency"). Each is answered with the existing answer named on the
// right (matched by its question); when that answer does not exist, nothing changes.
function chatbot_aliases(): array
{
    $price = 'How much do you charge?';
    $audit = 'Do you offer a free audit or growth plan?';
    $billing = 'How does billing work?';
    $speak = 'Can I speak to someone or get a call back?';
    $what = 'What does W&S Digital Marketing do?';
    $map = [
        $price => ['rate', 'rates', 'charges', 'fees', 'fee', 'cheap', 'affordable', 'expensive', 'discount', 'discounts', 'how much is it', 'what is the price', 'promo', 'coupon'],
        $audit => ['audit', 'free audit', 'free', 'trial', 'free trial', 'free consultation', 'free quote'],
        'What does the Starter plan include?' => ['starter'],
        'Which plan is right for me?' => ['growth'],
        'What does the Scale plan include?' => ['scale'],
        $billing => ['refund', 'refunds', 'payment', 'payments', 'pay', 'billing', 'monthly', 'yearly', 'annual', 'subscription', 'invoice', 'invoices'],
        $speak => ['support', 'complaint', 'problem', 'issue', 'customer service', 'help desk'],
        'What makes you different from other agencies?' => ['best agency', 'best digital marketing agency', 'best seo agency', 'why choose you'],
        'Do you work with businesses outside Sydney?' => ['australia', 'australian', 'aus', 'nationwide'],
        'Can you build me a new website?' => ['web'],
        'Do you manage social media accounts?' => ['social'],
        'What is W&S Digital Marketing?' => ['about', 'about us'],
        'How do I know if my marketing is working?' => ['roi', 'return on investment'],
        'How does your reporting work?' => ['analytics', 'tracking'],
        'Why is my website not ranking on Google?' => ['rankings', 'ranking', 'competitor', 'competitors'],
        'What is SEO?' => ['keywords', 'keyword', 'backlinks', 'backlink'],
        $what => ['leads', 'sales', 'traffic', 'customers', 'clients', 'more customers', 'i need more customers', 'get more customers', 'more leads', 'more sales', 'more clients', 'grow my business', 'marketing', 'digital marketing', 'online marketing', 'marketing agency'],
        'Who owns my website and domain name when a designer builds it?' => ['hosting', 'domain', 'domain name'],
        'Do you offer video or photography?' => ['video', 'videos', 'photography', 'photos', 'photographer', 'videographer'],
    ];
    $out = [];
    foreach ($map as $target => $words) {
        foreach ($words as $w) {
            $out[$w] = $target;
        }
    }
    return $out;
}

// The best entry for a typed question, or null when nothing is a clear match.
function chatbot_kb_match(string $question): ?array
{
    $plain = trim((string) preg_replace('/\s+/', ' ', (string) preg_replace('/[^a-z0-9 ]+/', ' ', strtolower($question))));
    $aliases = chatbot_aliases();
    if (isset($aliases[$plain])) {
        foreach (chatbot_kb_entries() as $e) {
            if ($e['q'] === $aliases[$plain]) {
                return $e;
            }
        }
    }
    $qTokens = chatbot_tokens($question);
    if (!$qTokens) {
        return null;
    }
    $qSet = array_flip($qTokens);
    $qNorm = ' ' . implode(' ', $qTokens) . ' ';

    $best = null;
    $bestScore = 0.0;
    foreach (chatbot_kb_entries() as $e) {
        // a suburb's FAQ only answers a question that names the suburb
        $scopeOk = true;
        foreach ($e['scope'] as $s) {
            if (!chatbot_token_in($s, $qSet)) {
                $scopeOk = false;
                break;
            }
        }
        if (!$scopeOk) {
            continue;
        }

        $score = 0.0;
        // keywords typed in admin: every word of the phrase present in the question. A phrase that
        // makes up at least half of the question is a clear hit; a keyword buried in a longer, more
        // specific question is trusted much less, so an exact FAQ answer can beat it.
        foreach ($e['kw'] as $phrase) {
            $pt = chatbot_tokens($phrase);
            if ($pt && count(array_filter($pt, fn($t) => chatbot_token_in($t, $qSet))) === count($pt)) {
                $hit = count($pt) / count($qTokens) >= 0.5 ? 0.82 : 0.6;
                // a rare word ("melbourne") says what the question is about even in a longer sentence
                if ($hit < 0.82 && chatbot_kb_rare($pt)) {
                    $hit = 0.82;
                }
                // "how much does SEO cost" must reach the SEO answer, not the general pricing one:
                // when the question names a service the entry never mentions, trust the keyword less
                $hay = array_flip(chatbot_tokens($e['q'] . ' ' . $e['a'] . ' ' . implode(' ', $e['kw'])));
                foreach (CHATBOT_TOPIC_WORDS as $topic) {
                    if (chatbot_token_in($topic, $qSet) && !chatbot_token_in($topic, $hay)) {
                        $hit = min($hit, 0.55);
                        break;
                    }
                }
                $score = max($score, $hit);
            }
        }

        // The suburb in a suburb FAQ is only the "gate" (checked above): it does not count
        // as a matching word, so "cost of SEO in Penrith" cannot match a Penrith web design FAQ.
        $eTokens = chatbot_tokens($e['q']);
        $scoreQ = $qTokens;
        if ($e['scope']) {
            $eTokens = array_values(array_filter($eTokens, fn($t) => !chatbot_token_in($t, array_flip($e['scope']))));
            $scoreQ = array_values(array_filter($qTokens, fn($t) => !chatbot_token_in($t, array_flip($e['scope']))));
        }
        $eSet = array_flip($eTokens);
        if ($eTokens && $scoreQ) {
            $matched = 0;
            foreach ($scoreQ as $t) {
                if (chatbot_token_in($t, $eSet)) {
                    $matched++;
                }
            }
            $coverage = $matched / count($scoreQ);           // how much of the question the entry covers
            $entryCoverage = $matched / count($eTokens);      // how much of the entry the question covers
            // two shared words out of a long entry is a coincidence ("offer" + "discount"), not a match
            $hasTopic = false;
            if ($matched === 2 && $entryCoverage < 0.4) {
                foreach ($scoreQ as $t) {
                    if (chatbot_token_in($t, $eSet) && in_array($t, CHATBOT_TOPIC_WORDS, true)) {
                        $hasTopic = true;   // "own" + "website": a question about a service, not a coincidence
                        break;
                    }
                }
            }
            if (($matched >= 2 && !($matched === 2 && $entryCoverage < 0.4 && !$hasTopic)) || (count($scoreQ) === 1 && $matched === 1 && count($eTokens) <= 2)) {
                $score = max($score, 0.6 * $coverage + 0.4 * $entryCoverage);
            }
        }
        $score *= $e['weight'] > 1 ? 1.05 : 1.0;
        if ($score > $bestScore) {
            $bestScore = $score;
            $best = $e;
        }
    }
    if ($best === null || $bestScore < 0.55) {
        return null;
    }
    // a question with a word the site never uses ("podcast") is only answered by a near-exact match
    if ($bestScore < 0.9) {
        require_once __DIR__ . '/chatbot-search.php';
        if (chatbot_unknown_tokens($qTokens)) {
            return null;
        }
    }
    return $best;
}

// ------------------------------------------------------------------ unanswered log

function chatbot_log_unanswered(string $question): void
{
    $question = trim((string) preg_replace('/\s+/u', ' ', strip_tags($question)));
    if ($question === '' || mb_strlen($question, 'UTF-8') < 4) {
        return;
    }
    // Never keep what looks like personal details typed into the question box.
    if (strpos($question, '@') !== false || preg_match('/\d[\d\s().+-]{6,}\d/', $question)) {
        return;
    }
    $question = mb_substr($question, 0, 255, 'UTF-8');
    $norm = mb_substr(implode(' ', chatbot_tokens($question)) ?: strtolower($question), 0, 190, 'UTF-8');
    $pdo = seo_db();
    if (!$pdo || !chatbot_kb_ensure_tables($pdo)) {
        return;
    }
    try {
        $open = (int) $pdo->query("SELECT COUNT(*) FROM chat_unanswered WHERE status = 'open'")->fetchColumn();
        $stmt = $pdo->prepare('SELECT id FROM chat_unanswered WHERE question_norm = ?');
        $stmt->execute([$norm]);
        $id = $stmt->fetchColumn();
        if ($id) {
            $pdo->prepare("UPDATE chat_unanswered SET hits = hits + 1, last_seen_at = NOW(), status = 'open' WHERE id = ?")->execute([$id]);
        } elseif ($open < 500) {
            $pdo->prepare('INSERT INTO chat_unanswered (question_norm, question, first_seen_at, last_seen_at) VALUES (?, ?, NOW(), NOW())')->execute([$norm, $question]);
        }
    } catch (Throwable $e) {
        // logging must never break the chat
    }
}
