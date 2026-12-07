-- Search Console + Business Profile update: On Crew, Freak Eats Australia, Fridge
-- Experts, Fridge Repair Experts, Fast Appliance Repairs, AI Appliance Repairs and
-- Ace Fridge Repairs Sydney.
--
-- SEARCH CONSOLE ("Last 7 days", chart axis 11/29/26 - 12/5/26), entered as the
-- week 30 Nov - 6 Dec 2026 like the other sites:
--
--                          Clicks  Impressions  CTR   Position | AI clicks  AI impressions
--   On Crew                   35       6.15K     0.6%   17.1   |     8        1.06K
--   Freak Eats Australia      79       8.19K     1%     18     |     3          512
--   Fridge Experts            48       10.4K     0.5%   44.3   |    20          1.2K
--   Fridge Repair Experts     30       8.64K     0.3%   54.9   |    13          514
--   Fast Appliance Repairs    89       17.2K     0.5%   30     |    16         1.53K
--   AI Appliance Repairs      46       3.71K     1.2%   23.4   |     5          329
--   Ace Fridge Repairs Syd   102       15.5K     0.7%   36.7   |    24         1.43K
--
-- BUSINESS PROFILE (the screenshots are for the MONTH of November 2026, 1 - 30
-- Nov, not a week), so it is entered as its own row dated 1 - 30 Nov 2026:
--
--                          Interactions  Calls  Directions  Website clicks
--   Freak Eats Australia        87        (only the overview screenshot was sent)
--   Fridge Experts              96        18       54          24
--   Fridge Repair Experts       88        20       53          15
--   Fast Appliance Repairs     277       117       35         125
--   AI Appliance Repairs       191        46       58          79   (+ 8 chat clicks)
--   Ace Fridge Repairs Syd     121        35       43          39
--   On Crew                   (no Business Profile screenshots were sent)
-- (Search Console rounds big numbers, e.g. 6.15K is stored as 6,150.)
--
-- For each case study this file:
--   1. Makes sure the weekly table has the CTR / position / Generative AI columns.
--   2. Adds the Search Console week (30 Nov - 6 Dec) and the Business Profile
--      month (1 - 30 Nov) as Weekly Stats rows, so they are added to the case
--      study total, the service pages and the homepage totals. Each is added only
--      once (re-running updates it), and only when the case study has its starting
--      entry (or no manual numbers a weekly row could replace).
--   3. Sets the case study's "Google Search Console Performance" and "Google
--      Business Profile Performance" sections (numbers + screenshots) to these.
--      NOTE: this replaces what those sections showed before.
--
-- If the November Business Profile numbers were already added to the totals some
-- other way (e.g. typed into a weekly row), delete that row in Admin -> Weekly
-- Stats so they are not counted twice.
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

-- ---------------------------------------------------------------- On Crew
INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position, ai_clicks, ai_impressions)
SELECT cs.id, 0, '', '2026-11-30', '2026-12-06', 35, 6150, 0.6, 17.1, 8, 1060
FROM case_studies cs
WHERE (cs.slug = 'on-crew' OR cs.name = 'On Crew')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-11-30');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'on-crew' OR cs.name = 'On Crew')
SET w.week_end = '2026-12-06', w.organic_clicks = 35, w.search_impressions = 6150, w.gsc_ctr = 0.6, w.gsc_position = 17.1, w.ai_clicks = 8, w.ai_impressions = 1060
WHERE w.is_baseline = 0 AND w.week_start = '2026-11-30';

UPDATE case_studies cs SET
    cs.gsc_clicks = '35',
    cs.gsc_impressions = '6.15K',
    cs.gsc_ctr = '0.6',
    cs.gsc_position = '17.1',
    cs.gsc_image = '/images/case-studies/on-crew-dec06-gsc.png',
    cs.gsc_ai_value = '1.06K',
    cs.gsc_ai_image = '/images/case-studies/on-crew-dec06-gsc-ai.png'
