-- Search Console update (week 12 - 18 Dec 2026): Same Day Fridge Repair, Fridge
-- Repairs Blacktown, Fridge Repairs Parramatta, Fridge Repairs Near Me, Quality
-- Appliance Repairs and All Out Detailing.
--
-- "Last 7 days" (compare view, last 7 days vs previous 7 days; the numbers below are
-- the LAST 7 DAYS), entered as the week ending today, 12 - 18 Dec 2026:
--
--                            Clicks  Impressions  CTR    Position | AI clicks  AI impressions
--   Same Day Fridge Repair       5      1.09K     0.5%    53.3    |     1           42
--   Fridge Repairs Blacktown    51      5.44K     0.9%    12      |    22         1.55K
--   Fridge Repairs Parramatta   34      5.9K      0.6%    20.9    |    17         1.24K
--   Fridge Repairs Near Me       5      1.8K      0.3%    45.9    |     0           81
--   Quality Appliance Repairs   39      6.28K     0.6%    19.2    |     9         1.29K
--   All Out Detailing           18      2.33K     0.8%    43.5    |     4           84
--
-- (Search Console rounds big numbers, e.g. 5.44K is stored as 5,440.)
-- No Business Profile screenshots were sent, so nothing is changed there.
--
-- For each case study this file adds the week as a Weekly Stats row (counted in the
-- case study total, the service pages and the homepage totals), only once (re-running
-- updates it) and only when the case study has its starting entry (or no manual
-- numbers a weekly row could replace), and sets its "Google Search Console
-- Performance" numbers, Generative AI value and both pictures.
-- The last statement lists what happened. Safe to re-run.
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

-- ---------------------------------------------------------------- Same Day Fridge Repair
INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position, ai_clicks, ai_impressions)
SELECT cs.id, 0, '', '2026-12-12', '2026-12-18', 5, 1090, 0.5, 53.3, 1, 42
FROM case_studies cs
WHERE (cs.slug LIKE 'same-day-fridge-repair%' OR cs.name LIKE 'Same Day Fridge Repair%')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-12-12');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug LIKE 'same-day-fridge-repair%' OR cs.name LIKE 'Same Day Fridge Repair%')
SET w.week_end = '2026-12-18', w.organic_clicks = 5, w.search_impressions = 1090, w.gsc_ctr = 0.5, w.gsc_position = 53.3, w.ai_clicks = 1, w.ai_impressions = 42
WHERE w.is_baseline = 0 AND w.week_start = '2026-12-12';

UPDATE case_studies cs SET
    cs.gsc_clicks = '5',
    cs.gsc_impressions = '1.09K',
    cs.gsc_ctr = '0.5',
    cs.gsc_position = '53.3',
    cs.gsc_image = '/images/case-studies/same-day-fridge-repair-dec18-gsc.png',
    cs.gsc_ai_value = '42',
    cs.gsc_ai_image = '/images/case-studies/same-day-fridge-repair-dec18-gsc-ai.png'
WHERE (cs.slug LIKE 'same-day-fridge-repair%' OR cs.name LIKE 'Same Day Fridge Repair%');

-- ---------------------------------------------------------------- Fridge Repairs Blacktown
INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position, ai_clicks, ai_impressions)
SELECT cs.id, 0, '', '2026-12-12', '2026-12-18', 51, 5440, 0.9, 12, 22, 1550
FROM case_studies cs
WHERE (cs.slug = 'fridge-repair-blacktown' OR cs.name LIKE 'Fridge Repair%Blacktown%')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-12-12');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'fridge-repair-blacktown' OR cs.name LIKE 'Fridge Repair%Blacktown%')
SET w.week_end = '2026-12-18', w.organic_clicks = 51, w.search_impressions = 5440, w.gsc_ctr = 0.9, w.gsc_position = 12, w.ai_clicks = 22, w.ai_impressions = 1550
WHERE w.is_baseline = 0 AND w.week_start = '2026-12-12';

UPDATE case_studies cs SET
    cs.gsc_clicks = '51',
    cs.gsc_impressions = '5.44K',
    cs.gsc_ctr = '0.9',
    cs.gsc_position = '12',
    cs.gsc_image = '/images/case-studies/fridge-repair-blacktown-dec18-gsc.png',
    cs.gsc_ai_value = '1.55K',
    cs.gsc_ai_image = '/images/case-studies/fridge-repair-blacktown-dec18-gsc-ai.png'
WHERE (cs.slug = 'fridge-repair-blacktown' OR cs.name LIKE 'Fridge Repair%Blacktown%');

