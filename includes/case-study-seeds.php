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
        'appliance-repair-solutions' => [
            'name' => 'Appliance Repair Solutions',
            'slug' => 'appliance-repair-solutions',
            'tag' => 'Appliance Repairs',
            'image_path' => '/images/case-studies/appliance-repair-solutions-case-study.webp',
            'image_alt' => 'Appliance Repair Solutions, washing machine, dryer and oven repairs in Kellyville, Sydney',
            'meta_title' => 'Appliance Repair Solutions Case Study | WordPress, SEO & GMB',
            'meta_description' => 'How WS Digital Marketing built a WordPress website, completed an SEO audit and optimised the Google Business Profile for Appliance Repair Solutions in Kellyville, Sydney.',
            'no_suffix' => true,
            'summary' => <<<'SUMMARY_HTML'
<p>Appliance Repair Solutions is a Sydney business based in Kellyville that repairs washing machines, dryers and electric ovens, backed by a 2-year warranty and 24/7 phone support.</p>
<p>We delivered the full online presence for the business: a custom WordPress website built with Elementor, search engine optimisation, and Google Business Profile (GMB) optimisation. The website has dedicated pages for each service, individual brand pages, a service areas page, a gallery and an FAQ section, designed so customers can quickly find the right repair service and get in touch.</p>

<h3>How We Work</h3>
<p>Our team began with website development, planning the page structure around the services, brands and service areas the business covers, then building a responsive WordPress site with Elementor, including service pages, brand pages, a gallery, an FAQ section and clear contact options.</p>
<p>For SEO, we completed a full technical audit using Screaming Frog and Semrush, covering crawlability, indexing, canonical tags, redirects, sitemap, page titles, meta descriptions, heading structure, image alt text and internal links, and reviewed how service areas and local relevance can be strengthened, including LocalBusiness, Service and FAQ schema. For local visibility, we set up and optimised the Google Business Profile (GMB) so the business information, services and service areas are presented clearly and consistently with the website. Every issue and recommendation was grouped by priority so the work can be carried out in a clear order.</p>

<h3>Results &amp; Outcomes</h3>
<p>Appliance Repair Solutions now has a professional website, a clear SEO roadmap and an optimised Google Business Profile working together to support local visibility. The audit confirmed a well-organised foundation, including a single clear H1, structured H2 and H3 headings, a title and meta description covering the appliances, brands and warranty, canonical and robots tags, and internal links between service, brand and contact pages.</p>
<p>It also identified the next opportunities: LocalBusiness, Service and FAQ schema, dedicated suburb and region pages with unique content, and stronger internal links between services, brands and areas.</p>
SUMMARY_HTML,
            'services' => <<<'SERVICES_LIST'
Custom WordPress Website Development (Elementor)
Responsive, Mobile-Friendly Design
Service, Brand & Service Area Pages
Gallery, FAQ & Contact Enquiry Setup
Complete Technical SEO Audit (Semrush & Screaming Frog)
On-Page SEO (Titles, Meta Descriptions, Headings)
Indexing, Canonical Tags & Redirect Review
Image Alt Text & Internal Linking Review
Local SEO & Service Area Recommendations
Structured Data (Schema) Recommendations
Google Business Profile (GMB) Optimisation
Clear, Actionable SEO Roadmap
SERVICES_LIST,
        ],
        'detail-planet' => [
            'name' => 'Detail Planet',
            'slug' => 'detail-planet',
            'tag' => 'Ecommerce',
            'image_path' => '/images/case-studies/detail-planet-case-study.webp',
            'image_alt' => 'Detail Planet Shopify store selling professional car detailing products across Australia',
            'meta_title' => 'Detail Planet Case Study | Shopify SEO, Design & Meta Ads',
            'meta_description' => 'How WS Digital Marketing improved Detail Planet\'s Shopify store with a technical SEO audit, category and product page optimisation, a design upgrade and Meta Ads.',
            'no_suffix' => true,
            // If a Detail Planet case study already exists with no write-up, fill it in.
            'fill_if_empty' => true,
            'summary' => <<<'SUMMARY_HTML'
<p>Detail Planet is a Sydney-based online retailer of professional car detailing products, shipping across Australia. The store covers Exterior, Interior, Wheels and Tyres, Coatings, Polishing, and Tools and Accessories, with products from around 30 brands.</p>
<p>Our work with Detail Planet spans technical SEO, a redesign of the store's category pages, product page optimisation, a wider design upgrade of the Shopify storefront, and paid advertising on Meta. Together, these services make the store easier to find, easier to browse and ready to turn visitors into customers.</p>

<h3>How We Work</h3>
<p>We started with a complete technical SEO audit, crawling the whole store with Screaming Frog and running a full site audit in Semrush to see the website the way a search engine does. We reviewed crawlability, indexing, canonical tags, redirects, sitemap coverage, page titles, meta descriptions, heading structure, image alt text, internal linking and structured data.</p>
<p>The findings then guided the design and content work. We retouched the category pages so each category has a clear layout, easy navigation and its own targeted content, and we optimised the product pages with a dedicated primary keyword, a matching product name and URL, clear descriptions, related long-tail keywords and FAQs. Alongside this, we upgraded the overall design of the store so the shopping experience is cleaner, more consistent and works well on mobile.</p>
<p>In parallel, we run Meta ads for the store, with Australia as the target market and the goal of generating sales. We test video creatives to find the winning products first, then scale what works.</p>

<h3>Results &amp; Outcomes</h3>
<p>Detail Planet now has a store built on a clear technical SEO foundation, with category and product pages that are structured around specific keywords and a design that guides customers from browsing to purchase. The audit confirmed a solid base, including defined page titles, meta descriptions, canonical tags and social sharing tags, and highlighted further opportunities such as product and breadcrumb schema and more descriptive image alt text.</p>
<p>With SEO, design and Meta advertising working together, the business has a joined-up approach to organic visibility and paid sales activity.</p>
SUMMARY_HTML,
            'services' => <<<'SERVICES_LIST'
Complete Technical SEO Audit (Semrush & Screaming Frog)
Full Website Crawl & Site Structure Review
Indexing, Canonical Tags & Redirect Review
Category Page Retouch & Redesign
Category Page Content & Keyword Targeting
Product Page Optimisation (Keyword, Title, URL, Description)
Product FAQs & Long-Tail Keyword Additions
Storefront Design Upgrade
Mobile-Friendly Shopping Experience
Image Alt Text & Internal Linking Improvements
Structured Data (Schema) Recommendations
Meta Ads Management (Sales Campaigns, Video Creative Testing)
SERVICES_LIST,
        ],
        'brisbane-islamic-centre' => [
            'name' => 'Brisbane Islamic Centre',
            'slug' => 'brisbane-islamic-centre',
            'tag' => 'Community & Not-for-Profit',
            'image_path' => '/images/case-studies/brisbane-islamic-centre-case-study.webp',
            'image_alt' => 'Brisbane Islamic Centre and Sukoon Village website redesign',
            'meta_title' => 'Brisbane Islamic Centre Case Study | Website Redesign – WS Digital',
            'meta_description' => 'How WS Digital Marketing redesigned and rebuilt the Brisbane Islamic Centre and Sukoon Village website with clear, audience-focused journeys.',
            'no_suffix' => true,
            'summary' => <<<'SUMMARY_HTML'
<p>Brisbane Islamic Centre (BIC) is a registered charity building a masjid and community complex at Eight Mile Plains in Brisbane's south. The same site will also hold Sukoon Village, a seniors living and aged care community with an Islamic ethos. Two large projects with different audiences sat under one name, and the old website struggled to present both clearly.</p>
<p>WS Digital Marketing redesigned and rebuilt the website from the ground up. The new site opens with a clear choice between the two projects. Worshippers, donors, families and future residents can each go straight to the information they need. Each project has its own space, with its own message and calls to action, while both stay under the trusted BIC identity.</p>

<h3>How We Work</h3>
<p>We began by mapping who visits the site and why. Community members want updates on the masjid. Supporters want to see progress and know how to help. Families want details about Sukoon Village for their parents. These groups needed different journeys, so we planned the site structure around them rather than around a single generic homepage.</p>
<p>We then designed a modern, respectful look that reflects the centre's purpose and the calm meaning of the word “Sukoon”. During development, we focused on mobile layouts, fast loading, clear navigation and simple enquiry paths. We also built the site so the BIC team can update content as construction moves forward.</p>

<h3>Results &amp; Outcomes</h3>
<p>BIC now has a clean, modern website that presents the Brisbane Islamic Centre and Sukoon Village as two clear projects under one organisation. Visitors land on the right section in one click, and the content for each audience is easier to find and understand.</p>
<p>The site works well on desktop, tablet and mobile, and it gives the organisation a credible online home to share progress, build community support and take enquiries. Its flexible structure means new pages, project updates and features can be added as both developments grow.</p>
SUMMARY_HTML,
            'services' => <<<'SERVICES_LIST'
Complete Website Redesign
Custom Website Development
Dual-Project Site Architecture
Audience-Based User Journeys
Modern, Respectful Visual Design
Mobile-Responsive Layouts
Clear Navigation & Page Structure
Enquiry & Contact Forms
Speed & Performance Optimisation
Search-Friendly Website Structure
Easy Content Management for the Team
Scalable Platform for Future Growth
SERVICES_LIST,
        ],
        'scarlet-homes' => [
            'name' => 'Scarlet Homes',
            'slug' => 'scarlet-homes',
            'tag' => 'Home Building',
            'image_path' => '/images/case-studies/scarlet-homes-case-study.webp',
            'image_alt' => 'Scarlet Homes, custom home builder in Hornsby, Sydney',
            'meta_title' => 'Scarlet Homes Case Study | SEO for a Sydney Home Builder – WS Digital',
            'meta_description' => 'How WS Digital Marketing built a search marketing strategy for Scarlet Homes, a Hornsby custom home builder, to grow local visibility and quality enquiries.',
            'no_suffix' => true,
            'summary' => <<<'SUMMARY_HTML'
<p>Scarlet Homes is a Sydney custom home builder based in Hornsby, specialising in single and double-storey homes with granny flats, duplex construction and knockdown rebuilds. The objective of this project was to build a strong online presence that helps homeowners across Hornsby and greater Sydney find Scarlet Homes, understand its services and get in touch with confidence.</p>
<p>A professional search marketing strategy was developed to strengthen the Scarlet Homes brand online, increase visibility and generate quality enquiries from homeowners planning their next build.</p>

<h3>How We Work</h3>
<p>Our team works closely with Scarlet Homes to understand its builds, its customers and the suburbs it serves. Each service, from duplexes to knockdown rebuilds and granny flats, is presented clearly so homeowners can quickly find the right build for their family and their block.</p>
<p>Special attention is given to local visibility, mobile experience and a clear path from first visit to enquiry, so homeowners can easily explore the builds on offer and get in touch on any device.</p>
<p>The project combines search best practices with a consistent, results-focused approach to support long-term growth for Scarlet Homes.</p>

<h3>Results &amp; Outcomes</h3>
<p>The project gives Scarlet Homes a professional, trusted online presence that reflects the quality of its homes. Stronger visibility helps more homeowners discover the business, feel confident in the brand and take the next step towards their new home.</p>
<p>By combining search expertise with a focus on quality leads, the website serves as a reliable platform for business growth. Live results are shown below and updated as the project progresses.</p>
SUMMARY_HTML,
            'services' => <<<'SERVICES_LIST'
Custom SEO Strategy for a Sydney Home Builder
Local Search Visibility Across Hornsby & Sydney
Clear Service Pages for Every Build Type
Strong Presence in AI Search Results
Optimised Local Business Listing
Lead-Focused User Journey
Ongoing Performance Tracking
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
            if ((int) $exists->fetchColumn() && !empty($s['fill_if_empty'])) {
                // Already there: only fill in the write-up when it has none yet.
                $blank = $pdo->prepare("SELECT COUNT(*) FROM case_studies WHERE slug = ? AND TRIM(IFNULL(summary, '')) = ''");
                $blank->execute([$s['slug']]);
                if ((int) $blank->fetchColumn()) {
                    $pdo->prepare('UPDATE case_studies SET summary = ?, services = ?, tag = IF(TRIM(IFNULL(tag, \'\')) = \'\', ?, tag) WHERE slug = ?')
                        ->execute([$s['summary'], $s['services'], $s['tag'], $s['slug']]);
                    try {
                        $pdo->prepare('UPDATE case_studies SET meta_title = IF(TRIM(IFNULL(meta_title, \'\')) = \'\', ?, meta_title), meta_description = IF(TRIM(IFNULL(meta_description, \'\')) = \'\', ?, meta_description) WHERE slug = ?')
                            ->execute([$s['meta_title'], $s['meta_description'], $s['slug']]);
                    } catch (PDOException $e) {
                    }
                    $added++;
                }
                $done[] = $key;
                continue;
            }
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
