-- Search Console update, entered as the week 30 Nov - 6 Dec 2026:
-- Fast Fridge Spares, Royal Fragrances, Detail Planet and Sydney Appliance
-- Services.
--
-- Source: the Google Search Console "Last 7 days" screenshots (the Performance
-- report and the Generative AI features report for each site).
--
--                         Clicks  Impressions  CTR   Position | AI clicks  AI impressions
--   Fast Fridge Spares       97       7.75K     1.3%    11.3   |    54        2.11K
--   Royal Fragrances        623       32.4K     1.9%    12.4   |    87        4.54K
--   Detail Planet           384         14K     2.7%    15.9   |    41         2.3K
--   Sydney Appliance Svcs    70       6.96K     1%      23.3   |    25        1.14K
-- (Search Console rounds the big numbers, e.g. 7.75K is stored as 7,750.)
--
-- For each case study this file:
--   1. Makes sure the weekly table has the columns for CTR, position and the
--      Generative AI numbers (adds them if missing).
--   2. If an earlier version of this file already added the week with other
--      dates (29 Nov - 5 Dec, or 6 - 12 Dec), moves that row to 30 Nov - 6 Dec
--      (an old duplicate is removed).
--   3. Adds the week as a Weekly Stats row (30 Nov - 6 Dec 2026) so it is added
--      to the case study total, the service pages and the homepage totals. If the
--      week is already there it is updated, never doubled. The row is only added
--      when the case study already has its starting entry (or has no manual
--      Search Console / GBP numbers that a weekly row could replace).
--   4. Sets the case study's "Google Search Console Performance" figures and
--      screenshots (Search Performance + Generative AI Features) to this week.
--      NOTE: this replaces whatever that section showed before.
--
-- The very last statement shows what happened for each case study, so you can
-- see at a glance if one was not found. Safe to re-run. Run in Hostinger hPanel
-- -> phpMyAdmin -> SQL tab (paste the whole file and click Go).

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
UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'fast-fridge-spares' OR cs.name = 'Fast Fridge Spares')
SET w.week_start = '2026-11-30', w.week_end = '2026-12-06'
WHERE w.is_baseline = 0 AND ((w.week_start = '2026-11-29' AND w.week_end = '2026-12-05') OR (w.week_start = '2026-12-06' AND w.week_end = '2026-12-12')) AND w.organic_clicks = 97
  AND NOT EXISTS (SELECT 1 FROM (SELECT case_study_id FROM case_study_weekly_stats WHERE is_baseline = 0 AND week_start = '2026-11-30') n WHERE n.case_study_id = w.case_study_id);

DELETE w FROM case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'fast-fridge-spares' OR cs.name = 'Fast Fridge Spares')
WHERE w.is_baseline = 0 AND ((w.week_start = '2026-11-29' AND w.week_end = '2026-12-05') OR (w.week_start = '2026-12-06' AND w.week_end = '2026-12-12')) AND w.organic_clicks = 97;

DELETE w FROM case_study_weekly_stats w
JOIN case_study_weekly_stats keep ON keep.case_study_id = w.case_study_id AND keep.is_baseline = 0 AND keep.week_start = w.week_start AND keep.id < w.id
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'fast-fridge-spares' OR cs.name = 'Fast Fridge Spares')
WHERE w.is_baseline = 0 AND w.week_start = '2026-11-30';

INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position, ai_clicks, ai_impressions)
SELECT cs.id, 0, '', '2026-11-30', '2026-12-06', 97, 7750, 1.3, 11.3, 54, 2110
FROM case_studies cs
WHERE (cs.slug = 'fast-fridge-spares' OR cs.name = 'Fast Fridge Spares')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-11-30');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'fast-fridge-spares' OR cs.name = 'Fast Fridge Spares')
SET w.week_end = '2026-12-06', w.organic_clicks = 97, w.search_impressions = 7750, w.gsc_ctr = 1.3, w.gsc_position = 11.3, w.ai_clicks = 54, w.ai_impressions = 2110
WHERE w.is_baseline = 0 AND w.week_start = '2026-11-30';

UPDATE case_studies cs SET
    cs.gsc_clicks = '97',
    cs.gsc_impressions = '7.75K',
    cs.gsc_ctr = '1.3',
    cs.gsc_position = '11.3',
    cs.gsc_image = '/images/case-studies/fast-fridge-spares-dec05-gsc.png',
    cs.gsc_ai_value = '2.11K',
    cs.gsc_ai_image = '/images/case-studies/fast-fridge-spares-dec05-gsc-ai.png'
WHERE (cs.slug = 'fast-fridge-spares' OR cs.name = 'Fast Fridge Spares');

