# Builds assets/data/content_l10n.json from the hand translations here:
#   needs.txt            English heading|es|fr|pt|it (book numbering removed)
#   learn/<id>.py        T = {lang: {title, intro, sections: [(heading, [paras])], closing}}
#   devotions/<id>.py    T = {lang: {title, note, omitted?, sections: [(heading, [paras])]}}
# Run from src/: python3 tool/l10n_content/build.py
# Every translation must have the same shape as the English source; refs and
# source labels are converted mechanically (CCC numbers, canon law).
import json, pathlib, re, runpy, sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
HERE = pathlib.Path(__file__).resolve().parent
LANGS = ['es', 'fr', 'pt', 'it']

CCC = {'es': 'CEC', 'fr': 'CEC', 'pt': 'CIC', 'it': 'CCC'}
CATECHISM = {
    'es': 'Catecismo de la Iglesia Católica',
    'fr': 'Catéchisme de l’Église catholique',
    'pt': 'Catecismo da Igreja Católica',
    'it': 'Catechismo della Chiesa Cattolica',
}
CANON = {
    'es': ('Código de Derecho Canónico', 'canon', 'cánones'),
    'fr': ('Code de droit canonique', 'canon', 'canons'),
    'pt': ('Código de Direito Canónico', 'cânone', 'cânones'),
    'it': ('Codice di Diritto Canonico', 'canone', 'canoni'),
}


def refs(s, lang):
    if not s:
        return s
    name, one, many = CANON[lang]
    s = s.replace('Code of Canon Law, canons', f'{name}, {many}')
    s = s.replace('Code of Canon Law, canon', f'{name}, {one}')
    s = s.replace('Code of Canon Law', name)
    s = re.sub(r'\bCCC\b', CCC[lang], s)
    s = s.replace(' and ', {'es': ' y ', 'fr': ' et ', 'pt': ' e ', 'it': ' e '}[lang])
    return s


def source_label(s, lang):
    s = s.replace('Catechism of the Catholic Church', CATECHISM[lang])
    name, one, many = CANON[lang]
    s = s.replace('Code of Canon Law', name)
    return s


def fail(msg):
    print('ERROR:', msg)
    sys.exit(1)


def main():
    out = {'needs': {l: {} for l in LANGS}, 'learn': {l: {} for l in LANGS},
           'devotions': {l: {} for l in LANGS}}
    for line in (HERE / 'needs.txt').read_text().splitlines():
        if not line.strip():
            continue
        p = line.split('|')
        if len(p) != 5:
            fail(line)
        for i, l in enumerate(LANGS):
            out['needs'][l][p[0]] = p[i + 1]

    learn = {p['id']: p for p in json.loads((ROOT / 'assets/data/learn_pages.json').read_text())['pages']}
    for f in sorted((HERE / 'learn').glob('*.py')):
        T = runpy.run_path(str(f))['T']
        pid = f.stem
        en = learn.get(pid) or fail(f'unknown page {pid}')
        for l in LANGS:
            t = T.get(l) or fail(f'{pid}: no {l}')
            if len(t['sections']) != len(en['sections']):
                fail(f'{pid} {l}: {len(t["sections"])} sections, English has {len(en["sections"])}')
            for k in ('intro', 'closing'):
                if len(t.get(k, [])) != len(en[k]):
                    fail(f'{pid} {l}: {k} has {len(t.get(k, []))}, English {len(en[k])}')
            secs = []
            for (h, paras), es in zip(t['sections'], en['sections']):
                if len(paras) != len(es['paragraphs']):
                    fail(f'{pid} {l} "{h}": {len(paras)} paragraphs, English {len(es["paragraphs"])}')
                secs.append({'heading': h, 'refs': refs(es.get('refs', ''), l), 'paragraphs': paras})
            out['learn'][l][pid] = {
                'title': t['title'], 'intro': t.get('intro', []), 'closing': t.get('closing', []),
                'sections': secs,
                'sources': [source_label(s[0], l) for s in en.get('sources', [])],
            }

    devs = {d['id']: d for d in json.loads((ROOT / 'assets/data/devotions.json').read_text())['devotions']}
    for f in sorted((HERE / 'devotions').glob('[!_]*.py')):
        T = runpy.run_path(str(f))['T']
        did = f.stem
        en = devs.get(did) or fail(f'unknown devotion {did}')
        for l in LANGS:
            t = T.get(l) or fail(f'{did}: no {l}')
            if len(t['sections']) != len(en['sections']):
                fail(f'{did} {l}: {len(t["sections"])} sections, English {len(en["sections"])}')
            secs = []
            for (h, paras), es in zip(t['sections'], en['sections']):
                if len(paras) != len(es['paragraphs']):
                    fail(f'{did} {l} "{h}": {len(paras)} paragraphs, English {len(es["paragraphs"])}')
                if bool(h) != bool(es['heading']):
                    fail(f'{did} {l}: heading presence differs at "{es["heading"]}"')
                secs.append({'heading': h, 'paragraphs': paras})
            e = {'title': t['title'], 'note': t['note'], 'sections': secs}
            if en.get('omitted'):
                e['omitted'] = t.get('omitted') or fail(f'{did} {l}: omitted missing')
            out['devotions'][l][did] = e

    bad = re.compile(r'machine|automátic|automatique|automátic|automatic', re.I)
    blob = json.dumps(out, ensure_ascii=False)
    if bad.search(blob):
        fail('a translation mentions machine/automatic translation')
    (ROOT / 'assets/data/content_l10n.json').write_text(
        json.dumps(out, ensure_ascii=False, indent=1) + '\n')
    print('needs', len(out['needs']['es']), 'learn', len(out['learn']['es']),
          'devotions', len(out['devotions']['es']))


main()
