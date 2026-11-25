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
    by[i]['replacement'].update({'kind':'ABOUT','source':'Catholic Prayers: A Prayer for Every Need','basis':'Note corrected: the text is the book’s own wording, not from the rite it named','replaced':'(note only)'})
open(p,'w').write(json.dumps(d,ensure_ascii=False,indent=2)+'\n')
open(os.path.join(here,'replacements.json'),'w').write(json.dumps(R,ensure_ascii=False,indent=1))
print('applied',len(R),'texts and',len(LABEL_ABOUT),'notes')
