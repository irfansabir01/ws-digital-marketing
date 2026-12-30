-- Search Console update for Scarlet Homes, up to 25 Dec 2026.
--
-- Search Console, Custom range 12/15/26 - 12/25/26 (continues from the last entry, which
-- ended on 12/16):
--   Clicks 17, Impressions 2.17K (2,170), CTR 0.8%, Average position 45.9
-- Stored as the row 19 - 25 Dec, the one after the last row (12 - 18 Dec).
-- No Generative AI or Business Profile screenshot was sent, so those stay as they were.
--
-- Adds the week as a Weekly Stats row (counted in the case study total, the service
-- pages and the homepage totals), only once (re-running updates it) and only when the
-- case study has its starting entry (or no manual numbers a weekly row could replace),
-- and sets its "Google Search Console Performance" numbers and picture. Safe to re-run.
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

-- ---------------------------------------------------------------- Scarlet Homes
INSERT INTO case_study_weekly_stats (case_study_id, is_baseline, label, week_start, week_end, organic_clicks, search_impressions, gsc_ctr, gsc_position)
SELECT cs.id, 0, '', '2026-12-19', '2026-12-25', 17, 2170, 0.8, 45.9
FROM case_studies cs
WHERE (cs.slug LIKE 'scarlet-homes%' OR cs.name LIKE 'Scarlet Homes%')
  AND (
        EXISTS (SELECT 1 FROM case_study_weekly_stats b WHERE b.case_study_id = cs.id AND b.is_baseline = 1)
        OR NOT (   LOWER(TRIM(IFNULL(cs.stat1_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat2_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat3_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp')
                OR LOWER(TRIM(IFNULL(cs.stat4_label, ''))) IN ('organic clicks','search impressions','gbp interactions','calls from gbp'))
      )
  AND NOT EXISTS (SELECT 1 FROM case_study_weekly_stats w WHERE w.case_study_id = cs.id AND w.is_baseline = 0 AND w.week_start = '2026-12-19');

UPDATE case_study_weekly_stats w
JOIN case_studies cs ON cs.id = w.case_study_id AND (cs.slug LIKE 'scarlet-homes%' OR cs.name LIKE 'Scarlet Homes%')
SET w.week_end = '2026-12-25', w.organic_clicks = 17, w.search_impressions = 2170, w.gsc_ctr = 0.8, w.gsc_position = 45.9
WHERE w.is_baseline = 0 AND w.week_start = '2026-12-19';

UPDATE case_studies cs SET
    cs.gsc_clicks = '17',
    cs.gsc_impressions = '2.17K',
    cs.gsc_ctr = '0.8',
    cs.gsc_position = '45.9',
    cs.gsc_image = '/images/case-studies/scarlet-homes-dec25-gsc.jpg'
WHERE (cs.slug LIKE 'scarlet-homes%' OR cs.name LIKE 'Scarlet Homes%');

-- ---------------------------------------------------------------- Result
-- case_studies_found 1 + search_console_week_added 1 = done.
-- found 0 = no case study with that name. found 1 but week_added 0 = the case study
-- has manual Search Console numbers but no starting entry: open Admin -> Case Studies
-- -> Weekly Update (all), press 'Add starting entries', then run this file again.
SELECT 'Scarlet Homes' AS site,
       (SELECT COUNT(*) FROM case_studies cs WHERE cs.slug LIKE 'scarlet-homes%' OR cs.name LIKE 'Scarlet Homes%') AS case_studies_found,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug LIKE 'scarlet-homes%' OR cs.name LIKE 'Scarlet Homes%') WHERE x.is_baseline = 1) AS has_starting_entry,
       (SELECT COUNT(*) FROM case_study_weekly_stats x JOIN case_studies cs ON cs.id = x.case_study_id AND (cs.slug LIKE 'scarlet-homes%' OR cs.name LIKE 'Scarlet Homes%') WHERE x.is_baseline = 0 AND x.week_start = '2026-12-19') AS search_console_week_added;
