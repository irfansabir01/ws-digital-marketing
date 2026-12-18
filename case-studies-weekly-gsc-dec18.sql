-- Search Console update (week 12 - 18 Dec 2026): Royal Fragrances, Sydney Appliance
-- Services, Cafe Calibre and Appliance Repair Solutions.
--
-- "Last 7 days" (chart axis 12/10/26 - 12/16/26), entered as the week ending today,
-- 12 - 18 Dec 2026:
--
--                              Clicks  Impressions  CTR    Position
--   Royal Fragrances             1.08K     51.2K     2.1%     9.1
--   Sydney Appliance Services      64      7.35K     0.9%    25.7
--   Cafe Calibre                  333      8.39K     4%       8.8
--   Appliance Repair Solutions     17      2.41K     0.7%    29.4
--
-- (Search Console rounds big numbers, e.g. 1.08K is stored as 1,080.)
-- No Generative AI or Business Profile screenshots were sent this week, so those
-- are left exactly as they were: the case study's AI value / picture (if any) still
-- shows the previous week's, and no AI numbers are added for this week.
--
-- For each case study this file:
--   1. Makes sure the weekly table has the CTR / position / Generative AI columns.
--   2. Adds the week as a Weekly Stats row (added to the case study total, the
--      service pages and the homepage totals), only once (re-running updates it)
--      and only when the case study has its starting entry (or no manual numbers
--      a weekly row could replace).
--   3. Sets the case study's "Google Search Console Performance" numbers and picture.
--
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

-- ---------------------------------------------------------------- Royal Fragrances
-- If an earlier version of this file already added the week as 2026-12-10, move it to the new dates.
UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'royal-fragrances' OR cs.name = 'Royal Fragrances')
SET w.week_start = '2026-12-12', w.week_end = '2026-12-18'
WHERE w.is_baseline = 0 AND w.week_start = '2026-12-10'
  AND NOT EXISTS (SELECT 1 FROM (SELECT case_study_id FROM case_study_weekly_stats WHERE is_baseline = 0 AND week_start = '2026-12-12') x WHERE x.case_study_id = w.case_study_id);

INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position)
SELECT cs.id, 0, '', '2026-12-12', '2026-12-18', 1080, 51200, 2.1, 9.1
FROM case_studies cs
WHERE (cs.slug = 'royal-fragrances' OR cs.name = 'Royal Fragrances')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-12-12');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'royal-fragrances' OR cs.name = 'Royal Fragrances')
SET w.week_end = '2026-12-18', w.organic_clicks = 1080, w.search_impressions = 51200, w.gsc_ctr = 2.1, w.gsc_position = 9.1
WHERE w.is_baseline = 0 AND w.week_start = '2026-12-12';

UPDATE case_studies cs SET
    cs.gsc_clicks = '1080',
    cs.gsc_impressions = '51.2K',
    cs.gsc_ctr = '2.1',
    cs.gsc_position = '9.1',
    cs.gsc_image = '/images/case-studies/royal-fragrances-dec16-gsc.png'
WHERE (cs.slug = 'royal-fragrances' OR cs.name = 'Royal Fragrances');

-- ---------------------------------------------------------------- Sydney Appliance Services
-- If an earlier version of this file already added the week as 2026-12-10, move it to the new dates.
UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug LIKE 'sydney-appliance-services%' OR cs.name LIKE 'Sydney Appliance Services%')
SET w.week_start = '2026-12-12', w.week_end = '2026-12-18'
WHERE w.is_baseline = 0 AND w.week_start = '2026-12-10'
  AND NOT EXISTS (SELECT 1 FROM (SELECT case_study_id FROM case_study_weekly_stats WHERE is_baseline = 0 AND week_start = '2026-12-12') x WHERE x.case_study_id = w.case_study_id);

INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position)
SELECT cs.id, 0, '', '2026-12-12', '2026-12-18', 64, 7350, 0.9, 25.7
FROM case_studies cs
WHERE (cs.slug LIKE 'sydney-appliance-services%' OR cs.name LIKE 'Sydney Appliance Services%')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-12-12');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug LIKE 'sydney-appliance-services%' OR cs.name LIKE 'Sydney Appliance Services%')
SET w.week_end = '2026-12-18', w.organic_clicks = 64, w.search_impressions = 7350, w.gsc_ctr = 0.9, w.gsc_position = 25.7
WHERE w.is_baseline = 0 AND w.week_start = '2026-12-12';

UPDATE case_studies cs SET
    cs.gsc_clicks = '64',
    cs.gsc_impressions = '7.35K',
    cs.gsc_ctr = '0.9',
    cs.gsc_position = '25.7',
    cs.gsc_image = '/images/case-studies/sydney-appliance-services-dec16-gsc.png'
WHERE (cs.slug LIKE 'sydney-appliance-services%' OR cs.name LIKE 'Sydney Appliance Services%');

-- ---------------------------------------------------------------- Cafe Calibre
-- If an earlier version of this file already added the week as 2026-12-10, move it to the new dates.
UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'cafe-calibre' OR cs.name = 'Cafe Calibre')
SET w.week_start = '2026-12-12', w.week_end = '2026-12-18'
WHERE w.is_baseline = 0 AND w.week_start = '2026-12-10'
  AND NOT EXISTS (SELECT 1 FROM (SELECT case_study_id FROM case_study_weekly_stats WHERE is_baseline = 0 AND week_start = '2026-12-12') x WHERE x.case_study_id = w.case_study_id);

INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position)
SELECT cs.id, 0, '', '2026-12-12', '2026-12-18', 333, 8390, 4, 8.8
FROM case_studies cs
WHERE (cs.slug = 'cafe-calibre' OR cs.name = 'Cafe Calibre')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-12-12');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'cafe-calibre' OR cs.name = 'Cafe Calibre')
SET w.week_end = '2026-12-18', w.organic_clicks = 333, w.search_impressions = 8390, w.gsc_ctr = 4, w.gsc_position = 8.8
WHERE w.is_baseline = 0 AND w.week_start = '2026-12-12';

UPDATE case_studies cs SET
    cs.gsc_clicks = '333',
    cs.gsc_impressions = '8.39K',
    cs.gsc_ctr = '4',
    cs.gsc_position = '8.8',
    cs.gsc_image = '/images/case-studies/cafe-calibre-dec16-gsc.png'
WHERE (cs.slug = 'cafe-calibre' OR cs.name = 'Cafe Calibre');

-- ---------------------------------------------------------------- Appliance Repair Solutions
-- If an earlier version of this file already added the week as 2026-12-10, move it to the new dates.
UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'appliance-repair-solutions' OR cs.name = 'Appliance Repair Solutions')
SET w.week_start = '2026-12-12', w.week_end = '2026-12-18'
WHERE w.is_baseline = 0 AND w.week_start = '2026-12-10'
  AND NOT EXISTS (SELECT 1 FROM (SELECT case_study_id FROM case_study_weekly_stats WHERE is_baseline = 0 AND week_start = '2026-12-12') x WHERE x.case_study_id = w.case_study_id);

INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position)
SELECT cs.id, 0, '', '2026-12-12', '2026-12-18', 17, 2410, 0.7, 29.4
FROM case_studies cs
WHERE (cs.slug = 'appliance-repair-solutions' OR cs.name = 'Appliance Repair Solutions')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-12-12');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'appliance-repair-solutions' OR cs.name = 'Appliance Repair Solutions')
SET w.week_end = '2026-12-18', w.organic_clicks = 17, w.search_impressions = 2410, w.gsc_ctr = 0.7, w.gsc_position = 29.4
WHERE w.is_baseline = 0 AND w.week_start = '2026-12-12';

UPDATE case_studies cs SET
    cs.gsc_clicks = '17',
    cs.gsc_impressions = '2.41K',
    cs.gsc_ctr = '0.7',
    cs.gsc_position = '29.4',
    cs.gsc_image = '/images/case-studies/appliance-repair-solutions-dec16-gsc.png'
WHERE (cs.slug = 'appliance-repair-solutions' OR cs.name = 'Appliance Repair Solutions');

-- ---------------------------------------------------------------- Result
-- case_studies_found 1 + search_console_week_added 1 = done.
-- found 0 = no case study with that name. found 1 but week_added 0 = the case study
-- has manual Search Console numbers but no starting entry: open Admin -> Case Studies
-- -> Weekly Update (all), press 'Add starting entries', then run this file again.
SELECT 'Royal Fragrances' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug = 'royal-fragrances' OR cs.name = 'Royal Fragrances') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'royal-fragrances' OR cs.name = 'Royal Fragrances') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'royal-fragrances' OR cs.name = 'Royal Fragrances') WHERE x.is_baseline = 0 AND x.week_start = '2026-12-12') AS search_console_week_added,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'royal-fragrances' OR cs.name = 'Royal Fragrances') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-01') AS business_profile_month_added,
       0 AS business_profile_expected
UNION ALL
SELECT 'Sydney Appliance Services' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug LIKE 'sydney-appliance-services%' OR cs.name LIKE 'Sydney Appliance Services%') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug LIKE 'sydney-appliance-services%' OR cs.name LIKE 'Sydney Appliance Services%') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug LIKE 'sydney-appliance-services%' OR cs.name LIKE 'Sydney Appliance Services%') WHERE x.is_baseline = 0 AND x.week_start = '2026-12-12') AS search_console_week_added,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug LIKE 'sydney-appliance-services%' OR cs.name LIKE 'Sydney Appliance Services%') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-01') AS business_profile_month_added,
       0 AS business_profile_expected
UNION ALL
SELECT 'Cafe Calibre' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug = 'cafe-calibre' OR cs.name = 'Cafe Calibre') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'cafe-calibre' OR cs.name = 'Cafe Calibre') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'cafe-calibre' OR cs.name = 'Cafe Calibre') WHERE x.is_baseline = 0 AND x.week_start = '2026-12-12') AS search_console_week_added,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'cafe-calibre' OR cs.name = 'Cafe Calibre') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-01') AS business_profile_month_added,
       0 AS business_profile_expected
UNION ALL
SELECT 'Appliance Repair Solutions' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug = 'appliance-repair-solutions' OR cs.name = 'Appliance Repair Solutions') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'appliance-repair-solutions' OR cs.name = 'Appliance Repair Solutions') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'appliance-repair-solutions' OR cs.name = 'Appliance Repair Solutions') WHERE x.is_baseline = 0 AND x.week_start = '2026-12-12') AS search_console_week_added,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'appliance-repair-solutions' OR cs.name = 'Appliance Repair Solutions') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-01') AS business_profile_month_added,
       0 AS business_profile_expected;
