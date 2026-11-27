#!/usr/bin/env python3
"""Builds tool/intentions/intentions.json (published at
https://modernlife.studio/prayerlife/intentions.json) from the bundled
PopeIntention tables in lib/v12/extras.dart.

Only months published by the Pope's Worldwide Prayer Network are included,
from FIRST_MONTH on, and only when all five languages are present.
Never add an intention that has not been officially published.
"""
import json, re, pathlib, sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
SRC = (ROOT / 'lib/v12/extras.dart').read_text(encoding='utf-8')
LANGS = ['en', 'es', 'fr', 'pt', 'it']
FIRST_MONTH = (2026, 11)

# Official sources on popesprayer.va, per year and language.
SOURCES = {
    2026: {
        'en': 'https://www.popesprayer.va/wp-content/uploads/2025/06/ING-PRAYER-INTENTIONS-OF-THE-HOLY-FATHER-2026.pdf',
        'es': 'https://www.popesprayer.va/wp-content/uploads/2025/06/ESP-INTENCIONES-DE-ORACION-DEL-SANTO-PADRE-2026-1.pdf',
        'fr': 'https://www.popesprayer.va/wp-content/uploads/2025/06/FRA-INTENTIONS-DE-PRIERE-DU-SAINT-PERE-2026.pdf',
        'pt': 'https://www.popesprayer.va/the-popes-prayer-intentions-for-2026/',
        'it': 'https://www.popesprayer.va/wp-content/uploads/2025/06/ITA-INTENZIONI-DI-PREGHIERA-DEL-SANTO-PADRE-2026-1.pdf',
    },
    2027: {
        'en': 'https://www.popesprayer.va/the-popes-prayer-intentions-for-2027/',
        'es': 'https://www.popesprayer.va/wp-content/uploads/2026/01/ESP-INTENCIONES-PAPA-LEON-XIV-1.pdf',
        'fr': 'https://www.popesprayer.va/wp-content/uploads/2026/01/FR-INTENTIONS-2027-PAPE-LEON-XIV-P.-Fabre.pdf',
        'pt': 'https://www.popesprayer.va/the-popes-prayer-intentions-for-2027/',
        'it': 'https://www.popesprayer.va/wp-content/uploads/2026/01/ITA-INTENZIONI-PAPA-LEON-XIV.pdf',
    },
}

STR = r"'((?:[^'\\]|\\.)*)'"
ENTRY = re.compile(r"^\s*(\d+): <String>\[" + STR + r", " + STR + r"\],", re.M)
YEAR = re.compile(r"^\s*(\d{4}): <int, List<String>>\{", re.M)


def unesc(s):
    return s.replace("\\'", "'").replace('\\\\', '\\')


def tables():
    start = SRC.index('class PopeIntention')
    body = SRC[start:SRC.index('static ({String title', start)]
    l10n_at = body.index('_l10n =')
    out = {c: {} for c in LANGS}

    def scan(text, code):
        year = None
        for line in text.splitlines():
            y = YEAR.match(line)
            if y:
                year = int(y.group(1))
                continue
            m = ENTRY.match(line)
            if m and year:
                out[code][(year, int(m.group(1)))] = (unesc(m.group(2)), unesc(m.group(3)))

    scan(body[:l10n_at], 'en')
    rest = body[l10n_at:]
    parts = re.split(r"^\s*'(es|fr|pt|it)': <int, Map", rest, flags=re.M)
    for i in range(1, len(parts), 2):
        scan(parts[i + 1], parts[i])
    return out


def main():
    t = tables()
    months = []
    for (y, m) in sorted(t['en']):
        if (y, m) < FIRST_MONTH:
            continue
        if not all((y, m) in t[c] for c in LANGS):
            sys.exit(f'missing a language for {y}-{m:02d}')
        item = {'month': f'{y}-{m:02d}'}
        for c in LANGS:
            title, summary = t[c][(y, m)]
            item[c] = {'title': title, 'summary': summary, 'source': SOURCES[y][c]}
        months.append(item)
    feed = {
        'schema': 'prayerlife.intentions',
        'version': 1,
        'publisher': "Official titles: the Pope's Worldwide Prayer Network (popesprayer.va). Summaries: Catholic Prayer Life.",
        'source': 'https://www.popesprayer.va/',
        'months': months,
    }
    out = ROOT / 'tool/intentions/intentions.json'
    out.write_text(json.dumps(feed, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
    print(out, len(months), 'months', out.stat().st_size, 'bytes')


if __name__ == '__main__':
    main()
