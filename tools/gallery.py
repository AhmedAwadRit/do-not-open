"""Before and after: the same views in version 2.0.1 and today, side by side.
python tools/gallery.py            reads build/baseline/shots and build/shots/gallery, writes docs/production/img/before_after_N.jpg
The new pictures come from tools/gallery.sh; the old ones were taken in the old game before the overhaul began and cannot be taken again
(eye and guard are cut from the pictures the owner sent of version 2.0.1). end_factory and guard come from tools/review.sh with size=1600x935: factory_3_peak and itsyou_3_peak."""
import os, sys
from PIL import Image, ImageDraw, ImageFont
O, N, T = 'build/baseline/shots/', 'build/shots/gallery/', 'docs/production/img/'
PAGES = [[('room_console', 'The desk'), ('door', 'The door'), ('west', 'The lift wall')], [('vending', 'The drinks machine, close'), ('vending_wide', 'The machine and the Founder'), ('monitor', 'The monitor')],
         [('terminal', 'The terminal'), ('menu', 'The main menu'), ('end_factory', 'Ending 14: behind the door')],
         [('eye', 'The peephole'), ('guard', 'Another guard behind the door')]]
W, H, G, B = 960, 561, 16, 44; f = ImageFont.truetype('game/assets/fonts/plex.ttf', 20); os.makedirs(T, exist_ok=True)
def fit(p):
    im = Image.open(p).convert('RGB'); w, h = im.size; k = max(W / w, H / h); im = im.resize((round(w * k), round(h * k)), Image.LANCZOS); x, y = (im.width - W) // 2, (im.height - H) // 2; return im.crop((x, y, x + W, y + H))
for i, page in enumerate(PAGES):
    s = Image.new('RGB', (W * 2 + G * 3, (H + B) * len(page) + G), (18, 20, 20)); d = ImageDraw.Draw(s)
    for r, (n, t) in enumerate(page):
        y = r * (H + B)
        for c, (p, l) in enumerate([(O, '2.0.1'), (N, '3.0.0')]):
            x = G + c * (W + G); d.text((x, y + 12), f'{t}, version {l}' + (' (cut from a small picture)' if n == 'guard' and c == 0 else ''), fill=(214, 206, 186), font=f)
            if os.path.exists(p + n + '.png'): s.paste(fit(p + n + '.png'), (x, y + B))
            else: print('missing', p + n)
    s.save(f'{T}before_after_{i + 1}.jpg', quality=86); print(T, i + 1)
