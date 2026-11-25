import json,sys
b=json.load(open('/workspace/prayer-life-1.0.2/src/assets/data/book_prayers.json'))['prayers']
l=json.load(open('/workspace/prayer-life-1.0.2/src/assets/data/prayers_l10n.json'))
dnt=json.load(open('/workspace/aso/copyright-audit/do_not_translate.json'))
ex=set(json.load(open('excluded.json')))|set(dnt if isinstance(dnt,list) else dnt.keys())
lo,hi=sys.argv[1],sys.argv[2]
for p in b:
    if lo<=p['id']<=hi and p['id'] not in ex and p['id'] not in l['es']:
        print(f"### {p['id']} | {p['title']} | lines={p['text'].count(chr(10))+1}")
        print(p['text']); print()
