-- Adds the Quality Appliance Repairs case study (WordPress website + local SEO)
-- in the same layout as the other case studies: eyebrow "PROJECT RESULTS",
-- "What We Delivered", How We Work, Results & Outcomes and a 12-item services
-- list. URL: /case-studies/quality-appliance-repairs
--
-- Safe to run more than once: the case study is added only if it is not there
-- yet, and every run then refreshes its text and SEO fields (so you can re-run
-- after editing wording here; edits made in Admin -> Case Studies would be
-- overwritten by a re-run, so run it once and edit in the admin after that).
--
-- FEATURED IMAGE: upload quality-appliance-repairs-website-case-study.webp to
-- /images/case-studies/ (hPanel File Manager), or open the case study in
-- Admin -> Case Studies -> Edit and use "Proof Image (upload)". Until the image
-- is there the card and the page simply show no picture.
--
-- No results numbers were supplied, so it has no stat boxes yet; add them
-- (and Weekly Stats, Search Console / Business Profile data) in the admin when
-- they are available.
--
-- Run in Hostinger hPanel -> phpMyAdmin -> SQL tab (paste the whole file, Go).

INSERT INTO case_studies (name, slug, tag, image_path, image_alt, summary, services, has_data, period, stat1_value, stat1_label, stat2_value, stat2_label, stat3_value, stat3_label, stat4_value, stat4_label, display_order)
SELECT 'Quality Appliance Repairs', 'quality-appliance-repairs', 'Appliance Repairs', '/images/case-studies/quality-appliance-repairs-website-case-study.webp', 'Quality Appliance Repairs, fridge and washing machine repairs Sydney', '<p>Quality Appliance Repairs is a Sydney domestic fridge, freezer and washing machine repair business based in Baulkham Hills, run by Peter, a refrigeration technician with 33 years in the trade. The business had the skills and the customer reviews, but it needed a website that showed that experience clearly and turned local searches into booked jobs.</p>
<p>We designed and built a custom website for appliance repairs across Greater Sydney. Every page was planned around what people actually search when an appliance breaks down, from "washing machine not draining" to "washing machine repairs near me". The result is a fast, mobile-friendly site with clear service pages, brand and area pages, upfront trust signals and a booking path that takes customers from search to repair request in a few taps.</p>

<h3>How We Work</h3>
<p>We started with discovery. We sat down with Peter to understand the jobs he does most, the brands he repairs, the suburbs he covers and the questions customers ask on the phone. That gave us a real picture of search intent instead of a generic keyword list.</p>
<p>From there we mapped a site structure built for local SEO. Fridge repairs and washing machine repairs each got their own service hub, supported by dedicated fault pages (not draining, not spinning, leaking, door seal, door lock and bearing replacement) and front loader and top loader pages. We added brand menus for Samsung, LG, Bosch, Fisher &amp; Paykel, Westinghouse, Electrolux and more, plus service area pages grouped by region: Parramatta and Western Sydney, the Hills District, the Inner West, the North Shore and Ryde, South West Sydney, and the Eastern Suburbs and CBD.</p>
<p>On the homepage we placed a booking form near the top, followed by trust badges for the ARC licence, 12-month parts and labour warranty, written upfront quotes and same-day service where available. We wrote helpful content that explains how repairs work, what happens if a job can''t be finished on the first visit, and answers common questions such as repair versus replace. We also launched a blog with in-depth troubleshooting guides on washing machine problems, written in plain Australian English, to build topical authority and capture problem-based searches. Google Site Kit was connected so traffic and search performance can be tracked from day one.</p>

<h3>Results &amp; Outcomes</h3>
<p>Quality Appliance Repairs now has a professional, search-friendly website that reflects the quality of its work. Customers can find the exact repair they need, see which brands and suburbs are covered, check licences and warranty details, and book a technician without hunting through the site.</p>
<p>The clear structure of service hubs, fault pages, brand pages and area pages gives Google a strong understanding of what the business does and where it works. This sets up a solid foundation for local search, Google Maps visibility and AI search answers. Real customer reviews, Peter''s experience and transparent policies are front and centre, which builds trust before the phone even rings. The site is fully responsive, quick to load and easy for the business to update as it grows into new services and suburbs.</p>', 'Custom Website Design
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
Google Site Kit and Analytics Setup', 1, '', '', '', '', '', '', '', '', '', (SELECT IFNULL(MAX(display_order), 0) + 1 FROM case_studies)
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM case_studies WHERE slug = 'quality-appliance-repairs');

