"""Builds assets/data/devotions.json from public-domain prayer books on Wikisource.
Texts are kept as printed (archaic English included). Only mechanical cleaning is done:
line-wrap joins, drop-cap casing, footnote markers and a few OCR fixes, all logged in FIXES."""
import json,re,os
D=os.path.join(os.path.dirname(__file__),'sources')
FIXES=[]
OCR={r'let everything he said':'let everything be said', r'\bIsreal\b':'Israel', r'^O Most sweet':'O most sweet', r'\bJeans\b':'Jesus', r'\baud\b':'and', r'\bFill Marias\b':'Fili Mariae'}
def load(fn):
    t=re.sub(r'[ \t]+',' ',open(os.path.join(D,fn)).read().replace('\u200b','').replace('\xa0',' '))
    src=t.split('\n',1)[0].replace('SOURCE: ','')
    return src,t
def clean_para(p):
    p=re.sub(r'\[\d+\]','',p)
    lines=[re.sub(r'\s+',' ',l).strip() for l in p.split('\n')]
    lines=[l for l in lines if l and not l.startswith('Page:')]
    if not lines: return ''
    out=[]
    for l in lines:
        verse = all(len(x)<48 and re.match(r'^[A-Z“"‘(]',x) for x in lines)
        vr = any(re.match(r'^(V\.|R\.)',x) for x in lines)
        keep = (verse and not vr) or re.match(r'^(V\.|R\.|℣|℟)',l)
        if out and not keep: out[-1]+=' '+l
        else: out.append(l)
    s='\n'.join(out)
    s=re.sub(r' ([.,;:!?])',r'\1',s); s=re.sub(r'“ ','“',s)
    # drop caps: "MY adorable" -> "My adorable", "O GOD, who" -> "O God, who", "O MOST sweet" -> "O most sweet"
    if not re.match(r'^[A-Z\s\.\-—,;:!\'’()\[\]0-9]+$',s):
        m=re.match(r'^(O )?([A-Z]{2,})(?=[\s,;:!.])',s)
        if m and m.group(2) not in ('II','III','IV','VI','VII','VIII','IX','XI','XII','IHS'):
            w=m.group(2)
            nxt=s[m.end():m.end()+2].strip()
            w2=w.capitalize() if (not m.group(1) or w in ('GOD','LORD','JESUS','MARY','FATHER','HOLY')) else w.lower()
            s=(m.group(1) or '')+w2+s[m.end():]
    for a,b in OCR.items():
        if re.search(a,s): FIXES.append(f'{a} -> {b}'); s=re.sub(a,b,s)
    return s
def is_heading(p):
    if p.startswith('V. The Word'): return False
    if p=='V. The Circumcision.' or re.match(r'^[IVX]+\. The [A-Z][\w ]+\.?$',p): return True
    if re.match(r'^Prayer for the \w+ day\.?$',p): return True
    return bool(re.match(r'^[A-Z0-9][A-Z0-9\s\.\-—,;:!\'’()]+$',p)) and len(p)<160 and not re.match(r'^(V\.|R\.)',p)
def sentence_case(h):
    h=h.strip().rstrip('.,').strip()
    if re.match(r'^[IVX]+\. ',h) and not h.isupper(): return h
    words=h.lower().split(' ')
    keep={'jesus','mary','christ','god','his','him','he','cross','mother','holy','ghost','spirit','immaculate','conception','st.','xavier','francis','simon','cyrene','veronica','jerusalem','lord','nicodemus','joseph','infant','incarnation','nativity','visitation','circumcision','kings','purification','presentation','egypt','nazareth','temple','first','second','third','fourth','fifth','sixth','seventh','eighth','ninth'}
    out=[w.capitalize() if (i==0 or w in keep) else w for i,w in enumerate(words)]
    return ' '.join(out)
def paras(t,start,end=None):
    i=t.index(start); j=t.index(end,i) if end else len(t)
    body=t[i:j]
    ps=[clean_para(p) for p in re.split(r'\n\s*\n',body)]
    return [p for p in ps if p and not p.startswith('↑')]
def sections(ps,first_heading=None):
    secs=[]; cur={'heading':first_heading or '','paragraphs':[]}
    for p in ps:
        if is_heading(p):
            if cur['paragraphs'] or cur['heading']:
                if cur['paragraphs']: secs.append(cur); cur={'heading':sentence_case(p),'paragraphs':[]}
                else: cur['heading']=(cur['heading']+' · ' if cur['heading'] else '')+sentence_case(p)
            else: cur['heading']=sentence_case(p)
        else: cur['paragraphs'].append(p)
    if cur['paragraphs']: secs.append(cur)
    return secs
