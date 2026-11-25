"""Build assets/data/scripture.json: Scripture of the day and Scripture by chapter (need).
Douay-Rheims, Challoner revision (1899 American edition, eBible.org engDRA, public domain) only.
Psalm numbers follow the Douay (Vulgate) numbering. No lectionary text is shipped: the app links
out for the day's Mass readings."""
import json,os,sys,re
sys.path.insert(0,'/workspace/l10n-1.2.0/bible'); from dra import dra
NAMES={'GEN':'Genesis','EXO':'Exodus','DEU':'Deuteronomy','JOS':'Josue','1SA':'1 Kings','PSA':'Psalm','PRO':'Proverbs','ECC':'Ecclesiastes','SNG':'Canticle of Canticles','WIS':'Wisdom','SIR':'Ecclesiasticus','ISA':'Isaias','JER':'Jeremias','LAM':'Lamentations','EZK':'Ezechiel','HOS':'Osee','MIC':'Micheas','ZEP':'Sophonias','HAB':'Habacuc','MAT':'Matthew','MRK':'Mark','LUK':'Luke','JHN':'John','JOH':'John','ACT':'Acts','ROM':'Romans','1CO':'1 Corinthians','2CO':'2 Corinthians','GAL':'Galatians','EPH':'Ephesians','PHP':'Philippians','PHI':'Philippians','COL':'Colossians','1TH':'1 Thessalonians','2TH':'2 Thessalonians','1TI':'1 Timothy','2TI':'2 Timothy','HEB':'Hebrews','JAS':'James','JAM':'James','1PE':'1 Peter','1JN':'1 John','1JO':'1 John','REV':'Apocalypse','TOB':'Tobias','2MA':'2 Machabees','JDT':'Judith','NAM':'Nahum','JOL':'Joel','JOB':'Job','RUT':'Ruth','NUM':'Numbers','LEV':'Leviticus','MAL':'Malachias','ZEC':'Zacharias','BAR':'Baruch','DAN':'Daniel'}
DAILY=['PSA 22:1-4','JOH 14:27','MAT 11:28-30','ISA 40:31','ROM 8:28','PHI 4:6-7','PSA 26:1','LAM 3:22-23','MAT 6:33-34','JOH 15:9-12','1CO 13:4-7','PSA 45:11','ISA 43:1-2','2CO 12:9','PSA 102:1-4','MAT 5:3-9','LUK 1:46-49','PSA 120:1-3','JOH 6:35','ROM 12:12','1PE 5:7','PSA 33:9','MIC 6:8','HEB 13:5-6','PSA 4:9','JOS 1:9','PSA 90:1-2','JOH 11:25-26','MAT 7:7-8','ISA 41:10','GAL 5:22-23','COL 3:12-15','PSA 50:12-14','LUK 15:20','1JO 4:16','PSA 15:11','JER 29:11','MAT 18:20','PHI 4:13','PSA 26:14','EPH 3:17-19','1TH 5:16-18','PSA 41:2-3','JOH 10:11','REV 21:4','PSA 62:2','MAT 28:20','ROM 15:13','PSA 118:105','ISA 9:6','LUK 2:10-11','PSA 144:18','SIR 2:6','JAM 1:5','PSA 83:5','JOH 8:12','ZEP 3:17','PSA 36:5','HEB 12:1-2','PSA 116:1-2']
BY={
 'Essential prayers':['MAT 6:9-13','LUK 1:28','LUK 11:9-10'],
 'Strength, Courage and Endurance':['JOS 1:9','ISA 40:31','2CO 12:9'],
 'Mental and Emotional Wellbeing':['PHI 4:6-7','MAT 11:28-30','1PE 5:7'],
 'Healing':['JER 17:14','JAM 5:14-15','PSA 102:2-3'],
 'Guidance and Wisdom':['PRO 3:5-6','JAM 1:5','PSA 118:105'],
 'Forgiveness and Mercy':['PSA 50:3-4','1JO 1:9','LUK 15:20'],
 'Protection':['PSA 90:1-2','PSA 120:7-8','ISA 43:1-2'],
 'Gratitude and Thanksgiving':['1TH 5:18','PSA 99:4-5','COL 3:17'],
 'Hope and Joy':['ROM 15:13','LAM 3:22-24','PHI 4:4'],
 'Family and Relationships':['COL 3:12-14','JOS 24:15','EPH 6:1-4'],
 'Work and Finances':['MAT 6:31-33','PHI 4:19','COL 3:23-24'],
 'Faith and Spiritual Growth':['HEB 11:1','JOH 6:35','ROM 10:17'],
 'The Christian Life':['MIC 6:8','ROM 12:9-12','GAL 5:22-23'],
 'Times of Loss':['JOH 11:25-26','REV 21:4','2MA 12:46'],
 'Society and the World':['MAT 5:9','MAT 25:35-36','1TI 2:1-2'],
 'Seasonal and Liturgical':['ISA 9:6','LUK 2:10-11','1CO 15:20'],
 'Remember':['JOH 11:25-26','2MA 12:46','1TH 4:12-13','WIS 3:1-3','REV 21:4'],
 'Family':['COL 3:12-14','PSA 127:1-3','LUK 2:51-52'],
}
def ref(r):
    b,cv=r.split(' '); return f"{NAMES[b]} {cv.replace('-','–')}"
from dra import V
KEEP={'God','Lord','I','Jesus','Christ','Thou','He','His','Him','Thy','Holy','Spirit','Ghost','Father','Son','O'}
TITLE=re.compile(r'^(A psalm[^.]*\.|The psalm[^.]*\.|For David himself\.|The praise of a canticle[^.]*\.|Unto the end[^.]*\.|A canticle[^.]*\.|Alleluia\.)\s*')
HEB=re.compile(r'\b(Aleph|Beth|Gimel|Daleth|He|Vau|Zain|Heth|Teth|Jod|Caph|Lamed|Mem|Nun|Samech|Ain|Phe|Sade|Coph|Res|Sin|Tau)\.\s',re.I)
def item(r):
    b,cv=r.split(' ');c,vs=cv.split(':');a,_,z=vs.partition('-');z=z or a
    parts=[]
    for v in range(int(a),int(z)+1):
        t=re.sub(r'\s+',' ',V[f'{b} {c}:{v}']).strip()
        if b=='PSA' and v==int(a): t=TITLE.sub('',t)
        t=HEB.sub('',t) if b in ('PSA','LAM') and HEB.match(t) else t
        if parts and not re.search(r'[.?!]$',parts[-1]):
            w=t.split(' ',1)[0].strip(',;:')
            if w not in KEEP: t=t[0].lower()+t[1:]
        parts.append(t)
    t=' '.join(parts)
    t=re.sub(r'\b([A-Z]{2,}(?: [A-Z]{2,})+)\b',lambda m:m.group(1).lower(),t)
    return {'ref':ref(r),'text':t}
out={'source':'Douay-Rheims Bible, Challoner revision (1899 American edition), public domain; Psalms in Douay numbering','daily':[item(r) for r in DAILY],'byChapter':{k:[item(r) for r in v] for k,v in BY.items()}}
here=os.path.dirname(os.path.abspath(__file__))
json.dump(out,open(os.path.join(here,'..','..','assets','data','scripture.json'),'w'),ensure_ascii=False,indent=1)
print(len(out['daily']),len(out['byChapter']))
