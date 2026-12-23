<?php
// Visible FAQ accordion for a service/industry page. Expects $faq_path (the key in
// includes/page-faqs.php) and $faq_heading (HTML). Prints nothing without FAQs.
$pageFaqs = seo_page_faqs($faq_path);
if ($pageFaqs):
?>
    <section class="services-section fade-up">
        <div class="container" style="max-width: 900px;">
            <div class="section-header">
                <span class="eyebrow">FAQ</span>
                <h2 style="font-size: clamp(1.8rem, 4vw, 2.8rem); margin-top: 10px;"><?php echo $faq_heading; ?></h2>
            </div>
            <div class="faq-list" style="margin-top: clamp(30px, 5vw, 50px);">
<?php foreach ($pageFaqs as $i => $f): ?>
                <details class="faq-item"<?php echo $i === 0 ? ' open' : ''; ?>>
                    <summary><h3><?php echo htmlspecialchars($f['q'], ENT_QUOTES, 'UTF-8'); ?></h3></summary>
                    <p><?php echo $f['a']; ?></p>
                </details>
<?php endforeach; ?>
            </div>
        </div>
    </section>
<?php endif; ?>
