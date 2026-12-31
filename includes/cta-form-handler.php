<?php
// Shared enquiry-form handler for every page's "Ready To...?" CTA section
// (includes/cta-form.php renders the matching form). Required at the very
// top of each page, before header.php, using the same header-injection-safe
// mail handling as contact.php's own form. Sets $cta_email_sent/$cta_form_error
// for the page (or includes/cta-form.php) to read.
$cta_email_sent = false;
$cta_form_error = '';
// js/main.js sends the form with fetch() and this header, and gets JSON back instead of a
// full page (no reload). A normal browser POST (JS off or failed) still gets the page.
$cta_ajax = ($_SERVER['REQUEST_METHOD'] ?? '') === 'POST' && ($_SERVER['HTTP_X_REQUESTED_WITH'] ?? '') === 'XMLHttpRequest';

if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['name'], $_POST['email'], $_POST['message'])) {
    $cta_clean = function ($value) {
        $value = preg_replace('/[\r\n\x00-\x1F\x7F]/', '', (string) $value);
        return trim(strip_tags($value));
    };

    $cta_name    = $cta_clean($_POST['name'] ?? '');
    $cta_email   = filter_var($cta_clean($_POST['email'] ?? ''), FILTER_SANITIZE_EMAIL);
    $cta_phone   = $cta_clean($_POST['phone'] ?? '');
    $cta_service = $cta_clean($_POST['service'] ?? '');
    $cta_message = $cta_clean($_POST['message'] ?? '');
    $cta_plan    = $cta_clean($_POST['plan'] ?? '');

    if ($cta_name === '' || $cta_message === '' || !filter_var($cta_email, FILTER_VALIDATE_EMAIL)) {
        $cta_form_error = 'Please fill in your name, a valid email address, and your message.';
    } else {
        // Save to the enquiry tracker (admin -> Enquiries) before emailing, so
        // the lead is kept even if the email fails. Fail-safe: never blocks.
        require_once __DIR__ . '/enquiries.php';
        $cta_page = parse_url($_SERVER['REQUEST_URI'] ?? '/', PHP_URL_PATH) ?: '/';
        $cta_enquiry_id = enquiry_save([
            'name' => $cta_name, 'email' => $cta_email, 'phone' => $cta_phone,
            'service' => $cta_service, 'plan' => $cta_plan, 'source' => 'page-form',
            'page' => $cta_page, 'message' => $cta_message,
        ]);

        $cta_to = 'info@wsdigitalmarketing.com.au';
        $cta_subject = 'New Growth Plan Request from ' . $cta_name;

        $cta_body = "Name: $cta_name\n";
        $cta_body .= "Email: $cta_email\n";
        $cta_body .= "Phone: $cta_phone\n";
        $cta_body .= "Service Needed: $cta_service\n";
        if ($cta_plan !== '') {
            $cta_body .= "Plan Enquired About: $cta_plan\n";
        }
        $cta_body .= "Page: $cta_page\n";
        $cta_body .= "\nMessage:\n$cta_message\n";

        $cta_headers = "From: W&S Digital Marketing <info@wsdigitalmarketing.com.au>\r\n";
        $cta_headers .= "Reply-To: $cta_name <$cta_email>\r\n";
        $cta_headers .= 'X-Mailer: PHP/' . phpversion();

        $cta_mailed = mail($cta_to, $cta_subject, $cta_body, $cta_headers);
        enquiry_mark_emailed($cta_enquiry_id, $cta_mailed);
        enquiry_send_autoreply($cta_enquiry_id, $cta_name, $cta_email);
        // The enquiry counts as received if it was emailed OR saved to the tracker.
        if ($cta_mailed || $cta_enquiry_id) {
            $cta_email_sent = true;
        } else {
            $cta_form_error = 'Something went wrong sending your message. Please try again or email us directly at info@wsdigitalmarketing.com.au.';
        }
    }
}

if ($cta_ajax) {
    $cta_validation = $cta_form_error !== '' && strpos($cta_form_error, 'Please fill in') === 0;
    http_response_code($cta_email_sent ? 200 : ($cta_validation || $cta_form_error === '' ? 422 : 500));
    header('Content-Type: application/json; charset=utf-8');
    header('Cache-Control: no-store');
    echo json_encode([
        'ok' => $cta_email_sent,
        'message' => $cta_email_sent
            ? 'Thank you! Your message has been successfully sent. We will get back to you shortly.'
            : ($cta_form_error !== '' ? $cta_form_error : 'Please fill in your name, a valid email address, and your message.'),
    ], JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    exit;
}
