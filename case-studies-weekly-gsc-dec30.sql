-- Search Console update (19 - 30 Dec 2026): Same Day Fridge Repair, Fridge
-- Repairs Blacktown, Fridge Repairs Parramatta, Fridge Repairs Near Me, Quality
-- Appliance Repairs and All Out Detailing.
--
-- "Last 7 days" view in Search Console on 30 Dec 2026 (it shows data up to 28 Dec).
-- Entered as the row running from the day after the last row (19 Dec) to today, 30 Dec
-- (All Out Detailing and Fridge Repairs Blacktown: 22 - 28 Dec, the dates of their screenshots):
--
--                            Clicks  Impressions  CTR    Position | AI clicks  AI impressions
--   Same Day Fridge Repair      22      5.38K     0.4%    18.3    |    16          1.21K
--   Fridge Repairs Blacktown   116     14.9K      0.8%    10.3    |    61          4.42K
--   Fridge Repairs Parramatta   53     11K        0.5%    13.8    |    31          2.38K
--   Fridge Repairs Near Me       6      2.52K     0.2%    40.4    |     0           220
--   Quality Appliance Repairs   37      7.24K     0.5%    18.4    |    19          1.5K
--   All Out Detailing           17      2.94K     0.6%    34.6    |     5           223
--
-- (Search Console rounds big numbers, e.g. 5.38K is stored as 5,380.)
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
SELECT cs.id, 0, '', '2026-12-19', '2026-12-30', 22, 5380, 0.4, 18.3, 16, 1210
FROM case_studies cs
WHERE (cs.slug LIKE 'same-day-fridge-repair%' OR cs.name LIKE 'Same Day Fridge Repair%')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-12-19');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug LIKE 'same-day-fridge-repair%' OR cs.name LIKE 'Same Day Fridge Repair%')
SET w.week_end = '2026-12-30', w.organic_clicks = 22, w.search_impressions = 5380, w.gsc_ctr = 0.4, w.gsc_position = 18.3, w.ai_clicks = 16, w.ai_impressions = 1210
WHERE w.is_baseline = 0 AND w.week_start = '2026-12-19';

UPDATE case_studies cs SET
    cs.gsc_clicks = '22',
    cs.gsc_impressions = '5.38K',
    cs.gsc_ctr = '0.4',
    cs.gsc_position = '18.3',
    cs.gsc_image = '/images/case-studies/same-day-fridge-repair-dec30-gsc.png',
    cs.gsc_ai_value = '1.21K',
    cs.gsc_ai_image = '/images/case-studies/same-day-fridge-repair-dec30-gsc-ai.png'
WHERE (cs.slug LIKE 'same-day-fridge-repair%' OR cs.name LIKE 'Same Day Fridge Repair%');

-- ---------------------------------------------------------------- Fridge Repairs Blacktown
INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position, ai_clicks, ai_impressions)
SELECT cs.id, 0, '', '2026-12-22', '2026-12-28', 116, 14900, 0.8, 10.3, 61, 4420
FROM case_studies cs
WHERE (cs.slug = 'fridge-repair-blacktown' OR cs.name LIKE 'Fridge Repair%Blacktown%')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-12-22');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'fridge-repair-blacktown' OR cs.name LIKE 'Fridge Repair%Blacktown%')
SET w.week_end = '2026-12-28', w.organic_clicks = 116, w.search_impressions = 14900, w.gsc_ctr = 0.8, w.gsc_position = 10.3, w.ai_clicks = 61, w.ai_impressions = 4420
WHERE w.is_baseline = 0 AND w.week_start = '2026-12-22';

UPDATE case_studies cs SET
    cs.gsc_clicks = '116',
    cs.gsc_impressions = '14.9K',
    cs.gsc_ctr = '0.8',
    cs.gsc_position = '10.3',
    cs.gsc_image = '/images/case-studies/fridge-repair-blacktown-dec30-gsc.png',
    cs.gsc_ai_value = '4.42K',
    cs.gsc_ai_image = '/images/case-studies/fridge-repair-blacktown-dec30-gsc-ai.png'
WHERE (cs.slug = 'fridge-repair-blacktown' OR cs.name LIKE 'Fridge Repair%Blacktown%');

-- ---------------------------------------------------------------- Fridge Repairs Parramatta
INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position, ai_clicks, ai_impressions)
SELECT cs.id, 0, '', '2026-12-19', '2026-12-30', 53, 11000, 0.5, 13.8, 31, 2380
FROM case_studies cs
WHERE (cs.slug = 'fridge-repair-parramatta' OR cs.name LIKE 'Fridge Repair%Parramatta%')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-12-19');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'fridge-repair-parramatta' OR cs.name LIKE 'Fridge Repair%Parramatta%')
SET w.week_end = '2026-12-30', w.organic_clicks = 53, w.search_impressions = 11000, w.gsc_ctr = 0.5, w.gsc_position = 13.8, w.ai_clicks = 31, w.ai_impressions = 2380
WHERE w.is_baseline = 0 AND w.week_start = '2026-12-19';

