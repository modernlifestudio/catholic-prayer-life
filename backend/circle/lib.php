<?php
// Novena Circles backend for Catholic Prayer Life.
// Stores only: circle code, novena id, start date, and for each member an
// anonymous device id, a random member secret (hashed), a first name or
// initial, and the dates they marked as prayed. No IP addresses are stored.
declare(strict_types=1);

const NC_ALPHABET = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
const NC_CODE_LEN = 10;
const NC_MAX_MEMBERS = 30;
const NC_MAX_NAME = 20;
const NC_KEEP_DAYS_AFTER_END = 30;
const NC_NOVENA_DAYS = 9;

/** UTF-8 helpers that do not need the mbstring extension. */
function nc_chars(string $s): array {
    preg_match_all('/./us', $s, $m);
    return $m[0];
}
function nc_len(string $s): int { return count(nc_chars($s)); }
function nc_sub(string $s, int $start, ?int $len = null): string {
    $c = nc_chars($s);
    return implode('', $len === null ? array_slice($c, $start) : array_slice($c, $start, $len));
}
function nc_upper(string $s): string {
    static $map = null;
    if (function_exists('mb_strtoupper')) return mb_strtoupper($s);
    return strtr($s, 'abcdefghijklmnopqrstuvwxyzàáâãäåçèéêëìíîïñòóôõöùúûüý', 'ABCDEFGHIJKLMNOPQRSTUVWXYZÀÁÂÃÄÅÇÈÉÊËÌÍÎÏÑÒÓÔÕÖÙÚÛÜÝ');
}

function nc_db_path(): string {
    $env = getenv('NC_DB');
    if ($env) return $env;
    return __DIR__ . '/circles.sqlite';
}

function nc_db(): PDO {
    $pdo = new PDO('sqlite:' . nc_db_path(), null, null, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    ]);
    $pdo->exec('PRAGMA journal_mode=WAL');
    $pdo->exec('PRAGMA busy_timeout=5000');
    $pdo->exec('CREATE TABLE IF NOT EXISTS circles (
        code TEXT PRIMARY KEY,
        novena_id TEXT NOT NULL,
        start_date TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        expires_at INTEGER NOT NULL)');
    $pdo->exec('CREATE TABLE IF NOT EXISTS members (
        code TEXT NOT NULL,
        device_id TEXT NOT NULL,
        secret_hash TEXT NOT NULL,
        name TEXT NOT NULL,
        is_host INTEGER NOT NULL DEFAULT 0,
        joined_at INTEGER NOT NULL,
        PRIMARY KEY (code, device_id))');
    $pdo->exec('CREATE TABLE IF NOT EXISTS prayed (
        code TEXT NOT NULL,
        device_id TEXT NOT NULL,
        day TEXT NOT NULL,
        PRIMARY KEY (code, device_id, day))');
    $pdo->exec('CREATE TABLE IF NOT EXISTS rate (
        bucket TEXT PRIMARY KEY,
        window_start INTEGER NOT NULL,
        hits INTEGER NOT NULL)');
    return $pdo;
}

function nc_out(int $status, array $body): void {
    http_response_code($status);
    header('Content-Type: application/json; charset=utf-8');
    header('Cache-Control: no-store');
    header('X-Robots-Tag: noindex, nofollow');
    echo json_encode($body, JSON_UNESCAPED_UNICODE);
    exit;
}

function nc_fail(int $status, string $error): void {
    nc_out($status, ['ok' => false, 'error' => $error]);
}

/** Per-IP limit. Only a salted hash of the IP is kept, and only for the window. */
function nc_rate_limit(PDO $db, string $action, int $now): void {
    $ip = $_SERVER['REMOTE_ADDR'] ?? 'unknown';
    $limit = ($action === 'create' || $action === 'join') ? 20 : 120;
    $window = 3600;
    $bucket = hash('sha256', 'nc-rate|' . $ip . '|' . (($action === 'create' || $action === 'join') ? 'write' : 'read'));
    $db->beginTransaction();
    $st = $db->prepare('SELECT window_start, hits FROM rate WHERE bucket = ?');
    $st->execute([$bucket]);
    $row = $st->fetch();
    if (!$row || $now - (int)$row['window_start'] >= $window) {
        $db->prepare('INSERT OR REPLACE INTO rate (bucket, window_start, hits) VALUES (?, ?, 1)')->execute([$bucket, $now]);
        $hits = 1;
    } else {
        $hits = (int)$row['hits'] + 1;
        $db->prepare('UPDATE rate SET hits = ? WHERE bucket = ?')->execute([$hits, $bucket]);
    }
    $db->commit();
    if ($hits > $limit) {
        header('Retry-After: 600');
        nc_fail(429, 'rate_limited');
    }
}

function nc_cleanup(PDO $db, int $now): void {
    if (random_int(1, 10) !== 1) return;
    $st = $db->prepare('SELECT code FROM circles WHERE expires_at < ?');
    $st->execute([$now]);
    $codes = array_column($st->fetchAll(), 'code');
    foreach ($codes as $c) nc_delete_circle($db, $c);
    $db->prepare('DELETE FROM rate WHERE window_start < ?')->execute([$now - 7200]);
}

