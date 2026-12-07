-- Adds the All Out Detailing case study (website + SEO + Meta Ads + social media)
-- in the same layout as the other case studies: eyebrow "PROJECT RESULTS",
-- "What We Delivered", How We Work, Results & Outcomes and a 12-item services
-- list. URL: /case-studies/all-out-detailing
--
-- Safe to run more than once: the case study is added only if it is not there
-- yet, and every run then refreshes its text and SEO fields. Run it once and
-- make later edits in Admin -> Case Studies (a re-run would overwrite them).
--
-- FEATURED IMAGE: upload your image to /images/case-studies/ as
-- all-out-detailing-case-study.webp (hPanel File Manager), or open the case
-- study in Admin -> Case Studies -> Edit and use "Proof Image (upload)". Until
-- the image is there, the card and the page show no picture.
--
-- No results numbers were supplied, so there are no stat boxes yet; add them
-- (and Weekly Stats, Search Console / Business Profile data) in the admin later.
--
-- Run in Hostinger hPanel -> phpMyAdmin -> your site's database -> SQL tab
-- (paste the whole file, Go). The last line lists the case study if it worked.

SET NAMES utf8mb4;

INSERT INTO case_studies (name, slug, tag, image_path, image_alt, summary, services, has_data, period, stat1_value, stat1_label, stat2_value, stat2_label, stat3_value, stat3_label, stat4_value, stat4_label, display_order)
SELECT 'All Out Detailing', 'all-out-detailing', 'Automotive Services', '/images/case-studies/all-out-detailing-case-study.webp', 'All Out Detailing mobile car detailing service in Sydney', '<p>All Out Detailing is a mobile car detailing business that comes to customers across Sydney. Their detailers clean, correct and protect vehicles at the customer''s home or workplace. The quality of their work was already strong. What they lacked was a digital presence that matched it and brought in steady bookings from the right areas.</p>
<p>WS Digital Marketing became their full-service marketing partner. We built a new website designed to turn visitors into bookings, then put a growth system around it. SEO brings in people who are searching for detailing in their own suburb. Meta Ads reach car owners on Facebook and Instagram. Social media management keeps the brand active and trustworthy between bookings.</p>
<p>The result is one connected marketing setup. The website, search visibility, paid campaigns and social channels all work toward the same goal: more booked jobs across Sydney.</p>

<h3>How We Work</h3>
<p>We started by learning how the business runs: which services earn the most, which parts of Sydney they want more work from, and what makes a customer choose a mobile detailer over a car wash.</p>
<p>That research shaped everything after it. On the website, we planned a clear structure with a dedicated page for each service and each region, plus a Sydney hub page linking out to individual suburb pages. Every page targets its own keyword, so pages never compete with each other in Google.</p>
<p>For SEO, we handled technical setup, on-page optimisation, title and heading cleanup, and local search signals. Our Meta Ads campaigns target car owners in the service areas, using before-and-after creative that shows the real difference a detail makes. On social media, we plan and publish content that shows finished vehicles, explains services and keeps All Out Detailing visible to past and future customers.</p>

<h3>Results &amp; Outcomes</h3>
<p>All Out Detailing now has a fast, mobile-friendly website. Customers can see the full service range, check that their area is covered and send a booking enquiry in a few taps.</p>
<p>The site''s structure gives them a strong base to rank for “car detailing” searches across Sydney''s regions and suburbs. New suburb and service pages can be added without overlapping existing ones. Meta Ads bring a steady flow of local enquiries, and the social channels build the trust that helps people book with confidence.</p>
<p>The business now has one marketing system that works together, and it can scale into new suburbs and services as demand grows.</p>', 'Custom Website Design & Development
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
Ongoing Reporting & Growth Strategy', 1, '', '', '', '', '', '', '', '', '', (SELECT IFNULL(MAX(display_order), 0) + 1 FROM case_studies)
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM case_studies WHERE slug = 'all-out-detailing');

UPDATE case_studies SET
    name = 'All Out Detailing',
    tag = 'Automotive Services',
    image_path = '/images/case-studies/all-out-detailing-case-study.webp',
    image_alt = 'All Out Detailing mobile car detailing service in Sydney',
    summary = '<p>All Out Detailing is a mobile car detailing business that comes to customers across Sydney. Their detailers clean, correct and protect vehicles at the customer''s home or workplace. The quality of their work was already strong. What they lacked was a digital presence that matched it and brought in steady bookings from the right areas.</p>
<p>WS Digital Marketing became their full-service marketing partner. We built a new website designed to turn visitors into bookings, then put a growth system around it. SEO brings in people who are searching for detailing in their own suburb. Meta Ads reach car owners on Facebook and Instagram. Social media management keeps the brand active and trustworthy between bookings.</p>
<p>The result is one connected marketing setup. The website, search visibility, paid campaigns and social channels all work toward the same goal: more booked jobs across Sydney.</p>

<h3>How We Work</h3>
<p>We started by learning how the business runs: which services earn the most, which parts of Sydney they want more work from, and what makes a customer choose a mobile detailer over a car wash.</p>
<p>That research shaped everything after it. On the website, we planned a clear structure with a dedicated page for each service and each region, plus a Sydney hub page linking out to individual suburb pages. Every page targets its own keyword, so pages never compete with each other in Google.</p>
<p>For SEO, we handled technical setup, on-page optimisation, title and heading cleanup, and local search signals. Our Meta Ads campaigns target car owners in the service areas, using before-and-after creative that shows the real difference a detail makes. On social media, we plan and publish content that shows finished vehicles, explains services and keeps All Out Detailing visible to past and future customers.</p>

<h3>Results &amp; Outcomes</h3>
<p>All Out Detailing now has a fast, mobile-friendly website. Customers can see the full service range, check that their area is covered and send a booking enquiry in a few taps.</p>
<p>The site''s structure gives them a strong base to rank for “car detailing” searches across Sydney''s regions and suburbs. New suburb and service pages can be added without overlapping existing ones. Meta Ads bring a steady flow of local enquiries, and the social channels build the trust that helps people book with confidence.</p>
<p>The business now has one marketing system that works together, and it can scale into new suburbs and services as demand grows.</p>',
    services = 'Custom Website Design & Development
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
Ongoing Reporting & Growth Strategy',
    has_data = 1,
    meta_title = 'All Out Detailing Case Study | Web, SEO & Meta Ads – WS Digital',
    meta_description = 'How WS Digital Marketing built All Out Detailing''s website and grew their Sydney mobile car detailing business with SEO, Meta Ads and social media.'
WHERE slug = 'all-out-detailing';

-- Show the page title exactly as written, without the site-wide
-- " | W&S Digital Marketing" ending. Needs the SEO dashboard tables
-- (seo-dashboard-migration.sql). If that table does not exist this one statement
-- gives an error, but the case study above is already saved. To bring the ending
-- back, untick "Don't add the site name" for this page in Admin -> Pages SEO.
INSERT INTO page_seo (path, no_suffix) VALUES ('/case-studies/all-out-detailing', 1)
ON DUPLICATE KEY UPDATE no_suffix = 1;

SELECT id, name, slug, tag, display_order, meta_title FROM case_studies WHERE slug = 'all-out-detailing';