-- ---------------------------------------------------------------- Royal Fragrances
UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'royal-fragrances' OR cs.name = 'Royal Fragrances')
SET w.week_start = '2026-11-30', w.week_end = '2026-12-06'
WHERE w.is_baseline = 0 AND ((w.week_start = '2026-11-29' AND w.week_end = '2026-12-05') OR (w.week_start = '2026-12-06' AND w.week_end = '2026-12-12')) AND w.organic_clicks = 623
  AND NOT EXISTS (SELECT 1 FROM (SELECT case_study_id FROM case_study_weekly_stats WHERE is_baseline = 0 AND week_start = '2026-11-30') n WHERE n.case_study_id = w.case_study_id);

DELETE w FROM case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'royal-fragrances' OR cs.name = 'Royal Fragrances')
WHERE w.is_baseline = 0 AND ((w.week_start = '2026-11-29' AND w.week_end = '2026-12-05') OR (w.week_start = '2026-12-06' AND w.week_end = '2026-12-12')) AND w.organic_clicks = 623;

DELETE w FROM case_study_weekly_stats w
JOIN case_study_weekly_stats keep ON keep.case_study_id = w.case_study_id AND keep.is_baseline = 0 AND keep.week_start = w.week_start AND keep.id < w.id
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'royal-fragrances' OR cs.name = 'Royal Fragrances')
WHERE w.is_baseline = 0 AND w.week_start = '2026-11-30';

INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position, ai_clicks, ai_impressions)
SELECT cs.id, 0, '', '2026-11-30', '2026-12-06', 623, 32400, 1.9, 12.4, 87, 4540
FROM case_studies cs
WHERE (cs.slug = 'royal-fragrances' OR cs.name = 'Royal Fragrances')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-11-30');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'royal-fragrances' OR cs.name = 'Royal Fragrances')
SET w.week_end = '2026-12-06', w.organic_clicks = 623, w.search_impressions = 32400, w.gsc_ctr = 1.9, w.gsc_position = 12.4, w.ai_clicks = 87, w.ai_impressions = 4540
WHERE w.is_baseline = 0 AND w.week_start = '2026-11-30';

UPDATE case_studies cs SET
    cs.gsc_clicks = '623',
    cs.gsc_impressions = '32.4K',
    cs.gsc_ctr = '1.9',
    cs.gsc_position = '12.4',
    cs.gsc_image = '/images/case-studies/royal-fragrances-dec05-gsc.png',
    cs.gsc_ai_value = '4.54K',
    cs.gsc_ai_image = '/images/case-studies/royal-fragrances-dec05-gsc-ai.png'
WHERE (cs.slug = 'royal-fragrances' OR cs.name = 'Royal Fragrances');

-- ---------------------------------------------------------------- Detail Planet
UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug LIKE 'detail-planet%' OR cs.name LIKE 'Detail Planet%')
SET w.week_start = '2026-11-30', w.week_end = '2026-12-06'
WHERE w.is_baseline = 0 AND ((w.week_start = '2026-11-29' AND w.week_end = '2026-12-05') OR (w.week_start = '2026-12-06' AND w.week_end = '2026-12-12')) AND w.organic_clicks = 384
  AND NOT EXISTS (SELECT 1 FROM (SELECT case_study_id FROM case_study_weekly_stats WHERE is_baseline = 0 AND week_start = '2026-11-30') n WHERE n.case_study_id = w.case_study_id);

DELETE w FROM case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug LIKE 'detail-planet%' OR cs.name LIKE 'Detail Planet%')
WHERE w.is_baseline = 0 AND ((w.week_start = '2026-11-29' AND w.week_end = '2026-12-05') OR (w.week_start = '2026-12-06' AND w.week_end = '2026-12-12')) AND w.organic_clicks = 384;

DELETE w FROM case_study_weekly_stats w
JOIN case_study_weekly_stats keep ON keep.case_study_id = w.case_study_id AND keep.is_baseline = 0 AND keep.week_start = w.week_start AND keep.id < w.id
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug LIKE 'detail-planet%' OR cs.name LIKE 'Detail Planet%')
WHERE w.is_baseline = 0 AND w.week_start = '2026-11-30';

INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position, ai_clicks, ai_impressions)
SELECT cs.id, 0, '', '2026-11-30', '2026-12-06', 384, 14000, 2.7, 15.9, 41, 2300
FROM case_studies cs
WHERE (cs.slug LIKE 'detail-planet%' OR cs.name LIKE 'Detail Planet%')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-11-30');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug LIKE 'detail-planet%' OR cs.name LIKE 'Detail Planet%')
SET w.week_end = '2026-12-06', w.organic_clicks = 384, w.search_impressions = 14000, w.gsc_ctr = 2.7, w.gsc_position = 15.9, w.ai_clicks = 41, w.ai_impressions = 2300
WHERE w.is_baseline = 0 AND w.week_start = '2026-11-30';

UPDATE case_studies cs SET
    cs.gsc_clicks = '384',
    cs.gsc_impressions = '14K',
    cs.gsc_ctr = '2.7',
    cs.gsc_position = '15.9',
    cs.gsc_image = '/images/case-studies/detail-planet-dec05-gsc.png',
    cs.gsc_ai_value = '2.3K',
    cs.gsc_ai_image = '/images/case-studies/detail-planet-dec05-gsc-ai.png'
