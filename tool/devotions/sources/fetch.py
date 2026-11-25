import json,sys,urllib.parse,urllib.request,re,html
def get(title):
    u="https://en.wikisource.org/w/api.php?action=parse&prop=text&formatversion=2&format=json&page="+urllib.parse.quote(title)
    d=json.load(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'PrayerLife-source-check/1.0'})))
    t=d['parse']['text']
    t=re.sub(r'<(script|style)[^>]*>.*?</\1>','',t,flags=re.S)
    t=re.sub(r'<br\s*/?>','\n',t); t=re.sub(r'</(p|div|li|tr|h\d)>','\n',t)
    t=html.unescape(re.sub(r'<[^>]+>','',t))
    t=re.sub(r'\n\s*\n+','\n\n',t)
    return t.strip()
for title in sys.argv[1:]:
    fn=re.sub(r'[^A-Za-z0-9]+','_',title)[:90]+'.txt'
    txt=get(title); open(fn,'w').write('SOURCE: https://en.wikisource.org/wiki/'+urllib.parse.quote(title.replace(' ','_'))+'\n\n'+txt)
    print(fn,len(txt.split()))