WHERE (cs.slug = 'on-crew' OR cs.name = 'On Crew');

-- ---------------------------------------------------------------- Freak Eats Australia
INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position, ai_clicks, ai_impressions)
SELECT cs.id, 0, '', '2026-11-30', '2026-12-06', 79, 8190, 1, 18, 3, 512
FROM case_studies cs
WHERE (cs.slug IN ('freak-eats-australia', 'freak-eats'))
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-11-30');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug IN ('freak-eats-australia', 'freak-eats'))
SET w.week_end = '2026-12-06', w.organic_clicks = 79, w.search_impressions = 8190, w.gsc_ctr = 1, w.gsc_position = 18, w.ai_clicks = 3, w.ai_impressions = 512
WHERE w.is_baseline = 0 AND w.week_start = '2026-11-30';

INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, gbp_interactions)
SELECT cs.id, 0, '', '2026-11-01', '2026-11-30', 87
FROM case_studies cs
WHERE (cs.slug IN ('freak-eats-australia', 'freak-eats'))
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-11-01');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug IN ('freak-eats-australia', 'freak-eats'))
SET w.week_end = '2026-11-30', w.gbp_interactions = 87
WHERE w.is_baseline = 0 AND w.week_start = '2026-11-01';

UPDATE case_studies cs SET
    cs.gsc_clicks = '79',
    cs.gsc_impressions = '8.19K',
    cs.gsc_ctr = '1',
    cs.gsc_position = '18',
    cs.gsc_image = '/images/case-studies/freak-eats-australia-dec06-gsc.png',
    cs.gsc_ai_value = '512',
    cs.gsc_ai_image = '/images/case-studies/freak-eats-australia-dec06-gsc-ai.png',
    cs.gbp_interactions = '87',
    cs.gbp_image = '/images/case-studies/freak-eats-australia-dec06-gbp.png'
WHERE (cs.slug IN ('freak-eats-australia', 'freak-eats'));

-- ---------------------------------------------------------------- Fridge Experts
INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position, ai_clicks, ai_impressions)
SELECT cs.id, 0, '', '2026-11-30', '2026-12-06', 48, 10400, 0.5, 44.3, 20, 1200
FROM case_studies cs
WHERE (cs.slug = 'fridge-experts' OR cs.name = 'Fridge Experts')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-11-30');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'fridge-experts' OR cs.name = 'Fridge Experts')
SET w.week_end = '2026-12-06', w.organic_clicks = 48, w.search_impressions = 10400, w.gsc_ctr = 0.5, w.gsc_position = 44.3, w.ai_clicks = 20, w.ai_impressions = 1200
WHERE w.is_baseline = 0 AND w.week_start = '2026-11-30';

INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, gbp_interactions, gbp_calls, gbp_directions, gbp_website_clicks)
SELECT cs.id, 0, '', '2026-11-01', '2026-11-30', 96, 18, 54, 24
FROM case_studies cs
WHERE (cs.slug = 'fridge-experts' OR cs.name = 'Fridge Experts')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-11-01');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'fridge-experts' OR cs.name = 'Fridge Experts')
SET w.week_end = '2026-11-30', w.gbp_interactions = 96, w.gbp_calls = 18, w.gbp_directions = 54, w.gbp_website_clicks = 24
WHERE w.is_baseline = 0 AND w.week_start = '2026-11-01';

UPDATE case_studies cs SET
    cs.gsc_clicks = '48',
    cs.gsc_impressions = '10.4K',
    cs.gsc_ctr = '0.5',
    cs.gsc_position = '44.3',
    cs.gsc_image = '/images/case-studies/fridge-experts-dec06-gsc.png',
    cs.gsc_ai_value = '1.2K',
    cs.gsc_ai_image = '/images/case-studies/fridge-experts-dec06-gsc-ai.png',
    cs.gbp_interactions = '96',
    cs.gbp_calls = '18',
    cs.gbp_directions = '54',
    cs.gbp_website_clicks = '24',
    cs.gbp_image = '/images/case-studies/fridge-experts-dec06-gbp.png',
    cs.gbp_calls_image = '/images/case-studies/fridge-experts-dec06-gbp-calls.png',
    cs.gbp_directions_image = '/images/case-studies/fridge-experts-dec06-gbp-directions.png',
    cs.gbp_website_image = '/images/case-studies/fridge-experts-dec06-gbp-website.png'