WHERE (cs.slug LIKE 'detail-planet%' OR cs.name LIKE 'Detail Planet%');

-- ---------------------------------------------------------------- Sydney Appliance Services
UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug LIKE 'sydney-appliance-services%' OR cs.name LIKE 'Sydney Appliance Services%')
SET w.week_start = '2026-11-30', w.week_end = '2026-12-06'
WHERE w.is_baseline = 0 AND ((w.week_start = '2026-11-29' AND w.week_end = '2026-12-05') OR (w.week_start = '2026-12-06' AND w.week_end = '2026-12-12')) AND w.organic_clicks = 70
  AND NOT EXISTS (SELECT 1 FROM (SELECT case_study_id FROM case_study_weekly_stats WHERE is_baseline = 0 AND week_start = '2026-11-30') n WHERE n.case_study_id = w.case_study_id);

DELETE w FROM case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug LIKE 'sydney-appliance-services%' OR cs.name LIKE 'Sydney Appliance Services%')
WHERE w.is_baseline = 0 AND ((w.week_start = '2026-11-29' AND w.week_end = '2026-12-05') OR (w.week_start = '2026-12-06' AND w.week_end = '2026-12-12')) AND w.organic_clicks = 70;

DELETE w FROM case_study_weekly_stats w
JOIN case_study_weekly_stats keep ON keep.case_study_id = w.case_study_id AND keep.is_baseline = 0 AND keep.week_start = w.week_start AND keep.id < w.id
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug LIKE 'sydney-appliance-services%' OR cs.name LIKE 'Sydney Appliance Services%')
WHERE w.is_baseline = 0 AND w.week_start = '2026-11-30';

INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position, ai_clicks, ai_impressions)
SELECT cs.id, 0, '', '2026-11-30', '2026-12-06', 70, 6960, 1, 23.3, 25, 1140
FROM case_studies cs
WHERE (cs.slug LIKE 'sydney-appliance-services%' OR cs.name LIKE 'Sydney Appliance Services%')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-11-30');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug LIKE 'sydney-appliance-services%' OR cs.name LIKE 'Sydney Appliance Services%')
SET w.week_end = '2026-12-06', w.organic_clicks = 70, w.search_impressions = 6960, w.gsc_ctr = 1, w.gsc_position = 23.3, w.ai_clicks = 25, w.ai_impressions = 1140
WHERE w.is_baseline = 0 AND w.week_start = '2026-11-30';

UPDATE case_studies cs SET
    cs.gsc_clicks = '70',
    cs.gsc_impressions = '6.96K',
    cs.gsc_ctr = '1',
    cs.gsc_position = '23.3',
    cs.gsc_image = '/images/case-studies/sydney-appliance-services-dec05-gsc.png',
    cs.gsc_ai_value = '1.14K',
    cs.gsc_ai_image = '/images/case-studies/sydney-appliance-services-dec05-gsc-ai.png'
WHERE (cs.slug LIKE 'sydney-appliance-services%' OR cs.name LIKE 'Sydney Appliance Services%');

-- ---------------------------------------------------------------- Result
-- case_studies_found 1 + week_added 1 = done. found 0 = no case study with that name.
-- found 1 + week_added 0 = the case study has manual Search Console numbers but no
-- starting entry: open Admin -> Case Studies -> Weekly Update (all) and press
-- 'Add starting entries', then run this file again.
SELECT 'Fast Fridge Spares' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug = 'fast-fridge-spares' OR cs.name = 'Fast Fridge Spares') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'fast-fridge-spares' OR cs.name = 'Fast Fridge Spares') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'fast-fridge-spares' OR cs.name = 'Fast Fridge Spares') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-30') AS week_added
UNION ALL
SELECT 'Royal Fragrances' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug = 'royal-fragrances' OR cs.name = 'Royal Fragrances') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'royal-fragrances' OR cs.name = 'Royal Fragrances') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'royal-fragrances' OR cs.name = 'Royal Fragrances') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-30') AS week_added
UNION ALL
SELECT 'Detail Planet' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug LIKE 'detail-planet%' OR cs.name LIKE 'Detail Planet%') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug LIKE 'detail-planet%' OR cs.name LIKE 'Detail Planet%') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug LIKE 'detail-planet%' OR cs.name LIKE 'Detail Planet%') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-30') AS week_added
UNION ALL
SELECT 'Sydney Appliance Services' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug LIKE 'sydney-appliance-services%' OR cs.name LIKE 'Sydney Appliance Services%') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug LIKE 'sydney-appliance-services%' OR cs.name LIKE 'Sydney Appliance Services%') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug LIKE 'sydney-appliance-services%' OR cs.name LIKE 'Sydney Appliance Services%') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-30') AS week_added;
