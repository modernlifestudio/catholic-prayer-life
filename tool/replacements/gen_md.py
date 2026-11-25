"""Write /workspace/aso/book-replacement-texts.md (and a copy in docs/) from replacements_a/b.py and book_prayers.json."""
import json,os
here=os.path.dirname(os.path.abspath(__file__)); root=os.path.abspath(os.path.join(here,'..','..'))
ns={}
exec(open(os.path.join(here,'replacements_a.py')).read(),ns); exec(open(os.path.join(here,'replacements_b.py')).read(),ns); exec(open(os.path.join(here,'replacements_c.py')).read(),ns)
R=ns['R']
by={x['id']:x for x in json.load(open(os.path.join(root,'assets/data/book_prayers.json')))['prayers']}
KIND={'OURS':'Fresh translation from the original (ours, may be used in the book)','PD':'Traditional public-domain wording','LABEL':'Extraction/label fix only (wording unchanged)'}
groups=[('ICEL texts (Roman Missal, Liturgy of the Hours, Rite of Penance, Pastoral Care of the Sick, Order of Christian Funerals, Book of Blessings)',lambda r:'ICEL' in r['replaced'] or 'Book of Blessings' in r['replaced']),
 ('Other publishers and modern authors (Marian Fathers, ICS, Vatican/LEV, Catholic Charities USA, bishops’ conference, Thomas Merton, Prisons Week, Sisters of Life, Missionaries of Charity, EWTN, Fr Puhl’s Spiritual Exercises)',lambda r:any(k in r['replaced'] for k in ('Marians','ICS','Vatican','Libreria','Catholic Charities','bishops','Merton','Prisons Week','Sisters of Life','Missionaries of Charity','EWTN','Puhl'))),
 ('Modern copyrighted Bible translations',lambda r:any(k in r['replaced'] for k in ('RSV','NRSV','ESV','NKJV','New American','Modern translation','NABRE','NAB','KJV','psalter'))),
 ('Texts whose owner could not be traced, and the Book of Common Prayer General Thanksgiving (treated as copyrighted; replaced 25 Nov)',lambda r:'untraced' in r['replaced'] or 'Common Prayer' in r['replaced']),
 ('Extraction and label fixes (no copyright issue)',lambda r:r['kind']=='LABEL')]
seen=set(); out=[]
out.append('# Catholic Prayer Life: replacement texts for the book and app\n')
out.append('Written Wed 25 Nov 2026, Europe/London (GMT), on branch release/1.2. Tom’s decision (11:00 GMT): replace the ICEL texts, the other publishers’ texts, the Book of Blessings and funeral-rite texts and modern copyrighted Bible translations with a faithful fresh translation from the official original or a traditional public-domain version.\n')
out.append('**How to use this file:** each entry gives the prayer id, the printed page in the current book (PDF page in brackets), the printed title, what the printed text was, and the replacement text to print. The app (release/1.2, not yet built or released) already uses these texts. Source of truth: `tool/replacements/replacements_a.py` and `replacements_b.py`.\n')
out.append('**Caveats (please read):**\n- Fresh translations were made by us from the Latin (or Polish, Spanish, Umbrian) original as I know it; I did not check each Latin text against a printed edition today. A Latin-literate reviewer should compare them with the Missale Romanum (2002/1962), Liturgia Horarum and Rituale Romanum before the book goes to print.\n- Short liturgical formulas translate almost the same way whoever translates them; resemblance to the ICEL wording in a few phrases is unavoidable and is not copying.\n- Where the printed prayer was written in English by a publisher and has no Latin original (several Book of Blessings prayers, Catholic Charities, Pope Francis, Pope Leo XIV, the bishops’ conference prayer, the Faustina Diary 950 prayer, Thomas Merton, the Sisters of Life’s Litany of Trust, St Teresa of Calcutta, Mother Angelica, and modern prayers wrongly or untraceably attributed to older saints), I could not translate an original, so the replacement is a different traditional prayer or Scripture passage for the same need. Each note says so, and the titles were changed where the old title no longer fits.\n- Douay-Rheims quotations in the Scripture section were checked word for word against the 1899 American edition (eBible.org engDRA, public domain); entries found in the second pass (part C) were taken directly from that text, and gaps inside a verse are marked with “…”.\n- Other traditional public-domain wording (the pre-1970 Creed, the traditional Act of Contrition, old missal prayers) is quoted from memory of the standard texts and should be proofread against a printed copy.\n- Not legal advice.\n')
out.append('**Not replaced:** none. The six items that earlier awaited a decision (cpl-0123, 0335, 0393, 0515, 0580, 0585) and every text whose owner could not be traced are now replaced, treated as copyrighted.\n')
for name,f in groups:
    ids=[i for i,r in R.items() if i not in seen and f(r)]
    if not ids: continue
    out.append(f'\n## {name} ({len(ids)})\n')
    for i in sorted(ids):
        seen.add(i); r=R[i]; x=by[i]; rep=x.get('replacement',{})
        pg=x.get('printed_page_start'); pdf=x.get('pdf_page_start')
        out.append(f"### {i} · printed p. {pg} (PDF p. {pdf}) · {x['chapter']} › {x['section']}\n")
        out.append(f"- **Printed title:** {rep.get('printed_title',x['title'])}")
        if x['title']!=rep.get('printed_title'): out.append(f"- **New title:** {x['title']}")
        out.append(f"- **Printed text was:** {r['replaced']}")
        out.append(f"- **Replacement:** {KIND[r['kind']]}. {r['basis']}.")
        out.append(f"- **Credit line in the app:** {r['source']}")
        out.append('\n```text\n'+r['text']+'\n```')
        if r['about']: out.append('\n**New note (“About this prayer”):** '+r['about'])
        out.append('')