-- ---------------------------------------------------------------- Fridge Repairs Parramatta
INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position, ai_clicks, ai_impressions)
SELECT cs.id, 0, '', '2026-12-12', '2026-12-18', 34, 5900, 0.6, 20.9, 17, 1240
FROM case_studies cs
WHERE (cs.slug = 'fridge-repair-parramatta' OR cs.name LIKE 'Fridge Repair%Parramatta%')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-12-12');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'fridge-repair-parramatta' OR cs.name LIKE 'Fridge Repair%Parramatta%')
SET w.week_end = '2026-12-18', w.organic_clicks = 34, w.search_impressions = 5900, w.gsc_ctr = 0.6, w.gsc_position = 20.9, w.ai_clicks = 17, w.ai_impressions = 1240
WHERE w.is_baseline = 0 AND w.week_start = '2026-12-12';

UPDATE case_studies cs SET
    cs.gsc_clicks = '34',
    cs.gsc_impressions = '5.9K',
    cs.gsc_ctr = '0.6',
    cs.gsc_position = '20.9',
    cs.gsc_image = '/images/case-studies/fridge-repair-parramatta-dec18-gsc.png',
    cs.gsc_ai_value = '1.24K',
    cs.gsc_ai_image = '/images/case-studies/fridge-repair-parramatta-dec18-gsc-ai.png'
WHERE (cs.slug = 'fridge-repair-parramatta' OR cs.name LIKE 'Fridge Repair%Parramatta%');

-- ---------------------------------------------------------------- Fridge Repairs Near Me
INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position, ai_clicks, ai_impressions)
SELECT cs.id, 0, '', '2026-12-12', '2026-12-18', 5, 1800, 0.3, 45.9, 0, 81
FROM case_studies cs
WHERE (cs.slug IN ('fridge-repairs-near-me', 'fridge-repair-near-me') OR cs.name LIKE 'Fridge Repair%Near Me%')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-12-12');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug IN ('fridge-repairs-near-me', 'fridge-repair-near-me') OR cs.name LIKE 'Fridge Repair%Near Me%')
SET w.week_end = '2026-12-18', w.organic_clicks = 5, w.search_impressions = 1800, w.gsc_ctr = 0.3, w.gsc_position = 45.9, w.ai_clicks = 0, w.ai_impressions = 81
WHERE w.is_baseline = 0 AND w.week_start = '2026-12-12';

UPDATE case_studies cs SET
    cs.gsc_clicks = '5',
    cs.gsc_impressions = '1.8K',
    cs.gsc_ctr = '0.3',
    cs.gsc_position = '45.9',
    cs.gsc_image = '/images/case-studies/fridge-repairs-near-me-dec18-gsc.png',
    cs.gsc_ai_value = '81',
    cs.gsc_ai_image = '/images/case-studies/fridge-repairs-near-me-dec18-gsc-ai.png'
WHERE (cs.slug IN ('fridge-repairs-near-me', 'fridge-repair-near-me') OR cs.name LIKE 'Fridge Repair%Near Me%');

-- ---------------------------------------------------------------- Quality Appliance Repairs
INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position, ai_clicks, ai_impressions)
SELECT cs.id, 0, '', '2026-12-12', '2026-12-18', 39, 6280, 0.6, 19.2, 9, 1290
FROM case_studies cs
WHERE (cs.slug = 'quality-appliance-repairs' OR cs.name = 'Quality Appliance Repairs')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-12-12');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'quality-appliance-repairs' OR cs.name = 'Quality Appliance Repairs')
SET w.week_end = '2026-12-18', w.organic_clicks = 39, w.search_impressions = 6280, w.gsc_ctr = 0.6, w.gsc_position = 19.2, w.ai_clicks = 9, w.ai_impressions = 1290
WHERE w.is_baseline = 0 AND w.week_start = '2026-12-12';

UPDATE case_studies cs SET
    cs.gsc_clicks = '39',
    cs.gsc_impressions = '6.28K',
    cs.gsc_ctr = '0.6',
    cs.gsc_position = '19.2',
    cs.gsc_image = '/images/case-studies/quality-appliance-repairs-dec18-gsc.png',
    cs.gsc_ai_value = '1.29K',
    cs.gsc_ai_image = '/images/case-studies/quality-appliance-repairs-dec18-gsc-ai.png'
WHERE (cs.slug = 'quality-appliance-repairs' OR cs.name = 'Quality Appliance Repairs');

-- ---------------------------------------------------------------- All Out Detailing
INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position, ai_clicks, ai_impressions)
SELECT cs.id, 0, '', '2026-12-12', '2026-12-18', 18, 2330, 0.8, 43.5, 4, 84
FROM case_studies cs
WHERE (cs.slug = 'all-out-detailing' OR cs.name = 'All Out Detailing')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-12-12');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'all-out-detailing' OR cs.name = 'All Out Detailing')
SET w.week_end = '2026-12-18', w.organic_clicks = 18, w.search_impressions = 2330, w.gsc_ctr = 0.8, w.gsc_position = 43.5, w.ai_clicks = 4, w.ai_impressions = 84
WHERE w.is_baseline = 0 AND w.week_start = '2026-12-12';

