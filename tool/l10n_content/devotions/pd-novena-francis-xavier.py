# Novena of Grace (St Francis Xavier), translated from the English source;
# data per language in _xavier_<lang>.py.
import os, runpy
HERE = os.path.dirname(os.path.abspath(__file__))
T = {}
for l in ['es', 'fr', 'pt', 'it']:
    d = runpy.run_path(os.path.join(HERE, f'_xavier_{l}.py'))
    assert len(d['DAYS']) == 9 and len(d['HEADS']) == 9 and len(d['OPEN']) == 2 and len(d['NINTH']) == 2
    s = [(d['LETUS'], d['OPEN'])]
    for i in range(9):
        s.append((d['HEADS'][i], [d['DAYS'][i]] + (d['NINTH'] if i == 8 else [])))
    T[l] = {'title': d['TITLE'], 'note': d['NOTE'], 'sections': s}