OUT=[]
def add(id,kind,title,fn,start,end,book,year,note,excerpt=False,heading=None,omitted=None):
    src,t=load(fn)
    ps=paras(t,start,end)
    if kind=='litany':
        merged=[]
        for p in ps:
            if merged and merged[-1].endswith(',') and len(p)<45 and re.match(r'^[A-Z]',p) and p[-1] in '!.' and not p.startswith(('V.','R.')):
                merged[-1]+='\n'+p[0].lower()+p[1:]
            else: merged.append(p)
        ps=merged
        ps=[re.sub(r', (Spare us|Graciously hear us|Have mercy on us|Hear us)',lambda m:',\n'+m.group(1)[0].lower()+m.group(1)[1:],p) for p in ps]
    secs=sections(ps,heading)
    OUT.append({'id':id,'kind':kind,'title':title,'source':{'book':book,'year':year,'url':src},'note':note,'excerpt':excerpt,'omitted':omitted,'sections':secs})
M='A Manual of Prayers for the Use of the Catholic Laity (Third Plenary Council of Baltimore)'
P="The Catholic's Pocket Prayer-Book (Abp Michael A. Corrigan)"
C='The Catholic Prayer Book and Manual of Meditations (Cardinal Patrick F. Moran)'
add('pd-litany-loreto','litany','Litany of the Blessed Virgin Mary (Litany of Loreto)','A_Manual_of_Prayers_for_the_Use_of_the_Catholic_Laity_The_Litany_of_the_Blessed_Virgin.txt','V. Lord, have mercy on us.',None,M,1889,
 'Text as printed in 1889. Since then the Popes have added further invocations, which many people now include: Queen of Peace (1917), Queen assumed into heaven (1950), Mother of the Church, Queen of families (1995), and Mother of mercy, Mother of hope and Solace of migrants (2020).')
add('pd-litany-sacred-heart','litany','Litany of the Sacred Heart of Jesus','The_Catholic_s_pocket_prayer_book_Litany_of_the_Sacred_Heart_of_Jesus.txt','Lord, have mercy on us.',None,P,1899,'Approved for the whole Church in 1899. Where a line has no response, answer “have mercy on us”.')
add('pd-litany-holy-name','litany','Litany of the Holy Name of Jesus',"The_Catholic_s_pocket_prayer_book_The_Litany_of_the_Holy_Name_of_Jesus.txt",'Lord, have mercy on us.','↑',P,1899,'Where a line has no response, repeat the last response (“have mercy on us” or “deliver us, O Jesus”).')
add('pd-litany-saints','litany','Litany of the Saints','The_Catholic_s_pocket_prayer_book_Litany_of_the_Saints.txt','Lord, have mercy on us.','Our Father, etc.',P,1899,'Where a line has no response, repeat the last response. This is the traditional (pre-1970) form.',excerpt=True,omitted='The psalm, versicles and closing prayers that follow in the source are left out.')
add('pd-stations','stations','The Way of the Cross (St Alphonsus Liguori)','A_Manual_of_Prayers_for_the_Use_of_the_Catholic_Laity_The_Stations_of_the_Cross.txt','My Lord Jesus Christ, Thou hast made this journey','After this, return to the High Altar',M,1889,'Composed by St Alphonsus Liguori (1787). The source\'s introduction and notes on indulgences are left out.',heading='Opening prayer',omitted='The introduction on the history and indulgences of the devotion.')
add('pd-novena-immaculate','novena','Novena for the Immaculate Conception','The_Catholic_Prayer_Book_and_Manual_of_Meditations_Novena_in_Preparation_for_the_Feast_of_.txt','EVERY',None,C,1883,'Traditionally begun on 29 November, ending on the eve of the feast (8 December). The prayer for the Pope names Leo XIII, who was Pope when this book was printed; pray it for the Pope of today.')
add('pd-novena-holy-ghost','novena','Novena to the Holy Spirit','The_Catholic_Prayer_Book_and_Manual_of_Meditations_Novena_of_the_Holy_Ghost.txt','FIRST DAY',None,C,1883,'Traditionally prayed in the nine days between the Ascension and Pentecost.')
add('pd-novena-christmas','novena','Christmas novena: the Mysteries of the Sacred Infancy','The_Catholic_Prayer_Book_and_Manual_of_Meditations_Novena_for_Christmas.txt','Prayers to be used during',None,C,1883,'For the nine days before Christmas and the Christmas octave, or at any time.')
add('pd-novena-francis-xavier','novena','Novena of Grace (St Francis Xavier)','The_Catholic_Prayer_Book_and_Manual_of_Meditations_Novena_of_St_Francis_Xavier.txt','LET US PRAY.',None,C,1883,'Traditionally prayed 4–12 March, before St Francis Xavier\'s feast of the canonisation, or 25 November–3 December before his feast day.')
out=os.path.join(os.path.dirname(__file__),'..','..','assets','data','devotions.json')
json.dump({'version':1,'devotions':OUT},open(out,'w'),ensure_ascii=False,indent=1)
for d in OUT: print(d['id'],len(d['sections']),sum(len(s['paragraphs']) for s in d['sections']),[s['heading'][:30] for s in d['sections']][:16])
print('FIXES',sorted(set(FIXES)))
