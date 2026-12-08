-- Detail Planet: Meta Ads campaign results, 17 Feb - 7 Dec 2026.
--
-- Source: "Detail Planet Campaign Stats Audit 07 Dec 2026" (Meta Ads Manager,
-- campaign "Detail Planet | Sales | AU Metro | 30% Sale", objective website
-- purchases, attribution 7-day click / 1-day view):
--
--   Amount spent          A$1,389.44
--   Website purchases     32   (31 direct + 1 Shops-assisted)
--   Cost per purchase     A$43.42
--   Purchase value        A$4,704.46  (attributed revenue, not profit)
--   Purchase ROAS         3.39x
--
-- Shown on the case study page in the "Results At A Glance" boxes, with the
-- period next to PROJECT RESULTS. These labels are not Search Console / Business
-- Profile ones, so they never touch the weekly stats or the search totals. They
-- also appear as extra boxes in the combined totals on the Case Studies page,
-- after the search ones.
--
-- Run in Hostinger hPanel -> phpMyAdmin -> SQL tab (paste the whole file, Go).
-- Safe to re-run. It replaces the 4 "Results At A Glance" boxes of this case
-- study; the last line shows the result.

UPDATE case_studies SET
    has_data     = 1,
    period       = 'Meta Ads, 17 Feb - 7 Dec 2026',
    stat1_value  = '32',        stat1_label = 'Website Purchases',
    stat2_value  = 'AU$43.42',  stat2_label = 'Cost Per Purchase',
    stat3_value  = 'AU$4,704',  stat3_label = 'Meta Purchase Value',
    stat4_value  = '3.39x',     stat4_label = 'Return On Ad Spend'
WHERE slug = 'detail-planet' OR name = 'Detail Planet';

SELECT name, period, stat1_value, stat1_label, stat2_value, stat2_label, stat3_value, stat3_label, stat4_value, stat4_label
FROM case_studies WHERE slug = 'detail-planet' OR name = 'Detail Planet';
