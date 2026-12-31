"""The open notebook the journal is written in: two ruled pages, the fold, a red line for the margin.   python tools/notebook_stock.py [OUT.webp]
1400 x 1018 units (paper.gd: BOOK), drawn at twice that. The pages are 640 wide from x = 4, the fold is at 644, the strip on the right is clear: the tabs are drawn by notebook.gd.
Ruled lines at 104 + n * 33 (notebook.gd: TOP and PITCH)."""
import os, sys
import numpy as np
from scipy import ndimage as nd
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'art'))
from ink import Print, smooth
from stocks import hl, vl, MM
OUT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'game', 'assets', 'doc', 'notebook.webp')
s = Print('stock_notebook', 1400, 1018, 2, MM, safe=.0)
s.paper((219, 209, 180), .42, tooth=.9, fibre=.4)
hl(s, 104 + np.arange(27) * 33., 4, 1284, 1.0, (112, 146, 178), .62); vl(s, [92, 732], 0, 1018, 1.2, (188, 84, 78), .62)
for x, y, r, k in ((470, 640, 44, .30), (1010, 836, 37, .16)): s.mug(x, y, r, k)                                   # it has been a table as well
s.drops(4, .22); s.thumb(40, 960, .4, .14); s.thumb(1262, 940, -.3, .16); s.thumb(1250, 90, .2, .10)
X = np.arange(s.W)[None] / s.k; Y = np.arange(s.H)[:, None] / s.k; d = X - 644
s.shade(np.broadcast_to(1 - .50 * np.exp(-np.abs(d) / 9) - .20 * np.exp(-np.abs(d) / 46), (s.H, s.W)).astype(np.float32))   # down into the fold
s.shade(np.broadcast_to(1 + .05 * np.exp(-((np.abs(d) - 120) / 60) ** 2), (s.H, s.W)).astype(np.float32))
for y in (150, 172, 498, 520, 846, 868): s.ink(s.rect(642.6, y, 645.4, y + 17), (196, 188, 164), 'litho', .8)                    # the thread
e = np.minimum.reduce([X - 4 + 0 * Y, 1284 - X + 0 * Y, Y + 0 * X, 1018 - Y + 0 * X]); s.shade((1 - .16 * np.exp(-np.clip(e, 0, None) / 9)).astype(np.float32))
n = nd.gaussian_filter1d(np.random.RandomState(5).normal(0, 1, s.H), 26) * 5; m = s.rect(4, 0, 1284, 1018, 13)
m *= smooth(3.0, 4.4, X - n[:, None] * .25) * smooth(1285.2, 1283.8, X + n[::-1][:, None] * .25); s.a = m.astype(np.float32)
s.image().save(OUT, quality=88, method=5); print(OUT, os.path.getsize(OUT) // 1024, 'KB')
