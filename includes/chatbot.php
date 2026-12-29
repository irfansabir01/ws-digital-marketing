<?php
// Content and lead handling for the site's chat assistant (js/chatbot.js, widget markup
// in includes/chatbot-widget.php, form endpoint chat-lead.php).
//
// It is a rule-based assistant, not an AI: every answer below is text that is already
// on the site (the services on the homepage, the plans on /pricing, the questions on
// /faq), shown as it is written there. It never states a price, a guarantee or a
// timeline of its own -- anything it cannot answer from that text it hands over to the
// team ("Get a free growth plan" form, phone, email, WhatsApp).

require_once __DIR__ . '/enquiries.php';
require_once __DIR__ . '/chatbot-kb.php';

// [name, description (homepage wording), page]
function chatbot_services(): array
{
    return [
        ['Search Engine Optimisation', 'Improve your visibility in Google Search and Maps with technical improvements, useful content and local optimisation that help relevant customers find your business.', '/seo'],
        ['Ecommerce', 'Build or improve your Shopify or WooCommerce store with clear product information, organised collections and a straightforward shopping experience from browsing to checkout.', '/ecommerce'],
        ['Website Design & Development', 'Fast, mobile-friendly websites with clear navigation and practical features that make it easier for customers to enquire, book a service or buy.', '/website-development'],
        ['Social Media Marketing', 'Keep your social channels active with planned content, consistent posting and community engagement that help customers understand and connect with your business.', '/social-media'],
        ['Paid Advertising', 'Reach relevant customers through Google Ads and paid social campaigns, with ongoing testing and reporting focused on enquiries, purchases and advertising costs.', '/ppc-advertising'],
        ['Graphic Design', 'Create a consistent business identity with logo design, social media graphics, advertising creative and marketing materials that reflect your brand across every channel.', '/graphic-design'],
        ['Content Writing', 'Clear website copy, product descriptions and blog articles shaped around customer questions, helping people understand your services and supporting your visibility in search.', '/content-writing'],
    ];
}

// Plans and the plan footnote, word for word from /pricing.
function chatbot_pricing(): array
{
    return [
        'intro' => 'We offer three plans: Starter, Growth and Scale. Every engagement is scoped around your goals and budget.',
        'plans' => [
            ['Starter', 'For small businesses ready to establish a real online presence.'],
            ['Growth', 'For businesses ready to scale with multiple channels working together.'],
            ['Scale', 'For established brands needing a full-funnel growth engine.'],
        ],
        'note' => 'All plans exclude ad spend and are billed monthly with no lock-in contracts. Get in touch for a tailored quote based on your goals.',
        'page' => '/pricing',
    ];
}

// The questions and answers of /faq, read from that page so the two always match.
function chatbot_faqs(): array
{
    $src = @file_get_contents(__DIR__ . '/../faq.php');
    $out = [];
    if ($src !== false && preg_match_all('#<details class="faq' . '-item"[^>]*>\s*<summary>(.*?)</summary>\s*<p>(.*?)</p>\s*</details>#s', $src, $m, PREG_SET_ORDER)) {
        foreach ($m as $x) {
            $out[] = [
                trim(html_entity_decode(strip_tags($x[1]), ENT_QUOTES, 'UTF-8')),
                trim(html_entity_decode(strip_tags($x[2]), ENT_QUOTES, 'UTF-8')),
            ];
        }
    }
    return $out;
}

