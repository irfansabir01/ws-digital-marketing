-- Chatbot Q&A, part 3. Run it after chatbot-qa-seed.sql and chatbot-qa-seed-2.sql.
-- * adds one answer: video and photography (they are not among our listed services);
-- * removes the keyword "work for you" from the hiring answer: it made "my website is not working"
--   answer "We do not list job openings". Safe to re-run.
-- Run in Hostinger hPanel -> phpMyAdmin -> SQL tab (paste the whole file, Go).

UPDATE chat_qa SET keywords = REPLACE(keywords, ', work for you', '') WHERE question = 'Are you hiring?';

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'Do you offer video or photography?', 'Our services are SEO, ecommerce, website design and development, social media marketing, paid advertising, graphic design and content writing. Video and photography are not listed among them, so if you need something specific, please ask the team.', 'video, videos, photography, photos, photographer, videographer, video production, filming, drone', 'Our services', '/services', 0, 1, 230
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'Do you offer video or photography?');

SELECT COUNT(*) AS chatbot_answers_now FROM chat_qa WHERE is_active = 1;
