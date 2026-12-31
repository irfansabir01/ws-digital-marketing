-- Chatbot Q&A: 25 answers added to Admin -> Chatbot Q&A.
-- Every answer only repeats what is already on the website (services, plans, contact details,
-- about page): no prices, guarantees or timelines of their own. Edit or switch any of them off in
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

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'What is W&S Digital Marketing?', 'W&S Digital Marketing helps ambitious Australian businesses grow online with transparent, measurable and scalable results. Our team is made up of data analysts, creative strategists and conversion experts focused on bringing you paying clients, not just traffic.', 'about ws, about w&s, about your company, tell me about your company, who is ws digital', 'Read about us', '/about', 0, 1, 100
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'What is W&S Digital Marketing?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'Where are you located?', 'Our address is 3 Weebill St, Melonba, NSW 2765, Australia. We work with Australian businesses and have dedicated pages for Sydney suburbs.', 'your address, office address, your office, where are you based', 'Contact us', '/contact', 0, 1, 101
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'Where are you located?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'How can I get in touch with you?', 'You can call us on +61 403 889 630, message us on WhatsApp, email info@wsdigitalmarketing.com.au, or use the contact form on our website. We typically respond within 2 business hours.', 'phone number, email address, whatsapp, contact details', 'Contact us', '/contact', 0, 1, 102
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'How can I get in touch with you?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'Can I speak to someone or get a call back?', 'Yes. Choose "Get a free growth plan" in this chat, or use our contact form, and leave your details. A member of our team will get back to you. We typically respond within 2 business hours. You can also call +61 403 889 630.', 'call me back, speak to someone, talk to someone, talk to a person, callback, ring me, someone call me', 'Contact us', '/contact', 0, 1, 103
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'Can I speak to someone or get a call back?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'Do you offer a free audit or growth plan?', 'Yes. You can book a zero-obligation growth audit. We review your current marketing, identify opportunities and recommend a plan tailored to your goals. Choose "Get a free growth plan" in this chat or use our contact form.', 'free audit, free plan, free quote, free consultation, growth plan, no obligation', 'Get a free growth plan', '/contact', 0, 1, 104
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'Do you offer a free audit or growth plan?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'How much do you charge?', 'We do not publish fixed prices because every engagement is scoped around your goals and budget. We offer three plans (Starter, Growth and Scale). All plans exclude ad spend and are billed monthly with no lock-in contracts. Get in touch for a tailored quote based on your goals.', 'price, prices, cost, how much, pricing, fees, quote, how much do you charge', 'See the plans', '/pricing', 0, 1, 105
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'How much do you charge?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'What does the Starter plan include?', 'The Starter plan is for small businesses ready to establish a real online presence. It includes 1 core channel (SEO or PPC), monthly performance reporting, local search optimisation and email support.', 'starter plan, starter package, small business plan, basic plan', 'See the plans', '/pricing', 0, 1, 106
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'What does the Starter plan include?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'What does the Growth plan include?', 'The Growth plan is for businesses ready to scale with multiple channels working together. It includes SEO, PPC and social combined, bi-weekly strategy calls, landing page and CRO support and priority support.', 'growth plan, growth package, popular plan, middle plan', 'See the plans', '/pricing', 0, 1, 107
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'What does the Growth plan include?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'What does the Scale plan include?', 'The Scale plan is for established brands needing a full-funnel growth engine. It includes a full-funnel multi-channel strategy, a dedicated account team, website and ecommerce development, and weekly reporting and calls.', 'scale plan, scale package, big plan, enterprise', 'See the plans', '/pricing', 0, 1, 108
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'What does the Scale plan include?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'Which plan is right for me?', 'Tell us where your business is at and we will recommend the right plan. Starter suits small businesses establishing an online presence, Growth suits businesses scaling across several channels, and Scale suits established brands needing a full-funnel approach. You can also ask for a free audit.', 'which plan, right plan, best plan, what plan, choose plan, what package, which package', 'See the plans', '/pricing', 0, 1, 109
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'Which plan is right for me?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'Are there any hidden fees?', 'No. We believe in radical transparency: no hidden fees and no confusing jargon. You always know where your budget goes, what we are testing and what returns it generates. Ad spend is billed directly by Google or Meta and stays in your control.', 'hidden fees, hidden costs, extra charges, setup fee, transparent, surprise costs', 'Read about us', '/about', 0, 1, 110
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'Are there any hidden fees?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'Do you work with small businesses?', 'Yes. Our Starter plan is designed for small businesses ready to establish a real online presence, and we work across many industries. Tell us about your business and we will recommend where to start.', 'small business, startup, new business, sole trader, local business, tradie', 'See the plans', '/pricing', 0, 1, 111
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'Do you work with small businesses?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'Which Sydney areas do you cover?', 'We work with Australian businesses and have dedicated Sydney pages, including Parramatta, Blacktown, Penrith, Castle Hill, Norwest, Baulkham Hills, Marsden Park, Rouse Hill, Liverpool, Chatswood, Hornsby, Campbelltown, Bankstown, Mount Druitt, North Sydney, Northern Beaches, Ryde, Wetherill Park, Windsor, Sutherland Shire, Surry Hills, Hurstville, Eastern Suburbs, Western Sydney and the Hills District.', 'suburb, suburbs, area, areas, sydney, western sydney, which areas, service area, parramatta, blacktown, penrith, hornsby', 'Sydney SEO', '/seo/sydney', 0, 1, 112
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'Which Sydney areas do you cover?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'Do you help with Google Maps and local search?', 'Yes. Our SEO service improves your visibility in Google Search and Maps with technical improvements, useful content and local optimisation, helping relevant customers find your business.', 'google maps, local seo, google business profile, gbp, near me, local search, map pack', 'Our SEO service', '/seo', 0, 1, 113
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'Do you help with Google Maps and local search?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'Do you build Shopify or WooCommerce stores?', 'Yes. We build or improve Shopify and WooCommerce stores with clear product information, organised collections and a straightforward shopping experience from browsing to checkout.', 'shopify, woocommerce, online store, ecommerce store, e-commerce, webstore, sell online', 'Our ecommerce service', '/ecommerce', 0, 1, 114
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'Do you build Shopify or WooCommerce stores?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'Do you run Google Ads and Facebook or Instagram ads?', 'Yes. Our paid advertising service reaches relevant customers through Google Ads and paid social campaigns on Facebook and Instagram, with ongoing testing and reporting focused on enquiries, purchases and advertising costs.', 'google ads, adwords, ppc, facebook ads, instagram ads, meta ads, paid ads, paid social, advertising', 'Our paid advertising service', '/ppc-advertising', 0, 1, 115
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'Do you run Google Ads and Facebook or Instagram ads?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'Do you manage social media accounts?', 'Yes. Our social media marketing keeps your channels active with planned content, consistent posting and community engagement that help customers understand and connect with your business.', 'social media, facebook posts, instagram posts, manage my social, tiktok, linkedin', 'Our social media service', '/social-media', 0, 1, 116
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'Do you manage social media accounts?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'Do you design logos and branding?', 'Yes. Our graphic design service covers logo design, social media graphics, advertising creative and marketing materials that reflect your brand across every channel.', 'logo, branding, graphic design, design a logo, brand identity, flyers', 'Our graphic design service', '/graphic-design', 0, 1, 117
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'Do you design logos and branding?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'Do you write website content and blog articles?', 'Yes. Our content writing service covers clear website copy, product descriptions and blog articles shaped around customer questions, helping people understand your services and supporting your visibility in search.', 'copywriting, blog writing, blog post, blog posts, blog articles, website copy, product descriptions, write content, content writing', 'Our content writing service', '/content-writing', 0, 1, 118
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'Do you write website content and blog articles?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'Can I see examples of your work?', 'Yes. Our case studies show real projects and results, including live Search Console performance for our clients.', 'case study, case studies, examples, portfolio, previous work, proof, testimonials, your clients', 'See case studies', '/case-studies', 0, 1, 119
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'Can I see examples of your work?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'Who is on your team?', 'Our team is made up of data analysts, creative strategists and conversion experts. You can meet the people behind your growth on our team page.', 'your team, meet the team, team members, who is on your team, specialists', 'Meet the team', '/our-team', 0, 1, 120
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'Who is on your team?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'What makes you different from other agencies?', 'We focus on revenue, not just clicks. We are transparent (no hidden fees and clear reporting), every decision is backed by data and testing, and we optimise your campaigns proactively. Our plans are month-to-month with no lock-in contracts.', 'why choose you, better than other agencies, what makes you different, other agencies, why ws', 'Read about us', '/about', 0, 1, 121
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'What makes you different from other agencies?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'Do you have a blog or marketing tips?', 'Yes. We publish marketing guides and tips on our blog, covering topics such as SEO, Google Business Profile and online advertising for Australian businesses.', 'blog, marketing tips, marketing guides, your articles', 'Read our blog', '/blog', 0, 1, 122
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'Do you have a blog or marketing tips?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'How do you handle my personal information?', 'You can read how we collect and use personal information in our Privacy Policy. By submitting a form on our website you agree to it.', 'privacy, privacy policy, personal information, my data, data protection, is my information safe', 'Privacy Policy', '/privacy-policy', 0, 1, 123
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'How do you handle my personal information?');

INSERT INTO chat_qa (question, answer, keywords, link_label, link_url, show_in_menu, is_active, display_order)
SELECT 'Do you work with my type of business?', 'We support many sectors, including accounting and finance, automotive, construction and building, dental, ecommerce, franchise, healthcare and medical, hospitality and tourism, hotels and motels, legal, real estate, small business, NDIS providers and trades. Each industry page explains how we apply our SEO, paid advertising and website services to that sector.', 'dentist, dentists, dental, plumber, plumbers, electrician, tradie, trades, builder, builders, lawyer, law firm, accountant, accountants, real estate, restaurant, hotel, motel, ndis, mechanic, clinic, doctor, my industry, my niche, my type of business', 'See industries', '/industries', 0, 1, 124
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM chat_qa WHERE question = 'Do you work with my type of business?');

SELECT COUNT(*) AS chatbot_answers_now FROM chat_qa WHERE is_active = 1;
