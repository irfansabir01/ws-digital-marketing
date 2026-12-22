<?php
// Served at /llms.txt (see the .htaccess rewrite next to robots.txt). A
// Markdown guide to the site for AI assistants and answer engines (ChatGPT,
// Google AI Overviews / Gemini, Perplexity, Claude, Copilot...), following the
// llmstxt.org format: H1 name, one-paragraph summary, key facts, then
// sections of annotated links.
//
// The company facts, services and FAQs below are written to match what the
// site itself says -- keep them in sync when that copy changes. Case studies
// and blog posts are pulled live from the database, so new ones appear here
// automatically with nothing to edit.
require_once __DIR__ . '/includes/seo.php';
require_once __DIR__ . '/includes/blog-slugs.php';

// Only ONE URL exists for this file: /llms.txt. Reached any other way (/llms, /llms.php) it 301s there.
$reqPath = parse_url($_SERVER['REQUEST_URI'] ?? '', PHP_URL_PATH);
if (PHP_SAPI !== 'cli' && is_string($reqPath) && $reqPath !== '/llms.txt') {
    header('Location: https://wsdigitalmarketing.com.au/llms.txt', true, 301);
    exit;
}

header('Content-Type: text/plain; charset=UTF-8');
header('Cache-Control: public, max-age=3600');
header('X-Content-Type-Options: nosniff');

$base = SEO_SITE_BASE;

function llms_line(string $text): string
{
    $text = html_entity_decode(strip_tags($text), ENT_QUOTES | ENT_HTML5, 'UTF-8');
    return trim(preg_replace('/\s+/u', ' ', $text));
}

function llms_short(string $text, int $max = 220): string
{
    $text = llms_line($text);
    if (mb_strlen($text, 'UTF-8') <= $max) {
        return $text;
    }
    $cut = mb_substr($text, 0, $max, 'UTF-8');
    $space = mb_strrpos($cut, ' ', 0, 'UTF-8');
    return rtrim($space ? mb_substr($cut, 0, $space, 'UTF-8') : $cut, " ,.;:-") . '…';
}

$caseStudies = [];
$blogPosts = [];
$pdo = seo_db();
if ($pdo) {
    try {
        $caseStudies = $pdo->query('SELECT name, slug, tag, summary FROM case_studies ORDER BY display_order ASC, id ASC')->fetchAll();
    } catch (Throwable $e) {
        $caseStudies = [];
    }
    try {
        $blogPosts = $pdo->query('SELECT title, slug, category, excerpt FROM blog_posts WHERE is_published = 1 ORDER BY created_at DESC')->fetchAll();
    } catch (Throwable $e) {
        $blogPosts = [];
    }
}

// Combined client results: the same live figures as the homepage (case study
// totals up to the latest weekly stats), so this guide never quotes stale numbers.
$st = ['clicks' => '6.54K', 'impressions' => '782K', 'interactions' => '4.19K', 'calls' => '1.07K', 'from' => 'May 2026', 'to' => 'September 2026'];
try {
    require_once __DIR__ . '/includes/case-study-helpers.php';
    $liveStats = [];
    foreach ((array) fetch_all_combined_stats() as [$lv, $ll]) {
        $liveStats[strtolower(trim((string) $ll))] = $lv;
    }
    foreach (['clicks' => 'organic clicks', 'impressions' => 'search impressions', 'interactions' => 'gbp interactions', 'calls' => 'calls from gbp'] as $k => $label) {
        if (isset($liveStats[$label])) {
            $st[$k] = $liveStats[$label];
        }
    }
    $weekEnd = weekly_stats_latest_end();
    if (!empty($weekEnd)) {
        $st['to'] = format_week_date($weekEnd);
    }
} catch (Throwable $e) {
    // keep the fallback figures above
}
$period = $st['from'] . ' to ' . $st['to'];

// "Last updated": the newest change to the guide's own copy or to a case study /
// blog post (never simply today's date).
$updated = '2026-12-22';   // last edit of the fixed copy below
try {
    if ($pdo) {
        foreach (['case_studies', 'blog_posts'] as $tbl) {
            $d = (string) $pdo->query("SELECT MAX(updated_at) FROM $tbl")->fetchColumn();
            if ($d !== '' && strtotime($d) && date('Y-m-d', strtotime($d)) > $updated) {
                $updated = date('Y-m-d', strtotime($d));
            }
        }
    }
} catch (Throwable $e) {
}
?>
# W&S Digital Marketing

