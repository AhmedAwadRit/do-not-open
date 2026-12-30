"""Draws every printed thing in the room onto one low-resolution sheet: art/build/tex/print.png + print.json. Plain Python with Pillow."""
import json, os, random, math
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageChops
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(HERE, 'build', 'tex'); os.makedirs(OUT, exist_ok=True)
FD = os.path.join(HERE, 'build', 'fonts'); os.makedirs(FD, exist_ok=True)
SRC = os.path.join(HERE, '..', 'web', 'assets', 'fonts')
def ttf(n):
    p = os.path.join(FD, n + '.ttf')
    if not os.path.exists(p):
        from fontTools.ttLib import TTFont
        f = TTFont(os.path.join(SRC, n + '.woff2')); f.flavor = None; f.save(p)
    return p
def F(n, s, wdth=None, wght=None):
    f = ImageFont.truetype(ttf(n), s)
    if n == 'archivo' and (wdth or wght):
        try:
            ax = f.get_variation_axes(); f.set_variation_by_axes([ (wght if a['name'] in (b'Weight', 'Weight') else wdth) or a['default'] for a in ax])
        except Exception: pass
    f.mk = (n, s, wdth, wght); return f
R = random.Random(4); S = {}
def new(name, w, h, bg=(0, 0, 0, 0)): im = Image.new('RGBA', (w, h), bg); S[name] = im; return im, ImageDraw.Draw(im)
def ctext(d, box, s, font, fill, spacing=2):
    b = d.multiline_textbbox((0, 0), s, font=font, spacing=spacing, align='center')
    while b[2] - b[0] > box[2] - box[0] - (4 if box[2] - box[0] > 40 else 0) and font.mk[1] > 6: n, z, wd, wg = font.mk; font = F(n, z - 1, wd, wg); b = d.multiline_textbbox((0, 0), s, font=font, spacing=spacing, align='center')
    w, h = b[2] - b[0], b[3] - b[1]
    d.multiline_text(((box[0] + box[2] - w) / 2 - b[0], (box[1] + box[3] - h) / 2 - b[1]), s, font=font, fill=fill, spacing=spacing, align='center')
def crisp(im):   # ink is on or off, so letters stay pixelated
    a = np.array(im); a[..., 3] = np.where(a[..., 3] > 110, 255, 0); im.paste(Image.fromarray(a)); return im
