"""1.2.5 data fix: the bundled romcal output put the memorial of the Immaculate
Heart of Mary on Saturday 29 June 2030 in the General Roman Calendar and
dropped the Solemnity of Sts Peter and Paul. A solemnity outranks an
obligatory memorial (General Norms, no. 59-60), so 29 June 2030 is Sts Peter
and Paul and the memorial is not kept that year. National calendars that
inherit the general day get the fix too; England keeps its own Sunday
transfer (30 June). Idempotent."""
import json, os
root = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
p = os.path.join(root, 'assets/data/liturgical_calendar.json')
raw = open(p).read()
d = json.loads(raw)
ids = d['ids']
pp = ids.index('peter_and_paul_apostles')
d['calendars']['general']['2030-06-29'] = [[pp, 'S', 'r']]
compact = ',' not in raw[:200] or ': ' not in raw[:200]
with open(p, 'w') as f:
    json.dump(d, f, ensure_ascii=False, separators=(',', ':') if compact else None)
print('fixed')