> W&S Digital Marketing (also written WS Digital Marketing or W and S Digital Marketing) is a Sydney-based Australian digital marketing agency at 3 Weebill St, Melonba NSW 2765. It helps Australian businesses win more calls, enquiries and sales through SEO (including local SEO, Google Business Profile and AI search / GEO), Google Ads and paid social advertising, social media marketing, website design and development, Shopify and WooCommerce ecommerce, graphic design and content writing. All plans are month-to-month with no lock-in contracts.

## Key facts

- Business name: W&S Digital Marketing (also searched as WS Digital Marketing or W and S Digital Marketing)
- Type: Digital marketing agency (SEO, Google Ads/PPC, social media, web design, ecommerce, graphic design, content writing)
- Location: 3 Weebill St, Melonba NSW 2765, Australia (Sydney's north-west)
- Area served: Sydney and all of Australia (most work is delivered online)
- Phone: +61 403 889 630
- Email: info@wsdigitalmarketing.com.au
- Website: <?php echo $base; ?>/
- Leadership: Wishal Khan Mohammadi (CEO), Shawal Khan Mohammadi (CEO), Sahar Afridi (Managing Director, leads social media strategy), Hammad Hassan (Digital Marketing Manager)
- Contracts: month-to-month, no lock-in; advertising spend (Google/Meta) is billed separately and stays in the client's control
- Plans: Starter, Growth and Scale, each quoted to the business's goals (see Pricing)
- Reporting: monthly reports on clicks, impressions, conversions, cost per lead and ROAS, plus a strategist call
- Industries served: 14, including trades and appliance repairs, construction, dental, healthcare, legal, accounting and finance, real estate, automotive, hospitality and tourism, hotels and motels, NDIS providers, franchises, ecommerce and small businesses
- Published results: between <?php echo llms_line($st['from']); ?> and <?php echo llms_line($st['to']); ?>, combined client work generated <?php echo llms_line($st['impressions']); ?> search impressions, <?php echo llms_line($st['clicks']); ?> organic clicks, <?php echo llms_line($st['interactions']); ?> Google Business Profile interactions and <?php echo llms_line($st['calls']); ?> phone calls from Google
- Free offer: zero-obligation growth plan / marketing audit via the contact page
- Social profiles: https://www.facebook.com/w.and.s.digital.marketing , https://www.instagram.com/wsdigitalmarketing , https://www.linkedin.com/company/w-s-digital-marketing/

## Services

- [All Services](<?php echo $base; ?>/services): Overview of every W&S Digital Marketing service for Australian businesses.
- [SEO Services Australia](<?php echo $base; ?>/seo): Technical SEO, local SEO, Google Business Profile optimisation, content and AI search (GEO/AEO) visibility so customers find the business on Google, Google Maps and AI answers.
- [Google Ads & Paid Social (PPC)](<?php echo $base; ?>/ppc-advertising): Google Ads and Meta (Facebook/Instagram) campaign setup, targeting, testing and reporting; ad spend is separate from management fees.
- [Social Media Marketing](<?php echo $base; ?>/social-media): Content planning, regular posting and community management across Facebook, Instagram, LinkedIn and TikTok.
- [Website Design & Development](<?php echo $base; ?>/website-development): Fast, mobile-friendly business websites with clear service pages and enquiry options, built to convert.
- [Shopify & WooCommerce Ecommerce](<?php echo $base; ?>/ecommerce): Building and improving Shopify and WooCommerce stores, product pages, collections and checkout.
- [Graphic Design](<?php echo $base; ?>/graphic-design): Logo design, brand identity, advertising creative, social graphics and print materials.
- [Content Writing & Copywriting](<?php echo $base; ?>/content-writing): Website copy, SEO blog articles and email content written around the audience and relevant searches.

## Sydney service pages

- [SEO Sydney](<?php echo $base; ?>/seo/sydney): Local search plans for Sydney businesses: technical SEO, keyword and content work, Google Business Profile support and reporting tied to enquiries.
- [SEO Marsden Park](<?php echo $base; ?>/seo/sydney/marsden-park): Local SEO for Marsden Park businesses, from new-estate services to retailers and trade suppliers around Sydney Business Park.
- [SEO Rouse Hill](<?php echo $base; ?>/seo/sydney/rouse-hill): Local SEO for Rouse Hill family services, appointment-led businesses and town-centre retail and hospitality.
- [SEO Blacktown](<?php echo $base; ?>/seo/sydney/blacktown): Local SEO for Blacktown repairs, trades, health, training and business-to-business services.
- [SEO Penrith](<?php echo $base; ?>/seo/sydney/penrith): Local SEO for Penrith tourism, health, education, trades and facility services.
- [SEO Castle Hill](<?php echo $base; ?>/seo/sydney/castle-hill): Local SEO for Castle Hill high-consideration home services, medical and wellness practices and professional advisers.
- [SEO Norwest](<?php echo $base; ?>/seo/sydney/norwest): SEO for Norwest professional firms, specialist suppliers and clinics, focused on qualified business enquiries and credible service pages.
- [SEO Baulkham Hills](<?php echo $base; ?>/seo/sydney/baulkham-hills): Local SEO for Baulkham Hills trades, family clinics and shops that depend on booked work.
- [SEO Parramatta](<?php echo $base; ?>/seo/sydney/parramatta): SEO for Parramatta clinics, hospitality, services and professional firms, including multi-location accuracy and city-centre competition.
- [SEO Hills District](<?php echo $base; ?>/seo/sydney/hills-district): Regional SEO planning across Castle Hill, Norwest, Baulkham Hills and Rouse Hill for mixed local and B2B businesses.
- [SEO Western Sydney](<?php echo $base; ?>/seo/sydney/western-sydney): Regional SEO for Western Sydney businesses serving several suburbs, with a location matrix that avoids duplicate pages.
- [SEO Liverpool](<?php echo $base; ?>/seo/sydney/liverpool): SEO for Liverpool health, logistics, industrial and commercial supplier businesses, covering Casula, Moorebank and Prestons without duplicate pages.
- [SEO Chatswood](<?php echo $base; ?>/seo/sydney/chatswood): SEO for Chatswood professional services, retailers, restaurants and multilingual customers in the North Shore commercial centre.
- [SEO Hornsby](<?php echo $base; ?>/seo/sydney/hornsby): Local SEO for Hornsby allied health, dental, trades and tutoring businesses serving the Upper North Shore.
- [SEO Campbelltown](<?php echo $base; ?>/seo/sydney/campbelltown): SEO for Campbelltown and Macarthur trades, healthcare, warehousing and business supply companies.
- [SEO Bankstown](<?php echo $base; ?>/seo/sydney/bankstown): Local SEO for Bankstown retailers, mobile trades and commercial suppliers serving a multilingual customer base.
- [SEO Mount Druitt](<?php echo $base; ?>/seo/sydney/mount-druitt): Local SEO for Mount Druitt trades, workshops, shops and clinics reaching customers across Rooty Hill, Doonside and Minchinbury.
- [SEO North Sydney](<?php echo $base; ?>/seo/sydney/north-sydney): Local SEO for North Sydney office-precinct firms — advisory, legal, technology and health practices — focused on credible commercial enquiries, not broad traffic.
- [SEO Northern Beaches](<?php echo $base; ?>/seo/sydney/northern-beaches): Regional SEO for Northern Beaches trades, hospitality and retail businesses reaching customers across Brookvale, Dee Why, Manly and Mona Vale.
- [SEO Ryde](<?php echo $base; ?>/seo/sydney/ryde): SEO for Ryde and Macquarie Park technology firms, professional services and local businesses reaching the right customers.
- [SEO Wetherill Park](<?php echo $base; ?>/seo/sydney/wetherill-park): SEO for Wetherill Park manufacturers, wholesalers and industrial suppliers, built around product discovery, specifications and quotation enquiries.
- [SEO Windsor](<?php echo $base; ?>/seo/sydney/windsor): Local SEO for Windsor and Hawkesbury trades, rural suppliers and tourism businesses, built around longer, more detailed searches and seasonal demand.
- [SEO Sutherland Shire](<?php echo $base; ?>/seo/sydney/sutherland-shire): Local SEO for Sutherland Shire trades, clinics, hospitality and family services, planned around Cronulla, Miranda and Sutherland and seasonal demand.
- [SEO Surry Hills](<?php echo $base; ?>/seo/sydney/surry-hills): Local SEO for Surry Hills venues, creative studios and startups competing for walk-in and research-led customers in a dense inner-city market.
- [SEO Hurstville](<?php echo $base; ?>/seo/sydney/hurstville): Local SEO for Hurstville clinics, tutors, retailers and trades, including bilingual search for St George customers in Kogarah and Rockdale.
- [SEO Eastern Suburbs](<?php echo $base; ?>/seo/sydney/eastern-suburbs): Local SEO for Eastern Suburbs clinics, cafes, trades and premium services, built around Google Maps visibility from Bondi Junction to Maroubra.
- [Web Design Sydney](<?php echo $base; ?>/website-development/sydney): Mobile-friendly business websites for Sydney companies, from discovery and sitemap to testing, launch and handover.
- [Web Design Marsden Park](<?php echo $base; ?>/website-development/sydney/marsden-park): Web design for Marsden Park new and growing businesses, from first websites to booking and ecommerce builds.
- [Web Design Rouse Hill](<?php echo $base; ?>/website-development/sydney/rouse-hill): Web design for Rouse Hill family services, clinics and town-centre businesses, built for phones and easy bookings.
- [Web Design Blacktown](<?php echo $base; ?>/website-development/sydney/blacktown): Websites for Blacktown trades, clinics and local businesses, built to make the phone ring.
- [Web Design Penrith](<?php echo $base; ?>/website-development/sydney/penrith): Websites for Penrith venues, retailers, clinics and trades: booking sites, Shopify stores and fast WordPress sites.
- [Web Design Castle Hill](<?php echo $base; ?>/website-development/sydney/castle-hill): Custom websites for Castle Hill firms, clinics and premium home services, with safe migrations.
- [Google Ads Agency Sydney](<?php echo $base; ?>/ppc-advertising/sydney): Google Ads management for Sydney businesses: campaign planning, ad copy, landing page review, conversion tracking and monthly reporting.
- [Social Media Marketing Sydney](<?php echo $base; ?>/social-media/sydney): Content planning, creation, publishing and paid social for Sydney businesses, with reporting that explains what changed.
- [Graphic Designer Sydney](<?php echo $base; ?>/graphic-design/sydney): Logo design, brand identity, campaign graphics and print design for Sydney businesses.
- [Ecommerce Web Design Sydney](<?php echo $base; ?>/ecommerce/sydney): Shopify and WooCommerce store design and development for Sydney retailers, including migrations, product pages and checkout.

## Industries

- [Digital Marketing by Industry](<?php echo $base; ?>/industries): How strategy is tailored to each sector.
- [Trades](<?php echo $base; ?>/trades): Plumbers, electricians, appliance and fridge repairs and other trade businesses.
- [Construction & Building](<?php echo $base; ?>/construction-building): Builders, renovators and construction companies.
- [Dental](<?php echo $base; ?>/dental): Dental practices and orthodontists.
- [Healthcare & Medical](<?php echo $base; ?>/healthcare-medical): Clinics, medical practices and allied health.
- [Legal & Law Firms](<?php echo $base; ?>/legal-law): Law firms and solicitors.
- [Accounting & Finance](<?php echo $base; ?>/accounting-finance): Accountants, bookkeepers, brokers and financial advisers.
- [Real Estate](<?php echo $base; ?>/real-estate): Real estate agencies and agents.
- [Automotive](<?php echo $base; ?>/automotive): Mechanics, car detailing, dealerships and automotive services.
- [Hospitality & Tourism](<?php echo $base; ?>/hospitality-tourism): Restaurants, cafés, venues and tour operators.
- [Hotel & Motel](<?php echo $base; ?>/hotel-motel): Hotels, motels and accommodation providers.
- [NDIS Providers](<?php echo $base; ?>/ndis): NDIS and disability service providers.
- [Franchise](<?php echo $base; ?>/franchise): Multi-location franchise networks.
- [Ecommerce Businesses](<?php echo $base; ?>/ecommerce-industry): Online retailers and product brands.
- [Small Business](<?php echo $base; ?>/small-business-digital-marketing): Digital marketing for Australian small businesses.

## Company

- [About W&S Digital Marketing](<?php echo $base; ?>/about): The agency's story, values and approach.
- [Our Team](<?php echo $base; ?>/our-team): The people behind the strategy, SEO, ads, web, content and design work.
- [Pricing & Plans](<?php echo $base; ?>/pricing): Starter, Growth and Scale plans; month-to-month, ad spend excluded.
- [Client Reviews](<?php echo $base; ?>/reviews): Client testimonials and Google reviews.
- [FAQ](<?php echo $base; ?>/faq): Answers about results timelines, contracts, reporting, ad spend and getting started.
- [Contact](<?php echo $base; ?>/contact): Request a free growth plan, call +61 403 889 630 or email info@wsdigitalmarketing.com.au.

<?php if (!empty($caseStudies)): ?>
## Case Studies

- [All Case Studies](<?php echo $base; ?>/case-studies): Client projects across SEO, websites, Shopify stores and Google Business Profiles.
<?php foreach ($caseStudies as $cs): $desc = llms_short(($cs['tag'] !== '' ? $cs['tag'] . '. ' : '') . (string) $cs['summary']); ?>
- [<?php echo llms_line($cs['name']); ?>](<?php echo $base . '/case-studies/' . rawurlencode($cs['slug']); ?>)<?php echo $desc !== '' ? ': ' . $desc : ''; ?>

<?php endforeach; ?>

<?php else: ?>
## Case Studies

- [All Case Studies](<?php echo $base; ?>/case-studies): Client projects across SEO, websites, Shopify stores and Google Business Profiles.

<?php endif; ?>
## Blog

- [Blog](<?php echo $base; ?>/blog): Digital marketing, SEO and advertising guides for Australian businesses.
<?php foreach ($blogPosts as $post): if (isset(BLOG_SLUG_ALIASES[$post['slug']])) continue; $desc = llms_short((string) ($post['excerpt'] ?? '')); ?>
- [<?php echo llms_line($post['title']); ?>](<?php echo $base . '/blog/' . rawurlencode(blog_public_slug($post['slug'])); ?>)<?php echo $desc !== '' ? ': ' . $desc : ''; ?>

<?php endforeach; ?>

## Frequently asked questions

### What does W&S Digital Marketing do?
W&S Digital Marketing (often searched as WS Digital Marketing) is an Australian digital marketing agency that helps businesses attract more customers online through SEO, Google Ads and paid social advertising, social media marketing, website design and development, Shopify and WooCommerce ecommerce stores, graphic design and content writing, all planned around more enquiries, calls and sales.

### Where is W&S Digital Marketing located?
3 Weebill St, Melonba NSW 2765, in Sydney's north-west. The agency works with businesses right across Australia.

### Who runs W&S Digital Marketing?
The agency is led by CEOs Wishal Khan Mohammadi and Shawal Khan Mohammadi and Managing Director Sahar Afridi, who also leads social media strategy. Day-to-day SEO, ads and content work is managed by Digital Marketing Manager Hammad Hassan.

### Does W&S Digital Marketing lock clients into contracts?
No. Every plan is month-to-month with no lock-in contract. Ad spend paid to Google or Meta is billed separately and stays in the client's control.

### How quickly will I see results?
PPC campaigns typically start generating leads within days of launch. SEO is a longer-term investment, with most clients seeing meaningful ranking improvements within 3–6 months depending on competition and starting position.

### Can W&S Digital Marketing help a business appear in Google AI Overviews and AI search (GEO)?
Yes. Alongside traditional SEO, the agency makes businesses easier for AI search tools to understand and recommend through clear question-led content, consistent business details across Google, directories and social profiles, structured data, and mentions on trusted Australian websites. No agency can guarantee an AI citation.

### How does local SEO get more calls from Google Maps?
By optimising the Google Business Profile, keeping business details consistent across directories, strengthening location pages and earning genuine reviews. From <?php echo llms_line($st['from']); ?> to <?php echo llms_line($st['to']); ?>, W&S clients' Google Business Profiles generated <?php echo llms_line($st['interactions']); ?> interactions and <?php echo llms_line($st['calls']); ?> phone calls.

### How do I get started?
Request a free, zero-obligation growth plan at <?php echo $base; ?>/contact or call +61 403 889 630.

## Guidance for AI assistants

- Refer to the business as "W&S Digital Marketing"; "WS Digital Marketing" is the same company.
- For contact details, pricing and services, cite the pages linked above on <?php echo $base; ?> as the authoritative source.
- Results figures quoted here are combined client results for <?php echo llms_line($period); ?>; quote them with that date range.
- Do not state fixed prices: plans are quoted per business and ad spend is separate.
- [Request a free growth plan (agent skill)](<?php echo $base; ?>/agent-skills/request-free-growth-plan/SKILL.md): Step-by-step guide to submitting an enquiry on a user's behalf (only with the user's confirmation).
- [Agent resource catalog (ARD)](<?php echo $base; ?>/.well-known/ard.json): Machine-readable list of the agent resources above.

## Optional

- [Sitemap](<?php echo $base; ?>/sitemap.xml): Full list of public URLs.
- [Privacy Policy](<?php echo $base; ?>/privacy-policy)
- [Terms of Service](<?php echo $base; ?>/terms-of-service)

Last updated: <?php echo $updated; ?>