def grime(im, amt=.18, stain=0, seed=0):
    r = np.random.RandomState(seed + im.width * 7 + im.height); a = np.array(im).astype(np.float32); h, w = a.shape[:2]
    n = np.array(Image.fromarray((r.rand(max(2, h // 12), max(2, w // 12)) * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC)).astype(np.float32) / 255
    f = r.rand(h, w); a[..., :3] *= (1 - amt * n - .06 * f)[..., None]
    for _ in range(stain):
        cx, cy, rr = r.randint(w), r.randint(h), r.randint(6, max(7, w // 4)); y, x = np.ogrid[:h, :w]; q = np.abs(np.hypot(x - cx, y - cy) - rr); m = np.clip(1.6 - q, 0, 1) * .16 * (n > .3); a[..., :3] *= (1 - m)[..., None] * np.array([1, .93, .8]) ** m[..., None]
    a[..., :3] = np.round(a[..., :3] / 9) * 9; im.paste(Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))); return im
def label(name, s, size, fill, font='archivo', pad=2, wdth=100, wght=700, bg=None, spacing=2, w=None, h=None):
    f = F(font, size, wdth, wght); d = ImageDraw.Draw(Image.new('RGBA', (4, 4))); b = d.multiline_textbbox((0, 0), s, font=f, spacing=spacing, align='center')
    W, H = w or int(b[2] - b[0] + pad * 2 + 1), h or int(b[3] - b[1] + pad * 2 + 1); im, d = new(name, W, H, bg or (0, 0, 0, 0)); ctext(d, (0, 0, W, H), s, f, fill, spacing)
    return crisp(im) if not bg else im
RED, INK, PALE, GRN = (178, 32, 26, 255), (24, 26, 32, 255), (206, 210, 220, 255), (34, 112, 72, 255)

# ---- console
for k in '0123456789': label('key_' + k, k, 25, GRN, wdth=112, wght=800, w=26, h=26)
label('key_C', 'C', 25, RED, wdth=112, wght=800, w=26, h=26)
label('key_star', '#', 22, GRN, wdth=112, wght=800, w=26, h=26)
for i, k in enumerate(('I', 'II', 'III')):
    im, d = new('roman_%d' % (i + 1), 26, 26); n = i + 1; x0 = 13 - n * 3 + 1
    for j in range(n): d.rectangle((x0 + j * 6, 5, x0 + j * 6 + 2, 20), fill=RED)
    d.rectangle((x0 - 3, 4, x0 + n * 6 - 1, 5), fill=RED); d.rectangle((x0 - 3, 20, x0 + n * 6 - 1, 21), fill=RED)
for n, s in dict(reset='RESET', number='NUMBER', metal='METAL', shape='SHAPE', year='YEAR', channel='CHANNEL', picture='PICTURE', onoff='MONITOR', nopress='DO NOT PRESS', order='IN ORDER', repeat='REPEAT AFTER ME', view='VIEW', sec='SECONDS', desk11='DESK 11', locks='LOCKS').items(): label('l_' + n, s, 15, RED if n in ('reset', 'nopress') else (38, 46, 72, 255), wdth=108, wght=700)
for i in range(1, 8): label('n_%d' % i, str(i), 30, RED, wdth=105, wght=600)
for k, ch in (('left', 0), ('right', 1)):
    im, d = new('arrow_' + k, 28, 14); p = [(2, 7), (11, 1), (11, 5), (26, 5), (26, 9), (11, 9), (11, 13)]; d.polygon([(27 - x if ch else x, y) for x, y in p], fill=RED)
def paper(name, w, h, base=(174, 181, 198), seed=0, lines=0, folds=True):
    im, d = new(name, w, h, (*base, 255)); r = random.Random(seed)
    if folds:
        for y in ([h // 2] if r.random() < .6 else []) + ([h // 4, 3 * h // 4] if r.random() < .3 else []): d.line((0, y, w, y), fill=tuple(int(c * .88) for c in base) + (255,)); d.line((0, y + 1, w, y + 1), fill=tuple(min(255, int(c * 1.06)) for c in base) + (255,))
        if r.random() < .4: d.line((w // 2, 0, w // 2, h), fill=tuple(int(c * .9) for c in base) + (255,))
    if r.random() < .5: k = r.randint(4, 10); d.polygon([(w, h), (w - k, h), (w, h - k)], fill=tuple(int(c * .72) for c in base) + (255,))
    for i in range(lines): y = 14 + i * 7; d.line((8, y, w - 8 - r.randint(0, w // 3), y), fill=(110, 116, 134, 255))
    d.rectangle((0, 0, w - 1, h - 1), outline=tuple(int(c * .84) for c in base) + (255,)); return im, d
for i in range(10):
    t = R.uniform(.82, 1.05); im, d = paper('paper_%d' % i, 74, 100, tuple(int(c * t) for c in (166, 174, 194)), i, 0); grime(im, .09, 1 if i % 4 == 0 else 0, i)
    if i % 2: d = ImageDraw.Draw(im); [d.rectangle((x, 0, x + 13, 5), fill=(188, 186, 160, 255)) for x in ((30,) if i % 4 == 1 else (3, 57))]
for i in range(4): im, d = paper('form_%d' % i, 74, 100, (182, 186, 192), 40 + i, 9); d.rectangle((8, 5, 36, 9), fill=(70, 76, 96, 255)); grime(im, .15, i % 2, 60 + i)
im, d = new('dont', 74, 62, (196, 199, 200, 255)); ctext(d, (4, 4, 70, 60), "DON'T", F('nanum-pen', 40), INK); d.rectangle((2, 0, 14, 5), fill=(170, 172, 150, 255)); d.rectangle((58, 0, 70, 5), fill=(170, 172, 150, 255)); grime(im, .12, 1)
label('scratch', "DON'T TURN ROUND", 21, (54, 66, 100, 255), 'reenie-beanie'); label('scratch2', 'is it still there', 20, (54, 66, 100, 255), 'reenie-beanie')
im, d = new('tally', 92, 26)
for g in range(5):
    for j in range(4): x = 3 + g * 18 + j * 3; d.line((x, 4 + R.randint(0, 2), x + R.randint(-1, 1), 21), fill=(56, 68, 100, 255))
    d.line((1 + g * 18, 19, 15 + g * 18, 6), fill=(56, 68, 100, 255))
# ---- door
im, d = new('sign', 330, 128, (212, 208, 196, 255)); d.rectangle((5, 5, 324, 140), outline=RED, width=5); ctext(d, (14, 4, 316, 126), 'DO NOT OPEN', F('archivo', 60, 118, 900), RED)
for x in range(330):
    k = int(7 + 5 * math.sin(x * .13) + 3 * math.sin(x * .41 + 1) + R.randint(0, 2)); d.line((x, 128 - k, x, 128), fill=(0, 0, 0, 0))
    if R.random() < .8: d.point((x, 127 - k), fill=(60, 58, 60, 255))
for _ in range(16): x, y, q = R.randint(0, 330), R.choice((R.randint(0, 9), R.randint(90, 118), R.randint(0, 118))), R.randint(1, 4); d.ellipse((x - q, y - q * .7, x + q, y + q * .7), fill=(52, 46, 46, 255))
grime(im, .25, 0)
im, d = new('signhalf', 330, 74, (212, 208, 196, 255)); d.rectangle((5, -20, 324, 68), outline=RED, width=5); ctext(d, (0, 6, 330, 66), 'UNTIL PAINT IS DRY', F('archivo', 26, 110, 800), RED); grime(im, .25)
label('miso', 'MISO', 20, (190, 176, 140, 255), 'nanum-pen'); label('post', 'LETTERS', 13, (60, 44, 18, 255)); label('push', 'PULL', 12, (180, 186, 196, 255))
im, d = new('mat', 150, 66, (0, 0, 0, 0)); ctext(d, (0, 0, 150, 64), 'NO', F('archivo', 62, 125, 900), (30, 24, 18, 255)); crisp(im)
im, d = new('plaque', 120, 52, (158, 122, 56, 255)); d.rectangle((3, 3, 116, 48), outline=(92, 68, 28, 255)); ctext(d, (6, 0, 114, 52), 'THIS PLAQUE WAS INSTALLED\nIN 1961.\nTHE DOOR WAS ALREADY HERE.', F('archivo', 8, 100, 700), (58, 40, 14, 255), 3); grime(im, .2)
im, d = new('days', 210, 84, (200, 202, 202, 255)); d.rectangle((0, 0, 209, 17), fill=(28, 34, 42, 255)); ctext(d, (0, 0, 210, 17), 'DAYS SINCE LAST OPENING', F('archivo', 12, 105, 700), (222, 224, 224, 255))
for i, c in enumerate('8395'): x = 32 + i * 38; d.rectangle((x, 26, x + 32, 74), fill=(22, 24, 30, 255)); ctext(d, (x, 26, x + 32, 74), c, F('archivo', 38, 90, 700), (226, 226, 214, 255)); d.line((x, 50, x + 32, 50), fill=(70, 74, 84, 255))
grime(im, .22, 1)
im, d = new('intercom', 34, 10); ctext(d, (0, 0, 34, 10), 'SPEAK', F('archivo', 10, 100, 700), INK); crisp(im)
im, d = new('stripes', 160, 16, (190, 158, 34, 255)); [d.polygon([(x, 16), (x + 10, 16), (x + 20, 0), (x + 10, 0)], fill=(26, 26, 30, 255)) for x in range(-20, 170, 20)]; grime(im, .35)
im, d = new('fireaxe', 90, 22, (168, 30, 24, 255)); ctext(d, (0, 0, 90, 22), 'FIRE ONLY', F('archivo', 14, 105, 800), (226, 222, 214, 255)); grime(im, .2)
im, d = new('firealarm', 52, 40, (168, 30, 24, 255)); ctext(d, (0, 0, 52, 40), 'FIRE\nPULL', F('archivo', 14, 100, 800), (228, 224, 216, 255)); grime(im, .2)
im, d = new('extlabel', 34, 48, (206, 204, 196, 255)); d.rectangle((0, 0, 33, 12), fill=(168, 30, 24, 255)); ctext(d, (0, 0, 34, 12), 'FOAM', F('archivo', 10, 95, 800), (230, 226, 218, 255)); [d.line((4, 18 + i * 5, 29, 18 + i * 5), fill=(90, 92, 98, 255)) for i in range(6)]
# ---- walls
im, d = new('clock', 104, 104, (0, 0, 0, 0)); d.ellipse((0, 0, 103, 103), fill=(178, 184, 194, 255))
for i in range(60):
    a = i / 60 * 2 * math.pi; r0, r1 = (40, 47) if i % 5 == 0 else (45, 47); d.line((52 + math.sin(a) * r0, 52 - math.cos(a) * r0, 52 + math.sin(a) * r1, 52 - math.cos(a) * r1), fill=INK, width=2 if i % 5 == 0 else 1)
for i in range(1, 13): a = i / 12 * 2 * math.pi; ctext(d, (52 + math.sin(a) * 32 - 8, 52 - math.cos(a) * 32 - 8, 52 + math.sin(a) * 32 + 8, 52 - math.cos(a) * 32 + 8), str(i), F('archivo', 11, 90, 700), INK)
crisp(im); grime(im, .15)
def poster(name, w, h, bg, draw, st=1): im, d = new(name, w, h, (*bg, 255)); draw(im, d, w, h); grime(im, .25, st, len(name)); return im
def p_eye(im, d, w, h): d.rectangle((0, 0, w, h), fill=(38, 52, 74, 255)); d.ellipse((12, 26, w - 12, 74), fill=(196, 198, 190, 255)); d.ellipse((w / 2 - 17, 33, w / 2 + 17, 67), fill=(70, 100, 84, 255)); d.ellipse((w / 2 - 8, 42, w / 2 + 8, 58), fill=(10, 12, 14, 255)); ctext(d, (0, 80, w, h - 4), 'YOU ARE THE\nCAMERA', F('archivo', 15, 95, 800), (206, 206, 196, 255), 3)
def p_drill(im, d, w, h): d.rectangle((0, 0, w, 20), fill=(168, 30, 24, 255)); ctext(d, (0, 0, w, 20), 'DRILL', F('archivo', 15, 110, 800), (226, 222, 214, 255)); ctext(d, (0, 22, w, 62), 'III   I   II', F('archivo', 22, 90, 800), INK); ctext(d, (0, 64, w, h), 'LEAVE CALMLY.\nTHERE IS NOBODY\nELSE TO PANIC.', F('archivo', 9, 100, 700), (60, 64, 74, 255), 3)
def p_asleep(im, d, w, h): d.rectangle((0, 0, w, h), fill=(150, 138, 96, 255)); d.rectangle((w / 2 - 19, 12, w / 2 + 19, 78), fill=(38, 58, 58, 255)); d.ellipse((w / 2 + 8, 44, w / 2 + 13, 49), fill=(200, 170, 80, 255)); ctext(d, (w / 2, 4, w - 2, 30), 'z z', F('archivo', 12, 100, 800), INK); ctext(d, (0, 82, w, h - 3), "SHH.", F('archivo', 24, 110, 900), INK)
def p_mush(im, d, w, h): d.rectangle((0, 0, w, h), fill=(46, 92, 52, 255)); ctext(d, (0, 2, w, 20), 'GREETINGS FROM', F('archivo', 10, 95, 700), (226, 220, 180, 255)); ctext(d, (0, 18, w, h - 2), 'UPSTAIRS', F('archivo', 20, 100, 900), (214, 180, 60, 255))
def p_busy(im, d, w, h): d.rectangle((0, 0, w, h), fill=(176, 176, 166, 255)); d.ellipse((22, 14, w - 22, w - 30), fill=(200, 164, 40, 255)); d.ellipse((36, 34, 42, 44), fill=INK); d.ellipse((w - 42, 34, w - 36, 44), fill=INK); d.line((36, 56, w - 36, 56), fill=INK, width=2); ctext(d, (0, w - 26, w, h - 2), 'LOOK\nBUSY', F('archivo', 19, 110, 900), (30, 34, 48, 255), 1)
def p_cal(im, d, w, h):
    d.rectangle((0, 0, w, 40), fill=(64, 76, 92, 255)); d.polygon([(0, 40), (24, 14), (40, 30), (58, 8), (w, 40)], fill=(40, 48, 60, 255)); ctext(d, (0, 40, w, 53), 'DECEMBER 1987', F('archivo', 9, 95, 800), RED)
    for r in range(5):
        for c in range(7):
            n = r * 7 + c - 0; 
            if 1 <= n <= 31: x, y = 5 + c * 12, 55 + r * 10; ctext(d, (x, y, x + 11, y + 9), str(n), F('archivo', 7, 90, 600), INK); (n < 22) and d.line((x + 1, y + 8, x + 9, y + 1), fill=RED)
def p_pizza(im, d, w, h): d.rectangle((0, 0, w, h), fill=(196, 150, 40, 255)); d.polygon([(w / 2, 58), (16, 16), (w - 16, 16)], fill=(206, 176, 96, 255)); [d.ellipse((x, y, x + 9, y + 9), fill=(160, 40, 26, 255)) for x, y in ((26, 20), (44, 24), (38, 38))]; ctext(d, (0, 60, w, h - 14), 'WE  COME  DOWN', F('archivo', 8, 90, 800), (90, 20, 14, 255)); ctext(d, (0, h - 19, w, h), '555-0142', F('archivo', 14, 95, 900), (90, 20, 14, 255))
def p_tips(im, d, w, h): ctext(d, (0, 2, w, 30), 'SEEN\nSOMETHING?', F('archivo', 11, 95, 900), INK, 1); d.rectangle((6, 34, w - 6, 60), fill=(120, 124, 130, 255)); d.rectangle((w / 2 - 6, 38, w / 2 + 6, 58), fill=(40, 42, 50, 255)); ctext(d, (0, 62, w, h), 'NEWS DESK\n555-0199', F('archivo', 9, 95, 800), RED, 2)
def p_memo(im, d, w, h): d.rectangle((6, 6, 40, 10), fill=(60, 64, 80, 255)); ctext(d, (0, 12, w, 34), 'RE: KEYPAD', F('archivo', 9, 95, 800), INK); [d.line((8, 38 + i * 6, w - 8 - (i % 3) * 9, 38 + i * 6), fill=(104, 108, 122, 255)) for i in range(8)]; d.rectangle((w - 28, h - 16, w - 6, h - 6), outline=RED)
def p_map(im, d, w, h):
    d.rectangle((0, 0, w, h), fill=(150, 158, 170, 255)); ctext(d, (0, 0, w, 12), 'YOU ARE HERE', F('archivo', 9, 95, 800), INK)
    for i in range(11): y = 14 + i * 7; d.rectangle((14, y, w - 14, y + 5), outline=(60, 70, 96, 255), fill=RED if i == 10 else None)
for n, w, h, f in (('po_eye', 100, 130, p_eye), ('po_drill', 100, 100, p_drill), ('po_asleep', 84, 116, p_asleep), ('po_mush', 100, 44, p_mush), ('po_busy', 92, 116, p_busy), ('po_cal', 92, 108, p_cal), ('po_pizza', 76, 96, p_pizza), ('po_tips', 74, 92, p_tips), ('po_memo', 76, 100, p_memo), ('po_map', 80, 96, p_map)): poster(n, w, h, (182, 184, 186), f)
im, d = new('photo', 60, 46, (196, 190, 170, 255)); d.rectangle((4, 4, 55, 24), fill=(120, 146, 160, 255)); d.rectangle((4, 24, 55, 36), fill=(76, 104, 116, 255)); [(d.ellipse((x, 13, x + 9, 22), fill=(170, 130, 104, 255)), d.rectangle((x - 2, 22, x + 11, 38), fill=c)) for x, c in ((17, (120, 48, 44, 255)), (33, (52, 66, 90, 255)))]; grime(im, .2, 1)
im, d = new('handbook', 92, 124, (38, 60, 66, 255)); d.rectangle((6, 6, 85, 117), outline=(150, 142, 110, 255)); ctext(d, (0, 12, 92, 62), "GUARD'S\nHANDBOOK", F('archivo', 13, 105, 800), (196, 186, 150, 255), 4); d.ellipse((30, 68, 62, 100), outline=(150, 142, 110, 255), width=2); d.rectangle((41, 74, 51, 95), fill=(150, 142, 110, 255)); grime(im, .3, 2, 3)
# ---- machines
for c in 'ABCDEF': label('v_' + c, c, 15, PALE, wdth=100, wght=800, w=16, h=16)
for c in '123456': label('v_' + c, c, 15, PALE, wdth=100, wght=800, w=16, h=16)
im, d = new('vendtop', 200, 54, (26, 34, 58, 255)); ctext(d, (12, 0, 188, 40), 'REFRESH', F('archivo', 34, 125, 900), (206, 212, 220, 255)); ctext(d, (0, 38, 200, 54), 'ONE COIN. NO RETURNS.', F('archivo', 9, 105, 700), (170, 40, 34, 255)); grime(im, .25)
for i, (c, t) in enumerate((((186, 160, 90), 'BEIGE'), ((84, 48, 34), 'CHOC'), ((170, 172, 160), 'EGG'), ((150, 34, 30), 'COLA'), ((60, 74, 98), '???'), ((196, 198, 190), 'SMALL'))): im, d = new('pk_%d' % i, 40, 52, (*c, 255)); d.rectangle((3, 14, 36, 34), fill=tuple(int(q * .62) for q in c) + (255,)); ctext(d, (0, 13, 40, 35), t, F('archivo', 11, 88, 900), (232, 228, 214, 255)); d.line((0, 3, 40, 3), fill=tuple(int(q * .7) for q in c) + (255,)); grime(im, .2)
for n, s in dict(lights='LIGHTS', maglock='DOOR MAG', lift='LIFT', vent='AIR', console='DESK', mystery='').items(): label('f_' + n, s or '    ', 11, INK, bg=(186, 184, 168, 255), w=58, h=15)
im, d = new('danger', 70, 56, (196, 164, 36, 255)); d.polygon([(35, 5), (60, 48), (10, 48)], fill=INK); d.polygon([(38, 13), (28, 32), (35, 32), (31, 45), (44, 27), (37, 27)], fill=(196, 164, 36, 255)); grime(im, .25)
label('ext304', 'EXT. 304', 11, INK, bg=(196, 194, 180, 255), w=54, h=14); label('punch', 'PUNCH IN', 12, (200, 204, 210, 255)); im, d = new('cards', 60, 40, (150, 146, 128, 255)); [d.line((2, 6 + i * 6, 57, 6 + i * 6), fill=(90, 86, 76, 255)) for i in range(6)]
im, d = new('therm', 60, 26, (196, 194, 180, 255)); [d.line((5 + i * 5, 4, 5 + i * 5, 12 if i % 5 else 16), fill=RED if i > 7 else INK) for i in range(11)]
for i, (c, t) in enumerate((((44, 58, 92), 'DOOR 1961-70'), ((112, 40, 36), 'DOOR 1971-80'), ((52, 84, 66), 'DOOR 1981-'), ((38, 40, 48), 'KNOCKS'), ((130, 118, 82), 'COMPLAINTS'), ((44, 58, 92), 'CATS'), ((86, 60, 92), 'DO NOT READ'))):
    im, d = new('spine_%d' % i, 26, 104, (*c, 255)); t2 = Image.new('RGBA', (80, 18), (188, 186, 172, 255)); ctext(ImageDraw.Draw(t2), (0, 0, 80, 18), t, F('archivo', 10, 88, 800), INK); im.paste(t2.rotate(90, expand=True), (4, 12)); d.ellipse((8, 90, 18, 100), fill=tuple(int(q * .5) for q in c) + (255,)); grime(im, .25, 0, i)
im, d = new('boxlabel', 60, 34, (190, 188, 176, 255)); ctext(d, (0, 0, 60, 34), 'PAPER,\nBLANK', F('archivo', 11, 95, 800), INK); grime(im, .2)
label('box_a', 'THIS WAY UP', 13, (70, 48, 30, 255)); label('box_b', 'NOT THIS ONE', 13, (70, 48, 30, 255))
im, d = new('up', 22, 26); d.polygon([(11, 1), (20, 12), (14, 12), (14, 24), (8, 24), (8, 12), (2, 12)], fill=(70, 48, 30, 255))
im, d = new('gerald', 92, 26, (158, 122, 56, 255)); ctext(d, (0, 0, 92, 26), 'GERALD\nREGIONAL MANAGER', F('archivo', 8, 95, 800), (52, 36, 12, 255), 2); grime(im, .15)
label('d4', 'D4', 26, (88, 98, 118, 255), wdth=100, wght=800); label('lift11', '-11', 20, RED, wdth=95, wght=800)
im, d = new('smiley', 30, 30); d.ellipse((1, 1, 28, 28), outline=INK, width=2); d.line((8, 9, 12, 13), fill=INK, width=2); d.line((12, 9, 8, 13), fill=INK, width=2); d.line((18, 9, 22, 13), fill=INK, width=2); d.line((22, 9, 18, 13), fill=INK, width=2); d.arc((8, 14, 22, 24), 200, 340, fill=INK, width=2); crisp(im)
im, d = new('keys', 150, 52, (0, 0, 0, 0)); f = F('archivo', 8, 95, 700)
im, d = new('hatchtag', 74, 26, (176, 160, 120, 255)); ctext(d, (0, 0, 74, 26), 'PLEASE OPEN', F('nanum-pen', 17), INK); grime(im, .2)
im, d = new('eye', 96, 96, (206, 200, 186, 255))
for k in range(26): a = R.random() * 6.28; x, y = 48 + math.cos(a) * 47, 48 + math.sin(a) * 47; [d.line((x, y, x := x + math.cos(a + 3.14 + R.uniform(-.7, .7)) * 5, y := y + math.sin(a + 3.14 + R.uniform(-.7, .7)) * 5), fill=(168, 70, 58, 255)) for _ in range(3)]
d.ellipse((24, 24, 72, 72), fill=(44, 58, 40, 255)); d.ellipse((26, 26, 70, 70), fill=(104, 118, 62, 255))
for k in range(60): a = k / 60 * 6.28; d.line((48 + math.cos(a) * 11, 48 + math.sin(a) * 11, 48 + math.cos(a) * (20 + (k * 7) % 3), 48 + math.sin(a) * (20 + (k * 7) % 3)), fill=[(150, 140, 60, 255), (72, 88, 48, 255), (120, 96, 44, 255)][k % 3])
d.ellipse((37, 37, 59, 59), fill=(6, 7, 8, 255)); d.rectangle((40, 33, 45, 37), fill=(240, 244, 240, 255))
# items
label('i_guard', 'GUARD\n0417', 10, INK, bg=(196, 198, 200, 255), w=58, h=36); im = S['i_guard']; ImageDraw.Draw(im).rectangle((0, 0, 57, 6), fill=(44, 58, 92, 255)); label('i_red', 'MANAGEMENT', 9, (232, 226, 214, 255), bg=(160, 28, 24, 255), w=58, h=36)
im, d = new('i_form', 60, 80, (190, 192, 188, 255)); ctext(d, (0, 2, 60, 20), 'FORM R-1', F('archivo', 9, 95, 800), INK); [d.line((6, 26 + i * 6, 52 - i % 2 * 12, 26 + i * 6), fill=(110, 114, 124, 255)) for i in range(5)]; d.line((6, 68, 40, 68), fill=INK)
im, d = new('i_food', 40, 36, (196, 120, 34, 255)); ctext(d, (0, 0, 40, 36), 'FISH\nFOOD', F('archivo', 11, 92, 900), (240, 232, 214, 255)); im, d = new('i_tape', 60, 38, (188, 184, 166, 255)); ctext(d, (0, 0, 60, 16), 'for the next one', F('nanum-pen', 11), INK); d.rectangle((12, 17, 48, 32), fill=(26, 28, 34, 255)); d.ellipse((16, 19, 27, 30), fill=(190, 188, 176, 255)); d.ellipse((33, 19, 44, 30), fill=(190, 188, 176, 255))
im, d = new('i_batt', 26, 40, (34, 36, 44, 255)); d.rectangle((0, 24, 26, 40), fill=(176, 118, 46, 255)); ctext(d, (0, 2, 26, 22), '9V', F('archivo', 12, 95, 900), (226, 222, 208, 255)); im, d = new('i_mug', 76, 30, (0, 0, 0, 0)); ctext(d, (0, 0, 76, 30), "YOU DON'T HAVE\nTO OPEN IT TO\nWORK HERE", F('archivo', 8, 90, 800), INK, 1); crisp(im)
im, d = new('i_pizza', 96, 96, (186, 180, 164, 255)); ctext(d, (0, 24, 96, 60), 'EXTRA\nLARGE', F('archivo', 20, 105, 900), RED, 2); grime(im, .2, 2); label('i_cola', 'COLA', 14, (232, 226, 214, 255), bg=(150, 28, 26, 255), w=46, h=34); label('i_small', 'SMALL', 12, INK, bg=(200, 202, 198, 255), w=46, h=34)

for n in ('settings', 'reports', 'exit'): label('menu_' + n, n.upper(), 15, INK, wdth=105, wght=800)
# ---- pack
W = 1024; pad = 2; x = y = row = 0; order = sorted(S.items(), key=lambda k: -k[1].height); pos = {}
for n, im in order:
    if x + im.width + pad > W: x, y, row = 0, y + row + pad, 0
    pos[n] = (x, y); x += im.width + pad; row = max(row, im.height)
H = 1
while H < y + row: H *= 2
sheet = Image.new('RGBA', (W, H), (0, 0, 0, 0)); meta = {}
for n, im in order: sheet.paste(im, pos[n]); px, py = pos[n]; meta[n] = dict(u0=px / W, u1=(px + im.width) / W, v0=1 - (py + im.height) / H, v1=1 - py / H, w=im.width, h=im.height)
a = np.array(sheet); a[a[..., 3] == 0, :3] = 60; Image.fromarray(a).save(os.path.join(OUT, 'print.png')); json.dump(meta, open(os.path.join(OUT, 'print.json'), 'w'))
print(len(S), 'prints on', W, 'x', H, 'used', y + row)
