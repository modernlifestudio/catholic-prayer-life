const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const crypto = require('node:crypto');

const html = fs.readFileSync(path.join(__dirname, 'index.html'), 'utf8');
const script = html.match(/<script>([\s\S]*?)<\/script>/)[1];
const style = html.match(/<style>([\s\S]*?)<\/style>/)[1];

function render(search = '', hash = '', ua = 'Mozilla/5.0 (iPhone)') {
  const elements = {};
  for (const id of ['heading', 'label', 'prayer', 'open-app']) {
    elements[id] = {
      innerHTML: '',
      hidden: id === 'open-app',
      setAttribute(k, v) { this[k] = v; },
    };
  }
  vm.runInNewContext(script, {
    window: {location: {search, hash}},
    document: {getElementById: id => elements[id]},
    navigator: {userAgent: ua, platform: '', maxTouchPoints: 0},
  });
  return elements;
}

test('renders all eight prayers consistently with the app', () => {
  const dart = fs.readFileSync(path.join(__dirname, '../../lib/data/candle_links.dart'), 'utf8');
  const parts = dart.split('CandlePrayer(').slice(1);
  for (let id = 1; id <= 8; id++) {
    const e = render('?c=' + id + '.Tom');
    assert.equal(e.heading.innerHTML, 'Tom sent you a candle');
    const part = parts.find(block => block.trim().indexOf('"' + id + '"') === 0);
    assert.ok(part, 'Missing app prayer ' + id);
    assert.ok(part.includes('"' + e.label.innerHTML + '"'));
    assert.ok(part.includes('"' + e.prayer.innerHTML + '"'));
    assert.equal(e['open-app'].href, 'catholicprayerlife://candle/?c=' + id + '.Tom');
    assert.equal(render('?c=' + id).heading.innerHTML, 'Someone sent you a candle');
  }
});

test('renders and escapes accented and hyphenated names', () => {
  for (const name of ["D'Arcy", 'O’Connor', 'Anne-Marie', 'Renée', 'محمد']) {
    const code = '1.' + encodeURIComponent(name).replace(/'/g, '%27');
    const e = render('?c=' + code);
    const escaped = name.replace(/'/g, '&#39;');
    assert.equal(e.heading.innerHTML, escaped + ' sent you a candle');
    assert.equal(e['open-app'].href, 'catholicprayerlife://candle/?c=' + code);
  }
});

test('rejects injection, free text and oversized links', () => {
  const bad = [
    '?c=1.' + encodeURIComponent('<img src=x onerror=alert(1)>'),
    '?c=1.' + encodeURIComponent('<script>alert(1)<\/script>'),
    '?c=1.' + encodeURIComponent('Buy now'),
    '?c=1.' + encodeURIComponent('https://example.com'),
    '?c=1.' + 'a'.repeat(21),
    '?c=1.' + 'a'.repeat(300),
    '?c=1.fuck',
    '?c=9',
    '?c=__proto__',
    '?c=1.',
    '?c=1.%FF',
    '?c=1.%',
    '?c=1&c=2',
    '?c=1&message=hello',
  ];
  for (const search of bad) {
    const e = render(search);
    assert.equal(e.heading.innerHTML, 'This candle link could not be read', search);
    assert.equal(e['open-app'].hidden, true);
    assert.equal(e['open-app'].href, undefined);
  }
});

test('bare page, desktop and store link work', () => {
  const e = render('', '', 'Mozilla/5.0 (Windows NT 10.0)');
  assert.equal(e.heading.innerHTML, 'Someone sent you a candle');
  assert.equal(e.label.innerHTML, 'For an intention');
  assert.equal(e['open-app'].hidden, true);
  assert.ok(html.includes('href="https://apps.apple.com/app/id6820480958"'));
});

test('content security policy matches inline code', () => {
  for (const content of [script, style]) {
    const hash = crypto.createHash('sha256').update(content).digest('base64');
    assert.ok(html.includes("'sha256-" + hash + "'"));
  }
});
