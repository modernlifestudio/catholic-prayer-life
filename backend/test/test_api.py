#!/usr/bin/env python3
"""Backend checks for Novena Circles. Usage: test_api.py BASE_URL [sqlite_path]"""
import json, os, secrets, sqlite3, sys, urllib.request, urllib.error, datetime
base = sys.argv[1].rstrip('/')
api = base + '/api.php'

def call(body, method='POST'):
    data = json.dumps(body).encode() if isinstance(body, (dict, list)) else body
    req = urllib.request.Request(api, data=data if method == 'POST' else None, method=method, headers={'Content-Type': 'application/json'})
    try:
        with urllib.request.urlopen(req, timeout=20) as r:
            return r.status, json.loads(r.read())
    except urllib.error.HTTPError as e:
        txt = e.read()
        try: return e.code, json.loads(txt)
        except Exception: return e.code, {'raw': txt[:200].decode('latin1')}

def dev(): return secrets.token_hex(16)
def sec(): return secrets.token_hex(32)
results = []
def check(name, cond, detail=''):
    results.append((name, bool(cond)))
    print(('PASS ' if cond else 'FAIL ') + name + ('' if cond else '  ' + str(detail)))

today = datetime.date.today().isoformat()
h, hs = dev(), sec()
s, r = call({'action': 'create', 'novena': 'novena-jude', 'start': today, 'name': 'Tom Cox', 'device': h, 'secret': hs})
check('create', s == 200 and r.get('ok'), r)
code = r.get('code', '')
check('code is 10 chars from unambiguous alphabet', len(code) == 10 and all(c in 'ABCDEFGHJKMNPQRSTUVWXYZ23456789' for c in code), code)
check('only first name kept', r['members'][0]['name'] == 'Tom', r)
check('host flagged', r['members'][0]['host'] is True)

m, ms = dev(), sec()
s, r = call({'action': 'join', 'code': code.lower(), 'name': 'sophie', 'device': m, 'secret': ms})
check('join with lower-case code', s == 200 and len(r['members']) == 2, r)
check('name capitalised', any(x['name'] == 'Sophie' for x in r['members']), r)
s, r = call({'action': 'pray', 'code': code, 'day': today, 'device': m, 'secret': ms})
check('member marks prayed', s == 200 and [x for x in r['members'] if x['device'] == m][0]['prayed'] == [today], r)
s, r = call({'action': 'state', 'code': code, 'device': m, 'secret': hs})
check('wrong secret refused', s == 403, (s, r))
x, xs = dev(), sec()
s, r = call({'action': 'state', 'code': code, 'device': x, 'secret': xs})
check('non-member refused', s == 403, (s, r))
s, r = call({'action': 'join', 'code': code, 'name': 'Mallory', 'device': m, 'secret': xs})
check('cannot take over a device id with another secret', s == 403, (s, r))
s, r = call({'action': 'state', 'code': 'ZZZZZZZZZZ', 'device': m, 'secret': ms})
check('unknown code 404', s == 404, (s, r))
s, r = call({'action': 'close', 'code': code, 'device': m, 'secret': ms})
check('non-host cannot close', s == 403, (s, r))
s, r = call({'action': 'join', 'code': code, 'name': '<script>', 'device': x, 'secret': xs})
check('markup name refused', s == 400, (s, r))
s, r = call({'action': 'create', 'novena': 'novena', 'start': today, 'name': 'A' * 40, 'device': x, 'secret': xs})
check('overlong name refused', s == 400, (s, r))
s, r = call({'action': 'create', 'novena': "x'; DROP TABLE circles;--", 'start': today, 'name': 'Ann', 'device': x, 'secret': xs})
check('bad novena id refused', s == 400, (s, r))
s, r = call(b'{"action":"create","pad":"' + b'a' * 5000 + b'"}')
check('oversized body refused', s == 413, (s, r))
s, r = call({'action': 'pray', 'code': code, 'day': '2020-01-01', 'device': m, 'secret': ms})
check('far-off day refused', s == 400, (s, r))
s, r = call({}, method='GET')
check('GET refused', s == 405, (s, r))
s, r = call({'action': 'pray', 'code': code, 'day': today, 'on': False, 'device': m, 'secret': ms})
check('undo prayed', s == 200 and [x for x in r['members'] if x['device'] == m][0]['prayed'] == [], r)
s, r = call({'action': 'rename', 'code': code, 'name': 'S', 'device': m, 'secret': ms})
check('rename to initial', s == 200 and [x for x in r['members'] if x['device'] == m][0]['name'] == 'S', r)

# landing page
with urllib.request.urlopen(base + '/index.php?code=' + code, timeout=20) as rr:
    page = rr.read().decode()
check('landing shows code and app link', code in page and 'catholicprayerlife://circle/join?code=' + code in page)
try:
    with urllib.request.urlopen(base + '/index.php?code=%3Cscript%3E', timeout=20) as rr:
        page = rr.read().decode(); st = rr.status
except urllib.error.HTTPError as e:
    st, page = e.code, e.read().decode('latin1')
check('landing escapes or rejects bad code', '<script>' not in page and st in (200, 403), st)

# leave deletes member
s, r = call({'action': 'leave', 'code': code, 'device': m, 'secret': ms})
check('member leaves', s == 200, (s, r))
s, r = call({'action': 'state', 'code': code, 'device': h, 'secret': hs})
check('left member removed', s == 200 and len(r['members']) == 1, r)

# expiry
if len(sys.argv) > 2:
    db = sqlite3.connect(sys.argv[2])
    exp = db.execute('SELECT expires_at, start_date FROM circles WHERE code=?', (code,)).fetchone()
    start = datetime.datetime.fromisoformat(exp[1]).replace(tzinfo=datetime.timezone.utc)
    days = (exp[0] - start.timestamp()) / 86400
    check('expires about 30 days after the novena ends', 39 <= days <= 41, days)
    cols = [c[1] for c in db.execute('PRAGMA table_info(members)')]
    check('no IP column stored', not any('ip' in c.lower() for c in cols), cols)
    db.execute('UPDATE circles SET expires_at = 1 WHERE code = ?', (code,))
    db.commit()
    s, r = call({'action': 'state', 'code': code, 'device': h, 'secret': hs})
    check('expired circle not readable', s == 404, (s, r))
    for _ in range(12):
        call({'action': 'state', 'code': code, 'device': h, 'secret': hs})
    left = db.execute('SELECT COUNT(*) FROM circles WHERE code = ?', (code,)).fetchone()[0]
    check('expired circle deleted by cleanup', left == 0, left)
else:
    s, r = call({'action': 'leave', 'code': code, 'device': h, 'secret': hs})
    check('host leaves and circle closes', s == 200, (s, r))
    s, r = call({'action': 'state', 'code': code, 'device': h, 'secret': hs})
    check('closed circle gone', s == 404, (s, r))

failed = [n for n, ok in results if not ok]
print(f'{len(results) - len(failed)}/{len(results)} passed')
sys.exit(1 if failed else 0)
