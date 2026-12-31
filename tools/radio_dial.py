"""Draws the scale of the radio's dial: game/assets/tex/radio_dial.png (left half of the brightness: what the lamp behind it lights). The needle stands at 0.5 + (f - 98) / 20 * 0.9 of the width (room.gd)."""
from PIL import Image, ImageDraw, ImageFont
W, H = 2048, 208; o = Image.new('L', (W, H), 26); d = ImageDraw.Draw(o); x = lambda f: (0.5 + (f - 98) / 20 * 0.9) * W
f = ImageFont.truetype('game/assets/fonts/plex.ttf', 62); s = ImageFont.truetype('game/assets/fonts/plex.ttf', 40)
for i in range(H): d.line((0, i, W, i), fill=int(20 + 16 * (1 - abs(i / H - .5) * 2)))
for k in range(88 * 2, 108 * 2 + 1):
    q = k / 2; d.line((x(q), 98 - (26 if q % 4 == 0 else 17 if q % 1 == 0 else 9), x(q), 98), fill=235, width=5 if q % 4 == 0 else 3)
for q in range(88, 109, 4): d.text((x(q), 36), str(q), font=f, fill=255, anchor='mm')
d.line((x(88), 104, x(108), 104), fill=150, width=3)
for i, t in enumerate(['530', '600', '700', '900', '1200', '1600']): q = 88 + i * 4; d.line((x(q), 110, x(q), 132), fill=200, width=4); d.text((x(q), 166), t, font=s, fill=205, anchor='mm')
d.text((x(90), 36), 'FM', font=s, fill=225, anchor='mm'); d.text((x(106), 36), 'MHz', font=s, fill=225, anchor='mm'); d.text((x(90), 166), 'AM', font=s, fill=190, anchor='mm'); d.text((x(106), 166), 'kHz', font=s, fill=190, anchor='mm')
o.convert('RGB').resize((W // 2, H // 2), Image.LANCZOS).save('game/assets/tex/radio_dial.png')
