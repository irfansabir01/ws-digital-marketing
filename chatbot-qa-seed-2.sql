-- Chatbot Q&A, part 2: 15 more answers for Admin -> Chatbot Q&A. Run it after chatbot-qa-seed.sql.
-- Every answer repeats what is already on the website (Terms of Service, pricing, FAQ and home
-- pages): no new prices, guarantees or timelines. Edit or switch any of them off in
-- Admin -> Chatbot Q&A. Safe to re-run: a question that is already there is not added twice.
-- Run in Hostinger hPanel -> phpMyAdmin -> SQL tab (paste the whole file, Go).

CREATE TABLE IF NOT EXISTS chat_qa (
    id INT AUTO_INCREMENT PRIMARY KEY,
    question VARCHAR(255) NOT NULL,
    answer TEXT NOT NULL,
    keywords VARCHAR(500) NOT NULL DEFAULT '',
    link_label VARCHAR(100) NOT NULL DEFAULT '',
    link_url VARCHAR(255) NOT NULL DEFAULT '',
    show_in_menu TINYINT(1) NOT NULL DEFAULT 0,
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    display_order INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- the word "rates" in the pricing answer's keywords made "conversion rate" questions land there
UPDATE chat_qa SET keywords = REPLACE(keywords, ' rates,', '') WHERE question = 'How much do you charge?';

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'Do you guarantee rankings or results?', 'No. Digital marketing results depend on many factors outside our control, such as platform algorithm changes, market conditions and competitor activity, so we do not guarantee specific rankings, traffic or revenue figures. We focus on transparent, data-driven work and clear monthly reporting so you can see what is happening.', 'guarantee, guaranteed, guarantee rankings, first page of google, number one on google, top of google, rank number 1, guaranteed results', 'Terms of Service', '/terms-of-service', 0, 1, 200
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'Do you guarantee rankings or results?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'Can I cancel at any time?', 'Our plans are billed monthly with no lock-in contracts, so there is no long-term commitment. For an ongoing engagement, either side can end it in line with the notice period set out in your agreement.', 'cancel, cancellation, cancel anytime, minimum contract, minimum term, lock in, notice period, terminate, end my contract, how do i cancel', 'Terms of Service', '/terms-of-service', 0, 1, 201
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'Can I cancel at any time?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'How does billing work?', 'Fees are billed as agreed in your individual proposal or contract. Unless stated otherwise, plans are billed monthly with no lock-in contract. Advertising spend paid directly to platforms such as Google or Meta is separate from our management fees.', 'invoice, invoices, billing, billed, how do i pay, payment terms, payment plan, payment plans, pay monthly, payment method', 'Terms of Service', '/terms-of-service', 0, 1, 202
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'How does billing work?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'Do I own the content and work you create for me?', 'Content produced for clients as part of a paid engagement is licensed or transferred as set out in the relevant client agreement. Ask us to confirm the details for your project before you start.', 'do i own, ownership, own my content, own my account, intellectual property, copyright, who owns the content', 'Terms of Service', '/terms-of-service', 0, 1, 203
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'Do I own the content and work you create for me?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'What is SEO?', 'SEO (search engine optimisation) improves your visibility in Google Search and Maps with technical improvements, useful content and local optimisation that help relevant customers find your business.', 'what is seo, what does seo mean, seo meaning, explain seo, seo explained', 'Our SEO service', '/seo', 0, 1, 204
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'What is SEO?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'What is PPC?', 'PPC (pay-per-click) advertising means you pay when someone clicks your ad. Our paid advertising service runs Google Ads and paid social campaigns, with ongoing testing and reporting focused on enquiries, purchases and advertising costs.', 'what is ppc, what does ppc mean, ppc meaning, pay per click, explain ppc', 'Our paid advertising service', '/ppc-advertising', 0, 1, 205
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'What is PPC?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'What are AEO and GEO?', 'SEO improves visibility in search results. AEO (answer engine optimisation) focuses on clear answers to specific questions, and GEO (generative engine optimisation) on being referenced by AI-generated answers. They overlap heavily, and for Google they rest on the same foundations.', 'what is aeo, what is geo, aeo, geo, answer engine optimisation, generative engine optimisation, what does aeo mean, what does geo mean', 'Our SEO service', '/seo', 0, 1, 206
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'What are AEO and GEO?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'Do you work with businesses outside Sydney?', 'We work with Australian businesses, and because most of our work is delivered online, location is no barrier. We are based in Sydney''s north-west, and our dedicated location pages are for Sydney suburbs. For a business in another city, such as Melbourne, Brisbane, Perth or Adelaide, we build your strategy around the suburbs, cities or regions where your customers are searching.', 'outside sydney, melbourne, brisbane, perth, adelaide, canberra, queensland, victoria, nationwide, australia wide, interstate, remote, other cities, do you work remotely, work remotely, hobart, darwin, newcastle, gold coast, wollongong, tasmania, western australia, south australia, new south wales', 'Which areas we serve', '/seo/sydney', 0, 1, 207
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'Do you work with businesses outside Sydney?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'Are you hiring?', 'We do not list job openings on our website. If you would like to get in touch, you can email info@wsdigitalmarketing.com.au.', 'hiring, careers, career, vacancy, vacancies, job opening, job openings, employment, internship, work for you, are you hiring, do you have jobs', 'Contact us', '/contact', 0, 1, 208
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'Are you hiring?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'What are your terms and conditions?', 'You can read our Terms of Service, and how we handle personal information in our Privacy Policy, on our website.', 'terms and conditions, terms of service, legal terms, t&c, tos, your terms', 'Terms of Service', '/terms-of-service', 0, 1, 209
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'What are your terms and conditions?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'Do you have client reviews?', 'Yes. You can read what clients say on our reviews page, and our case studies show real projects and results.', 'reviews, client reviews, google reviews, what do clients say, what do your clients say, are your clients happy, customer feedback, customer reviews', 'Read the reviews', '/reviews', 0, 1, 210
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'Do you have client reviews?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'What happens after I send an enquiry?', 'A member of our team will get back to you, and we typically respond within 2 business hours. You can book a zero-obligation growth audit: we review your current marketing, identify opportunities and recommend a plan tailored to your goals.', 'after i enquire, after i contact, after i submit, what happens next, next steps, what happens after, after i send', 'Get a free growth plan', '/contact', 0, 1, 211
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'What happens after I send an enquiry?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'How often will we talk, and how will I get reports?', 'Every client gets monthly reporting covering clicks, impressions, conversions, cost per lead and ROAS, plus a strategist call to walk through what is working and what is next. The Growth plan also includes bi-weekly strategy calls, and the Scale plan includes weekly reporting and calls.', 'how often will we talk, how often do we meet, strategy calls, catch up, meetings, weekly calls, check ins, progress updates, weekly reports', 'See the plans', '/pricing', 0, 1, 212
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'How often will we talk, and how will I get reports?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'What are your opening hours?', 'We do not list set opening hours on our website. You can call +61 403 889 630, message us on WhatsApp or email info@wsdigitalmarketing.com.au, and we typically respond within 2 business hours.', 'opening hours, business hours, what time, when are you open, are you open, open now, hours of operation, office hours', 'Contact us', '/contact', 0, 1, 213
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'What are your opening hours?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'Who runs W&S Digital Marketing?', 'You can meet the people behind W&S Digital Marketing on our team page.', 'owner, founder, ceo, who runs, who started, who founded, who owns ws, who owns the company', 'Meet the team', '/our-team', 0, 1, 214
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'Who runs W&S Digital Marketing?');

SELECT COUNT(*) AS chatbot_answers_now FROM chat_qa WHERE is_active = 1;
