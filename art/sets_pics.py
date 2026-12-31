"""python art/sets_pics.py   pictures for the frames behind the door (p_pics.webp, 4 x 3) and the stock of signs (p_signs.webp, 4 rows). All drawn here."""
import os, numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); T = R + '/game/assets/tex/'; F = R + '/game/assets/fonts/'; W, H = 512, 716; rng = np.random.default_rng(7)
def fbm(w, h, s, seed):
    g = np.random.default_rng(seed); o = np.zeros((h, w)); a = 1
    for k in range(5): n = max(2, int(s * 2 ** k)); o += a * np.asarray(Image.fromarray(g.random((n + 1, n + 1)).astype('f4')).resize((w, h), Image.BICUBIC)); a *= .55
    return (o - o.min()) / (o.max() - o.min())
def grad(a, b, n=1.0): t = np.linspace(0, 1, H)[:, None, None] ** n; return Image.fromarray(((np.array(a) * (1 - t) + np.array(b) * t) * np.ones((H, W, 3))).astype('u1'))
def paint(im, seed, k=1.0):   # brushwork: colours pushed about along a flow, a craquelure, a warm varnish
    a = np.asarray(im.convert('RGB')).astype('f4'); fx = (fbm(W, H, 9, seed) - .5) * 26 * k; fy = (fbm(W, H, 9, seed + 1) - .5) * 26 * k; y, x = np.mgrid[0:H, 0:W]; a = a[np.clip(y + fy, 0, H - 1).astype(int), np.clip(x + fx, 0, W - 1).astype(int)]
    a = np.asarray(Image.fromarray(a.astype('u1')).filter(ImageFilter.MedianFilter(7))).astype('f4'); st = fbm(W, H, 60, seed + 2) - .5; a = a * (1 + .30 * st[..., None]) * np.array([1.0, .95, .80]); a *= (.80 + .20 * np.clip(np.minimum(np.minimum(x, W - x), np.minimum(y, H - y)) / 90, 0, 1))[..., None]; return Image.fromarray(np.clip(a, 0, 255).astype('u1'))
def D(im): return ImageDraw.Draw(im)
def door():
    im = grad((52, 60, 58), (34, 36, 34)); d = D(im); d.rectangle((120, 130, 392, 640), fill=(24, 28, 27)); d.rectangle((136, 146, 376, 640), fill=(92, 116, 106)); [d.rectangle((136, y, 376, y + 5), fill=(62, 80, 74)) for y in (250, 380, 510)]; d.rectangle((178, 262, 334, 318), fill=(226, 220, 200)); d.text((256, 290), 'DO NOT OPEN', font=ImageFont.truetype(F + 'archivo.ttf', 21), fill=(150, 20, 16), anchor='mm'); d.ellipse((222, 400, 290, 468), outline=(170, 150, 90), width=9); d.rectangle((0, 640, W, H), fill=(48, 44, 38)); return im