function nc_delete_circle(PDO $db, string $code): void {
    $db->prepare('DELETE FROM prayed WHERE code = ?')->execute([$code]);
    $db->prepare('DELETE FROM members WHERE code = ?')->execute([$code]);
    $db->prepare('DELETE FROM circles WHERE code = ?')->execute([$code]);
}

function nc_str(array $in, string $key, int $max): string {
    $v = $in[$key] ?? null;
    if (!is_string($v)) nc_fail(400, 'bad_' . $key);
    if (strlen($v) > $max * 4) nc_fail(400, 'bad_' . $key);
    return trim($v);
}

function nc_code(array $in): string {
    $c = strtoupper(preg_replace('/[^A-Za-z0-9]/', '', nc_str($in, 'code', 16)));
    if (strlen($c) !== NC_CODE_LEN || strspn($c, NC_ALPHABET) !== NC_CODE_LEN) nc_fail(400, 'bad_code');
    return $c;
}

function nc_device(array $in): string {
    $d = nc_str($in, 'device', 64);
    if (!preg_match('/^[a-f0-9]{32}$/', $d)) nc_fail(400, 'bad_device');
    return $d;
}

function nc_secret(array $in): string {
    $s = nc_str($in, 'secret', 64);
    if (!preg_match('/^[a-f0-9]{64}$/', $s)) nc_fail(400, 'bad_secret');
    return $s;
}

function nc_day(array $in, string $key): string {
    $d = nc_str($in, $key, 10);
    $dt = DateTime::createFromFormat('!Y-m-d', $d);
    if (!$dt || $dt->format('Y-m-d') !== $d) nc_fail(400, 'bad_' . $key);
    $y = (int)$dt->format('Y');
    if ($y < 2026 || $y > 2100) nc_fail(400, 'bad_' . $key);
    return $d;
}

/** First name or initial only: first word, letters (any script), marks, apostrophes and hyphens. */
function nc_name(array $in): string {
    $n = nc_str($in, 'name', NC_MAX_NAME * 2);
    $parts = preg_split('/\s+/u', $n);
    $n = $parts[0] ?? '';
    $n = rtrim($n, '.');
    if ($n === '' || nc_len($n) > NC_MAX_NAME || !preg_match("/^[\p{L}\p{M}][\p{L}\p{M}'’-]*$/u", $n)) {
        nc_fail(400, 'bad_name');
    }
    return nc_upper(nc_sub($n, 0, 1)) . nc_sub($n, 1);
}

function nc_new_code(PDO $db): string {
    for ($try = 0; $try < 20; $try++) {
        $c = '';
        for ($i = 0; $i < NC_CODE_LEN; $i++) $c .= NC_ALPHABET[random_int(0, strlen(NC_ALPHABET) - 1)];
        $st = $db->prepare('SELECT 1 FROM circles WHERE code = ?');
        $st->execute([$c]);
        if (!$st->fetch()) return $c;
    }
    nc_fail(500, 'server');
    return '';
}

function nc_circle(PDO $db, string $code, int $now): array {
    $st = $db->prepare('SELECT * FROM circles WHERE code = ?');
    $st->execute([$code]);
    $c = $st->fetch();
    if (!$c || (int)$c['expires_at'] < $now) nc_fail(404, 'not_found');
    return $c;
}

function nc_member(PDO $db, string $code, string $device, string $secret): array {
    $st = $db->prepare('SELECT * FROM members WHERE code = ? AND device_id = ?');
    $st->execute([$code, $device]);
    $m = $st->fetch();
    if (!$m || !hash_equals($m['secret_hash'], hash('sha256', $secret))) nc_fail(403, 'not_member');
    return $m;
}

function nc_state(PDO $db, array $c): array {
    $st = $db->prepare('SELECT device_id, name, is_host FROM members WHERE code = ? ORDER BY joined_at');
    $st->execute([$c['code']]);
    $members = [];
    foreach ($st->fetchAll() as $m) {
        $p = $db->prepare('SELECT day FROM prayed WHERE code = ? AND device_id = ? ORDER BY day');
        $p->execute([$c['code'], $m['device_id']]);
        $members[] = [
            'device' => $m['device_id'],
            'name' => $m['name'],
            'host' => (int)$m['is_host'] === 1,
            'prayed' => array_column($p->fetchAll(), 'day'),
        ];
    }
    return [
        'ok' => true,
        'code' => $c['code'],
        'novena' => $c['novena_id'],
        'start' => $c['start_date'],
        'members' => $members,
    ];
}

