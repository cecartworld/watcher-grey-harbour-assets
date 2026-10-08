"""annotate a render_topdown.py image: arrows = the way each seat FACES (from the seat centre), labels = node names.
python3 annotate_topdown.py raw.png out.png title seats.json   (seats.json: [{name, x, z, fx, fz, col?}])"""
import sys, json
from PIL import Image, ImageDraw, ImageFont
raw, out, title, sj = sys.argv[1:5]
M = json.load(open(raw[:-4] + '.json')); S = json.load(open(sj))
im = Image.open(raw).convert('RGB'); d = ImageDraw.Draw(im)
F = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 15); FT = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 22)
P = lambda x, z: (M['ox'] + x * M['s'], M['oy'] + z * M['s'])
for e in S:
    c = tuple(e.get('col', (40, 230, 90))); x, z = e['x'], e['z']; L = e.get('len', 0.42)
    a = P(x, z); b = P(x + e['fx'] * L, z + e['fz'] * L)
    d.ellipse((a[0] - 5, a[1] - 5, a[0] + 5, a[1] + 5), fill=c); d.line((a, b), fill=c, width=4)
    import math
    ang = math.atan2(b[1] - a[1], b[0] - a[0])
    for s_ in (2.6, -2.6): d.line((b, (b[0] + 13 * math.cos(ang + s_), b[1] + 13 * math.sin(ang + s_))), fill=c, width=4)
    t = e['name'].replace('INT_TAVERN_', '').replace('INT_TIMES_', '').replace('EVENT_MeatClown_', 'EV_')
    d.text((a[0] + 7, a[1] + 4), t, font=F, fill=(255, 255, 255), stroke_width=3, stroke_fill=(0, 0, 0))
d.text((12, 8), title, font=FT, fill=(255, 255, 255), stroke_width=3, stroke_fill=(0, 0, 0))
d.text((12, im.height - 30), 'top-down, front wall at top (Godot -Z up, +X right); arrows = the way each seat faces', font=F, fill=(230, 230, 230), stroke_width=3, stroke_fill=(0, 0, 0))
im.save(out); print('ANNOT', out)