def land():
    im = grad((196, 178, 132), (120, 136, 120)); d = D(im)
    for i, (y, c) in enumerate(((330, (112, 128, 116)), (390, (92, 108, 78)), (460, (84, 92, 52)), (540, (62, 70, 36)))): p = [(x, y + 34 * np.sin(x / 90 + i * 2) + 12 * np.sin(x / 31 + i)) for x in range(-10, W + 20, 10)]; d.polygon(p + [(W + 20, H), (-10, H)], fill=c)
    [d.ellipse((x - r, y - r, x + r, y + r * .8), fill=(46 + r // 3, 58 + r // 3, 28)) for x, y, r in ((90, 420, 60), (140, 390, 50), (60, 380, 44), (430, 470, 40))]; d.line((100, 440, 104, 540), fill=(40, 28, 18), width=12); d.polygon([(250, 470), (300, 470), (360, H), (180, H)], fill=(168, 146, 98)); return im
def ship():
    im = grad((138, 148, 150), (44, 66, 72)); d = D(im); d.polygon([(110, 470), (400, 470), (360, 530), (150, 530)], fill=(46, 30, 20)); [d.line((x, 470, x, y), fill=(50, 34, 22), width=7) for x, y in ((180, 210), (260, 160), (340, 220))]
    for x, y0, y1, w in ((180, 230, 440, 62), (260, 180, 440, 74), (340, 240, 440, 56)): [d.polygon([(x - w * .7 + 8, a), (x + w * .7, a - 6), (x + w * .62 + 10, a + h_), (x - w * .8, a + h_)], fill=(214, 204, 176)) for a, h_ in ((y0, (y1 - y0) * .42), (y0 + (y1 - y0) * .5, (y1 - y0) * .44))]
    [d.arc((x, 520 + (x % 70) // 3, x + 90, 560 + (x % 70) // 3), 190, 350, fill=(190, 204, 200), width=5) for x in range(-20, W, 62)]; [d.arc((x, 590 + (x % 50), x + 110, 640 + (x % 50)), 190, 350, fill=(120, 148, 150), width=5) for x in range(-40, W, 74)]; return im
def bust(d, c, skin, x=256): d.polygon([(x - 170, H), (x - 140, 520), (x - 60, 470), (x + 60, 470), (x + 140, 520), (x + 170, H)], fill=c); d.rectangle((x - 34, 400, x + 34, 490), fill=tuple(int(v * .8) for v in skin)); d.ellipse((x - 82, 210, x + 82, 430), fill=skin)
def fish():
    im = grad((40, 34, 26), (24, 20, 16)); d = D(im); d.polygon([(80, H), (110, 540), (200, 480), (310, 480), (400, 540), (430, H)], fill=(26, 26, 32)); d.polygon([(214, 486), (298, 486), (256, 620)], fill=(216, 210, 196)); d.polygon([(248, 500), (264, 500), (272, 610), (256, 630), (240, 610)], fill=(120, 24, 24)); d.ellipse((140, 190, 390, 470), fill=(206, 116, 40)); d.ellipse((160, 200, 370, 330), fill=(222, 140, 58)); d.polygon([(256, 110), (330, 220), (190, 220)], fill=(196, 92, 34)); [d.polygon([(x, 330), (x + s * 74, 280), (x + s * 74, 390)], fill=(196, 92, 34)) for x, s in ((148, -1), (382, 1))]
    for x in (200, 320): d.ellipse((x - 34, 262, x + 34, 330), fill=(236, 230, 206)); d.ellipse((x - 15, 280, x + 15, 312), fill=(14, 12, 12)); d.arc((x - 44, 244, x + 44, 330), 200, 340, fill=(90, 44, 18), width=8)
    d.ellipse((216, 372, 304, 424), fill=(120, 44, 24)); d.ellipse((228, 384, 292, 414), fill=(40, 12, 10)); return im
def cat():
    im = grad((104, 60, 46), (60, 34, 28)); d = D(im); d.ellipse((120, 330, 400, 780), fill=(206, 170, 118)); d.ellipse((150, 180, 370, 390), fill=(214, 180, 128)); [d.polygon(p, fill=(200, 160, 108)) for p in ([(160, 250), (176, 120), (250, 200)], [(360, 250), (344, 120), (270, 200)])]; [d.ellipse((x - 24, 262, x + 24, 304), fill=(140, 160, 60)) for x in (212, 308)]; [d.ellipse((x - 6, 264, x + 6, 302), fill=(12, 12, 10)) for x in (212, 308)]; d.polygon([(248, 322), (272, 322), (260, 336)], fill=(180, 90, 90)); [d.line((260 + s * 20, 336 + k * 8, 260 + s * 130, 322 + k * 18), fill=(240, 230, 210), width=2) for s in (-1, 1) for k in range(3)]; [d.line((236 + i * 24, 190, 240 + i * 20, 230), fill=(150, 104, 62), width=10) for i in range(3)]; return im
def guard():
    im = grad((70, 78, 80), (38, 42, 44)); d = D(im); bust(d, (96, 118, 142), (196, 160, 132)); d.polygon([(246, 480), (266, 480), (276, 620), (256, 650), (236, 620)], fill=(24, 26, 36)); d.pieslice((168, 170, 344, 330), 180, 360, fill=(26, 30, 42)); d.polygon([(160, 250), (352, 250), (330, 282), (182, 282)], fill=(16, 18, 26)); d.ellipse((240, 190, 272, 226), fill=(200, 170, 80)); [d.ellipse((x - 8, 312, x + 8, 326), fill=(30, 24, 22)) for x in (222, 290)]; d.arc((222, 350, 290, 396), 20, 160, fill=(120, 60, 50), width=5); d.rectangle((320, 560, 376, 580), fill=(220, 214, 196)); return im
def house():
    im = grad((150, 176, 190), (96, 112, 70)); d = D(im); d.rectangle((130, 330, 390, 560), fill=(206, 190, 160)); d.polygon([(110, 334), (190, 220), (330, 220), (410, 334)], fill=(120, 62, 44)); d.rectangle((180, 180, 212, 250), fill=(140, 76, 54)); [d.rectangle((x, y, x + 52, y + 60), fill=(60, 66, 74), outline=(236, 230, 214), width=5) for x in (156, 312) for y in (360, 470)]; d.rectangle((234, 450, 286, 560), fill=(150, 30, 26)); d.polygon([(240, 560), (282, 560), (330, H), (190, H)], fill=(178, 160, 126)); return im
def moon():
    im = grad((14, 18, 44), (30, 40, 78)); d = D(im); [d.point((int(x), int(y)), fill=(230, 230, 210)) or d.ellipse((x, y, x + r, y + r), fill=(230, 230, 210)) for x, y, r in zip(rng.random(90) * W, rng.random(90) * 560, rng.random(90) * 5)]; d.ellipse((130, 150, 380, 400), fill=(236, 226, 184)); [d.ellipse((x, y, x + r, y + r * .9), fill=(206, 194, 150)) for x, y, r in ((180, 210, 60), (270, 190, 40), (290, 290, 66), (200, 310, 44))]; d.polygon([(0, 600), (130, 540), (250, 610), (380, 530), (W, 590), (W, H), (0, H)], fill=(10, 14, 30)); d.polygon([(330, 480), (352, 440), (374, 480), (374, 560), (330, 560)], fill=(196, 40, 34)); return im
def bowl():
    im = grad((92, 76, 58), (120, 92, 62)); d = D(im); d.rectangle((0, 470, W, H), fill=(142, 108, 70)); d.pieslice((110, 330, 402, 610), 0, 180, fill=(70, 100, 130)); [d.ellipse((x - 52, y - 52, x + 52, y + 52), fill=c) for x, y, c in ((200, 440, (176, 40, 30)), (290, 420, (206, 160, 50)), (340, 450, (120, 140, 50)), (250, 400, (190, 60, 34)))]; d.pieslice((110, 330, 402, 610), 4, 176, fill=(74, 106, 138)); d.ellipse((190, 590, 322, 620), fill=(54, 78, 102)); return im
def light():
    im = grad((170, 176, 170), (60, 84, 92)); d = D(im); d.polygon([(214, 470), (232, 210), (290, 210), (308, 470)], fill=(226, 220, 206)); [d.polygon([(228 - i * 4, 262 + i * 70), (294 + i * 4, 262 + i * 70), (298 + i * 4, 296 + i * 70), (224 - i * 4, 296 + i * 70)], fill=(166, 40, 32)) for i in range(3)]; d.rectangle((238, 170, 284, 210), fill=(240, 214, 120)); d.polygon([(230, 172), (261, 134), (292, 172)], fill=(60, 40, 36)); d.polygon([(284, 180), (W, 120), (W, 230), (284, 204)], fill=(232, 222, 170)); d.polygon([(100, 540), (180, 462), (340, 462), (450, 540)], fill=(70, 62, 52)); [d.arc((x, 530 + (x % 60), x + 100, 580 + (x % 60)), 190, 350, fill=(206, 214, 206), width=5) for x in range(-20, W, 48)]; return im
def school():
    im = Image.new('RGB', (W, H), (176, 160, 128)); d = D(im); d.rectangle((40, 160, 472, 520), fill=(120, 108, 86))
    for r in range(3):
        for i in range(7 + r % 2): x = 74 + i * 56 - (r % 2) * 22; y = 230 + r * 82; d.ellipse((x - 17, y - 22, x + 17, y + 20), fill=(210, 190, 156)); d.pieslice((x - 19, y - 26, x + 19, y + 12), 180, 360, fill=(54 + 20 * (i % 3), 42 + 12 * (i % 2), 32)); d.rectangle((x - 26, y + 18, x + 26, y + 70), fill=(70 + 16 * ((i + r) % 4), 66 + 14 * (i % 3), 58))
    d.ellipse((74 + 4 * 56 - 24, 230 + 82 - 30, 74 + 4 * 56 + 8, 230 + 82 + 20), outline=(170, 24, 20), width=4); d.text((256, 570), 'CLASS 4   1949', font=ImageFont.truetype(F + 'archivo.ttf', 26), fill=(60, 50, 38), anchor='mm'); return im
def sign(k):
    w, h = 1920, 768; im = Image.new('RGB', (w, h), (236, 230, 212)); d = D(im); d.rectangle((34, 34, w - 35, h - 35), outline=(166, 26, 20), width=22); f = lambda s: ImageFont.truetype(F + 'archivo.ttf', s)
    if k == 3: d.text((w / 2, 250), 'PLEASE', font=f(170), fill=(166, 26, 20), anchor='mm'); d.text((w / 2, 490), 'DO NOT OPEN', font=f(232), fill=(166, 26, 20), anchor='mm')
    else: d.text((w / 2, h / 2 + 6), 'DO NOT OPEN', font=f(236), fill=(166, 26, 20), anchor='mm')
    [(d.ellipse((x - 17, y - 17, x + 17, y + 17), fill=(120, 118, 112)), d.line((x - 11, y - 8, x + 11, y + 8), fill=(60, 58, 54), width=5)) for x in (100, w - 100) for y in (100, h - 100)]
    a = np.asarray(im).astype('f4'); n = fbm(w, h, 5, 40 + k); m = fbm(w, h, 40, 50 + k); e = np.minimum(np.minimum(*np.mgrid[0:h, 0:w]), np.minimum(h - np.mgrid[0:h, 0:w][0], w - np.mgrid[0:h, 0:w][1])); a *= (1 - .10 * n)[..., None]
    if k in (1, 2): r = np.clip((n * .6 + m * .5 + .30 * np.exp(-e / 26.) - (.80 if k == 1 else .74)) * 9, 0, 1)[..., None]; a = a * (1 - r) + np.array([92, 52, 28]) * (.7 + .6 * m[..., None]) * r
    if k == 2: a = a * .72 + np.array([190, 182, 160]) * .28
    return Image.fromarray(np.clip(a, 0, 255).astype('u1'))
if __name__ == '__main__':
    A = Image.new('RGB', (W * 4, H * 3))
    for i, f in enumerate((door, land, ship, fish, cat, guard, house, moon, bowl, light, school, lambda: Image.new('RGB', (W, H), (226, 218, 198)))): im = f(); A.paste(paint(im, i * 5, .35 if i in (0, 10) else 1.0) if i != 11 else im, (i % 4 * W, i // 4 * H))
    A.save(T + 'p_pics.webp', quality=88); S = Image.new('RGB', (2048, 2048), (120, 122, 122)); [S.paste(sign(k).resize((1925, 512), Image.LANCZOS), (0, k * 512)) for k in range(4)]; S.save(T + 'p_signs.webp', quality=88); A.resize((A.width // 3, A.height // 3)).save(R + '/build/sets/pics.jpg'); S.resize((900, 900)).save(R + '/build/sets/signs.jpg'); print('ok')