UPDATE case_studies cs SET
    cs.gsc_clicks = '53',
    cs.gsc_impressions = '11K',
    cs.gsc_ctr = '0.5',
    cs.gsc_position = '13.8',
    cs.gsc_image = '/images/case-studies/fridge-repair-parramatta-dec30-gsc.png',
    cs.gsc_ai_value = '2.38K',
    cs.gsc_ai_image = '/images/case-studies/fridge-repair-parramatta-dec30-gsc-ai.png'
WHERE (cs.slug = 'fridge-repair-parramatta' OR cs.name LIKE 'Fridge Repair%Parramatta%');

-- ---------------------------------------------------------------- Fridge Repairs Near Me
INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position, ai_clicks, ai_impressions)
SELECT cs.id, 0, '', '2026-12-19', '2026-12-30', 6, 2520, 0.2, 40.4, 0, 220
FROM case_studies cs
WHERE (cs.slug IN ('fridge-repairs-near-me', 'fridge-repair-near-me') OR cs.name LIKE 'Fridge Repair%Near Me%')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-12-19');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug IN ('fridge-repairs-near-me', 'fridge-repair-near-me') OR cs.name LIKE 'Fridge Repair%Near Me%')
SET w.week_end = '2026-12-30', w.organic_clicks = 6, w.search_impressions = 2520, w.gsc_ctr = 0.2, w.gsc_position = 40.4, w.ai_clicks = 0, w.ai_impressions = 220
WHERE w.is_baseline = 0 AND w.week_start = '2026-12-19';

UPDATE case_studies cs SET
    cs.gsc_clicks = '6',
    cs.gsc_impressions = '2.52K',
    cs.gsc_ctr = '0.2',
    cs.gsc_position = '40.4',
    cs.gsc_image = '/images/case-studies/fridge-repairs-near-me-dec30-gsc.png',
    cs.gsc_ai_value = '220',
    cs.gsc_ai_image = '/images/case-studies/fridge-repairs-near-me-dec30-gsc-ai.png'
WHERE (cs.slug IN ('fridge-repairs-near-me', 'fridge-repair-near-me') OR cs.name LIKE 'Fridge Repair%Near Me%');

-- ---------------------------------------------------------------- Quality Appliance Repairs
INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position, ai_clicks, ai_impressions)
SELECT cs.id, 0, '', '2026-12-19', '2026-12-30', 37, 7240, 0.5, 18.4, 19, 1500
FROM case_studies cs
WHERE (cs.slug = 'quality-appliance-repairs' OR cs.name = 'Quality Appliance Repairs')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-12-19');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'quality-appliance-repairs' OR cs.name = 'Quality Appliance Repairs')
SET w.week_end = '2026-12-30', w.organic_clicks = 37, w.search_impressions = 7240, w.gsc_ctr = 0.5, w.gsc_position = 18.4, w.ai_clicks = 19, w.ai_impressions = 1500
WHERE w.is_baseline = 0 AND w.week_start = '2026-12-19';

UPDATE case_studies cs SET
    cs.gsc_clicks = '37',
    cs.gsc_impressions = '7.24K',
    cs.gsc_ctr = '0.5',
    cs.gsc_position = '18.4',
    cs.gsc_image = '/images/case-studies/quality-appliance-repairs-dec30-gsc.png',
    cs.gsc_ai_value = '1.5K',
    cs.gsc_ai_image = '/images/case-studies/quality-appliance-repairs-dec30-gsc-ai.png'
WHERE (cs.slug = 'quality-appliance-repairs' OR cs.name = 'Quality Appliance Repairs');

-- ---------------------------------------------------------------- All Out Detailing
INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position, ai_clicks, ai_impressions)
SELECT cs.id, 0, '', '2026-12-22', '2026-12-28', 17, 2940, 0.6, 34.6, 5, 223
FROM case_studies cs
WHERE (cs.slug = 'all-out-detailing' OR cs.name = 'All Out Detailing')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-12-22');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'all-out-detailing' OR cs.name = 'All Out Detailing')
SET w.week_end = '2026-12-28', w.organic_clicks = 17, w.search_impressions = 2940, w.gsc_ctr = 0.6, w.gsc_position = 34.6, w.ai_clicks = 5, w.ai_impressions = 223
WHERE w.is_baseline = 0 AND w.week_start = '2026-12-22';

