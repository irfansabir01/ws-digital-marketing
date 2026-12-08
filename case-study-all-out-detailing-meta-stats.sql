-- All Out Detailing (AOD): Meta Ads campaign results, 10 Nov - 7 Dec 2026.
--
-- Source: "Campaign Stats Audit - AOD Compaign 1 & AOD campaign 2" (Meta Ads
-- Manager, both campaigns combined, Leads objective, AU$50/day in total):
--
--   Amount spent                      AU$1,353.24  (Campaign 1: 674.19, Campaign 2: 679.05)
--   Impressions                       35,750       (15,972 + 19,778)
--   Reach                             19,688       (8,962 + 10,726)
--   Messaging conversations started   66           (39 + 27)
--   Cost per messaging conversation   AU$20.50
--
-- Shown on the case study page in the "Results At A Glance" boxes, with the
-- period next to PROJECT RESULTS. These labels are not Search Console / Business
-- Profile ones, so they never touch the weekly stats or the search totals.
-- The "Meta Ads" figures also appear as extra boxes in the combined totals on
-- the Case Studies page, after the search ones.
--
-- Run in Hostinger hPanel -> phpMyAdmin -> SQL tab (paste the whole file, Go).
-- Safe to re-run. It replaces the 4 "Results At A Glance" boxes of this case
-- study; the last line shows the result.

UPDATE case_studies SET
    has_data     = 1,
    period       = 'Meta Ads, 10 Nov - 7 Dec 2026',
    stat1_value  = '66',        stat1_label = 'Messaging Conversations',
    stat2_value  = 'AU$20.50',  stat2_label = 'Cost Per Conversation',
    stat3_value  = 'AU$1,353',  stat3_label = 'Meta Ad Spend',
    stat4_value  = '35.75K',    stat4_label = 'Meta Ad Impressions'
WHERE slug = 'all-out-detailing' OR name = 'All Out Detailing';

SELECT name, period, stat1_value, stat1_label, stat2_value, stat2_label, stat3_value, stat3_label, stat4_value, stat4_label
FROM case_studies WHERE slug = 'all-out-detailing' OR name = 'All Out Detailing';
