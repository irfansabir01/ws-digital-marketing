-- Search Console update: Same Day Fridge Repair, Fridge Repairs Blacktown, Fridge
-- Repairs Parramatta, Quality Appliance Repairs and All Out Detailing.
--
-- SEARCH CONSOLE ("Last 7 days", chart axis 11/29/26 - 12/5/26), entered as the
-- week 30 Nov - 6 Dec 2026 like the other sites:
--
--                            Clicks  Impressions  CTR    Position | AI clicks  AI impressions
--   Same Day Fridge Repair       1        619      0.2%   55.6    |     0           49
--   Fridge Repairs Blacktown    16       1.53K     1%     26.2    |     8          271
--   Fridge Repairs Parramatta   13       2.02K     0.6%   36.5    |     5          271
--   Quality Appliance Repairs   14       1.5K      0.9%   50.5    |     2          118
--   All Out Detailing           14       1.53K     0.9%   48.4    |     1           44
--
-- (Search Console rounds big numbers, e.g. 1.53K is stored as 1,530.)
-- No Business Profile screenshots were sent for these five, so nothing is changed
-- there.
--
-- Quality Appliance Repairs and All Out Detailing are created automatically the
-- first time /case-studies or Admin -> Case Studies is opened after the latest
-- deploy: open one of those pages once BEFORE running this file.
--
-- For each case study this file:
--   1. Makes sure the weekly table has the CTR / position / Generative AI columns.
--   2. Adds the Search Console week (30 Nov - 6 Dec) as a Weekly Stats row, so it is
--      added to the case study total, the service pages and the homepage totals.
--      Added only once (re-running updates it), and only when the case study has
--      its starting entry (or no manual numbers a weekly row could replace).
--   3. Sets the case study's "Google Search Console Performance" section
--      (numbers + screenshots) to these.
--
-- The last statement lists what happened for each case study. Safe to re-run.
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
SELECT cs.id, 0, '', '2026-11-30', '2026-12-06', 1, 619, 0.2, 55.6, 0, 49
FROM case_studies cs
WHERE (cs.slug LIKE 'same-day-fridge-repair%' OR cs.name LIKE 'Same Day Fridge Repair%')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-11-30');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug LIKE 'same-day-fridge-repair%' OR cs.name LIKE 'Same Day Fridge Repair%')
SET w.week_end = '2026-12-06', w.organic_clicks = 1, w.search_impressions = 619, w.gsc_ctr = 0.2, w.gsc_position = 55.6, w.ai_clicks = 0, w.ai_impressions = 49
WHERE w.is_baseline = 0 AND w.week_start = '2026-11-30';

UPDATE case_studies cs SET
    cs.gsc_clicks = '1',
    cs.gsc_impressions = '619',
    cs.gsc_ctr = '0.2',
    cs.gsc_position = '55.6',
    cs.gsc_image = '/images/case-studies/same-day-fridge-repair-dec06-gsc.png',
    cs.gsc_ai_value = '49',
    cs.gsc_ai_image = '/images/case-studies/same-day-fridge-repair-dec06-gsc-ai.png'
WHERE (cs.slug LIKE 'same-day-fridge-repair%' OR cs.name LIKE 'Same Day Fridge Repair%');

-- ---------------------------------------------------------------- Fridge Repairs Blacktown
INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position, ai_clicks, ai_impressions)
SELECT cs.id, 0, '', '2026-11-30', '2026-12-06', 16, 1530, 1, 26.2, 8, 271
FROM case_studies cs
WHERE (cs.slug = 'fridge-repair-blacktown' OR cs.name LIKE 'Fridge Repair%Blacktown%')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-11-30');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'fridge-repair-blacktown' OR cs.name LIKE 'Fridge Repair%Blacktown%')
SET w.week_end = '2026-12-06', w.organic_clicks = 16, w.search_impressions = 1530, w.gsc_ctr = 1, w.gsc_position = 26.2, w.ai_clicks = 8, w.ai_impressions = 271
WHERE w.is_baseline = 0 AND w.week_start = '2026-11-30';

