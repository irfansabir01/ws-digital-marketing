<?php
// Case studies that are added to the site automatically the first time the admin
// Case Studies page (or the public Case Studies page) is opened after a deploy,
// so no database file has to be run by hand. Each one is added once: if it is
// deleted later in the admin it is NOT added back, and if a case study with the
// same address already exists it is left exactly as it is.
//
// To add another one, append an entry below with a new, unique 'key'.
// Featured images are uploaded separately (File Manager or Admin -> Case Studies
// -> Edit); until the file exists the card simply shows no picture.

function case_study_seeds(): array
{
    return [
        'quality-appliance-repairs' => [
            'name' => 'Quality Appliance Repairs',
            'slug' => 'quality-appliance-repairs',
            'tag' => 'Appliance Repairs',
            'image_path' => '/images/case-studies/quality-appliance-repairs-website-case-study.webp',
            'image_alt' => 'Quality Appliance Repairs, fridge and washing machine repairs Sydney',
            'meta_title' => 'Quality Appliance Repairs Case Study | WordPress & SEO',
            'meta_description' => 'See how WS Digital Marketing built an SEO-ready WordPress website for Quality Appliance Repairs, a Sydney fridge and washing machine repair business.',
            'no_suffix' => true,
            'summary' => <<<'SUMMARY_HTML'
<p>Quality Appliance Repairs is a Sydney domestic fridge, freezer and washing machine repair business based in Baulkham Hills, run by Peter, a refrigeration technician with 33 years in the trade. The business had the skills and the customer reviews, but it needed a website that showed that experience clearly and turned local searches into booked jobs.</p>
<p>We designed and built a custom website for appliance repairs across Greater Sydney. Every page was planned around what people actually search when an appliance breaks down, from "washing machine not draining" to "washing machine repairs near me". The result is a fast, mobile-friendly site with clear service pages, brand and area pages, upfront trust signals and a booking path that takes customers from search to repair request in a few taps.</p>

<h3>How We Work</h3>
<p>We started with discovery. We sat down with Peter to understand the jobs he does most, the brands he repairs, the suburbs he covers and the questions customers ask on the phone. That gave us a real picture of search intent instead of a generic keyword list.</p>
<p>From there we mapped a site structure built for local SEO. Fridge repairs and washing machine repairs each got their own service hub, supported by dedicated fault pages (not draining, not spinning, leaking, door seal, door lock and bearing replacement) and front loader and top loader pages. We added brand menus for Samsung, LG, Bosch, Fisher &amp; Paykel, Westinghouse, Electrolux and more, plus service area pages grouped by region: Parramatta and Western Sydney, the Hills District, the Inner West, the North Shore and Ryde, South West Sydney, and the Eastern Suburbs and CBD.</p>
<p>On the homepage we placed a booking form near the top, followed by trust badges for the ARC licence, 12-month parts and labour warranty, written upfront quotes and same-day service where available. We wrote helpful content that explains how repairs work, what happens if a job can't be finished on the first visit, and answers common questions such as repair versus replace. We also launched a blog with in-depth troubleshooting guides on washing machine problems, written in plain Australian English, to build topical authority and capture problem-based searches. Google Site Kit was connected so traffic and search performance can be tracked from day one.</p>

<h3>Results &amp; Outcomes</h3>
<p>Quality Appliance Repairs now has a professional, search-friendly website that reflects the quality of its work. Customers can find the exact repair they need, see which brands and suburbs are covered, check licences and warranty details, and book a technician without hunting through the site.</p>
<p>The clear structure of service hubs, fault pages, brand pages and area pages gives Google a strong understanding of what the business does and where it works. This sets up a solid foundation for local search, Google Maps visibility and AI search answers. Real customer reviews, Peter's experience and transparent policies are front and centre, which builds trust before the phone even rings. The site is fully responsive, quick to load and easy for the business to update as it grows into new services and suburbs.</p>
SUMMARY_HTML,
            'services' => <<<'SERVICES_LIST'
Custom Website Design
Local SEO for Quality Appliance Repairs
Search Intent and Keyword Mapping
Fridge and Washing Machine Service Pages
Fault-Specific Repair Pages
Brand and Service Area Pages
Mobile-Friendly, Responsive Layout
Online Booking and Enquiry Forms
Trust Badges, Licensing and Warranty Sections
FAQ and Helpful Repair Content
SEO Blog and Troubleshooting Guides
Google Site Kit and Analytics Setup
SERVICES_LIST,
        ],
        'all-out-detailing' => [
            'name' => 'All Out Detailing',
            'slug' => 'all-out-detailing',
            'tag' => 'Automotive Services',
            'image_path' => '/images/case-studies/all-out-detailing-case-study.webp',
            'image_alt' => 'All Out Detailing mobile car detailing service in Sydney',
            'meta_title' => 'All Out Detailing Case Study | Web, SEO & Meta Ads – WS Digital',
            'meta_description' => 'How WS Digital Marketing built All Out Detailing\'s website and grew their Sydney mobile car detailing business with SEO, Meta Ads and social media.',
            'no_suffix' => true,
            'summary' => <<<'SUMMARY_HTML'
<p>All Out Detailing is a mobile car detailing business that comes to customers across Sydney. Their detailers clean, correct and protect vehicles at the customer's home or workplace. The quality of their work was already strong. What they lacked was a digital presence that matched it and brought in steady bookings from the right areas.</p>
<p>WS Digital Marketing became their full-service marketing partner. We built a new website designed to turn visitors into bookings, then put a growth system around it. SEO brings in people who are searching for detailing in their own suburb. Meta Ads reach car owners on Facebook and Instagram. Social media management keeps the brand active and trustworthy between bookings.</p>
<p>The result is one connected marketing setup. The website, search visibility, paid campaigns and social channels all work toward the same goal: more booked jobs across Sydney.</p>

<h3>How We Work</h3>
<p>We started by learning how the business runs: which services earn the most, which parts of Sydney they want more work from, and what makes a customer choose a mobile detailer over a car wash.</p>
<p>That research shaped everything after it. On the website, we planned a clear structure with a dedicated page for each service and each region, plus a Sydney hub page linking out to individual suburb pages. Every page targets its own keyword, so pages never compete with each other in Google.</p>
<p>For SEO, we handled technical setup, on-page optimisation, title and heading cleanup, and local search signals. Our Meta Ads campaigns target car owners in the service areas, using before-and-after creative that shows the real difference a detail makes. On social media, we plan and publish content that shows finished vehicles, explains services and keeps All Out Detailing visible to past and future customers.</p>

<h3>Results &amp; Outcomes</h3>
<p>All Out Detailing now has a fast, mobile-friendly website. Customers can see the full service range, check that their area is covered and send a booking enquiry in a few taps.</p>
<p>The site's structure gives them a strong base to rank for “car detailing” searches across Sydney's regions and suburbs. New suburb and service pages can be added without overlapping existing ones. Meta Ads bring a steady flow of local enquiries, and the social channels build the trust that helps people book with confidence.</p>
<p>The business now has one marketing system that works together, and it can scale into new suburbs and services as demand grows.</p>
SUMMARY_HTML,
            'services' => <<<'SERVICES_LIST'
Custom Website Design & Development
Mobile-First, Conversion-Focused Layout
Service & Location Page Architecture
Local SEO for Sydney Suburbs & Regions
Keyword Research & Page-Level Keyword Mapping
On-Page & Technical SEO
Meta Ads (Facebook & Instagram) Campaign Management
Before-and-After Ad Creative
Social Media Content & Management
Booking & Enquiry Form Integration
Speed & Performance Optimisation
Ongoing Reporting & Growth Strategy
SERVICES_LIST,
        ],
    ];
}

