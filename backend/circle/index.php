<?php
// Invite landing page: shows the circle code and a button that opens the app.
// It never reads or shows circle data.
declare(strict_types=1);
$raw = isset($_GET['code']) && is_string($_GET['code']) ? substr($_GET['code'], 0, 16) : '';
$code = strtoupper(preg_replace('/[^A-Za-z0-9]/', '', $raw));
$valid = strlen($code) === 10 && strspn($code, 'ABCDEFGHJKMNPQRSTUVWXYZ23456789') === 10;
header('Content-Type: text/html; charset=utf-8');
header('Cache-Control: no-store');
header('X-Robots-Tag: noindex, nofollow');
header('Referrer-Policy: no-referrer');
$safe = htmlspecialchars($code, ENT_QUOTES, 'UTF-8');
$app = 'catholicprayerlife://circle/join?code=' . $safe;
$store = 'https://apps.apple.com/app/apple-store/id6820480958?pt=129238607&amp;ct=novena_circle&amp;mt=8';
?><!doctype html>
<html lang="en-GB">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="robots" content="noindex, nofollow">
<title>Novena Circle | Catholic Prayer Life</title>
<link rel="stylesheet" href="/assets/css/site.css?v=17">
</head>
<body>
<main id="main"><section class="page-head"><div class="wrap narrow">
<?php if ($valid): ?>
<h1>You are invited to a Novena Circle</h1>
<p class="lead">Pray the same novena together with family and friends in Catholic Prayer Life. Joining is free.</p>
<p>Circle code: <strong style="letter-spacing:3px"><?= $safe ?></strong></p>
<p><a class="btn btn-dark" href="<?= $app ?>">Open in Catholic Prayer Life</a> <a class="btn btn-ghost" href="<?= $store ?>">Get the app</a></p>
<p>If the app does not open, open Catholic Prayer Life, go to Novena Circles and enter the code.</p>
<?php else: ?>
<h1>Novena Circle</h1>
<p class="lead">This invite link is incomplete. Ask the person who invited you to send it again.</p>
<p><a class="btn btn-dark" href="/catholic-prayer-life/">Catholic Prayer Life</a></p>
<?php endif; ?>
</div></section></main>
</body>
</html>
