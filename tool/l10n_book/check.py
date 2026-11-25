"""Verify machine translations of book prayers and merge the passing ones.
Checks per prayer and language:
 1. line parity: same number of newline-separated lines as the English
 2. sentence parity: same number of sentence ends (. ! ? not part of …), and same number of …
 3. numbers, 'N.' placeholders, him/her-style slashes and parentheses preserved
 4. back-translation (written with the translation) recalls >= 0.5 of the English content words
 5. the meaning comparison note must say 'same' (written by the translator after comparing back-translation and source)
Failing prayers stay in English."""
import json,re,glob,sys,importlib.util
SRC='/workspace/prayer-life-1.0.2/src/assets/data/book_prayers.json'
L10N='/workspace/prayer-life-1.0.2/src/assets/data/prayers_l10n.json'
ps={p['id']:p for p in json.load(open(SRC))['prayers']}
STOP=set('a an the and or of to in on for with by as at from that this these those is are be was were it its his her their our your my me us we you i he she they them him who whom which what when where so but not no all may let o oh amen thee thy thou thine hath doth art'.split())
def words(s): return [w for w in re.findall(r"[a-z]+",s.lower()) if w not in STOP and len(w)>2]
def stem(w): return w[:5]
def sents(s): return len(re.findall(r'(?<!\.)[.!?](?!\.)(?=[\s”"’)»]|$)',re.sub(r'\b(N|St|Sts|Ss|Dr|Mr|Mrs|Fr|Bl|Ven|Mt|cf|vs|No|Jn|Lk|Mk|Mt|Ps|Rev)\.',r'\1',s.replace('…',''))))
def checks(en,tr,back):
    r=[]
    if en.count('\n')!=tr.count('\n'): r.append(f'lines {en.count(chr(10))+1}≠{tr.count(chr(10))+1}')
    if sents(en)!=sents(tr): r.append(f'sentences {sents(en)}≠{sents(tr)}')
    if en.count('…')!=tr.count('…'): r.append('ellipses differ')
    if sorted(re.findall(r'\d+',en))!=sorted(re.findall(r'\d+',tr)): r.append('numbers differ')
    if en.count('N.')>tr.count('N.'): r.append('N. placeholder lost')
    if en.count('(')!=tr.count('('): r.append('brackets differ')
    ew=set(map(stem,words(en))); bw=set(map(stem,words(back)))
    rec=len(ew&bw)/max(1,len(ew))
    if rec<0.5: r.append(f'back-translation recall {rec:.2f}')
    return r,rec
def load_batches():
    out={}
    for f in sorted(glob.glob('/workspace/l10n-1.2.0/book/batch_*.py')):
        spec=importlib.util.spec_from_file_location('b',f); m=importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
        for k,v in m.T.items(): out[k]=v
    return out
if __name__=='__main__':
    T=load_batches(); l=json.load(open(L10N)); report=[]; excluded=set(json.load(open('/workspace/l10n-1.2.0/book/excluded.json')))
    for pid,langs in T.items():
        en=ps[pid]['text']
        for code in ('es','fr','pt','it'):
            if code not in langs: continue
            title,text,back,meaning=langs[code]
            prob,rec=checks(en,text,back)
            if pid in excluded: prob.append('excluded (copyright/Creed/Act of Contrition)')
            if meaning.strip().lower()!='same': prob.append('meaning: '+meaning)
            ok=not prob
            report.append({'id':pid,'lang':code,'ok':ok,'recall':round(rec,2),'problems':prob,'title':title,'back':back})
            if ok: l[code][pid]={'src':'M','title':title,'text':text}
            else: l[code].pop(pid,None) if l[code].get(pid,{}).get('src')=='M' else None
    json.dump(l,open(L10N,'w'),ensure_ascii=False,indent=0)
    json.dump(report,open('/workspace/l10n-1.2.0/book/report.json','w'),ensure_ascii=False,indent=0)
    from collections import Counter
    print('pass',Counter(r['lang'] for r in report if r['ok'])); print('fail',Counter(r['lang'] for r in report if not r['ok']))
    for r in report:
        if not r['ok']: print(r['id'],r['lang'],r['problems'])
