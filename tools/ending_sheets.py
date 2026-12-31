"""One sheet for every six endings: number and title on the left, then reveal, key moment, peak and last picture. These give everything away.
python tools/ending_sheets.py FOLDER     FOLDER as tools/review.sh leaves it (build/review/NAME). Writes docs/production/img/endings/001-006.jpg ..."""
import csv, os, sys, textwrap
from PIL import Image, ImageDraw, ImageFont
D = sys.argv[1]; O = 'docs/production/img/endings'; os.makedirs(O, exist_ok=True); W, H, L, G = 480, 270, 210, 6
rows = list(csv.DictReader(open('docs/production/ENDING_COVERAGE.csv', encoding='utf8'))); f1 = ImageFont.truetype('game/assets/fonts/plex.ttf', 20); f2 = ImageFont.truetype('game/assets/fonts/plex.ttf', 34); missing = []
for a in range(0, len(rows), 6):
    part = rows[a:a + 6]; o = Image.new('RGB', (L + 4 * (W + G), len(part) * (H + G) + 30), (16, 17, 18)); d = ImageDraw.Draw(o)
    for k, t in enumerate(['reveal', 'key', 'peak', 'last']): d.text((L + k * (W + G) + 4, 4), t, font=f1, fill=(150, 155, 158))
    for j, r in enumerate(part):
        y = 30 + j * (H + G); d.text((14, y + 14), r['number'], font=f2, fill=(214, 84, 66)); d.multiline_text((14, y + 62), '\n'.join(textwrap.wrap(r['title'], 17)), font=f1, fill=(226, 226, 220), spacing=6)
        for k, m in enumerate(['1_reveal', '2_key', '3_peak', '4_resolve']):
            p = f"{D}/{r['id']}_{m}.jpg"
            if os.path.exists(p): o.paste(Image.open(p).convert('RGB').resize((W, H), Image.LANCZOS), (L + k * (W + G), y))
            else: missing.append(r['id'] + ' ' + m)
    o.save('%s/%s-%s.jpg' % (O, part[0]['number'], part[-1]['number']), quality=82, optimize=True, progressive=True)
print(len(rows), 'endings,', len(missing), 'pictures missing', missing[:12])
