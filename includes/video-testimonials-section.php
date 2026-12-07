<?php
// The video testimonials section (homepage and /reviews). Managed in Admin ->
// Video Testimonials; hidden when there are no videos. js/main.js swaps the
// poster for the video / player when play is pressed.
require_once __DIR__ . '/video-testimonials.php';
$vtList = fetch_video_testimonials();
$vtEsc = static fn($v): string => htmlspecialchars((string) $v, ENT_QUOTES, 'UTF-8');
?>
<?php if ($vtList): ?>
    <!-- VIDEO TESTIMONIALS: nothing is downloaded until a visitor presses play
         (js/main.js swaps the poster for the video / embed). -->
    <section class="vt-section fade-up" id="video-testimonials">
        <div class="container">
            <div class="section-header">
                <span class="eyebrow">VIDEO TESTIMONIALS</span>
                <h2 style="font-size: clamp(1.8rem, 4vw, 2.8rem); margin-top: 10px;">Hear It Straight From Our Clients</h2>
            </div>
            <div class="vt-grid vt-count-<?php echo min(count($vtList), 3); ?>">
                <?php foreach ($vtList as $vt): ?>
                <figure class="vt-card">
                    <div class="vt-media<?php echo $vt['poster_path'] === '' ? ' vt-media-logo' : ''; ?>" data-kind="<?php echo $vtEsc($vt['source']['kind']); ?>" data-src="<?php echo $vtEsc($vt['source']['src']); ?>" data-title="Video testimonial from <?php echo $vtEsc($vt['client_name']); ?>">
                        <?php if ($vt['poster_path'] !== ''): ?>
                        <img class="vt-poster" loading="lazy" decoding="async" src="<?php echo $vtEsc($vt['poster_path']); ?>" alt="">
                        <?php else: ?>
                        <img class="vt-poster vt-poster-logo" loading="lazy" decoding="async" src="/images/logo-ws.webp" alt="">
                        <?php endif; ?>
                        <button type="button" class="vt-play" aria-label="Play video testimonial from <?php echo $vtEsc($vt['client_name']); ?>"><span><i class="fa-solid fa-play"></i></span></button>
                    </div>
                    <figcaption>
                        <strong><?php echo $vtEsc($vt['client_name']); ?></strong>
                        <?php if ($vt['client_role'] !== ''): ?><span><?php echo $vtEsc($vt['client_role']); ?></span><?php endif; ?>
                    </figcaption>
                </figure>
                <?php endforeach; ?>
            </div>
        </div>
    </section>
<?php endif; ?>

