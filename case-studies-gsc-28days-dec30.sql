-- Search Console, last 28 days (3 - 30 Dec 2026), for Cafe Calibre, Royal Fragrances, Sydney Appliance
-- Services and Appliance Repair Solutions. From the "Compare: last 28 days" screenshots (the dates come
-- from the day labels in the graphs).
--
--                              Clicks  Impressions  CTR    Position | AI clicks  AI impressions
--   Cafe Calibre                1.35K     37.3K     3.6%     8.1    |     87        5.75K
--   Royal Fragrances            3.68K      173K     2.1%     9      |    814        38.5K
--   Sydney Appliance Services    226      26.1K     0.9%    26.2    |     86        3.36K
--   Appliance Repair Solutions    67      8.91K     0.8%    29.1    |     10         513
--
-- This sets the "Google Search Console Performance" block of each case study page (numbers, the date
-- label "3 - 30 Dec 2026" and both screenshots). It does NOT add a weekly row: the numbers cover four
-- weeks, and the weekly rows already added would be counted twice. "This Week's Results" and
-- "Total Results" are not changed.
-- Safe to re-run. Run in Hostinger hPanel -> phpMyAdmin -> SQL tab (paste the whole file, Go).

SET @col_exists = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'case_studies' AND COLUMN_NAME = 'gsc_ai_clicks');
SET @sql = IF(@col_exists = 0, 'ALTER TABLE case_studies ADD COLUMN gsc_ai_clicks VARCHAR(30) NOT NULL DEFAULT ''''', 'SELECT ''gsc_ai_clicks already exists''');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @col_exists = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'case_studies' AND COLUMN_NAME = 'gsc_period');
SET @sql = IF(@col_exists = 0, 'ALTER TABLE case_studies ADD COLUMN gsc_period VARCHAR(100) NOT NULL DEFAULT ''''', 'SELECT ''gsc_period already exists''');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- ---------------------------------------------------------------- Cafe Calibre
UPDATE case_studies cs SET
    cs.gsc_clicks = '1.35K',
    cs.gsc_impressions = '37.3K',
    cs.gsc_ctr = '3.6',
    cs.gsc_position = '8.1',
    cs.gsc_image = '/images/case-studies/cafe-calibre-28d-gsc.webp',
    cs.gsc_ai_clicks = '87',
    cs.gsc_ai_value = '5.75K',
    cs.gsc_ai_image = '/images/case-studies/cafe-calibre-28d-gsc-ai.webp',
    cs.gsc_period = CONCAT('3', CONVERT(0xE28093 USING utf8mb4), '30 Dec 2026')
WHERE (cs.slug = 'cafe-calibre' OR cs.name = 'Cafe Calibre');

-- ---------------------------------------------------------------- Royal Fragrances
UPDATE case_studies cs SET
    cs.gsc_clicks = '3.68K',
    cs.gsc_impressions = '173K',
    cs.gsc_ctr = '2.1',
    cs.gsc_position = '9',
    cs.gsc_image = '/images/case-studies/royal-fragrances-28d-gsc.jpg',
    cs.gsc_ai_clicks = '814',
    cs.gsc_ai_value = '38.5K',
    cs.gsc_ai_image = '/images/case-studies/royal-fragrances-28d-gsc-ai.jpg',
    cs.gsc_period = CONCAT('3', CONVERT(0xE28093 USING utf8mb4), '30 Dec 2026')
WHERE (cs.slug = 'royal-fragrances' OR cs.name = 'Royal Fragrances');

-- ---------------------------------------------------------------- Sydney Appliance Services
UPDATE case_studies cs SET
    cs.gsc_clicks = '226',
    cs.gsc_impressions = '26.1K',
    cs.gsc_ctr = '0.9',
    cs.gsc_position = '26.2',
    cs.gsc_image = '/images/case-studies/sydney-appliance-services-28d-gsc.jpg',
    cs.gsc_ai_clicks = '86',
    cs.gsc_ai_value = '3.36K',
    cs.gsc_ai_image = '/images/case-studies/sydney-appliance-services-28d-gsc-ai.jpg',
    cs.gsc_period = CONCAT('3', CONVERT(0xE28093 USING utf8mb4), '30 Dec 2026')
WHERE (cs.slug LIKE 'sydney-appliance-services%' OR cs.name LIKE 'Sydney Appliance Services%');

-- ---------------------------------------------------------------- Appliance Repair Solutions
UPDATE case_studies cs SET
    cs.gsc_clicks = '67',
    cs.gsc_impressions = '8.91K',
    cs.gsc_ctr = '0.8',
    cs.gsc_position = '29.1',
    cs.gsc_image = '/images/case-studies/appliance-repair-solutions-28d-gsc.jpg',
    cs.gsc_ai_clicks = '10',
    cs.gsc_ai_value = '513',
    cs.gsc_ai_image = '/images/case-studies/appliance-repair-solutions-28d-gsc-ai.jpg',
    cs.gsc_period = CONCAT('3', CONVERT(0xE28093 USING utf8mb4), '30 Dec 2026')
WHERE (cs.slug = 'appliance-repair-solutions' OR cs.name = 'Appliance Repair Solutions');

-- Result: every site should show case_studies_found 1.
SELECT cs.name, cs.gsc_clicks, cs.gsc_impressions, cs.gsc_ctr, cs.gsc_position, cs.gsc_ai_clicks, cs.gsc_ai_value, cs.gsc_period
FROM case_studies cs
WHERE cs.slug IN ('cafe-calibre','royal-fragrances','appliance-repair-solutions') OR cs.slug LIKE 'sydney-appliance-services%';
