-- Gilgit Shilajit: Search Console weekly results (same layout as Fast Fridge Spares).
--
-- THIS WEEK'S RESULTS (21 - 27 Dec 2026): 1 click, 189 impressions, CTR 0.5%
-- TOTAL RESULTS (29 Sep 2026 - 28 Dec 2026): 31 clicks, 1.54K impressions, AI Features
--   Impressions 93, CTR 2%
-- GOOGLE SEARCH CONSOLE PERFORMANCE (29 Sep - 28 Dec 2026): 31 clicks, 1.54K impressions,
--   CTR 2%, Average Position 43.3 (from the screenshot), AI Features Impressions 93
--   and the Search Console screenshot (3 months, 29 Sep - 28 Dec)
--
-- Two rows hold it: 29 Sep - 20 Dec (30 clicks, 1,351 impressions, AI 93 = the total
-- minus the week) and 21 - 27 Dec (1 click, 189 impressions). This REPLACES every earlier
-- Gilgit Shilajit weekly row, so nothing is counted twice. The two typed CTRs (2.21% and 0.5%)
-- make the total come out at 2%.
-- The Total Results date reads "29 Sep 2026 - 27 Dec 2026": it ends on the last weekly row.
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

-- ---------------------------------------------------------------- Gilgit Shilajit
DELETE w FROM case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug LIKE 'gilgit-shilajit%' OR cs.name LIKE 'Gilgit Shilajit%');

INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, ai_impressions)
SELECT cs.id, 0, '', '2026-09-29', '2026-12-20', 30, 1351, 2.21, 93
FROM case_studies cs WHERE (cs.slug LIKE 'gilgit-shilajit%' OR cs.name LIKE 'Gilgit Shilajit%');

INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr)
SELECT cs.id, 0, '', '2026-12-21', '2026-12-27', 1, 189, 0.5
FROM case_studies cs WHERE (cs.slug LIKE 'gilgit-shilajit%' OR cs.name LIKE 'Gilgit Shilajit%');

UPDATE case_studies cs SET
    cs.gsc_clicks = '31',
    cs.gsc_impressions = '1.54K',
    cs.gsc_ctr = '2',
    cs.gsc_position = '43.3',
    cs.gsc_image = '/images/case-studies/gilgit-shilajit-dec28-gsc.jpg',
    cs.gsc_ai_clicks = '',
    cs.gsc_ai_value = '93'
WHERE (cs.slug LIKE 'gilgit-shilajit%' OR cs.name LIKE 'Gilgit Shilajit%');

-- ---------------------------------------------------------------- Result
-- Expect: case_studies_found 1, rows_added 2.
SELECT 'Gilgit Shilajit' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE (cs.slug LIKE 'gilgit-shilajit%' OR cs.name LIKE 'Gilgit Shilajit%')) AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug LIKE 'gilgit-shilajit%' OR cs.name LIKE 'Gilgit Shilajit%')) AS rows_added;
