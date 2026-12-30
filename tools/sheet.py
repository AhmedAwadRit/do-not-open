"""python tools/sheet.py OUT.jpg COLS WIDTH picture...   one contact sheet with names, for looking at many pictures at once"""
import sys, os
from PIL import Image, ImageDraw
out, c, w = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]); P = sys.argv[4:]; im = [Image.open(p).convert('RGB') for p in P]
h = max(round(w * i.height / i.width) for i in im); M = Image.new('RGB', (c * w, (len(im) + c - 1) // c * h)); d = ImageDraw.Draw(M)
for n, i in enumerate(im): t = i.resize((w, round(w * i.height / i.width)), Image.LANCZOS); M.paste(t, (n % c * w, n // c * h)); d.text((n % c * w + 6, n // c * h + 4), os.path.splitext(os.path.basename(P[n]))[0], fill=(255, 255, 0))
M.save(out, quality=88)
