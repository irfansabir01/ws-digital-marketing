-- Search Console update: Fridge Repairs Near Me.
--
-- "Last 7 days" (chart axis 11/29/26 - 12/5/26), entered as the week 30 Nov - 6 Dec 2026:
--   Clicks 5, Impressions 1.34K (1,340), CTR 0.4%, Position 48.9
--   Generative AI: clicks 0, impressions 75
-- No Business Profile screenshots were sent, so nothing is changed there.
--
-- Adds the week as a Weekly Stats row (counted in the case study total, service
-- pages and homepage totals) only once and only when the case study has its starting
-- entry (or no manual numbers a weekly row could replace), and sets the case study's
-- "Google Search Console Performance" section (numbers + screenshots).
-- The last statement shows what happened. Safe to re-run.
-- Run in Hostinger hPanel -> phpMyAdmin -> SQL tab (paste the whole file, Go).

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

-- ---------------------------------------------------------------- Fridge Repairs Near Me
INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position, ai_clicks, ai_impressions)
SELECT cs.id, 0, '', '2026-11-30', '2026-12-06', 5, 1340, 0.4, 48.9, 0, 75
FROM case_studies cs
WHERE (cs.slug IN ('fridge-repairs-near-me', 'fridge-repair-near-me') OR cs.name LIKE 'Fridge Repair%Near Me%')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-11-30');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug IN ('fridge-repairs-near-me', 'fridge-repair-near-me') OR cs.name LIKE 'Fridge Repair%Near Me%')
SET w.week_end = '2026-12-06', w.organic_clicks = 5, w.search_impressions = 1340, w.gsc_ctr = 0.4, w.gsc_position = 48.9, w.ai_clicks = 0, w.ai_impressions = 75
WHERE w.is_baseline = 0 AND w.week_start = '2026-11-30';

UPDATE case_studies cs SET
    cs.gsc_clicks = '5',
    cs.gsc_impressions = '1.34K',
    cs.gsc_ctr = '0.4',
    cs.gsc_position = '48.9',
    cs.gsc_image = '/images/case-studies/fridge-repairs-near-me-dec06-gsc.png',
    cs.gsc_ai_value = '75',
    cs.gsc_ai_image = '/images/case-studies/fridge-repairs-near-me-dec06-gsc-ai.png'
WHERE (cs.slug IN ('fridge-repairs-near-me', 'fridge-repair-near-me') OR cs.name LIKE 'Fridge Repair%Near Me%');

-- ---------------------------------------------------------------- Result
-- case_studies_found 1 + search_console_week_added 1 = done.
-- found 0 = no case study with that name. found 1 but week_added 0 = the case study
-- has manual Search Console numbers but no starting entry: open Admin -> Case Studies
-- -> Weekly Update (all), press 'Add starting entries', then run this file again.
SELECT 'Fridge Repairs Near Me' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug IN ('fridge-repairs-near-me', 'fridge-repair-near-me') OR cs.name LIKE 'Fridge Repair%Near Me%') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug IN ('fridge-repairs-near-me', 'fridge-repair-near-me') OR cs.name LIKE 'Fridge Repair%Near Me%') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug IN ('fridge-repairs-near-me', 'fridge-repair-near-me') OR cs.name LIKE 'Fridge Repair%Near Me%') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-30') AS search_console_week_added,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug IN ('fridge-repairs-near-me', 'fridge-repair-near-me') OR cs.name LIKE 'Fridge Repair%Near Me%') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-01') AS business_profile_month_added,
       0 AS business_profile_expected;