UPDATE case_studies cs SET
    cs.gsc_clicks = '18',
    cs.gsc_impressions = '2.33K',
    cs.gsc_ctr = '0.8',
    cs.gsc_position = '43.5',
    cs.gsc_image = '/images/case-studies/all-out-detailing-dec18-gsc.png',
    cs.gsc_ai_value = '84',
    cs.gsc_ai_image = '/images/case-studies/all-out-detailing-dec18-gsc-ai.png'
WHERE (cs.slug = 'all-out-detailing' OR cs.name = 'All Out Detailing');

-- ---------------------------------------------------------------- Result
-- case_studies_found 1 + search_console_week_added 1 = done.
-- found 0 = no case study with that name. found 1 but week_added 0 = the case study
-- has manual Search Console numbers but no starting entry: open Admin -> Case Studies
-- -> Weekly Update (all), press 'Add starting entries', then run this file again.
SELECT 'Same Day Fridge Repair' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug LIKE 'same-day-fridge-repair%' OR cs.name LIKE 'Same Day Fridge Repair%') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug LIKE 'same-day-fridge-repair%' OR cs.name LIKE 'Same Day Fridge Repair%') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug LIKE 'same-day-fridge-repair%' OR cs.name LIKE 'Same Day Fridge Repair%') WHERE x.is_baseline = 0 AND x.week_start = '2026-12-12') AS search_console_week_added,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug LIKE 'same-day-fridge-repair%' OR cs.name LIKE 'Same Day Fridge Repair%') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-01') AS business_profile_month_added,
       0 AS business_profile_expected
UNION ALL
SELECT 'Fridge Repairs Blacktown' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug = 'fridge-repair-blacktown' OR cs.name LIKE 'Fridge Repair%Blacktown%') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'fridge-repair-blacktown' OR cs.name LIKE 'Fridge Repair%Blacktown%') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'fridge-repair-blacktown' OR cs.name LIKE 'Fridge Repair%Blacktown%') WHERE x.is_baseline = 0 AND x.week_start = '2026-12-12') AS search_console_week_added,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'fridge-repair-blacktown' OR cs.name LIKE 'Fridge Repair%Blacktown%') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-01') AS business_profile_month_added,
       0 AS business_profile_expected
UNION ALL
SELECT 'Fridge Repairs Parramatta' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug = 'fridge-repair-parramatta' OR cs.name LIKE 'Fridge Repair%Parramatta%') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'fridge-repair-parramatta' OR cs.name LIKE 'Fridge Repair%Parramatta%') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'fridge-repair-parramatta' OR cs.name LIKE 'Fridge Repair%Parramatta%') WHERE x.is_baseline = 0 AND x.week_start = '2026-12-12') AS search_console_week_added,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'fridge-repair-parramatta' OR cs.name LIKE 'Fridge Repair%Parramatta%') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-01') AS business_profile_month_added,
       0 AS business_profile_expected
UNION ALL
SELECT 'Fridge Repairs Near Me' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug IN ('fridge-repairs-near-me', 'fridge-repair-near-me') OR cs.name LIKE 'Fridge Repair%Near Me%') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug IN ('fridge-repairs-near-me', 'fridge-repair-near-me') OR cs.name LIKE 'Fridge Repair%Near Me%') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug IN ('fridge-repairs-near-me', 'fridge-repair-near-me') OR cs.name LIKE 'Fridge Repair%Near Me%') WHERE x.is_baseline = 0 AND x.week_start = '2026-12-12') AS search_console_week_added,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug IN ('fridge-repairs-near-me', 'fridge-repair-near-me') OR cs.name LIKE 'Fridge Repair%Near Me%') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-01') AS business_profile_month_added,
       0 AS business_profile_expected
UNION ALL
SELECT 'Quality Appliance Repairs' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug = 'quality-appliance-repairs' OR cs.name = 'Quality Appliance Repairs') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'quality-appliance-repairs' OR cs.name = 'Quality Appliance Repairs') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'quality-appliance-repairs' OR cs.name = 'Quality Appliance Repairs') WHERE x.is_baseline = 0 AND x.week_start = '2026-12-12') AS search_console_week_added,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'quality-appliance-repairs' OR cs.name = 'Quality Appliance Repairs') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-01') AS business_profile_month_added,
       0 AS business_profile_expected
UNION ALL
SELECT 'All Out Detailing' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug = 'all-out-detailing' OR cs.name = 'All Out Detailing') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'all-out-detailing' OR cs.name = 'All Out Detailing') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'all-out-detailing' OR cs.name = 'All Out Detailing') WHERE x.is_baseline = 0 AND x.week_start = '2026-12-12') AS search_console_week_added,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'all-out-detailing' OR cs.name = 'All Out Detailing') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-01') AS business_profile_month_added,
       0 AS business_profile_expected;
