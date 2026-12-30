-- Admin -> SEO -> 404 Errors: removes the rows that are not real problems, so what is
-- left in the list is worth looking at. Nothing on the website itself changes.
--
-- Removed:
--   * old WordPress / shop URLs (/wp-content/*, /wp-json/*, /wp-includes/*, /wp/xmlrpc,
--     /cart, /my-account, /hello-world, /sample-page, /product/*, /tag/*, /category/* ...):
--     they now answer 410 Gone and are no longer listed;
--   * old-site pages with no replacement (careers / jobs, portfolio, write-for-us, theme demo
--     pages): they now answer 410 Gone;
--   * source map requests (*.map), made by browser developer tools;
--   * bot probes for config / manifest files, /ipfs/, and mis-read tel: links;
--   * old sitemap URLs (now 301 to /sitemap.xml);
--   * the made-up test URLs used while checking the site (fake-xyz, abcdefg ...);
--   * /images/blog/is-seo-worth-it.webp and the other /images/blog/* rows (a bug that
--     is fixed: the images were being renamed by mistake), and
--     /images/case-studies/detail-planet-dec16-gsc.png (uploaded since).
--
-- Kept (real things to look at): missing images such as
-- /images/case-studies/scarlet-homes-case-study.webp and /images/videos/*-poster-*.jpg,
-- and everything else.
--
-- Safe to run more than once. Run in Hostinger hPanel -> phpMyAdmin -> SQL tab.
-- The last line shows how many rows are left.

DELETE FROM not_found_log
WHERE path REGEXP '^/(wp-[a-z-]+|wp|xmlrpc|feed|comments/feed|product|cart|my-account|hello-world|sample-page|tag|category)(/|\\.|$)'
   OR path REGEXP '^/(about/)?(careers?|jobs?|employment|hiring|join-us|write-for-us|contribute|leadership|portfolio|portfolio-tag|services-old|standart-post|image-post|home-[0-9]+)(/|\\.|$)'
   OR path REGEXP '\\.map$'
   OR path REGEXP '/(tel|mailto):'
   OR path REGEXP '^/(\\.[a-z]+/)?(config|env|env-config|runtime-config|appsettings|settings|manifest|asset-manifest|firebase-config|swagger|openapi|package|composer|meta|products)\\.(js|json)$'
   OR path REGEXP '^/(error_log|ipfs/)'
   OR path REGEXP 'sitemap[^/]*\\.xml$'
   OR path LIKE '/images/blog/%'
   OR path = '/images/case-studies/detail-planet-dec16-gsc.png'
   OR path REGEXP '(fake-xyz|fake-post-xyz|zzz-nonexistent-xyz|this-page-does-not-exist-xyz|^/abcdefg$|^/peec-agent-readiness)';

SELECT COUNT(*) AS rows_left, SUM(status = 'open') AS still_open FROM not_found_log;