left=[i for i in R if i not in seen]
assert not left,left
out.append('\n## Notes corrected without changing the prayer\n\n- cpl-0316 (Prayer in Time of Natural Disaster): the note said it draws on the Roman Ritual; it is the book’s own prayer. New note: “'+by['cpl-0316']['about']+'”\n- cpl-0559 (Prayer for Catechumens and Candidates): the note implied it is from the Rite of Christian Initiation; it is the book’s own prayer. New note: “'+by['cpl-0559']['about']+'”\n')
out.append('\n## App-only changes (not in the book)\n\nThe app’s own small library (lib/data/prayer_library.dart) also used copyrighted wording, now replaced: Psalm 23 (King James Version) and the Magnificat, Benedictus and Nunc Dimittis (Book of Common Prayer 1662 wording; Crown rights in the UK) now follow the Douay-Rheims Bible, the Te Deum is our own translation from the Latin, the Suscipe (Fr Puhl’s 1951 wording) our own translation from the Spanish and the Canticle of the Sun our own translation from the Umbrian; the Nicene Creed (traditional public-domain text, as cpl-0015), Compline (our translation of “In manus tuas” and “Salva nos”), the Confiteor (our translation of the Latin of the Order of Mass, replacing ICEL 2010), Psalm 4 (Douay-Rheims, replacing NRSV) and the Divine Mercy Chaplet (our translation from St Faustina’s Polish, replacing the Marian Fathers’ wording).\n')
out.append('\n## Credit lines for the book’s copyright page\n\n- English translation of the Benedictus, Magnificat and Nunc dimittis © 1988 English Language Liturgical Consultation (ELLC), used freely with acknowledgement (englishtexts.org).\n- Scripture quotations marked Douay-Rheims are from the Douay-Rheims Bible, Challoner revision, which is in the public domain.\n- Translations from the Latin, Polish, Spanish and Umbrian originals marked as ours © Modern Life Press.\n- Splendor Paternae Gloriae tr. Robert Bridges (1899); Veni Sancte Spiritus tr. Edward Caswall (1849); “All creatures of our God and King”, William H. Draper (1919): public domain.\n- The second pass (part C) switched every Scripture quotation I could identify in RSV, ESV, NABRE, a modern psalter or the King James Version to the Douay-Rheims. Short Gospel phrases used as ordinary prayer language (for example “Not my will but Yours be done”) and the ELLC canticles were left as they are.\n')
s='\n'.join(out)
open('/workspace/aso/book-replacement-texts.md','w').write(s)
os.makedirs(os.path.join(root,'docs'),exist_ok=True); open(os.path.join(root,'docs/book-replacement-texts.md'),'w').write(s)
print('wrote',len(R),'entries')
