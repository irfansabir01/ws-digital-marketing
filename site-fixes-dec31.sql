-- Site fixes, 31 Dec 2026. Run in Hostinger hPanel -> phpMyAdmin -> SQL tab (paste the whole file, Go).
-- Safe to re-run.
--
--  * Chatbot answer: "do you work with businesses in melbourne" (and other cities): a location answer,
--    with no Melbourne office or page claimed.
--  * Chatbot answer: "do you run facebook ads" now names Facebook and Instagram.
--  * All Out Detailing and Fridge Repair Blacktown: "This Week's Results" is 22 - 28 Dec 2026 (the dates of
--    the 7-day Search Console screenshots; the numbers are unchanged), and the Google Search Console
--    Performance block gets the same date label.

UPDATE chat_qa SET
    answer = 'We work with Australian businesses, and because most of our work is delivered online, location is no barrier. We are based in Sydney''s north-west, and our dedicated location pages are for Sydney suburbs. For a business in another city, such as Melbourne, Brisbane, Perth or Adelaide, we build your strategy around the suburbs, cities or regions where your customers are searching.',
    keywords = 'outside sydney, melbourne, brisbane, perth, adelaide, canberra, queensland, victoria, nationwide, australia wide, interstate, remote, other cities, do you work remotely, work remotely, hobart, darwin, newcastle, gold coast, wollongong, tasmania, western australia, south australia, new south wales'
WHERE question = 'Do you work with businesses outside Sydney?';

UPDATE chat_qa SET
    answer = 'Yes. Our paid advertising service reaches relevant customers through Google Ads and paid social campaigns on Facebook and Instagram, with ongoing testing and reporting focused on enquiries, purchases and advertising costs.'
WHERE question = 'Do you run Google Ads and Facebook or Instagram ads?';

-- "do you service adelaide" went to the Sydney suburbs answer: its keyword "do you service" is too general
UPDATE chat_qa SET keywords = REPLACE(keywords, ', do you service', '') WHERE question = 'Which Sydney areas do you cover?';

-- date label for the Google Search Console Performance section of a case study page
SET @col_exists = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'case_studies' AND COLUMN_NAME = 'gsc_period');
SET @sql = IF(@col_exists = 0, 'ALTER TABLE case_studies ADD COLUMN gsc_period VARCHAR(100) NOT NULL DEFAULT ''''', 'SELECT ''gsc_period already exists''');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'all-out-detailing' OR cs.name = 'All Out Detailing' OR cs.slug = 'fridge-repair-blacktown' OR cs.name LIKE 'Fridge Repair%Blacktown%')
SET w.week_start = '2026-12-22', w.week_end = '2026-12-28'
WHERE w.is_baseline = 0 AND w.week_start = '2026-12-19' AND w.week_end = '2026-12-30'
  AND NOT EXISTS (SELECT 1 FROM (SELECT case_study_id FROM case_study_weekly_stats WHERE is_baseline = 0 AND week_start = '2026-12-22') x WHERE x.case_study_id = w.case_study_id);

UPDATE case_studies cs SET cs.gsc_period = CONCAT('22', CONVERT(0xE28093 USING utf8mb4), '28 Dec 2026') WHERE (cs.slug = 'all-out-detailing' OR cs.name = 'All Out Detailing');
UPDATE case_studies cs SET cs.gsc_period = CONCAT('22', CONVERT(0xE28093 USING utf8mb4), '28 Dec 2026') WHERE (cs.slug = 'fridge-repair-blacktown' OR cs.name LIKE 'Fridge Repair%Blacktown%');

SELECT cs.name, w.week_start, w.week_end, w.organic_clicks, w.search_impressions, cs.gsc_period
FROM case_studies cs LEFT JOIN case_study_weekly_stats w ON w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start >= '2026-12-19'
WHERE (cs.slug = 'all-out-detailing' OR cs.name = 'All Out Detailing') OR (cs.slug = 'fridge-repair-blacktown' OR cs.name LIKE 'Fridge Repair%Blacktown%');
