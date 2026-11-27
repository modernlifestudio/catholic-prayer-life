# The Way of the Cross of St Alphonsus Liguori, translated from the English source
# (his 18th-century text is public domain); data per language in _stations_<lang>.py.
import os, runpy
HERE = os.path.dirname(os.path.abspath(__file__))
T = {}
for l in ['es', 'fr', 'pt', 'it']:
    d = runpy.run_path(os.path.join(HERE, f'_stations_{l}.py'))
    assert len(d['ST']) == 14
    sections = [(d['OPEN_H'], [d['OPEN']] + d['STANZA'])]
    for h, consider, prayer in d['ST']:
        sections.append((h, d['VR'] + [consider, prayer, d['PATER']] + d['STANZA']))
    T[l] = {'title': d['TITLE'], 'note': d['NOTE'], 'omitted': d['OMITTED'], 'sections': sections}
