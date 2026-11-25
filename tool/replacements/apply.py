"""Apply Tom's 25 Nov 2026 replacement decision to assets/data/book_prayers.json.
Single source: replacements_a.py + replacements_b.py + replacements_c.py. Also writes /workspace/aso/book-replacement-texts.md
and the audit section. Re-running is safe (the original text is kept in 'replacement.printed_sha256')."""
import json,hashlib,os,sys
here=os.path.dirname(os.path.abspath(__file__)); root=os.path.abspath(os.path.join(here,'..','..'))
ns={}
exec(open(os.path.join(here,'replacements_a.py')).read(),ns)
exec(open(os.path.join(here,'replacements_b.py')).read(),ns); exec(open(os.path.join(here,'replacements_c.py')).read(),ns)
R=ns['R']
LABEL_ABOUT={
 'cpl-0316':'Written for this book in the spirit of the Church’s prayers in time of calamity. It acknowledges God’s sovereignty over creation while pleading for protection and trust, echoing the confidence of Psalm 46 that God remains our refuge even when the mountains shake and the waters rage.',
 'cpl-0500':'The first sentence is from the opening of St Augustine’s Confessions (Book I, 1): “You have made us for Yourself, and our heart is restless until it rests in You.” The petition that follows is not Augustine’s own words but a prayer in the same spirit. The great Doctor of the Church expresses the fundamental truth that the human heart is made for God and can find lasting peace only in loving Him.',
 'cpl-0559':'Written for this book, rooted in 1 Timothy 2:4 and the Church’s ancient prayers for catechumens. It asks God to guide those preparing for Baptism or full communion (through the Order of Christian Initiation of Adults) toward the fullness of Catholic faith and the sacraments.',
}
p=os.path.join(root,'assets/data/book_prayers.json')
d=json.load(open(p)); by={x['id']:x for x in d['prayers']}
for i,r in R.items():
    x=by[i]
    rep=x.get('replacement') or {'printed_title':x['title'],'printed_sha256':x['text_sha256']}
    x['text']=r['text']
    x['text_sha256']=hashlib.sha256(r['text'].encode()).hexdigest()
    if r['title']: x['title']=r['title']
    if r['about']: x['about']=r['about']
    x['excerpt_in_book']= '…' in r['text']
    rep.update({'kind':r['kind'],'source':r['source'],'basis':r['basis'],'replaced':r['replaced']})
    x['replacement']=rep
for i,a in LABEL_ABOUT.items():
    by[i]['about']=a
    by[i].setdefault('replacement',{'printed_title':by[i]['title'],'printed_sha256':by[i]['text_sha256']})
    by[i]['replacement'].update({'kind':'ABOUT','source':'Catholic Prayers: A Prayer for Every Need','basis':('Note corrected: only the first sentence is St Augustine’s (Confessions I, 1); the petition after it is not his' if i=='cpl-0500' else 'Note corrected: the text is the book’s own wording, not from the rite it named'),'replaced':'(note only)'})
NEWMAN_FIX={'cpl-0117':('title',),'cpl-0117 ':('about',),'cpl-0194':('about',),'cpl-0386':('about',)}
for i,fs in NEWMAN_FIX.items():
    for f in fs:
        x=by[i.strip()]; x[f]=x[f].replace('Bl. John Henry Newman','St. John Henry Newman').replace('Blessed John Henry Newman','St. John Henry Newman').replace('By Bl. John','By St. John')
open(p,'w').write(json.dumps(d,ensure_ascii=False,indent=2)+'\n')
open(os.path.join(here,'replacements.json'),'w').write(json.dumps(R,ensure_ascii=False,indent=1))
print('applied',len(R),'texts and',len(LABEL_ABOUT),'notes')
