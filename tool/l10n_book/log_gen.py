"""Regenerates the per-prayer tables of the '1.2.0 machine translation of book prayers'
section of /workspace/aso/localisation-review-log.md from report.json (no duplicates)."""
import json
LOG='/workspace/aso/localisation-review-log.md'
R=json.load(open('/workspace/l10n-1.2.0/book/report.json'))
ps={p['id']:p for p in json.load(open('/workspace/prayer-life-1.0.2/src/assets/data/book_prayers.json'))['prayers']}
LN={'es':'Spanish (es)','fr':'French (fr)','pt':'Portuguese (pt)','it':'Italian (it)'}
order={'es':0,'fr':1,'pt':2,'it':3}
R.sort(key=lambda r:(order[r['lang']],r['id']))
ok=[r for r in R if r['ok']]; bad=[r for r in R if not r['ok']]
o=[f"Passed: {len(ok)} (prayer × language). Failed and kept in English: {len(bad)}.","",
"| Language | Prayer | Title shown | Source | Machine | Reviewed |","|---|---|---|---|---|---|"]
for r in ok:
    o.append(f"| {LN[r['lang']]} | {r['id']} {ps[r['id']]['title']} | {r['title']} | machine translation of the book's English (back-translation recall {r['recall']}) | machine | no |")
o+=["","Failures (kept in English):","","| Language | Prayer | Reason |","|---|---|---|"]
for r in bad:
    o.append(f"| {LN[r['lang']]} | {r['id']} {ps[r['id']]['title']} | {'; '.join(r['problems'])} |")
o.append("")
s=open(LOG).read().split('\n')
a=next(i for i,l in enumerate(s) if l.startswith('Passed: '))
b=next(i for i,l in enumerate(s) if l.startswith('## 1.2.0 public-domain devotions'))
s=s[:a]+o+s[b:]
open(LOG,'w').write('\n'.join(s))
print(len(ok),len(bad))