// Adds any seed that has not been added before. Returns how many were added.
// Fail-safe: any database problem just means nothing is added this time.
function ensure_case_study_seeds(PDO $pdo): int
{
    try {
        $pdo->exec('CREATE TABLE IF NOT EXISTS site_settings (
            setting_key VARCHAR(100) NOT NULL PRIMARY KEY,
            setting_value MEDIUMTEXT NULL,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4');
        $row = $pdo->query("SELECT setting_value FROM site_settings WHERE setting_key = 'case_seeds_done'")->fetchColumn();
        $done = array_filter(explode(',', (string) $row));
        $pending = array_diff(array_keys(case_study_seeds()), $done);
        if (!$pending) {
            return 0;
        }

        $added = 0;
        foreach ($pending as $key) {
            $s = case_study_seeds()[$key];
            $exists = $pdo->prepare('SELECT COUNT(*) FROM case_studies WHERE slug = ?');
            $exists->execute([$s['slug']]);
            if (!(int) $exists->fetchColumn()) {
                $order = (int) $pdo->query('SELECT IFNULL(MAX(display_order), 0) + 1 FROM case_studies')->fetchColumn();
                $pdo->prepare('INSERT INTO case_studies (name, slug, tag, image_path, image_alt, summary, services, has_data, period, stat1_value, stat1_label, stat2_value, stat2_label, stat3_value, stat3_label, stat4_value, stat4_label, display_order) VALUES (?, ?, ?, ?, ?, ?, ?, 1, \'\', \'\', \'\', \'\', \'\', \'\', \'\', \'\', \'\', ?)')
                    ->execute([$s['name'], $s['slug'], $s['tag'], $s['image_path'], $s['image_alt'], $s['summary'], $s['services'], $order]);
                try {
                    $pdo->prepare('UPDATE case_studies SET meta_title = ?, meta_description = ? WHERE slug = ?')->execute([$s['meta_title'], $s['meta_description'], $s['slug']]);
                } catch (PDOException $e) {
                    // SEO columns not there yet: the case study is still added
                }
                if (!empty($s['no_suffix'])) {
                    try {
                        $pdo->prepare('INSERT INTO page_seo (path, no_suffix) VALUES (?, 1) ON DUPLICATE KEY UPDATE no_suffix = 1')->execute(['/case-studies/' . $s['slug']]);
                    } catch (PDOException $e) {
                        // SEO dashboard tables not set up: the title just keeps the site ending
                    }
                }
                $added++;
            }
            $done[] = $key;
        }
        $pdo->prepare("INSERT INTO site_settings (setting_key, setting_value) VALUES ('case_seeds_done', ?) ON DUPLICATE KEY UPDATE setting_value = VALUES(setting_value)")
            ->execute([implode(',', array_unique($done))]);
        return $added;
    } catch (Throwable $e) {
        return 0;
    }
}
