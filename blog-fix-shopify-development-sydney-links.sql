-- Internal link fix: the blogs "shopify-seo-checklist" and "squarespace-vs-shopify"
-- still link to the old /shopify-development-sydney URL, which only redirects.
-- This points those links straight at /ecommerce (the page the old URL redirects to).
-- Only these two posts are touched, and only that link text is replaced.
--
-- Safe to run more than once. Run in Hostinger hPanel -> phpMyAdmin -> SQL tab.
-- The last line shows how many links are left in the two posts (0 = done).

UPDATE blog_posts
SET content = REPLACE(REPLACE(content, '/shopify-development-sydney/', '/ecommerce'), '/shopify-development-sydney', '/ecommerce')
WHERE slug IN ('shopify-seo-checklist', 'squarespace-vs-shopify')
  AND content LIKE '%/shopify-development-sydney%';

SELECT slug, (LENGTH(content) - LENGTH(REPLACE(content, '/shopify-development-sydney', ''))) / LENGTH('/shopify-development-sydney') AS old_links_left
FROM blog_posts WHERE slug IN ('shopify-seo-checklist', 'squarespace-vs-shopify');
