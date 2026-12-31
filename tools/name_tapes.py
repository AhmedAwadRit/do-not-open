"""The name tapes on the uniforms: one picture, eight strips. The legs sheet has 0417 baked in; everybody else gets a strip of this one (cloth.gdshader, `tape`)."""
import os, sys, numpy as np
from PIL import Image, ImageDraw, ImageFont
HERE = os.path.dirname(os.path.abspath(__file__)); FONT = os.path.join(HERE, '..', 'game', 'assets', 'fonts', 'archivo.ttf')
NAMES = ['0413', '0414', '0415', '0418', '0419', '7140', 'KEITH', '']      # keep the order: person.gd counts on it
W, H = 512, 128; out = np.zeros((H * len(NAMES), W, 3), np.float32); hexc = lambda h: np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)], np.float32) / 255
for i, n in enumerate(NAMES):
    im = Image.new('L', (W, H)); f = ImageFont.truetype(FONT, int(H * .72)); f.set_variation_by_axes([100, 800]); ImageDraw.Draw(im).text((W / 2, H / 2), n, fill=255, font=f, anchor='mm'); num = np.asarray(im, np.float32) / 255
    y, x = np.mgrid[0:H, 0:W]; e = np.minimum(np.minimum(x, W - 1 - x), np.minimum(y, H - 1 - y)); st = np.exp(-((e - 7) / 1.6) ** 2) * ((x + y) % 11 < 7); th = .5 + .5 * np.sin(y * 2 * np.pi / 3.2)
    c = hexc('#1a1d28') * (1 - num[..., None]) + num[..., None] * hexc('#d9d6c8') * (.8 + .2 * th)[..., None]; out[i * H:(i + 1) * H] = c * (1 - .4 * st[..., None])
Image.fromarray((out.clip(0, 1) * 255 + .5).astype(np.uint8)).save(sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, '..', 'game', 'assets', 'models', 'people', 'tapes.png'))