UPDATE case_studies cs SET
    cs.gsc_clicks = '16',
    cs.gsc_impressions = '1.53K',
    cs.gsc_ctr = '1',
    cs.gsc_position = '26.2',
    cs.gsc_image = '/images/case-studies/fridge-repair-blacktown-dec06-gsc.png',
    cs.gsc_ai_value = '271',
    cs.gsc_ai_image = '/images/case-studies/fridge-repair-blacktown-dec06-gsc-ai.png'
WHERE (cs.slug = 'fridge-repair-blacktown' OR cs.name LIKE 'Fridge Repair%Blacktown%');

-- ---------------------------------------------------------------- Fridge Repairs Parramatta
INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position, ai_clicks, ai_impressions)
SELECT cs.id, 0, '', '2026-11-30', '2026-12-06', 13, 2020, 0.6, 36.5, 5, 271
FROM case_studies cs
WHERE (cs.slug = 'fridge-repair-parramatta' OR cs.name LIKE 'Fridge Repair%Parramatta%')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-11-30');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'fridge-repair-parramatta' OR cs.name LIKE 'Fridge Repair%Parramatta%')
SET w.week_end = '2026-12-06', w.organic_clicks = 13, w.search_impressions = 2020, w.gsc_ctr = 0.6, w.gsc_position = 36.5, w.ai_clicks = 5, w.ai_impressions = 271
WHERE w.is_baseline = 0 AND w.week_start = '2026-11-30';

UPDATE case_studies cs SET
    cs.gsc_clicks = '13',
    cs.gsc_impressions = '2.02K',
    cs.gsc_ctr = '0.6',
    cs.gsc_position = '36.5',
    cs.gsc_image = '/images/case-studies/fridge-repair-parramatta-dec06-gsc.png',
    cs.gsc_ai_value = '271',
    cs.gsc_ai_image = '/images/case-studies/fridge-repair-parramatta-dec06-gsc-ai.png'
WHERE (cs.slug = 'fridge-repair-parramatta' OR cs.name LIKE 'Fridge Repair%Parramatta%');

-- ---------------------------------------------------------------- Quality Appliance Repairs
INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position, ai_clicks, ai_impressions)
SELECT cs.id, 0, '', '2026-11-30', '2026-12-06', 14, 1500, 0.9, 50.5, 2, 118
FROM case_studies cs
WHERE (cs.slug = 'quality-appliance-repairs' OR cs.name = 'Quality Appliance Repairs')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-11-30');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'quality-appliance-repairs' OR cs.name = 'Quality Appliance Repairs')
SET w.week_end = '2026-12-06', w.organic_clicks = 14, w.search_impressions = 1500, w.gsc_ctr = 0.9, w.gsc_position = 50.5, w.ai_clicks = 2, w.ai_impressions = 118
WHERE w.is_baseline = 0 AND w.week_start = '2026-11-30';

UPDATE case_studies cs SET
    cs.gsc_clicks = '14',
    cs.gsc_impressions = '1.5K',
    cs.gsc_ctr = '0.9',
    cs.gsc_position = '50.5',
    cs.gsc_image = '/images/case-studies/quality-appliance-repairs-dec06-gsc.png',
    cs.gsc_ai_value = '118',
    cs.gsc_ai_image = '/images/case-studies/quality-appliance-repairs-dec06-gsc-ai.png'
WHERE (cs.slug = 'quality-appliance-repairs' OR cs.name = 'Quality Appliance Repairs');

-- ---------------------------------------------------------------- All Out Detailing
INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position, ai_clicks, ai_impressions)
SELECT cs.id, 0, '', '2026-11-30', '2026-12-06', 14, 1530, 0.9, 48.4, 1, 44
FROM case_studies cs
WHERE (cs.slug = 'all-out-detailing' OR cs.name = 'All Out Detailing')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-11-30');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'all-out-detailing' OR cs.name = 'All Out Detailing')
SET w.week_end = '2026-12-06', w.organic_clicks = 14, w.search_impressions = 1530, w.gsc_ctr = 0.9, w.gsc_position = 48.4, w.ai_clicks = 1, w.ai_impressions = 44
WHERE w.is_baseline = 0 AND w.week_start = '2026-11-30';

