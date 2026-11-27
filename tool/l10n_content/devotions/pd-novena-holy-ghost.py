# Novena to the Holy Spirit, translated from the English source;
# data per language in _holyghost_<lang>.py, Veni Sancte Spiritus in _common.py.
import os, runpy, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from _common import VENI, LANGS
T = {}
for l in LANGS:
    d = runpy.run_path(os.path.join(HERE, f'_holyghost_{l}.py'))
    assert len(d['PRAYERS']) == 9 and len(d['COLLECTS']) == 9 and len(d['TOPIC']) == 9
    s = []
    for i in range(9):
        purpose = d['FOR_FRUITS'].format(d['FRUITS'][i]) if i < 6 else d['HONOUR'][i - 6]
        intro = d['INTRO'].format(purpose)
        collect = d['COLLECTS'][i] if i == 0 else d['COLLECTS'][i] + d['END']
        head = f"{d['DAYH'][i]}. — {d['TOPIC'][i]}"
        if i == 0:
            paras = [intro, d['PRAYERS'][0]] + VENI[l] + [collect, d['BLESS_FULL']]
        else:
            paras = [intro, d['PRAYERS'][i], d['COME'], d['SEND'], collect, d['BLESS_FULL'] if i == 8 else d['BLESS']]
        s.append((head, paras))
    T[l] = {'title': d['TITLE'], 'note': d['NOTE'], 'sections': s}