function nc_handle(): void {
    if (($_SERVER['REQUEST_METHOD'] ?? '') !== 'POST') nc_fail(405, 'method');
    $raw = file_get_contents('php://input', false, null, 0, 4097);
    if ($raw === false || strlen($raw) > 4096) nc_fail(413, 'too_large');
    $in = json_decode($raw, true);
    if (!is_array($in)) nc_fail(400, 'bad_json');
    $action = $in['action'] ?? '';
    if (!is_string($action) || !in_array($action, ['create', 'join', 'state', 'pray', 'leave', 'rename', 'close'], true)) {
        nc_fail(400, 'bad_action');
    }
    $now = time();
    $db = nc_db();
    nc_rate_limit($db, $action, $now);
    nc_cleanup($db, $now);

    if ($action === 'create') {
        $novena = nc_str($in, 'novena', 64);
        if (!preg_match('/^[a-z0-9-]{1,64}$/', $novena)) nc_fail(400, 'bad_novena');
        $start = nc_day($in, 'start');
        $name = nc_name($in);
        $device = nc_device($in);
        $secret = nc_secret($in);
        $code = nc_new_code($db);
        $expires = (new DateTime($start, new DateTimeZone('UTC')))->modify('+' . (NC_NOVENA_DAYS + NC_KEEP_DAYS_AFTER_END + 1) . ' days')->getTimestamp();
        $db->beginTransaction();
        $db->prepare('INSERT INTO circles (code, novena_id, start_date, created_at, expires_at) VALUES (?, ?, ?, ?, ?)')
            ->execute([$code, $novena, $start, $now, $expires]);
        $db->prepare('INSERT INTO members (code, device_id, secret_hash, name, is_host, joined_at) VALUES (?, ?, ?, ?, 1, ?)')
            ->execute([$code, $device, hash('sha256', $secret), $name, $now]);
        $db->commit();
        nc_out(200, nc_state($db, nc_circle($db, $code, $now)));
    }

    $code = nc_code($in);
    $device = nc_device($in);
    $c = nc_circle($db, $code, $now);

    if ($action === 'join') {
        $name = nc_name($in);
        $secret = nc_secret($in);
        $st = $db->prepare('SELECT * FROM members WHERE code = ? AND device_id = ?');
        $st->execute([$code, $device]);
        $existing = $st->fetch();
        if ($existing) {
            if (!hash_equals($existing['secret_hash'], hash('sha256', $secret))) nc_fail(403, 'not_member');
            $db->prepare('UPDATE members SET name = ? WHERE code = ? AND device_id = ?')->execute([$name, $code, $device]);
        } else {
            $st = $db->prepare('SELECT COUNT(*) AS n FROM members WHERE code = ?');
            $st->execute([$code]);
            if ((int)$st->fetch()['n'] >= NC_MAX_MEMBERS) nc_fail(409, 'full');
            $db->prepare('INSERT INTO members (code, device_id, secret_hash, name, is_host, joined_at) VALUES (?, ?, ?, ?, 0, ?)')
                ->execute([$code, $device, hash('sha256', $secret), $name, $now]);
        }
        nc_out(200, nc_state($db, $c));
    }

    $secret = nc_secret($in);
    $m = nc_member($db, $code, $device, $secret);

    switch ($action) {
        case 'state':
            nc_out(200, nc_state($db, $c));
        case 'pray':
            $day = nc_day($in, 'day');
            $today = new DateTime('now', new DateTimeZone('UTC'));
            $diff = abs((new DateTime($day))->getTimestamp() - $today->getTimestamp()) / 86400;
            if ($diff > 2) nc_fail(400, 'bad_day');
            $on = !isset($in['on']) || $in['on'] === true;
            if ($on) {
                $db->prepare('INSERT OR IGNORE INTO prayed (code, device_id, day) VALUES (?, ?, ?)')->execute([$code, $device, $day]);
            } else {
                $db->prepare('DELETE FROM prayed WHERE code = ? AND device_id = ? AND day = ?')->execute([$code, $device, $day]);
            }
            nc_out(200, nc_state($db, $c));
        case 'rename':
            $name = nc_name($in);
            $db->prepare('UPDATE members SET name = ? WHERE code = ? AND device_id = ?')->execute([$name, $code, $device]);
            nc_out(200, nc_state($db, $c));
        case 'leave':
            // Removes this member's name, id and prayed days. If the host
            // leaves, or the last member leaves, the whole circle is deleted.
            $db->beginTransaction();
            $st = $db->prepare('SELECT COUNT(*) AS n FROM members WHERE code = ?');
            $st->execute([$code]);
            $count = (int)$st->fetch()['n'];
            if ((int)$m['is_host'] === 1 || $count <= 1) {
                nc_delete_circle($db, $code);
            } else {
                $db->prepare('DELETE FROM prayed WHERE code = ? AND device_id = ?')->execute([$code, $device]);
                $db->prepare('DELETE FROM members WHERE code = ? AND device_id = ?')->execute([$code, $device]);
            }
            $db->commit();
            nc_out(200, ['ok' => true, 'left' => true]);
        case 'close':
            if ((int)$m['is_host'] !== 1) nc_fail(403, 'not_host');
            nc_delete_circle($db, $code);
            nc_out(200, ['ok' => true, 'closed' => true]);
    }
}
