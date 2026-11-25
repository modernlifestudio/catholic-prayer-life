"""Add a prayer found during translation to every do-not-translate list and the audit addendum.
usage: python3 exclude.py cpl-XXXX "title" "finding" "evidence" "action" """
import json,sys
pid,title,finding,evidence,action=sys.argv[1:6]
for f in ['/workspace/l10n-1.2.0/book/excluded.json','/workspace/aso/copyright-audit/do_not_translate.json','/workspace/prayer-life-1.0.2/src/test/fixtures/do_not_translate.json','/workspace/prayer-life-1.0.2/src/tool/l10n_book/excluded.json']:
    try: d=json.load(open(f))
    except FileNotFoundError: continue
    if pid not in d: d.append(pid); d.sort(); json.dump(d,open(f,'w'),indent=0 if 'fixtures' not in f else 1)
row=f"| {pid} | {title} | {finding} | {evidence} | {action} |"
for f in ['/workspace/aso/liturgical-copyright-audit.md','/workspace/prayer-life-1.0.2/src/docs/liturgical-copyright-audit.md']:
    s=open(f).read()
    if pid+' |' in s.split('## Addendum')[-1]: continue
    lines=s.split('\n')
    a=next(i for i,l in enumerate(lines) if l.startswith('## Addendum'))
    last=max(i for i,l in enumerate(lines) if i>a and l.startswith('| cpl-'))
    lines.insert(last+1,row)
    open(f,'w').write('\n'.join(lines))
print('excluded',pid)