UPDATE case_studies cs SET
    cs.gsc_clicks = '17',
    cs.gsc_impressions = '2.94K',
    cs.gsc_ctr = '0.6',
    cs.gsc_position = '34.6',
    cs.gsc_image = '/images/case-studies/all-out-detailing-dec30-gsc.png',
    cs.gsc_ai_value = '223',
    cs.gsc_ai_image = '/images/case-studies/all-out-detailing-dec30-gsc-ai.png'
WHERE (cs.slug = 'all-out-detailing' OR cs.name = 'All Out Detailing');

-- ---------------------------------------------------------------- Result
-- case_studies_found 1 + search_console_week_added 1 = done.
-- found 0 = no case study with that name. found 1 but week_added 0 = the case study
-- has manual Search Console numbers but no starting entry: open Admin -> Case Studies
-- -> Weekly Update (all), press 'Add starting entries', then run this file again.
SELECT 'Same Day Fridge Repair' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug LIKE 'same-day-fridge-repair%' OR cs.name LIKE 'Same Day Fridge Repair%') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug LIKE 'same-day-fridge-repair%' OR cs.name LIKE 'Same Day Fridge Repair%') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug LIKE 'same-day-fridge-repair%' OR cs.name LIKE 'Same Day Fridge Repair%') WHERE x.is_baseline = 0 AND x.week_start = '2026-12-19') AS search_console_week_added,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug LIKE 'same-day-fridge-repair%' OR cs.name LIKE 'Same Day Fridge Repair%') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-01') AS business_profile_month_added,
       0 AS business_profile_expected
UNION ALL
SELECT 'Fridge Repairs Blacktown' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug = 'fridge-repair-blacktown' OR cs.name LIKE 'Fridge Repair%Blacktown%') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'fridge-repair-blacktown' OR cs.name LIKE 'Fridge Repair%Blacktown%') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'fridge-repair-blacktown' OR cs.name LIKE 'Fridge Repair%Blacktown%') WHERE x.is_baseline = 0 AND x.week_start = '2026-12-22') AS search_console_week_added,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'fridge-repair-blacktown' OR cs.name LIKE 'Fridge Repair%Blacktown%') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-01') AS business_profile_month_added,
       0 AS business_profile_expected
UNION ALL
SELECT 'Fridge Repairs Parramatta' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug = 'fridge-repair-parramatta' OR cs.name LIKE 'Fridge Repair%Parramatta%') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'fridge-repair-parramatta' OR cs.name LIKE 'Fridge Repair%Parramatta%') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'fridge-repair-parramatta' OR cs.name LIKE 'Fridge Repair%Parramatta%') WHERE x.is_baseline = 0 AND x.week_start = '2026-12-19') AS search_console_week_added,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'fridge-repair-parramatta' OR cs.name LIKE 'Fridge Repair%Parramatta%') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-01') AS business_profile_month_added,
       0 AS business_profile_expected
UNION ALL
SELECT 'Fridge Repairs Near Me' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug IN ('fridge-repairs-near-me', 'fridge-repair-near-me') OR cs.name LIKE 'Fridge Repair%Near Me%') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug IN ('fridge-repairs-near-me', 'fridge-repair-near-me') OR cs.name LIKE 'Fridge Repair%Near Me%') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug IN ('fridge-repairs-near-me', 'fridge-repair-near-me') OR cs.name LIKE 'Fridge Repair%Near Me%') WHERE x.is_baseline = 0 AND x.week_start = '2026-12-19') AS search_console_week_added,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug IN ('fridge-repairs-near-me', 'fridge-repair-near-me') OR cs.name LIKE 'Fridge Repair%Near Me%') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-01') AS business_profile_month_added,
       0 AS business_profile_expected
UNION ALL
SELECT 'Quality Appliance Repairs' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug = 'quality-appliance-repairs' OR cs.name = 'Quality Appliance Repairs') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'quality-appliance-repairs' OR cs.name = 'Quality Appliance Repairs') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'quality-appliance-repairs' OR cs.name = 'Quality Appliance Repairs') WHERE x.is_baseline = 0 AND x.week_start = '2026-12-19') AS search_console_week_added,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'quality-appliance-repairs' OR cs.name = 'Quality Appliance Repairs') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-01') AS business_profile_month_added,
       0 AS business_profile_expected
UNION ALL
SELECT 'All Out Detailing' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug = 'all-out-detailing' OR cs.name = 'All Out Detailing') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'all-out-detailing' OR cs.name = 'All Out Detailing') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'all-out-detailing' OR cs.name = 'All Out Detailing') WHERE x.is_baseline = 0 AND x.week_start = '2026-12-22') AS search_console_week_added,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'all-out-detailing' OR cs.name = 'All Out Detailing') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-01') AS business_profile_month_added,
       0 AS business_profile_expected;