WHERE (cs.slug = 'fridge-experts' OR cs.name = 'Fridge Experts');

-- ---------------------------------------------------------------- Fridge Repair Experts
INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position, ai_clicks, ai_impressions)
SELECT cs.id, 0, '', '2026-11-30', '2026-12-06', 30, 8640, 0.3, 54.9, 13, 514
FROM case_studies cs
WHERE (cs.slug = 'fridge-repair-experts' OR cs.name LIKE 'Fridge Repair Experts%')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-11-30');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'fridge-repair-experts' OR cs.name LIKE 'Fridge Repair Experts%')
SET w.week_end = '2026-12-06', w.organic_clicks = 30, w.search_impressions = 8640, w.gsc_ctr = 0.3, w.gsc_position = 54.9, w.ai_clicks = 13, w.ai_impressions = 514
WHERE w.is_baseline = 0 AND w.week_start = '2026-11-30';

INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, gbp_interactions, gbp_calls, gbp_directions, gbp_website_clicks)
SELECT cs.id, 0, '', '2026-11-01', '2026-11-30', 88, 20, 53, 15
FROM case_studies cs
WHERE (cs.slug = 'fridge-repair-experts' OR cs.name LIKE 'Fridge Repair Experts%')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-11-01');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'fridge-repair-experts' OR cs.name LIKE 'Fridge Repair Experts%')
SET w.week_end = '2026-11-30', w.gbp_interactions = 88, w.gbp_calls = 20, w.gbp_directions = 53, w.gbp_website_clicks = 15
WHERE w.is_baseline = 0 AND w.week_start = '2026-11-01';

UPDATE case_studies cs SET
    cs.gsc_clicks = '30',
    cs.gsc_impressions = '8.64K',
    cs.gsc_ctr = '0.3',
    cs.gsc_position = '54.9',
    cs.gsc_image = '/images/case-studies/fridge-repair-experts-dec06-gsc.png',
    cs.gsc_ai_value = '514',
    cs.gsc_ai_image = '/images/case-studies/fridge-repair-experts-dec06-gsc-ai.png',
    cs.gbp_interactions = '88',
    cs.gbp_calls = '20',
    cs.gbp_directions = '53',
    cs.gbp_website_clicks = '15',
    cs.gbp_image = '/images/case-studies/fridge-repair-experts-dec06-gbp.png',
    cs.gbp_calls_image = '/images/case-studies/fridge-repair-experts-dec06-gbp-calls.png',
    cs.gbp_directions_image = '/images/case-studies/fridge-repair-experts-dec06-gbp-directions.png',
    cs.gbp_website_image = '/images/case-studies/fridge-repair-experts-dec06-gbp-website.png'
WHERE (cs.slug = 'fridge-repair-experts' OR cs.name LIKE 'Fridge Repair Experts%');

-- ---------------------------------------------------------------- Fast Appliance Repairs
INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position, ai_clicks, ai_impressions)
SELECT cs.id, 0, '', '2026-11-30', '2026-12-06', 89, 17200, 0.5, 30, 16, 1530
FROM case_studies cs
WHERE (cs.slug = 'fast-appliance-repairs' OR cs.name = 'Fast Appliance Repairs')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-11-30');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'fast-appliance-repairs' OR cs.name = 'Fast Appliance Repairs')
SET w.week_end = '2026-12-06', w.organic_clicks = 89, w.search_impressions = 17200, w.gsc_ctr = 0.5, w.gsc_position = 30, w.ai_clicks = 16, w.ai_impressions = 1530
WHERE w.is_baseline = 0 AND w.week_start = '2026-11-30';

INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, gbp_interactions, gbp_calls, gbp_directions, gbp_website_clicks)
SELECT cs.id, 0, '', '2026-11-01', '2026-11-30', 277, 117, 35, 125
FROM case_studies cs
WHERE (cs.slug = 'fast-appliance-repairs' OR cs.name = 'Fast Appliance Repairs')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-11-01');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'fast-appliance-repairs' OR cs.name = 'Fast Appliance Repairs')
SET w.week_end = '2026-11-30', w.gbp_interactions = 277, w.gbp_calls = 117, w.gbp_directions = 35, w.gbp_website_clicks = 125
WHERE w.is_baseline = 0 AND w.week_start = '2026-11-01';

UPDATE case_studies cs SET
    cs.gsc_clicks = '89',
    cs.gsc_impressions = '17.2K',
    cs.gsc_ctr = '0.5',
    cs.gsc_position = '30',
    cs.gsc_image = '/images/case-studies/fast-appliance-repairs-dec06-gsc.png',
    cs.gsc_ai_value = '1.53K',
    cs.gsc_ai_image = '/images/case-studies/fast-appliance-repairs-dec06-gsc-ai.png',
    cs.gbp_interactions = '277',
    cs.gbp_calls = '117',
    cs.gbp_directions = '35',
    cs.gbp_website_clicks = '125',
    cs.gbp_image = '/images/case-studies/fast-appliance-repairs-dec06-gbp.png',
    cs.gbp_calls_image = '/images/case-studies/fast-appliance-repairs-dec06-gbp-calls.png',
    cs.gbp_directions_image = '/images/case-studies/fast-appliance-repairs-dec06-gbp-directions.png',
    cs.gbp_website_image = '/images/case-studies/fast-appliance-repairs-dec06-gbp-website.png'
WHERE (cs.slug = 'fast-appliance-repairs' OR cs.name = 'Fast Appliance Repairs');

-- ---------------------------------------------------------------- AI Appliance Repairs
INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position, ai_clicks, ai_impressions)
SELECT cs.id, 0, '', '2026-11-30', '2026-12-06', 46, 3710, 1.2, 23.4, 5, 329
FROM case_studies cs
WHERE (cs.slug = 'ai-appliance-repairs' OR cs.name = 'AI Appliance Repairs')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-11-30');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'ai-appliance-repairs' OR cs.name = 'AI Appliance Repairs')
SET w.week_end = '2026-12-06', w.organic_clicks = 46, w.search_impressions = 3710, w.gsc_ctr = 1.2, w.gsc_position = 23.4, w.ai_clicks = 5, w.ai_impressions = 329
WHERE w.is_baseline = 0 AND w.week_start = '2026-11-30';

INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, gbp_interactions, gbp_calls, gbp_directions, gbp_website_clicks, gbp_chat_clicks)
SELECT cs.id, 0, '', '2026-11-01', '2026-11-30', 191, 46, 58, 79, 8
FROM case_studies cs
WHERE (cs.slug = 'ai-appliance-repairs' OR cs.name = 'AI Appliance Repairs')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-11-01');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'ai-appliance-repairs' OR cs.name = 'AI Appliance Repairs')
SET w.week_end = '2026-11-30', w.gbp_interactions = 191, w.gbp_calls = 46, w.gbp_directions = 58, w.gbp_website_clicks = 79, w.gbp_chat_clicks = 8
WHERE w.is_baseline = 0 AND w.week_start = '2026-11-01';

