<?php
// Markup of the website chat assistant (rule-based, see includes/chatbot.php and
// js/chatbot.js). Included once from footer.php. Hidden until the script is ready, so
// it simply does not show if JavaScript is off.
require_once __DIR__ . '/chatbot.php';
$chatConfig = json_encode(chatbot_config(), JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_HEX_TAG | JSON_HEX_AMP | JSON_HEX_APOS | JSON_HEX_QUOT);
?>
    <div id="ws-chat" class="ws-chat">
        <button type="button" id="ws-chat-toggle" class="ws-chat-toggle" aria-expanded="false" aria-controls="ws-chat-panel">
            <i class="fa-solid fa-comments" aria-hidden="true"></i><span>Chat with us</span>
        </button>
        <section id="ws-chat-panel" class="ws-chat-panel" role="dialog" aria-label="Chat with W&amp;S Digital Marketing" hidden>
            <header class="ws-chat-head">
                <div>
                    <strong>W&amp;S Digital Marketing</strong>
                    <span>Ask a question or get a free growth plan</span>
                </div>
                <button type="button" id="ws-chat-close" class="ws-chat-close" aria-label="Close chat"><i class="fa-solid fa-xmark" aria-hidden="true"></i></button>
            </header>
            <div id="ws-chat-log" class="ws-chat-log" role="log" aria-live="polite"></div>
            <form id="ws-chat-form" class="ws-chat-input" autocomplete="off">
                <label for="ws-chat-text" class="ws-chat-sr">Type your question</label>
                <input type="text" id="ws-chat-text" maxlength="200" placeholder="Type your question...">
                <button type="submit" aria-label="Send"><i class="fa-solid fa-paper-plane" aria-hidden="true"></i></button>
            </form>
        </section>
    </div>
    <script type="application/json" id="ws-chat-config"><?php echo $chatConfig; ?></script>
    <script src="/js/chatbot.js?v=<?php echo asset_version('js/chatbot.js'); ?>" defer></script>
