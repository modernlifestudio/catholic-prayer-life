"""Add/refresh the 'Replacements made' section in both copies of liturgical-copyright-audit.md."""
import os
here=os.path.dirname(os.path.abspath(__file__)); root=os.path.abspath(os.path.join(here,'..','..'))
ns={}; exec(open(os.path.join(here,'replacements_a.py')).read(),ns); exec(open(os.path.join(here,'replacements_b.py')).read(),ns); exec(open(os.path.join(here,'replacements_c.py')).read(),ns); R=ns['R']
H='## Replacements made (Tom’s decision, 25 Nov 2026 11:00 GMT)'
rows=[H,'',
'On release/1.2 (not built or released) the app now shows the texts below instead of the printed wording. Full texts, page numbers and new notes: /workspace/aso/book-replacement-texts.md (copy in docs/). Each replaced prayer shows its source under the title and the line “Not as printed in the book”, and Settings › Acknowledgements gives the credit lines. The Creed and the Acts of Contrition stay in English only (not machine-translated); the other replaced prayers are machine-translated like the rest. The app’s own library (lib/data/prayer_library.dart) also had ICEL or other copyrighted wording in the Nicene Creed, Compline, the Confiteor, Psalm 4 (NRSV) and the Divine Mercy Chaplet; these were replaced the same way. Its Psalm 23 (King James Version), Magnificat, Benedictus, Nunc Dimittis and Te Deum (Book of Common Prayer 1662 wording; Crown rights in the UK) now use the Douay-Rheims Bible or our own translation from the Latin, its Canticle of the Sun is our own translation from the Umbrian, and its Suscipe (Fr Puhl’s 1951 wording, still in copyright) is our own translation from the Spanish.','',
'| id | printed text (what was replaced) | replacement | basis |','|---|---|---|---|']
for i in sorted(R):
    r=R[i]; k={'OURS':'our translation','PD':'public domain','LABEL':'label/extraction fix'}[r['kind']]
    rows.append(f"| {i} | {r['replaced']} | {k} | {r['basis']} |")
rows+=['','Still undecided (not in Tom’s categories): cpl-0123, cpl-0335, cpl-0393, cpl-0515, cpl-0580, cpl-0585. Notes corrected: cpl-0316, cpl-0559 (the prayers are the book’s own wording).','']
sec='\n'.join(rows)
for f in ['/workspace/aso/liturgical-copyright-audit.md',os.path.join(root,'docs/liturgical-copyright-audit.md')]:
    s=open(f).read()
    s=s.replace('Nothing has been removed or changed; this is a report only.','The first version was a report only; Tom decided on 25 Nov 2026 at 11:00 GMT to replace the copyrighted texts, and the section “Replacements made” at the end records what replaced what.')
    if H in s: s=s[:s.index(H)].rstrip()+'\n\n'+sec
    else: s=s.rstrip()+'\n\n'+sec
    open(f,'w').write(s)
print('audit updated',len(R))
