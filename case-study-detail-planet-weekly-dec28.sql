-- Detail Planet: Search Console weekly results (same layout as Fast Fridge Spares).
--
-- THIS WEEK'S RESULTS (21 - 27 Dec 2026): 412 clicks, 18.3K impressions, CTR 2.2%,
--   AI Features 62 clicks / 3K impressions, average position 11.4
-- TOTAL RESULTS: 12.5K clicks, 436K impressions, AI Features 1.26K clicks / 55.2K
--   impressions, CTR 2.9%
-- GOOGLE SEARCH CONSOLE PERFORMANCE: the same totals plus average position 11.8
--   (from the screenshots), and both Search Console screenshots.
--
-- Two rows hold it: 2 Feb - 20 Dec (the total minus the week: 12,088 clicks, 417,700
-- impressions, AI 1,198 clicks / 52,200 impressions) and 21 - 27 Dec (the week). This REPLACES
-- every earlier Detail Planet weekly row, so nothing is counted twice. The typed CTR of the
-- first row (2.93%) makes the total come out at 2.9%.
-- The Total Results date reads "2 Feb 2026 - 27 Dec 2026": 2 Feb is the start of the Search
-- Console range in the screenshot; change '2026-02-02' below if another start date is wanted.
-- Safe to re-run. Run in Hostinger hPanel -> phpMyAdmin -> SQL tab (paste the whole file, Go).

SET @col_exists = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'case_study_weekly_stats' AND COLUMN_NAME = 'gsc_ctr');
SET @sql = IF(@col_exists = 0, 'ALTER TABLE case_study_weekly_stats ADD COLUMN gsc_ctr DECIMAL(6,2) NULL', 'SELECT ''gsc_ctr already exists''');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @col_exists = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'case_study_weekly_stats' AND COLUMN_NAME = 'gsc_position');
SET @sql = IF(@col_exists = 0, 'ALTER TABLE case_study_weekly_stats ADD COLUMN gsc_position DECIMAL(6,2) NULL', 'SELECT ''gsc_position already exists''');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @col_exists = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'case_study_weekly_stats' AND COLUMN_NAME = 'ai_clicks');
SET @sql = IF(@col_exists = 0, 'ALTER TABLE case_study_weekly_stats ADD COLUMN ai_clicks DECIMAL(14,2) NULL', 'SELECT ''ai_clicks already exists''');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @col_exists = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'case_study_weekly_stats' AND COLUMN_NAME = 'ai_impressions');
SET @sql = IF(@col_exists = 0, 'ALTER TABLE case_study_weekly_stats ADD COLUMN ai_impressions DECIMAL(14,2) NULL', 'SELECT ''ai_impressions already exists''');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- Search Console block on the case study page: AI Features Clicks box (new column).
SET @col_exists = (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'case_studies' AND COLUMN_NAME = 'gsc_ai_clicks');
SET @sql = IF(@col_exists = 0, 'ALTER TABLE case_studies ADD COLUMN gsc_ai_clicks VARCHAR(30) NOT NULL DEFAULT ''''', 'SELECT ''gsc_ai_clicks already exists''');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- ---------------------------------------------------------------- Detail Planet
DELETE w FROM case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'detail-planet' OR cs.name = 'Detail Planet');

INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, ai_clicks, ai_impressions)
SELECT cs.id, 0, '', '2026-02-02', '2026-12-20', 12088, 417700, 2.93, 1198, 52200
FROM case_studies cs WHERE (cs.slug = 'detail-planet' OR cs.name = 'Detail Planet');

INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position, ai_clicks, ai_impressions)
SELECT cs.id, 0, '', '2026-12-21', '2026-12-27', 412, 18300, 2.2, 11.4, 62, 3000
FROM case_studies cs WHERE (cs.slug = 'detail-planet' OR cs.name = 'Detail Planet');

UPDATE case_studies cs SET
    cs.gsc_clicks = '12.5K',
    cs.gsc_impressions = '436K',
    cs.gsc_ctr = '2.9',
    cs.gsc_position = '11.8',
    cs.gsc_image = '/images/case-studies/detail-planet-dec28-gsc.jpg',
    cs.gsc_ai_clicks = '1.26K',
    cs.gsc_ai_value = '55.2K',
    cs.gsc_ai_image = '/images/case-studies/detail-planet-dec28-gsc-ai.jpg'
WHERE (cs.slug = 'detail-planet' OR cs.name = 'Detail Planet');

-- ---------------------------------------------------------------- Result
-- Expect: case_studies_found 1, rows_added 2.
SELECT 'Detail Planet' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE (cs.slug = 'detail-planet' OR cs.name = 'Detail Planet')) AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'detail-planet' OR cs.name = 'Detail Planet')) AS rows_added;