UPDATE case_studies cs SET
    cs.gsc_clicks = '46',
    cs.gsc_impressions = '3.71K',
    cs.gsc_ctr = '1.2',
    cs.gsc_position = '23.4',
    cs.gsc_image = '/images/case-studies/ai-appliance-repairs-dec06-gsc.png',
    cs.gsc_ai_value = '329',
    cs.gsc_ai_image = '/images/case-studies/ai-appliance-repairs-dec06-gsc-ai.png',
    cs.gbp_interactions = '191',
    cs.gbp_calls = '46',
    cs.gbp_directions = '58',
    cs.gbp_website_clicks = '79',
    cs.gbp_image = '/images/case-studies/ai-appliance-repairs-dec06-gbp.png',
    cs.gbp_calls_image = '/images/case-studies/ai-appliance-repairs-dec06-gbp-calls.png',
    cs.gbp_directions_image = '/images/case-studies/ai-appliance-repairs-dec06-gbp-directions.png',
    cs.gbp_website_image = '/images/case-studies/ai-appliance-repairs-dec06-gbp-website.png',
    cs.gbp_extra_label = 'Chat Clicks',
    cs.gbp_extra_value = '8',
    cs.gbp_extra_image = '/images/case-studies/ai-appliance-repairs-dec06-gbp-chat.png'
WHERE (cs.slug = 'ai-appliance-repairs' OR cs.name = 'AI Appliance Repairs');

-- ---------------------------------------------------------------- Ace Fridge Repairs Sydney
INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position, ai_clicks, ai_impressions)
SELECT cs.id, 0, '', '2026-11-30', '2026-12-06', 102, 15500, 0.7, 36.7, 24, 1430
FROM case_studies cs
WHERE (cs.slug = 'ace-fridge-repairs-sydney' OR cs.name = 'Ace Fridge Repairs Sydney')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-11-30');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'ace-fridge-repairs-sydney' OR cs.name = 'Ace Fridge Repairs Sydney')
SET w.week_end = '2026-12-06', w.organic_clicks = 102, w.search_impressions = 15500, w.gsc_ctr = 0.7, w.gsc_position = 36.7, w.ai_clicks = 24, w.ai_impressions = 1430
WHERE w.is_baseline = 0 AND w.week_start = '2026-11-30';

INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, gbp_interactions, gbp_calls, gbp_directions, gbp_website_clicks)
SELECT cs.id, 0, '', '2026-11-01', '2026-11-30', 121, 35, 43, 39
FROM case_studies cs
WHERE (cs.slug = 'ace-fridge-repairs-sydney' OR cs.name = 'Ace Fridge Repairs Sydney')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-11-01');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug = 'ace-fridge-repairs-sydney' OR cs.name = 'Ace Fridge Repairs Sydney')
SET w.week_end = '2026-11-30', w.gbp_interactions = 121, w.gbp_calls = 35, w.gbp_directions = 43, w.gbp_website_clicks = 39
WHERE w.is_baseline = 0 AND w.week_start = '2026-11-01';

UPDATE case_studies cs SET
    cs.gsc_clicks = '102',
    cs.gsc_impressions = '15.5K',
    cs.gsc_ctr = '0.7',
    cs.gsc_position = '36.7',
    cs.gsc_image = '/images/case-studies/ace-fridge-repairs-sydney-dec06-gsc.png',
    cs.gsc_ai_value = '1.43K',
    cs.gsc_ai_image = '/images/case-studies/ace-fridge-repairs-sydney-dec06-gsc-ai.png',
    cs.gbp_interactions = '121',
    cs.gbp_calls = '35',
    cs.gbp_directions = '43',
    cs.gbp_website_clicks = '39',
    cs.gbp_image = '/images/case-studies/ace-fridge-repairs-sydney-dec06-gbp.png',
    cs.gbp_calls_image = '/images/case-studies/ace-fridge-repairs-sydney-dec06-gbp-calls.png',
    cs.gbp_directions_image = '/images/case-studies/ace-fridge-repairs-sydney-dec06-gbp-directions.png',
    cs.gbp_website_image = '/images/case-studies/ace-fridge-repairs-sydney-dec06-gbp-website.png'
WHERE (cs.slug = 'ace-fridge-repairs-sydney' OR cs.name = 'Ace Fridge Repairs Sydney');

