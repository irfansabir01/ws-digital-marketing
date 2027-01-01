// Website chat assistant. Rule-based, not AI: it only shows text that is already on the
// site (services, plans, FAQ -- see includes/chatbot.php) and hands everything else to
// the team through the lead form (POST /chat-lead). No libraries.
(function () {
    'use strict';

    var root = document.getElementById('ws-chat');
    var cfgEl = document.getElementById('ws-chat-config');
    if (!root || !cfgEl) { return; }
    var cfg;
    try { cfg = JSON.parse(cfgEl.textContent); } catch (e) { return; }

    var toggle = document.getElementById('ws-chat-toggle');
    var panel = document.getElementById('ws-chat-panel');
    var closeBtn = document.getElementById('ws-chat-close');
    var log = document.getElementById('ws-chat-log');
    var form = document.getElementById('ws-chat-form');
    var input = document.getElementById('ws-chat-text');
    var reduceMotion = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    var started = false;

    root.classList.add('is-ready');

    // ---------------------------------------------------------------- helpers

    function el(tag, className, text) {
        var node = document.createElement(tag);
        if (className) { node.className = className; }
        if (text !== undefined) { node.textContent = text; }
        return node;
    }

    function scrollDown() { log.scrollTop = log.scrollHeight; }

    // One chat bubble. parts: {text, links:[{label,href,external}], chips:[{label,run}]}
    function bubble(who, parts) {
        var wrap = el('div', 'ws-chat-msg ws-chat-' + who);
        if (parts.text) {
            parts.text.split('\n').forEach(function (line) { wrap.appendChild(el('p', '', line)); });
        }
        if (parts.links && parts.links.length) {
            var links = el('div', 'ws-chat-links');
            parts.links.forEach(function (l) {
                var a = el('a', 'ws-chat-link', l.label);
                a.href = l.href;
                if (l.external) { a.target = '_blank'; a.rel = 'noopener noreferrer'; }
                links.appendChild(a);
            });
            wrap.appendChild(links);
        }
        if (parts.node) { wrap.appendChild(parts.node); }
        log.appendChild(wrap);
        if (parts.chips && parts.chips.length) {
            var chips = el('div', 'ws-chat-chips');
            parts.chips.forEach(function (c) {
                var b = el('button', 'ws-chat-chip', c.label);
                b.type = 'button';
                b.addEventListener('click', function () {
                    chips.remove();
                    say('user', { text: c.label });
                    c.run();
                });
                chips.appendChild(b);
            });
            log.appendChild(chips);
        }
        scrollDown();
        return wrap;
    }

    function say(who, parts) { return bubble(who, parts); }

    // Bot replies after a short pause (none when the visitor prefers reduced motion).
    function bot(parts) {
        if (reduceMotion) { bubble('bot', parts); return; }
        var typing = el('div', 'ws-chat-msg ws-chat-bot ws-chat-typing', '...');
        typing.setAttribute('aria-hidden', 'true');
        log.appendChild(typing);
        scrollDown();
        window.setTimeout(function () { typing.remove(); bubble('bot', parts); }, 380);
    }

    // ---------------------------------------------------------------- topics

    var MENU = function () {
        return [
            { label: 'Our services', run: topicServices },
            { label: 'Pricing & plans', run: topicPricing },
            { label: 'Common questions', run: topicFaqs },
            { label: 'Our results', run: topicResults },
            { label: 'Contact us', run: topicContact },
            { label: 'Get a free growth plan', run: function () { topicLead(''); } }
        ];
    };

    function start() {
        bot({
            text: 'Hi! I am the W&S Digital Marketing assistant.\nI can tell you about our services and plans, answer common questions, or pass your details to the team. What would you like to know?',
            chips: MENU()
        });
    }

    function backChips(extra) {
        return (extra || []).concat([{ label: 'Main menu', run: function () { bot({ text: 'What else can I help with?', chips: MENU() }); } }]);
    }

    function topicServices() {
        bot({
            text: 'We offer these services. Which one are you interested in?',
            chips: cfg.services.map(function (s) {
                return { label: s.name, run: function () { topicService(s); } };
            }).concat([{ label: 'Main menu', run: function () { bot({ text: 'What else can I help with?', chips: MENU() }); } }])
        });
    }

    function topicService(s) {
        bot({
            text: s.name + '\n' + s.text,
            links: [{ label: 'Learn more about ' + s.name, href: s.page }],
            chips: backChips([
                { label: 'Get a free growth plan', run: function () { topicLead(s.name); } },
                { label: 'Other services', run: topicServices }
            ])
        });
    }

    function topicPricing() {
        var p = cfg.pricing;
        var lines = [p.intro].concat(p.plans.map(function (x) { return x[0] + ': ' + x[1]; })).concat([p.note]);
        bot({
            text: lines.join('\n'),
            links: [{ label: 'See the plans', href: p.page }],
            chips: backChips([{ label: 'Get a free growth plan', run: function () { topicLead(''); } }])
        });
    }

    function topicFaqs() {
        if (!cfg.faqs.length) { topicContact(); return; }
        bot({
            text: 'Here are the questions we get asked most:',
            chips: cfg.faqs.map(function (f) {
                return { label: f.q, run: function () { topicFaq(f); } };
            }).concat([{ label: 'Main menu', run: function () { bot({ text: 'What else can I help with?', chips: MENU() }); } }])
        });
    }

    function topicFaq(f) {
        bot({
            text: f.a,
            links: [f.link ? { label: f.link[0], href: f.link[1] } : { label: 'More questions and answers', href: '/faq' }],
            chips: backChips([
                { label: 'Other questions', run: topicFaqs },
                { label: 'Get a free growth plan', run: function () { topicLead(''); } }
            ])
        });
    }

    function topicResults() {
        bot({
            text: 'You can see the work we have done for clients and what they say about us here:',
            links: [
                { label: 'Case studies', href: '/case-studies' },
                { label: 'Client reviews', href: '/reviews' }
            ],
            chips: backChips([{ label: 'Get a free growth plan', run: function () { topicLead(''); } }])
        });
    }

    function topicContact() {
        bot({
            text: 'You can reach the team here. ' + cfg.response,
            links: [
                { label: 'Call ' + cfg.phone, href: cfg.phoneHref },
                { label: 'WhatsApp us', href: cfg.whatsapp, external: true },
                { label: 'Email ' + cfg.email, href: 'mailto:' + cfg.email }
            ],
            chips: backChips([{ label: 'Leave my details instead', run: function () { topicLead(''); } }])
        });
    }

    // A question nobody could answer is remembered (admin -> Chatbot Q&A -> Unanswered)
    // so a real answer can be added.
    function logUnanswered(raw) {
        if (!cfg.askEndpoint || !raw) { return; }
        var d = new FormData(); d.append('action', 'log'); d.append('q', raw);
        try { fetch(cfg.askEndpoint, { method: 'POST', body: d, credentials: 'same-origin' }).catch(function () {}); } catch (e) {}
    }

    function topicFallback(raw) {
        logUnanswered(raw);
        bot({
            text: 'I am not sure about that one. I can help with our services, plans and common questions, or you can leave your details and the team will get back to you personally.',
            chips: [
                { label: 'Our services', run: topicServices },
                { label: 'Pricing & plans', run: topicPricing },
                { label: 'Leave my details', run: function () { topicLead(''); } },
                { label: 'Contact us', run: topicContact }
            ]
        });
    }

    // ---------------------------------------------------------------- lead form

    function topicLead(service) {
        var shownAt = Date.now();
        var f = el('form', 'ws-chat-lead');
        f.noValidate = true;

        function field(id, label, type, required, attrs) {
            var row = el('div', 'ws-chat-field');
            var lab = el('label', '', label + (required ? ' *' : ''));
            lab.setAttribute('for', 'ws-chat-' + id);
            var inp = el('input');
            inp.type = type; inp.id = 'ws-chat-' + id; inp.name = id;
            if (required) { inp.required = true; }
            Object.keys(attrs || {}).forEach(function (k) { inp.setAttribute(k, attrs[k]); });
            row.appendChild(lab); row.appendChild(inp);
            f.appendChild(row);
            return inp;
        }

        field('name', 'Your name', 'text', true, { autocomplete: 'name', maxlength: '150' });
        field('email', 'Email address', 'email', true, { autocomplete: 'email', maxlength: '190' });
        field('phone', 'Phone (optional)', 'tel', false, { autocomplete: 'tel', maxlength: '60' });

        var selRow = el('div', 'ws-chat-field');
        var selLab = el('label', '', 'What do you need help with?');
        selLab.setAttribute('for', 'ws-chat-service');
        var sel = el('select'); sel.id = 'ws-chat-service'; sel.name = 'service';
        cfg.services.map(function (s) { return s.name; }).concat(['Not sure / Multiple services']).forEach(function (n) {
            var o = el('option', '', n); o.value = n; sel.appendChild(o);
        });
        sel.value = service || 'Not sure / Multiple services';
        selRow.appendChild(selLab); selRow.appendChild(sel); f.appendChild(selRow);

        var msgRow = el('div', 'ws-chat-field');
        var msgLab = el('label', '', 'Anything we should know? (optional)');
        msgLab.setAttribute('for', 'ws-chat-message');
        var msg = el('textarea'); msg.id = 'ws-chat-message'; msg.name = 'message'; msg.rows = 3; msg.maxLength = 2000;
        msgRow.appendChild(msgLab); msgRow.appendChild(msg); f.appendChild(msgRow);

        // Spam trap: real visitors never see or fill this in.
        var trap = el('div', 'ws-chat-trap');
        trap.setAttribute('aria-hidden', 'true');
        var trapIn = el('input'); trapIn.type = 'text'; trapIn.name = 'company_site'; trapIn.tabIndex = -1; trapIn.autocomplete = 'off';
        trap.appendChild(trapIn); f.appendChild(trap);

        var status = el('p', 'ws-chat-status'); status.setAttribute('role', 'alert'); f.appendChild(status);
        var send = el('button', 'ws-chat-send', 'Request my free growth plan');
        send.type = 'submit'; f.appendChild(send);
        var note = el('p', 'ws-chat-note');
        note.appendChild(document.createTextNode('By sending this you agree to our '));
        var pp = el('a', '', 'Privacy Policy'); pp.href = '/privacy-policy'; pp.target = '_blank'; pp.rel = 'noopener noreferrer';
        note.appendChild(pp); note.appendChild(document.createTextNode('.'));
        f.appendChild(note);

        f.addEventListener('submit', function (e) {
            e.preventDefault();
            status.textContent = '';
            var name = f.elements.namedItem('name').value.trim();
            var email = f.elements.namedItem('email').value.trim();
            if (!name) { status.textContent = 'Please enter your name.'; f.elements.namedItem('name').focus(); return; }
            if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) { status.textContent = 'Please enter a valid email address.'; f.elements.namedItem('email').focus(); return; }
            var data = new FormData(f);
            data.append('t', String(Date.now() - shownAt));
            data.append('page', location.pathname);
            send.disabled = true; send.textContent = 'Sending...';
            fetch(cfg.endpoint, { method: 'POST', body: data, credentials: 'same-origin' })
                .then(function (r) { return r.json().catch(function () { return { ok: false }; }); })
                .then(function (res) {
                    if (res && res.ok) {
                        f.remove();
                        bot({ text: res.message || ('Thank you! We have received your details. ' + cfg.response), chips: backChips([]) });
                    } else {
                        send.disabled = false; send.textContent = 'Request my free growth plan';
                        status.textContent = (res && res.message) || ('Sorry, that did not send. Please call us on ' + cfg.phone + '.');
                    }
                })
                .catch(function () {
                    send.disabled = false; send.textContent = 'Request my free growth plan';
                    status.textContent = 'Sorry, that did not send. Please call us on ' + cfg.phone + ' or email ' + cfg.email + '.';
                });
        });

        bot({ text: 'Happy to help. Leave your details and the team will get back to you. ' + cfg.response, node: f });
        window.setTimeout(function () { var n = f.elements.namedItem('name'); if (n) { n.focus(); } }, reduceMotion ? 0 : 450);
    }

    // ---------------------------------------------------------------- typed questions

    function has(text, words) {
        return words.some(function (w) { return text.indexOf(w) !== -1; });
    }

    function faqBy(key) {
        for (var i = 0; i < cfg.faqs.length; i++) {
            if (cfg.faqs[i].q.toLowerCase().indexOf(key) !== -1) { return cfg.faqs[i]; }
        }
        return null;
    }

    // Short replies that are not questions ("thanks", "ok", "bye", "who are you").
    function smallTalk(raw) {
        var w = raw.toLowerCase().replace(/[^a-z0-9' ]+/g, ' ').replace(/\s+/g, ' ').trim();
        if (!w || w.split(' ').length > 5) { return false; }
        var menuChips = MENU();
        function say2(text, chips) { bot({ text: text, chips: chips || menuChips }); return true; }
        if (/^(salam|salaam|assalam o alaikum|assalamualaikum|assalamu alaikum|aoa|as salam o alaikum)\b/.test(w)) { return say2('Wa alaikum assalam! What would you like to know?'); }
        if (/^(thanks|thank you|thankyou|thx|ty|shukriya|thanks a lot|thank you very much|many thanks)$/.test(w)) { return say2('You are welcome! Is there anything else I can help with?'); }
        if (/^(ok|okay|k|kk|sure|fine|great|nice|cool|alright|got it|good|perfect|yes|yeah|yep|haan|han|ji)$/.test(w)) { return say2('Great! What would you like to know?'); }
        if (/^(no|nope|nothing|no thanks|no thank you|nahi|nah)$/.test(w)) {
            return say2('No problem. If you think of anything else, I am here. You can also call ' + cfg.phone + ' or leave your details and the team will get back to you.',
                backChips([{ label: 'Get a free growth plan', run: function () { topicLead(''); } }]));
        }
        if (/^(bye|goodbye|good bye|see you|see ya|later|take care|allah hafiz|khuda hafiz)$/.test(w)) {
            return say2('Goodbye! If you need anything else, I am here, or you can reach the team on ' + cfg.phone + '.',
                backChips([{ label: 'Get a free growth plan', run: function () { topicLead(''); } }]));
        }
        if (/^(help|help me|i need help|need help|can you help|can you help me|could you help me|please help|please help me|how can you help|how can you help me|what can you help with)$/.test(w)) {
            return say2('Of course. I can tell you about our services and plans, answer common questions, or pass your details to the team. What would you like to know?');
        }
        if (/^(who are you|what are you|are you a bot|are you a robot|are you ai|are you an ai|are you human|are you a human|are you real|are you a real person|is this a bot|is this a real person|bot|robot|human|real person)$/.test(w)) {
            return say2('I am the W&S Digital Marketing website assistant: an automated assistant, not a person. I answer from the information on our website, and I can pass your details to our team, who reply personally.',
                backChips([{ label: 'Contact us', run: topicContact }, { label: 'Get a free growth plan', run: function () { topicLead(''); } }]));
        }
        if (/^(how are you|how r u|how are u|how are you doing|hows it going|what s up|whats up|sup)$/.test(w)) { return say2('I am doing well, thank you for asking! How can I help you today?'); }
        if (/^(test|testing|test test|hello test|check)$/.test(w)) { return say2('Hello! The chat is working. What would you like to know?'); }
        return false;
    }

    // something on their own site is broken: send them to a person
    function brokenSite(raw) {
        var t = ' ' + raw.toLowerCase().replace(/[^a-z0-9&\-\/ ]+/g, ' ') + ' ';
        if (!has(t, ['not working', 'is broken', 'is down', 'stopped working', 'not loading', 'error on my', 'hacked']) || has(t, [' ad ', ' ads ', ' seo '])) { return false; }
        bot({
            text: 'I am sorry to hear that. Please call the team on ' + cfg.phone + ' or email ' + cfg.email + ' with the details, and someone will look at it.',
            chips: backChips([{ label: 'Contact us', run: topicContact }, { label: 'Leave my details', run: function () { topicLead(''); } }])
        });
        return true;
    }

    function localAnswer(raw) {
        if (smallTalk(raw)) { return; }
        var t = ' ' + raw.toLowerCase().replace(/[^a-z0-9&\-\/ ]+/g, ' ') + ' ';
        var f;

        if (brokenSite(raw)) { return; }

        // questions that /faq already answers
        if (has(t, ['how quickly', 'how long', 'when will i see', 'see results', 'timeline']) && (f = faqBy('how quickly'))) { return topicFaq(f); }
        if (has(t, ['contract', 'lock-in', 'lock in', 'cancel']) && (f = faqBy('contract'))) { return topicFaq(f); }
        if (has(t, ['industr', 'my business type', 'do you work with']) && (f = faqBy('industr'))) { return topicFaq(f); }
        if (has(t, ['report']) && (f = faqBy('report'))) { return topicFaq(f); }
        if (has(t, ['ad spend', 'ad budget', 'advertising budget']) && (f = faqBy('ad spend'))) { return topicFaq(f); }
        if (has(t, ['get started', 'how do i start', 'how to start', 'next step', 'onboard']) && (f = faqBy('get started'))) { return topicFaq(f); }
        if (has(t, ['new website', 'build me a website', 'build a website', 'build my website']) && (f = faqBy('website'))) { return topicFaq(f); }

        if (has(t, [' price', 'pricing', ' cost', 'how much', ' plan', ' plans', 'package', 'budget', 'quote', ' fee', 'rates', 'rate kya', 'rate batao', 'kitna', 'kitne', 'qeemat', 'kimat', 'kharcha', 'charges'])) { return topicPricing(); }

        var svc = null;
        function pick(name) { for (var i = 0; i < cfg.services.length; i++) { if (cfg.services[i].name.indexOf(name) === 0) { return cfg.services[i]; } } return null; }
        if (has(t, [' seo', 'search engine', 'google maps', 'local search', 'rank on google', 'google business'])) { svc = pick('Search Engine'); }
        else if (has(t, ['shopify', 'woocommerce', 'ecommerce', 'e-commerce', 'online store', 'online shop'])) { svc = pick('Ecommerce'); }
        else if (has(t, ['web design', 'website', 'web development', 'wordpress', 'landing page', 'website speed', 'page speed', 'slow website', ' speed'])) { svc = pick('Website'); }
        else if (has(t, ['google ads', 'adwords', ' ppc', 'paid ', 'meta ads', 'facebook ads', 'advertis', ' ads '])) { svc = pick('Paid'); }
        else if (has(t, ['social media', 'instagram', 'facebook', 'tiktok', 'linkedin'])) { svc = pick('Social'); }
        else if (has(t, ['logo', 'graphic', 'branding', ' brand '])) { svc = pick('Graphic'); }
        else if (has(t, ['content', 'copywrit', ' blog', 'writing', 'article'])) { svc = pick('Content'); }
        if (svc) { return topicService(svc); }

        if (has(t, ['service', 'what do you do', 'what can you do', 'offer', 'help with', 'google', 'online', 'digital'])) { return topicServices(); }
        if (has(t, ['case stud', 'portfolio', 'your work', 'past work', 'review', 'testimonial', 'results'])) { return topicResults(); }
        if (has(t, ['call', 'phone', 'ring ', 'email', 'whatsapp', 'contact', 'speak', 'talk to', 'human', 'someone', 'person', 'address', 'location', 'where are you'])) { return topicContact(); }
        if (has(t, [' faq', 'question'])) { return topicFaqs(); }
        if (/^ *(hi|hello|hey|g'?day|good (morning|afternoon|evening))\b/.test(t.trim() + ' ')) { return bot({ text: 'Hello! What would you like to know?', chips: MENU() }); }
        return topicFallback(raw);
    }

    // The website's own answers first (admin Q&As, the FAQ page, service and suburb FAQs),
    // then the built-in topics above, then "not sure" (which logs the question).
    function topicKb(res) {
        // an answer found by searching the website's own text: say so, show it as written, link the page
        var fromSite = res.source === 'site';
        bot({
            text: fromSite
                ? (res.exact ? 'Here is what I found on our website:' : 'I do not have a ready answer to that, but this part of our website may help:') + '\n' + res.answer
                : res.answer,
            links: res.linkUrl ? [{ label: fromSite ? 'Read more: ' + (res.linkLabel || 'this page') : (res.linkLabel || 'Read more'), href: res.linkUrl }] : [],
            chips: backChips([{ label: 'Get a free growth plan', run: function () { topicLead(''); } }])
        });
    }

    function ask(raw) {
        if (smallTalk(raw) || brokenSite(raw)) { return; }
        if (!cfg.askEndpoint || !window.fetch) { localAnswer(raw); return; }
        var finished = false;
        var data = new FormData(); data.append('action', 'ask'); data.append('q', raw);
        var timer = window.setTimeout(function () { if (!finished) { finished = true; localAnswer(raw); } }, 4000);
        fetch(cfg.askEndpoint, { method: 'POST', body: data, credentials: 'same-origin' })
            .then(function (r) { return r.json(); })
            .then(function (res) {
                if (finished) { return; }
                finished = true; window.clearTimeout(timer);
                if (res && res.found && res.answer) { topicKb(res); } else { localAnswer(raw); }
            })
            .catch(function () {
                if (finished) { return; }
                finished = true; window.clearTimeout(timer);
                localAnswer(raw);
            });
    }

    // ---------------------------------------------------------------- open / close

    function open() {
        panel.hidden = false;
        root.classList.add('is-open');
        toggle.setAttribute('aria-expanded', 'true');
        if (!started) { started = true; start(); }
        window.setTimeout(function () { input.focus(); }, 50);
    }

    function close() {
        panel.hidden = true;
        root.classList.remove('is-open');
        toggle.setAttribute('aria-expanded', 'false');
        toggle.focus();
    }

    toggle.addEventListener('click', function () { if (panel.hidden) { open(); } else { close(); } });
    closeBtn.addEventListener('click', close);
    document.addEventListener('keydown', function (e) { if (e.key === 'Escape' && !panel.hidden) { close(); } });

    form.addEventListener('submit', function (e) {
        e.preventDefault();
        var text = input.value.trim();
        if (!text) { return; }
        input.value = '';
        say('user', { text: text });
        ask(text);
    });
})();
