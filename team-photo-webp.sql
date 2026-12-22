-- Run AFTER the "Optimise Two Live-Only Images (FTP)" GitHub workflow has finished
-- (it creates images/team/azhar-rasheed-4fc885e1.webp next to the PNG).
-- Points Azhar Rasheed's team photo at the WebP file. The PNG stays on the server.
--
-- Safe to run more than once. Run in Hostinger hPanel -> phpMyAdmin -> SQL tab.

UPDATE team_members
SET photo_path = '/images/team/azhar-rasheed-4fc885e1.webp'
WHERE photo_path LIKE '%/images/team/azhar-rasheed-4fc885e1.png';

SELECT id, name, photo_path FROM team_members WHERE photo_path LIKE '%azhar-rasheed-4fc885e1%';