-- ---------------------------------------------------------------- Result
-- case_studies_found 1 + search_console_week_added 1 = done (and
-- business_profile_month_added 1 wherever business_profile_expected is 1).
-- found 0 = no case study with that name. found 1 but week_added 0 = the case study
-- has manual Search Console numbers but no starting entry: open Admin -> Case Studies
-- -> Weekly Update (all), press 'Add starting entries', then run this file again.
SELECT 'On Crew' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug = 'on-crew' OR cs.name = 'On Crew') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'on-crew' OR cs.name = 'On Crew') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'on-crew' OR cs.name = 'On Crew') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-30') AS search_console_week_added,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'on-crew' OR cs.name = 'On Crew') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-01') AS business_profile_month_added,
       0 AS business_profile_expected
UNION ALL
SELECT 'Freak Eats Australia' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug IN ('freak-eats-australia', 'freak-eats')) AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug IN ('freak-eats-australia', 'freak-eats')) WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug IN ('freak-eats-australia', 'freak-eats')) WHERE x.is_baseline = 0 AND x.week_start = '2026-11-30') AS search_console_week_added,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug IN ('freak-eats-australia', 'freak-eats')) WHERE x.is_baseline = 0 AND x.week_start = '2026-11-01') AS business_profile_month_added,
       1 AS business_profile_expected
UNION ALL
SELECT 'Fridge Experts' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug = 'fridge-experts' OR cs.name = 'Fridge Experts') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'fridge-experts' OR cs.name = 'Fridge Experts') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'fridge-experts' OR cs.name = 'Fridge Experts') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-30') AS search_console_week_added,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'fridge-experts' OR cs.name = 'Fridge Experts') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-01') AS business_profile_month_added,
       1 AS business_profile_expected
UNION ALL
SELECT 'Fridge Repair Experts' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug = 'fridge-repair-experts' OR cs.name LIKE 'Fridge Repair Experts%') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'fridge-repair-experts' OR cs.name LIKE 'Fridge Repair Experts%') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'fridge-repair-experts' OR cs.name LIKE 'Fridge Repair Experts%') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-30') AS search_console_week_added,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'fridge-repair-experts' OR cs.name LIKE 'Fridge Repair Experts%') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-01') AS business_profile_month_added,
       1 AS business_profile_expected
UNION ALL
SELECT 'Fast Appliance Repairs' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug = 'fast-appliance-repairs' OR cs.name = 'Fast Appliance Repairs') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'fast-appliance-repairs' OR cs.name = 'Fast Appliance Repairs') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'fast-appliance-repairs' OR cs.name = 'Fast Appliance Repairs') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-30') AS search_console_week_added,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'fast-appliance-repairs' OR cs.name = 'Fast Appliance Repairs') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-01') AS business_profile_month_added,
       1 AS business_profile_expected
UNION ALL
SELECT 'AI Appliance Repairs' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug = 'ai-appliance-repairs' OR cs.name = 'AI Appliance Repairs') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'ai-appliance-repairs' OR cs.name = 'AI Appliance Repairs') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'ai-appliance-repairs' OR cs.name = 'AI Appliance Repairs') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-30') AS search_console_week_added,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'ai-appliance-repairs' OR cs.name = 'AI Appliance Repairs') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-01') AS business_profile_month_added,
       1 AS business_profile_expected
UNION ALL
SELECT 'Ace Fridge Repairs Sydney' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug = 'ace-fridge-repairs-sydney' OR cs.name = 'Ace Fridge Repairs Sydney') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'ace-fridge-repairs-sydney' OR cs.name = 'Ace Fridge Repairs Sydney') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'ace-fridge-repairs-sydney' OR cs.name = 'Ace Fridge Repairs Sydney') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-30') AS search_console_week_added,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug = 'ace-fridge-repairs-sydney' OR cs.name = 'Ace Fridge Repairs Sydney') WHERE x.is_baseline = 0 AND x.week_start = '2026-11-01') AS business_profile_month_added,
       1 AS business_profile_expected;
