# Novena for the Immaculate Conception, translated from the English source;
# data per language in _immaculate_<lang>.py, shared prayers in _common.py.
import os, runpy, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from _common import VENI, LETUS, COLLECTS, LANGS
T = {}
for l in LANGS:
    d = runpy.run_path(os.path.join(HERE, f'_immaculate_{l}.py'))
    h = d['H']
    assert len(d['DAYS']) == 9 and len(d['DATES']) == 9 and len(d['HYMN']) == 16 and len(d['PRAYERS']) == 6
    s = [(h['every'], VENI[l]), (LETUS[l], COLLECTS[l]), (h['prep'], d['PREP']),
         (h['day'][0], [d['DATES'][0], d['DAYS'][0], d['DAY1_END']]),
         (h['hymn'], d['HYMN']), (LETUS[l], d['PRAYERS'])]
    for i in range(1, 9):
        s.append((h['day'][i], [d['DATES'][i], d['DAYS'][i], d['LATER_END'][i - 1]]))
    T[l] = {'title': d['TITLE'], 'note': d['NOTE'], 'sections': s}