UPDATE case_studies cs SET
    cs.gsc_clicks = '14',
    cs.gsc_impressions = '1.53K',
    cs.gsc_ctr = '0.9',
    cs.gsc_position = '48.4',
    cs.gsc_image = '/images/case-studies/all-out-detailing-dec06-gsc.png',
    cs.gsc_ai_value = '44',
    cs.gsc_ai_image = '/images/case-studies/all-out-detailing-dec06-gsc-ai.png'
WHERE (cs.slug = 'all-out-detailing' OR cs.name = 'All Out Detailing');

-- ---------------------------------------------------------------- Result
-- case_studies_found 1 + search_console_week_added 1 = done.
-- found 0 = no case study with that name. found 1 but week_added 0 = the case study
-- has manual Search Console numbers but no starting entry: open Admin -> Case Studies
-- -> Weekly Update (all), press 'Add starting entries', then run this file again.
SELECT 'Same Day Fridge Repair' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug LIKE 'same-day-fridge-repair%' OR cs.name LIKE 'Same Day Fridge Repair%') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug LIKE 'same-day-fridge-repair%' OR cs.name LIKE 'Same Day Fridge Repair%') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug LIKE 'same-day-fridge-repair%' OR cs.name LIKE 'Same Day Fridge Repair%') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-30') AS search_console_week_added,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug LIKE 'same-day-fridge-repair%' OR cs.name LIKE 'Same Day Fridge Repair%') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-01') AS business_profile_month_added,
       0 AS business_profile_expected
UNION ALL
SELECT 'Fridge Repairs Blacktown' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug = 'fridge-repair-blacktown' OR cs.name LIKE 'Fridge Repair%Blacktown%') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'fridge-repair-blacktown' OR cs.name LIKE 'Fridge Repair%Blacktown%') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'fridge-repair-blacktown' OR cs.name LIKE 'Fridge Repair%Blacktown%') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-30') AS search_console_week_added,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'fridge-repair-blacktown' OR cs.name LIKE 'Fridge Repair%Blacktown%') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-01') AS business_profile_month_added,
       0 AS business_profile_expected
UNION ALL
SELECT 'Fridge Repairs Parramatta' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug = 'fridge-repair-parramatta' OR cs.name LIKE 'Fridge Repair%Parramatta%') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'fridge-repair-parramatta' OR cs.name LIKE 'Fridge Repair%Parramatta%') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'fridge-repair-parramatta' OR cs.name LIKE 'Fridge Repair%Parramatta%') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-30') AS search_console_week_added,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'fridge-repair-parramatta' OR cs.name LIKE 'Fridge Repair%Parramatta%') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-01') AS business_profile_month_added,
       0 AS business_profile_expected
UNION ALL
SELECT 'Quality Appliance Repairs' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug = 'quality-appliance-repairs' OR cs.name = 'Quality Appliance Repairs') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'quality-appliance-repairs' OR cs.name = 'Quality Appliance Repairs') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'quality-appliance-repairs' OR cs.name = 'Quality Appliance Repairs') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-30') AS search_console_week_added,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'quality-appliance-repairs' OR cs.name = 'Quality Appliance Repairs') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-01') AS business_profile_month_added,
       0 AS business_profile_expected
UNION ALL
SELECT 'All Out Detailing' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug = 'all-out-detailing' OR cs.name = 'All Out Detailing') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'all-out-detailing' OR cs.name = 'All Out Detailing') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'all-out-detailing' OR cs.name = 'All Out Detailing') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-30') AS search_console_week_added,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'all-out-detailing' OR cs.name = 'All Out Detailing') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-01') AS business_profile_month_added,
       0 AS business_profile_expected;
