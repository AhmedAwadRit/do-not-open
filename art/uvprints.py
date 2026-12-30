"""The writing that only shows under the violet lamp: one white-on-clear atlas and its map. python art/uvprints.py"""
import json, math, os
from PIL import Image, ImageDraw, ImageFont
F = 'art/build/fonts/'; fonts = {}
def font(n, s): return fonts.setdefault((n, s), ImageFont.truetype(F + n + '.ttf', s))
ims = {}
def words(id, text, fn, w, h, size=None):
    """w and h in metres; 420 px to the metre keeps the same chunky texels as the room"""
    W, H = int(w * 420), int(h * 420); im = Image.new('L', (W, H), 0); d = ImageDraw.Draw(im); n = text.count('\n') + 1; s = size or int(H / n * 1.05)
    while True:
        f = font(fn, s); b = d.multiline_textbbox((0, 0), text, font=f, align='center', spacing=-s * .22)
        if (b[2] - b[0] <= W * .97 and b[3] - b[1] <= H * .97) or s < 8: break
        s -= 1
    d.multiline_text(((W - b[2] - b[0]) / 2, (H - b[3] - b[1]) / 2), text, font=f, fill=255, align='center', spacing=-s * .22); ims[id] = im; return im
A, B, C, E = 'reenie-beanie', 'nanum-pen', 'covered', 'reenie-beanie'
have = [os.path.splitext(x)[0] for x in os.listdir(F)]; C = 'covered' if 'covered' in have else B
words('first', 'I was\nFIRST\nmy number\nis 9', B, .40, .42); words('second', 'SECOND guard here\n3\npass it on', A, .46, .42); words('third', '6\nwas third. sorry\nabout the chair', C, .34, .28); words('fourth', 'number four\nthey gave me\n1', A, .44, .36)
words('phone', 'IT ANSWERS ON 617', B, .52, .12); words('safe', 'his watch, his watch,\nthen the year', A, .56, .20); words('vend', 'F 6', B, .15, .10); words('door', 'WHO IS THIS SIGN FOR', B, .80, .09); words('door2', 'it is a different room\nevery time', A, .72, .20); words('keypad2', 'fingers fade.\nbrightest = first', C, .30, .10)
words('ceiling', 'stop looking up here\nand go to sleep', A, 1.1, .30); words('lift', 'nobody ever comes back\nfor their coat', B, .62, .20); words('window', 'knock harder than that', A, .60, .11); words('paper', 'the paper is not blank', C, .46, .07); words('behind', 'it stands where\nyou stood', B, .40, .18)
im = Image.new('L', (170, 190), 0); d = ImageDraw.Draw(im); d.line((26, 22, 146, 168), fill=255, width=11); d.line((142, 26, 20, 164), fill=255, width=11); ims['hollow'] = im
im = Image.new('L', (150, 190), 0); d = ImageDraw.Draw(im); f = font(C, 22); d.text((14, 6), 'the answer is', font=f, fill=255); P = lambda n: (36 + (n - 1) % 3 * 39, 72 + (n - 1) // 3 * 42); d.line([P(n) for n in (1, 4, 7, 8, 9, 6, 3)], fill=255, width=6, joint='curve'); [d.ellipse((P(n)[0] - 6, P(n)[1] - 6, P(n)[0] + 6, P(n)[1] + 6), fill=255) for n in range(1, 10)]; ims['mirror'] = im
def finger(o):   # one fingertip, ridges and all
    im = Image.new('L', (26, 32), 0); d = ImageDraw.Draw(im); d.ellipse((3, 2, 22, 29), fill=int(110 * o)); [d.arc((3 + i * 2, 2 + i * 2.6, 22 - i * 2, 29 - i * 2.4), 20, 330, fill=int(255 * o), width=1) for i in range(5)]; return im
for k, o in ((7, 1), (2, .62), (5, .34), (8, .16)): ims['finger%d' % k] = finger(o)
im = Image.new('L', (52, 108), 0); d = ImageDraw.Draw(im); d.ellipse((14, 66, 38, 104), fill=235); d.ellipse((8, 26, 42, 66), fill=235); d.polygon([(12, 50), (36, 50), (36, 84), (17, 84)], fill=235); [d.ellipse((7 + i * 8.2 - r, 17 - math.sin((i + .5) / 5 * 3.1) * 6 - r, 7 + i * 8.2 + r, 17 - math.sin((i + .5) / 5 * 3.1) * 6 + r), fill=235) for i, r in enumerate((5.5, 4, 3.7, 3.4, 3))]; ims['steps'] = im
order = sorted(ims, key=lambda k: -ims[k].height); W = 1024; x = y = row = 0; at = {}
for k in order:
    w, h = ims[k].size
    if x + w + 2 > W: x, y, row = 0, y + row + 2, 0
    at[k] = [x, y, w, h]; x += w + 2; row = max(row, h)
H = 2 ** math.ceil(math.log2(y + row)); atlas = Image.new('RGBA', (W, H), (255, 255, 255, 0))
for k in at: a = Image.new('RGBA', ims[k].size, (255, 255, 255, 255)); a.putalpha(ims[k]); atlas.paste(a, at[k][:2])
atlas.save('game/assets/tex/uv.png'); json.dump({k: [v[0] / W, v[1] / H, v[2] / W, v[3] / H, v[2] / 420, v[3] / 420] for k, v in at.items()}, open('game/assets/tex/uv.json', 'w')); print(len(at), 'pieces', W, H)