// Everything the widget needs, as the JSON the script reads.
function chatbot_config(): array
{
    return [
        'services' => array_map(fn($s) => ['name' => $s[0], 'text' => $s[1], 'page' => $s[2]], chatbot_services()),
        'pricing' => chatbot_pricing(),
        // the /faq questions, then any Q&A marked "show as a button" in admin -> Chatbot Q&A
        'faqs' => array_merge(
            array_map(fn($f) => ['q' => $f[0], 'a' => $f[1]], chatbot_faqs()),
            array_map(
                fn($r) => ['q' => $r['question'], 'a' => chatbot_plain((string) $r['answer'], 1500), 'link' => $r['link_url'] !== '' ? [$r['link_label'] !== '' ? $r['link_label'] : 'Read more', $r['link_url']] : null],
                array_values(array_filter(chatbot_admin_qas(), fn($r) => (int) $r['show_in_menu'] === 1))
            )
        ),
        'askEndpoint' => '/chat-answer',
        'phone' => '+61 403 889 630',
        'phoneHref' => 'tel:+61403889630',
        'whatsapp' => 'https://wa.me/61403889630',
        'email' => 'info@wsdigitalmarketing.com.au',
        'response' => 'We typically respond within 2 business hours.',
        'endpoint' => '/chat-lead',
    ];
}

// Saves a chat enquiry (admin -> Enquiries, source "chatbot"), emails the team the same
// way the contact form does, and sends the visitor the automatic reply.
// Returns [ok, message]. $d keys: name, email, phone, service, message, page.
function chatbot_handle_lead(array $d): array
{
    $clean = function ($v, int $max) {
        $v = preg_replace('/[\r\n\x00-\x1F\x7F]/', ' ', (string) $v);
        $v = trim(strip_tags($v));
        return function_exists('mb_substr') ? mb_substr($v, 0, $max) : substr($v, 0, $max);
    };
    $name = $clean($d['name'] ?? '', 150);
    $email = filter_var($clean($d['email'] ?? '', 190), FILTER_SANITIZE_EMAIL);
    $phone = $clean($d['phone'] ?? '', 60);
    $service = $clean($d['service'] ?? '', 150);
    $message = $clean($d['message'] ?? '', 2000);
    $page = (string) ($d['page'] ?? '/');
    $page = ($page !== '' && $page[0] === '/' && strpos($page, '//') !== 0) ? $clean($page, 255) : '/';

    if ($name === '' || !filter_var($email, FILTER_VALIDATE_EMAIL)) {
        return [false, 'Please enter your name and a valid email address.'];
    }

    $pdo = seo_db();
    if ($pdo && enquiry_ensure_table($pdo)) {
        try {
            $n = $pdo->query("SELECT COUNT(*) FROM enquiries WHERE source = 'chatbot' AND created_at > (NOW() - INTERVAL 10 MINUTE)")->fetchColumn();
            if ((int) $n >= 20) {
                return [false, 'Sorry, we are getting a lot of messages right now. Please call us on +61 403 889 630 or email info@wsdigitalmarketing.com.au.'];
            }
        } catch (Throwable $e) {
            // counting is best-effort
        }
    }

    $text = $message !== '' ? $message : '(No message. Sent from the website chat and asked for a free growth plan / call back.)';
    $id = enquiry_save([
        'name' => $name, 'email' => $email, 'phone' => $phone, 'service' => $service,
        'plan' => '', 'source' => 'chatbot', 'page' => $page, 'message' => $text,
    ]);

    $body = "Name: $name\nEmail: $email\nPhone: $phone\nService Needed: $service\nPage: $page\nSource: website chat\n\nMessage:\n$text\n";
    $headers = "From: W&S Digital Marketing <info@wsdigitalmarketing.com.au>\r\n";
    $headers .= "Reply-To: $name <$email>\r\n";
    $headers .= 'X-Mailer: PHP/' . phpversion();
    $mailed = @mail('info@wsdigitalmarketing.com.au', 'New Growth Plan Request from ' . $name . ' (website chat)', $body, $headers);
    enquiry_mark_emailed($id, $mailed);
    if (!$mailed && !$id) {
        return [false, 'Something went wrong sending your message. Please call us on +61 403 889 630 or email info@wsdigitalmarketing.com.au.'];
    }
    enquiry_send_autoreply($id, $name, $email);
    return [true, 'Thank you! We have received your details. We typically respond within 2 business hours.'];
}