UPDATE case_studies SET
    name = 'Quality Appliance Repairs',
    tag = 'Appliance Repairs',
    image_path = '/images/case-studies/quality-appliance-repairs-website-case-study.webp',
    image_alt = 'Quality Appliance Repairs, fridge and washing machine repairs Sydney',
    summary = '<p>Quality Appliance Repairs is a Sydney domestic fridge, freezer and washing machine repair business based in Baulkham Hills, run by Peter, a refrigeration technician with 33 years in the trade. The business had the skills and the customer reviews, but it needed a website that showed that experience clearly and turned local searches into booked jobs.</p>
<p>We designed and built a custom website for appliance repairs across Greater Sydney. Every page was planned around what people actually search when an appliance breaks down, from "washing machine not draining" to "washing machine repairs near me". The result is a fast, mobile-friendly site with clear service pages, brand and area pages, upfront trust signals and a booking path that takes customers from search to repair request in a few taps.</p>

<h3>How We Work</h3>
<p>We started with discovery. We sat down with Peter to understand the jobs he does most, the brands he repairs, the suburbs he covers and the questions customers ask on the phone. That gave us a real picture of search intent instead of a generic keyword list.</p>
<p>From there we mapped a site structure built for local SEO. Fridge repairs and washing machine repairs each got their own service hub, supported by dedicated fault pages (not draining, not spinning, leaking, door seal, door lock and bearing replacement) and front loader and top loader pages. We added brand menus for Samsung, LG, Bosch, Fisher &amp; Paykel, Westinghouse, Electrolux and more, plus service area pages grouped by region: Parramatta and Western Sydney, the Hills District, the Inner West, the North Shore and Ryde, South West Sydney, and the Eastern Suburbs and CBD.</p>
<p>On the homepage we placed a booking form near the top, followed by trust badges for the ARC licence, 12-month parts and labour warranty, written upfront quotes and same-day service where available. We wrote helpful content that explains how repairs work, what happens if a job can''t be finished on the first visit, and answers common questions such as repair versus replace. We also launched a blog with in-depth troubleshooting guides on washing machine problems, written in plain Australian English, to build topical authority and capture problem-based searches. Google Site Kit was connected so traffic and search performance can be tracked from day one.</p>

<h3>Results &amp; Outcomes</h3>
<p>Quality Appliance Repairs now has a professional, search-friendly website that reflects the quality of its work. Customers can find the exact repair they need, see which brands and suburbs are covered, check licences and warranty details, and book a technician without hunting through the site.</p>
<p>The clear structure of service hubs, fault pages, brand pages and area pages gives Google a strong understanding of what the business does and where it works. This sets up a solid foundation for local search, Google Maps visibility and AI search answers. Real customer reviews, Peter''s experience and transparent policies are front and centre, which builds trust before the phone even rings. The site is fully responsive, quick to load and easy for the business to update as it grows into new services and suburbs.</p>',
    services = 'Custom Website Design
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
Google Site Kit and Analytics Setup',
    has_data = 1,
    meta_title = 'Quality Appliance Repairs Case Study | WordPress & SEO',
    meta_description = 'See how WS Digital Marketing built an SEO-ready WordPress website for Quality Appliance Repairs, a Sydney fridge and washing machine repair business.'
WHERE slug = 'quality-appliance-repairs';

-- Show the page title exactly as written (54 characters), without the site-wide
-- " | W&S Digital Marketing" ending. Needs the SEO dashboard tables
-- (seo-dashboard-migration.sql). To bring the ending back, untick "Don't add the
-- site name" for this page in Admin -> Pages SEO / Posts & Case Studies.
INSERT INTO page_seo (path, no_suffix) VALUES ('/case-studies/quality-appliance-repairs', 1)
ON DUPLICATE KEY UPDATE no_suffix = 1;

SELECT id, name, slug, tag, display_order, meta_title FROM case_studies WHERE slug = 'quality-appliance-repairs';
