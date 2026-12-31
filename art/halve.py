# python art/halve.py MODEL...   4096 sheets of these models to 2048: colour averaged in linear light, normals made unit length again.
# The room is baked at four times the size its source asks for (BAKE_SCALE=4) and halved here: smoother edges, and the margins round the islands cost half as much.
import sys, numpy as np
from PIL import Image
Image.MAX_IMAGE_PIXELS = None
half = lambda a: a.reshape(a.shape[0] // 2, 2, a.shape[1] // 2, 2, a.shape[2]).mean((1, 3))
for m in sys.argv[1:]:
    for k in ('col', 'orm', 'nrm'):
        p = f'game/assets/tex/{m}_{k}.png'; im = Image.open(p); mode = im.mode; assert mode in ('RGB', 'RGBA'), mode
        if im.size != (4096, 4096): print(p, im.size, 'left alone'); continue
        a = np.asarray(im, np.float32) / 255
        if k == 'col':
            c = a[..., :3]; a = a.copy(); a[..., :3] = np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4)
        b = half(a)
        if k == 'col': c = b[..., :3]; b[..., :3] = np.where(c <= .0031308, c * 12.92, 1.055 * np.maximum(c, 1e-9) ** (1 / 2.4) - .055)
        if k == 'nrm': n = b[..., :3] * 2 - 1; l = np.linalg.norm(n, axis=2, keepdims=True); b[..., :3] = np.where(l > .2, n / np.maximum(l, 1e-6), n) * .5 + .5
        Image.fromarray((b.clip(0, 1) * 255 + .5).astype(np.uint8), mode).save(p, optimize=True); print(p, mode, '2048')
