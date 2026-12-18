-- Search Console update (week 12 - 18 Dec 2026): Fast Fridge Spares, Gilgit Shilajit,
-- Scarlet Homes and Detail Planet.
--
-- "Last 7 days" (chart axis 12/10/26 - 12/16/26), entered as the week ending today,
-- 12 - 18 Dec 2026:
--
--                        Clicks  Impressions  CTR    Position
--   Fast Fridge Spares      138     9.25K     1.5%      9
--   Gilgit Shilajit           0       76      0%       37.1
--   Scarlet Homes             3      130      2.3%     40.1
--   Detail Planet           397     17.8K     2.2%     18.5
--
-- (Search Console rounds big numbers, e.g. 9.25K is stored as 9,250.)
-- No Generative AI or Business Profile screenshots were sent, so those are left
-- exactly as they were.
--
-- Gilgit Shilajit and Scarlet Homes only change something if a case study with
-- that name already exists: the last statement shows case_studies_found 0 for a
-- site that is not on the site yet (nothing is changed for it).
--
-- For each case study this file adds the week as a Weekly Stats row (counted in the
-- case study total, the service pages and the homepage totals), only once (re-running
-- updates it) and only when the case study has its starting entry (or no manual
-- numbers a weekly row could replace), and sets its "Google Search Console
-- Performance" numbers and picture. Safe to re-run.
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

-- ---------------------------------------------------------------- Fast Fridge Spares
-- If an earlier version of this file already added the week as 2026-12-10, move it to the new dates.
UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'fast-fridge-spares' OR cs.name = 'Fast Fridge Spares')
SET w.week_start = '2026-12-12', w.week_end = '2026-12-18'
WHERE w.is_baseline = 0 AND w.week_start = '2026-12-10'
  AND NOT EXISTS (SELECT 1 FROM (SELECT case_study_id FROM case_study_weekly_stats WHERE is_baseline = 0 AND week_start = '2026-12-12') x WHERE x.case_study_id = w.case_study_id);

INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position)
SELECT cs.id, 0, '', '2026-12-12', '2026-12-18', 138, 9250, 1.5, 9
FROM case_studies cs
WHERE (cs.slug = 'fast-fridge-spares' OR cs.name = 'Fast Fridge Spares')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-12-12');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'fast-fridge-spares' OR cs.name = 'Fast Fridge Spares')
SET w.week_end = '2026-12-18', w.organic_clicks = 138, w.search_impressions = 9250, w.gsc_ctr = 1.5, w.gsc_position = 9
WHERE w.is_baseline = 0 AND w.week_start = '2026-12-12';

UPDATE case_studies cs SET
    cs.gsc_clicks = '138',
    cs.gsc_impressions = '9.25K',
    cs.gsc_ctr = '1.5',
    cs.gsc_position = '9',
    cs.gsc_image = '/images/case-studies/fast-fridge-spares-dec16-gsc.png'
WHERE (cs.slug = 'fast-fridge-spares' OR cs.name = 'Fast Fridge Spares');

-- ---------------------------------------------------------------- Gilgit Shilajit
-- If an earlier version of this file already added the week as 2026-12-10, move it to the new dates.
UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug LIKE 'gilgit-shilajit%' OR cs.name LIKE 'Gilgit Shilajit%')
SET w.week_start = '2026-12-12', w.week_end = '2026-12-18'
WHERE w.is_baseline = 0 AND w.week_start = '2026-12-10'
  AND NOT EXISTS (SELECT 1 FROM (SELECT case_study_id FROM case_study_weekly_stats WHERE is_baseline = 0 AND week_start = '2026-12-12') x WHERE x.case_study_id = w.case_study_id);

INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position)
SELECT cs.id, 0, '', '2026-12-12', '2026-12-18', 0, 76, 0, 37.1
FROM case_studies cs
WHERE (cs.slug LIKE 'gilgit-shilajit%' OR cs.name LIKE 'Gilgit Shilajit%')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-12-12');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug LIKE 'gilgit-shilajit%' OR cs.name LIKE 'Gilgit Shilajit%')
SET w.week_end = '2026-12-18', w.organic_clicks = 0, w.search_impressions = 76, w.gsc_ctr = 0, w.gsc_position = 37.1
WHERE w.is_baseline = 0 AND w.week_start = '2026-12-12';

UPDATE case_studies cs SET
    cs.gsc_clicks = '0',
    cs.gsc_impressions = '76',
    cs.gsc_ctr = '0',
    cs.gsc_position = '37.1',
    cs.gsc_image = '/images/case-studies/gilgit-shilajit-dec16-gsc.png'
WHERE (cs.slug LIKE 'gilgit-shilajit%' OR cs.name LIKE 'Gilgit Shilajit%');

-- ---------------------------------------------------------------- Scarlet Homes
-- If an earlier version of this file already added the week as 2026-12-10, move it to the new dates.
UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug LIKE 'scarlet-homes%' OR cs.name LIKE 'Scarlet Homes%')
SET w.week_start = '2026-12-12', w.week_end = '2026-12-18'
WHERE w.is_baseline = 0 AND w.week_start = '2026-12-10'
  AND NOT EXISTS (SELECT 1 FROM (SELECT case_study_id FROM case_study_weekly_stats WHERE is_baseline = 0 AND week_start = '2026-12-12') x WHERE x.case_study_id = w.case_study_id);

INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position)
SELECT cs.id, 0, '', '2026-12-12', '2026-12-18', 3, 130, 2.3, 40.1
FROM case_studies cs
WHERE (cs.slug LIKE 'scarlet-homes%' OR cs.name LIKE 'Scarlet Homes%')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-12-12');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug LIKE 'scarlet-homes%' OR cs.name LIKE 'Scarlet Homes%')
SET w.week_end = '2026-12-18', w.organic_clicks = 3, w.search_impressions = 130, w.gsc_ctr = 2.3, w.gsc_position = 40.1
WHERE w.is_baseline = 0 AND w.week_start = '2026-12-12';

UPDATE case_studies cs SET
    cs.gsc_clicks = '3',
    cs.gsc_impressions = '130',
    cs.gsc_ctr = '2.3',
    cs.gsc_position = '40.1',
    cs.gsc_image = '/images/case-studies/scarlet-homes-dec16-gsc.png'
WHERE (cs.slug LIKE 'scarlet-homes%' OR cs.name LIKE 'Scarlet Homes%');

-- ---------------------------------------------------------------- Detail Planet
-- If an earlier version of this file already added the week as 2026-12-10, move it to the new dates.
UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'detail-planet' OR cs.name = 'Detail Planet')
SET w.week_start = '2026-12-12', w.week_end = '2026-12-18'
WHERE w.is_baseline = 0 AND w.week_start = '2026-12-10'
  AND NOT EXISTS (SELECT 1 FROM (SELECT case_study_id FROM case_study_weekly_stats WHERE is_baseline = 0 AND week_start = '2026-12-12') x WHERE x.case_study_id = w.case_study_id);

INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position)
SELECT cs.id, 0, '', '2026-12-12', '2026-12-18', 397, 17800, 2.2, 18.5
FROM case_studies cs
WHERE (cs.slug = 'detail-planet' OR cs.name = 'Detail Planet')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-12-12');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'detail-planet' OR cs.name = 'Detail Planet')
SET w.week_end = '2026-12-18', w.organic_clicks = 397, w.search_impressions = 17800, w.gsc_ctr = 2.2, w.gsc_position = 18.5
WHERE w.is_baseline = 0 AND w.week_start = '2026-12-12';

UPDATE case_studies cs SET
    cs.gsc_clicks = '397',
    cs.gsc_impressions = '17.8K',
    cs.gsc_ctr = '2.2',
    cs.gsc_position = '18.5',
    cs.gsc_image = '/images/case-studies/detail-planet-dec16-gsc.png'
WHERE (cs.slug = 'detail-planet' OR cs.name = 'Detail Planet');

-- ---------------------------------------------------------------- Result
-- case_studies_found 1 + search_console_week_added 1 = done.
-- found 0 = no case study with that name. found 1 but week_added 0 = the case study
-- has manual Search Console numbers but no starting entry: open Admin -> Case Studies
-- -> Weekly Update (all), press 'Add starting entries', then run this file again.
SELECT 'Fast Fridge Spares' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug = 'fast-fridge-spares' OR cs.name = 'Fast Fridge Spares') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'fast-fridge-spares' OR cs.name = 'Fast Fridge Spares') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'fast-fridge-spares' OR cs.name = 'Fast Fridge Spares') WHERE x.is_baseline = 0 AND x.week_start = '2026-12-12') AS search_console_week_added,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'fast-fridge-spares' OR cs.name = 'Fast Fridge Spares') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-01') AS business_profile_month_added,
       0 AS business_profile_expected
UNION ALL
SELECT 'Gilgit Shilajit' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug LIKE 'gilgit-shilajit%' OR cs.name LIKE 'Gilgit Shilajit%') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug LIKE 'gilgit-shilajit%' OR cs.name LIKE 'Gilgit Shilajit%') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug LIKE 'gilgit-shilajit%' OR cs.name LIKE 'Gilgit Shilajit%') WHERE x.is_baseline = 0 AND x.week_start = '2026-12-12') AS search_console_week_added,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug LIKE 'gilgit-shilajit%' OR cs.name LIKE 'Gilgit Shilajit%') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-01') AS business_profile_month_added,
       0 AS business_profile_expected
UNION ALL
SELECT 'Scarlet Homes' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug LIKE 'scarlet-homes%' OR cs.name LIKE 'Scarlet Homes%') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug LIKE 'scarlet-homes%' OR cs.name LIKE 'Scarlet Homes%') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug LIKE 'scarlet-homes%' OR cs.name LIKE 'Scarlet Homes%') WHERE x.is_baseline = 0 AND x.week_start = '2026-12-12') AS search_console_week_added,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug LIKE 'scarlet-homes%' OR cs.name LIKE 'Scarlet Homes%') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-01') AS business_profile_month_added,
       0 AS business_profile_expected
UNION ALL
SELECT 'Detail Planet' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug = 'detail-planet' OR cs.name = 'Detail Planet') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'detail-planet' OR cs.name = 'Detail Planet') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'detail-planet' OR cs.name = 'Detail Planet') WHERE x.is_baseline = 0 AND x.week_start = '2026-12-12') AS search_console_week_added,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'detail-planet' OR cs.name = 'Detail Planet') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-01') AS business_profile_month_added,
       0 AS business_profile_expected;
