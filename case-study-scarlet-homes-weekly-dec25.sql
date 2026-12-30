-- Scarlet Homes: Search Console weekly results, same layout as Fast Fridge Spares.
--
-- THIS WEEK'S RESULTS (19 - 25 Dec 2026): 11 clicks, 1,646 impressions, CTR 0.67%
-- TOTAL RESULTS (15 Dec - 25 Dec 2026):    17 clicks, 2,168 impressions, AI Features 2 clicks /
--                                          90 impressions, CTR 0.78%
-- (The total is the 15 - 18 Dec row: 6 clicks, 522 impressions, AI 2 / 90, plus the week.)
--
-- Replaces the Scarlet Homes rows from the earlier files (12 - 18 Dec and 19 - 25 Dec) with
-- these two, so nothing is counted twice, and sets the "Google Search Console Performance"
-- boxes: 17 clicks, 2.17K impressions, 0.78% CTR, 45.9 position, AI Features 2 / 90.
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


-- ---------------------------------------------------------------- Scarlet Homes
-- Take out the earlier Scarlet Homes rows (and an empty starting entry) so the two rows below are the only ones.
DELETE w FROM case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug LIKE 'scarlet-homes%' OR cs.name LIKE 'Scarlet Homes%')
WHERE (w.is_baseline = 0 AND w.week_start IN ('2026-12-10','2026-12-12','2026-12-15','2026-12-19'))
   OR (w.is_baseline = 1 AND w.organic_clicks IS NULL AND w.search_impressions IS NULL AND w.gbp_interactions IS NULL AND w.shop_sales IS NULL);

-- 15 - 18 Dec (includes the Generative AI numbers)
INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, ai_clicks, ai_impressions)
SELECT cs.id, 0, '', '2026-12-15', '2026-12-18', 6, 522, 2, 90
FROM case_studies cs
WHERE (cs.slug LIKE 'scarlet-homes%' OR cs.name LIKE 'Scarlet Homes%')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      );

-- 19 - 25 Dec (this week)
INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions)
SELECT cs.id, 0, '', '2026-12-19', '2026-12-25', 11, 1646
FROM case_studies cs
WHERE (cs.slug LIKE 'scarlet-homes%' OR cs.name LIKE 'Scarlet Homes%')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      );

UPDATE case_studies cs SET
    cs.gsc_clicks = '17',
    cs.gsc_impressions = '2.17K',
    cs.gsc_ctr = '0.78',
    cs.gsc_position = '45.9',
    cs.gsc_image = '/images/case-studies/scarlet-homes-dec25-gsc.jpg',
    cs.gsc_ai_clicks = '2',
    cs.gsc_ai_value = '90'
WHERE (cs.slug LIKE 'scarlet-homes%' OR cs.name LIKE 'Scarlet Homes%');

-- Fast Fridge Spares: the AI Features Clicks box in the Search Console block (271, from the 1 - 28 Dec screenshot).
UPDATE case_studies cs SET cs.gsc_ai_clicks = '271' WHERE cs.slug = 'fast-fridge-spares' OR cs.name = 'Fast Fridge Spares';

-- ---------------------------------------------------------------- Result
-- Expect: case_studies_found 1, rows_added 2.
SELECT 'Scarlet Homes' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE (cs.slug LIKE 'scarlet-homes%' OR cs.name LIKE 'Scarlet Homes%')) AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug LIKE 'scarlet-homes%' OR cs.name LIKE 'Scarlet Homes%') WHERE x.is_baseline = 0) AS rows_added;
