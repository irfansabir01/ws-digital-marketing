<?php
// Enquiry tracker: every enquiry-form submission (the contact page and the
// "Ready To...?" CTA forms on every other page) is saved to the `enquiries`
// table so it can be followed up from admin -> Enquiries, not just emailed.
//
// Fail-safe: saving never breaks a form. If the database is unreachable or
// the table can't be created, enquiry_save() returns null and the form
// carries on exactly as before (the notification email is still sent).

require_once __DIR__ . '/seo.php';

// status key => label shown in admin
const ENQUIRY_STATUSES = [
    'new' => 'New',
    'contacted' => 'Contacted',
    'quoted' => 'Quoted',
    'won' => 'Won',
    'lost' => 'Lost',
    'spam' => 'Spam',
];

function enquiry_create_table_sql(): string
{
    return "CREATE TABLE IF NOT EXISTS enquiries (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    email VARCHAR(190) NOT NULL,
    phone VARCHAR(60) NOT NULL DEFAULT '',
    service VARCHAR(150) NOT NULL DEFAULT '',
    plan VARCHAR(50) NOT NULL DEFAULT '',
    source VARCHAR(40) NOT NULL DEFAULT '',
    page VARCHAR(255) NOT NULL DEFAULT '',
    message TEXT NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'new',
    notes TEXT NULL,
    deal_value DECIMAL(12,2) NULL,
    email_sent TINYINT(1) NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_status (status),
    INDEX idx_created (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4";
}

// Creates the table if it doesn't exist yet (no phpMyAdmin step needed).
// Returns false when the table can't be created or read.
function enquiry_ensure_table(PDO $pdo): bool
{
    static $ok = null;
    if ($ok !== null) {
        return $ok;
    }
    try {
        $pdo->exec(enquiry_create_table_sql());
    } catch (Throwable $e) {
        return $ok = false;
    }
    // Added later: whether the automatic "we received your enquiry" email went out.
    try {
        $has = $pdo->query("SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'enquiries' AND COLUMN_NAME = 'autoreply_sent'")->fetchColumn();
        if (!(int) $has) {
            $pdo->exec('ALTER TABLE enquiries ADD COLUMN autoreply_sent TINYINT(1) NOT NULL DEFAULT 0');
        }
    } catch (Throwable $e) {
        // the auto-reply simply stays off until the column can be added
    }
    // Added later: A / B / C / UNSURE label from enquiry_classify().
    try {
        $has = $pdo->query("SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'enquiries' AND COLUMN_NAME = 'lead_class'")->fetchColumn();
        if (!(int) $has) {
            $pdo->exec("ALTER TABLE enquiries ADD COLUMN lead_class VARCHAR(10) NOT NULL DEFAULT ''");
        }
    } catch (Throwable $e) {
        // saving still works without the label
    }
    return $ok = true;
}

// Sorts an enquiry into one of four groups (rules only, no outside service):
//   A       a real customer asking for help               -> full auto-reply
//   B       a company selling something to us             -> short general reply
//   C       spam / phishing / bulk messaging              -> no reply, saved as Spam
//   UNSURE  too short, a job seeker, an existing client,
//           or anything else                              -> no reply, the team reads it
// Returns [class, reason]. Built from the examples in "WS chatbot training data".
function enquiry_classify(array $d): array
{
    $msg = trim((string) ($d['message'] ?? ''));
    $text = strtolower($msg . ' ' . (string) ($d['service'] ?? ''));
    $text = (string) preg_replace('/\s+/', ' ', $text);
    $words = (int) preg_match_all('/[\p{L}\p{N}\']+/u', $msg);

    // --- C: spam / phishing -------------------------------------------------
    $c = [
        '#(view|read)[- ]only access#', '#\bmcc\b#', '#manager account#',
        '#meta business (portfolio|manager|suite)#', '#business email address (of|associated|who)#',
        '#reply with the business email#', '#(send|grant|arrange) (you )?(view|read)[- ]only#',
        '#\b(telegram|whatsapp)\b.{0,60}\b(chat|contact|message)\b#', '#we use chat exclusively#',
        '#\bmillion messages\b#', '#up to [\d,]+ messages#', '#\bfree trial includes\b#',
        '#(account|password).{0,40}(suspend|expire|verify|confirm)#', '#(suspend|expire|verify|confirm).{0,40}(account|password)#',
        '#click here.{0,40}(confirm|verify|login|log in|password)#',
        '#\b(casino|crypto ?currency|bitcoin|forex|viagra|cialis|porn|escort|payday loan|loan approved)\b#',
    ];
    foreach ($c as $re) {
        if (preg_match($re, $text)) {
            return ['C', 'spam or phishing wording'];
        }
    }
    if (preg_match_all('#https?://|www\.#', $text) >= 4) {
        return ['C', 'many links'];
    }

    // --- B: someone selling to us ---------------------------------------------
    $pitch = [
        '#white[- ]?label#', '#guest post#', '#dofollow#', '#\bd[ar] ?\d{2}\b#', '#\bcommission\b#', '#\baffiliate\b#',
        '#referral (programme|program|fee|link)#', '#(partner|partnership) (with us|program|opportunit)#',
        '#(interested in|open to) partnering#', '#\bcontact form (marketing|submission)#', '#submitting your offer#',
        '#(buy|sell|selling|purchase) (verified |quality |seo |ppc )?leads#', '#(high[- ]quality|verified|quality).{0,40}leads#',
        '#leads (from|for) (your|specific)#', '#\b(14|7|30)[- ]day (free )?trial#', '#no credit card#', '#cancel anytime#',
        '#sell it under your#', '#under your (own )?(name|brand)#', '#we only take on a few#',
        '#(reply|just say|tell me|let me know).{0,25}(stop|not interested|delete your details)#',
        '#(won.t|will not|will stop).{0,20}(email|write|bother|contact) you (again|any ?more)#',
        '#developers? (available|for hire)#', '#(hire|hiring) (our )?(ai )?(engineers|developers)#', '#extend your (existing )?team#',
        '#(our|my) (platform|software|tool|app) (lets|helps|allows|checks)#', '#\bbacklink (monitor|mastery|checker)#',
        '#(i|we) (help|work with) (digital marketing |seo |marketing )?agencies#', '#\bfor your clients\b#',
        '#outreach (software|platform|through)#', '#not a client (inquiry|enquiry)#', '#submitted this contact form#',
        '#free (delivered messages|account)#', '#(book|schedule) a (quick |short )?demo#',
    ];
    foreach ($pitch as $re) {
        if (preg_match($re, $text)) {
            return ['B', 'sales pitch wording'];
        }
    }

    // --- UNSURE: needs a person ------------------------------------------------
    $needsPerson = [
        '#\b(resume|resum[eé]|curriculum vitae|cv|internship|job (opening|application)|are you hiring|vacanc\w*)\b#',
        '#\b(existing|current) (client|customer)#', '#\bmy (account|invoice|login|password)\b#',
        '#\b(website|site) is (down|broken|not working)#',
        '#\b(looking for|need|seeking|selecting) an? (digital marketing |advertising |marketing |full[- ]service )?agency#',
        '#\bsales representative\b#', '#\bagency partner\b#',
    ];
    foreach ($needsPerson as $re) {
        if (preg_match($re, $text)) {
            return ['UNSURE', 'needs a person to read it'];
        }
    }

    // --- A: a real customer ----------------------------------------------------
    $phone = (string) preg_replace('/\D+/', '', (string) ($d['phone'] ?? ''));
    if ($words === 0 || strpos($msg, '(No message') === 0) {
        // a form sent without text: a free-growth-plan request with a phone number is a real lead
        return strlen($phone) >= 8 ? ['A', 'growth plan request with a phone number'] : ['UNSURE', 'no message'];
    }
    if ($words < 5) {
        return ['UNSURE', 'very short message'];
    }
    $need = [
        '#\b(my|our) (own )?(business|company|website|site|shop|store|clinic|cafe|caf[eé]|restaurant|gym|salon|practice|brand|firm|page|profile)\b#',
        '#\b(small|local) business\b#', '#\bneed (more|a|an|help|someone)\b#',
        '#\b(can|could|would) (you|someone|your team)\b#', '#\bdo you (do|offer|have|provide)\b#',
        '#\b(how much|cost|price|pricing|quote|packages?|rates?|budget)\b#', '#\b(book|schedule|arrange) a (call|meeting|chat)\b#',
        '#\b(please )?(call|ring|phone|contact) me\b#', '#\b(i|we) (need|want|am looking|are looking|would like|\'d like)\b#',
        '#\b(do not|don.t|doesn.t|does not|not) (show|rank|appear|get)\b#',
    ];
    foreach ($need as $re) {
        if (preg_match($re, $text)) {
            return ['A', 'customer asking for help'];
        }
    }
    return ['UNSURE', 'could not tell'];
}

// Saves one enquiry. $d keys: name, email, phone, service, plan, source,
// page, message (already cleaned by the caller). Returns the new row id,
// the id of an identical enquiry sent in the last 2 minutes (double click /
// refresh), or null when it couldn't be saved.
function enquiry_save(array $d): ?int
{
    $pdo = seo_db();
    if (!$pdo || !enquiry_ensure_table($pdo)) {
        return null;
    }
    $cut = function ($v, int $max) {
        $v = (string) $v;
        return function_exists('mb_substr') ? mb_substr($v, 0, $max) : substr($v, 0, $max);
    };
    $row = [
        $cut($d['name'] ?? '', 150),
        $cut($d['email'] ?? '', 190),
        $cut($d['phone'] ?? '', 60),
        $cut($d['service'] ?? '', 150),
        $cut($d['plan'] ?? '', 50),
        $cut($d['source'] ?? '', 40),
        $cut($d['page'] ?? '', 255),
        $cut($d['message'] ?? '', 10000),
    ];
    try {
        $dupe = $pdo->prepare('SELECT id FROM enquiries WHERE email = ? AND message = ? AND created_at > (NOW() - INTERVAL 2 MINUTE) LIMIT 1');
        $dupe->execute([$row[1], $row[7]]);
        $existing = $dupe->fetchColumn();
        if ($existing) {
            return (int) $existing;
        }
        [$class] = enquiry_classify($d);
        try {
            $pdo->prepare('INSERT INTO enquiries (name, email, phone, service, plan, source, page, message, lead_class, status) VALUES (?,?,?,?,?,?,?,?,?,?)')
                ->execute(array_merge($row, [$class, $class === 'C' ? 'spam' : 'new']));
        } catch (Throwable $e) {
            // lead_class column missing: save without the label
            $pdo->prepare('INSERT INTO enquiries (name, email, phone, service, plan, source, page, message) VALUES (?,?,?,?,?,?,?,?)')
                ->execute($row);
        }
        return (int) $pdo->lastInsertId();
    } catch (Throwable $e) {
        return null;
    }
}

// Records whether the notification email for an enquiry went out, so a
// failed email is visible in admin instead of the lead being lost.
function enquiry_mark_emailed(?int $id, bool $sent): void
{
    $pdo = seo_db();
    if (!$id || !$pdo) {
        return;
    }
    try {
        $pdo->prepare('UPDATE enquiries SET email_sent = ? WHERE id = ?')->execute([$sent ? 1 : 0, $id]);
    } catch (Throwable $e) {
        // best-effort
    }
}


// Automatic "we received your enquiry" email to the person who filled in a form.
// Called by the contact page and the CTA forms right after the notification email
// to the team. Fail-safe like the rest of this file: a failure here never affects
// the form or the notification email.
//
// Abuse guards (a form that emails whatever address it is given can be misused):
//   * the email never repeats what the visitor typed apart from their first name;
//   * one auto-reply per enquiry, and none to an address that already got one in the
//     last hour;
//   * at most 30 auto-replies an hour across the whole site.
function enquiry_send_autoreply(?int $enquiryId, string $name, string $email): bool
{
    $pdo = seo_db();
    if (!$enquiryId || !$pdo || !filter_var($email, FILTER_VALIDATE_EMAIL) || !enquiry_ensure_table($pdo)) {
        return false;
    }
    try {
        $row = $pdo->prepare('SELECT autoreply_sent, lead_class FROM enquiries WHERE id = ?');
        $row->execute([$enquiryId]);
        $r = $row->fetch(PDO::FETCH_ASSOC);
        if (!$r || (int) $r['autoreply_sent'] === 1) {
            return false;
        }
        $class = (string) $r['lead_class'];
        // C (spam / phishing) and UNSURE get no automatic email: replying to spam only confirms
        // the address is live, and a person should read the unclear ones first.
        if ($class === 'C' || $class === 'UNSURE') {
            return false;
        }
        $recent = $pdo->prepare('SELECT COUNT(*) FROM enquiries WHERE email = ? AND autoreply_sent = 1 AND updated_at > (NOW() - INTERVAL 1 HOUR)');
        $recent->execute([$email]);
        if ((int) $recent->fetchColumn() > 0) {
            return false;
        }
        if ((int) $pdo->query('SELECT COUNT(*) FROM enquiries WHERE autoreply_sent = 1 AND updated_at > (NOW() - INTERVAL 1 HOUR)')->fetchColumn() >= 30) {
            return false;
        }
    } catch (Throwable $e) {
        return false;
    }

    $first = trim((string) preg_replace('/[^\p{L}\p{N}\' .\-]/u', '', strtok(trim($name), " \t")));
    $first = function_exists('mb_substr') ? mb_substr($first, 0, 40) : substr($first, 0, 40);
    $hello = $first !== '' ? 'Hi ' . $first . ',' : 'Hi,';

    if ($class === 'B') {
        // someone selling to us: a short, polite general reply that still leaves room if we misread it
        $subject = 'Your message to W&S Digital Marketing';
        $body = $hello . "\n\n"
            . "Thank you for getting in touch with W&S Digital Marketing. We have received your message.\n\n"
            . "We are not looking for outside services, white-label arrangements or partnerships at the moment, so we will not be taking this further. If that changes, we will be in touch.\n\n"
            . "If we have misread your message and you are a business looking for marketing help, please reply with a few details (what you sell, where, and your website) and we will take a look.\n\n"
            . "Kind regards,\n"
            . "W&S Digital Marketing\n"
            . "https://wsdigitalmarketing.com.au\n"
            . "info@wsdigitalmarketing.com.au\n";
    } else {
        $subject = 'We have received your enquiry - W&S Digital Marketing';
        $body = $hello . "\n\n"
            . "Thank you for contacting W&S Digital Marketing. We have received your enquiry and a member of our team will get back to you. "
            . "We typically respond within 2 business hours.\n\n"
            . "If your enquiry is urgent, you can call us on +61 403 889 630 or reply to this email.\n\n"
            . "Kind regards,\n"
            . "W&S Digital Marketing\n"
            . "https://wsdigitalmarketing.com.au\n"
            . "info@wsdigitalmarketing.com.au\n";
    }

    $headers = "From: W&S Digital Marketing <info@wsdigitalmarketing.com.au>\r\n";
    $headers .= "Reply-To: info@wsdigitalmarketing.com.au\r\n";
    $headers .= "Content-Type: text/plain; charset=UTF-8\r\n";
    $headers .= "Auto-Submitted: auto-replied\r\n";
    $headers .= 'X-Mailer: PHP/' . phpversion();

    $sent = @mail($email, $subject, $body, $headers);
    if ($sent) {
        try {
            $pdo->prepare('UPDATE enquiries SET autoreply_sent = 1 WHERE id = ?')->execute([$enquiryId]);
        } catch (Throwable $e) {
            // best-effort
        }
    }
    return $sent;
}
