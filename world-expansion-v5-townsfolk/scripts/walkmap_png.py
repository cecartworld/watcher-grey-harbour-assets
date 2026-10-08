"""Draw work/walkmap.json (+ optional routes json) as a top-down PNG for route planning.  python3 walkmap_png.py walkmap.json out.png [routes.json] [x0 x1 y0 y1]"""
import json, sys
from PIL import Image, ImageDraw
d = json.load(open(sys.argv[1])); g = d['grid']
routes = json.load(open(sys.argv[3]))['routes'] if len(sys.argv) > 3 and sys.argv[3] != '-' else []
X0, X1, Y0, Y1 = (float(a) for a in sys.argv[4:8]) if len(sys.argv) > 7 else (g['x0'], g['x0'] + g['s'] * (g['nx'] - 1), g['y0'], g['y0'] + g['s'] * (g['ny'] - 1))
P = max(6, int(1100 / (X1 - X0)))
W, H = int((X1 - X0) * P), int((Y1 - Y0) * P)
im = Image.new('RGB', (W, H), (20, 30, 60)); dr = ImageDraw.Draw(im)
def px(x, y): return ((x - X0) * P, (Y1 - y) * P)
for j in range(g['ny']):
    for i in range(g['nx']):
        h = g['h'][j][i]; x = g['x0'] + i * g['s']; y = g['y0'] + j * g['s']
        if h < -8: continue
        c = int(max(0, min(255, 90 + h * 12)))
        a, b = px(x - g['s'] / 2, y + g['s'] / 2); a2, b2 = px(x + g['s'] / 2, y - g['s'] / 2)
        dr.rectangle([a, b, a2, b2], fill=(c, c, int(c * 0.9)))
for bx in d['boxes']:
    hull = bx['hull'] or [(bx['mn'][0], bx['mn'][1]), (bx['mx'][0], bx['mn'][1]), (bx['mx'][0], bx['mx'][1]), (bx['mn'][0], bx['mx'][1])]
    pts = [px(*p) for p in hull]
    if bx['ground']: dr.polygon(pts, outline=(60, 160, 60))
    else: dr.polygon(pts, fill=(170, 40, 40), outline=(255, 90, 90))
# reserved spots
RES = [('plaza', 'c', 0, -24, 5), ('stairAlley', 'r', -9.5, -42, -5, -28), ('netAlley', 'r', -21, -42, -18.5, -28), ('waterSteps', 'r', -8.4, -16, -4.8, -12.7),
       ('beachWL', 'r', 22, -21, 34, -17), ('lookout', 'c', 0, -53, 3)]
for r in RES:
    if r[1] == 'c':
        a, b = px(r[2] - r[4], r[3] + r[4]); a2, b2 = px(r[2] + r[4], r[3] - r[4]); dr.ellipse([a, b, a2, b2], outline=(255, 220, 0), width=2)
    else:
        a, b = px(r[2], r[5]); a2, b2 = px(r[4], r[3]); dr.rectangle([a, b, a2, b2], outline=(255, 220, 0), width=2)
for gx in range(int(X0) // 5 * 5, int(X1) + 1, 5):
    dr.line([px(gx, Y0), px(gx, Y1)], fill=(80, 80, 120)); dr.text(px(gx + 0.2, Y1 - 0.3), str(gx), fill=(255, 255, 255))
for gy in range(int(Y0) // 5 * 5, int(Y1) + 1, 5):
    dr.line([px(X0, gy), px(X1, gy)], fill=(80, 80, 120)); dr.text(px(X0 + 0.2, gy + 0.9), str(gy), fill=(255, 255, 255))
COLS = [(0, 255, 255), (255, 0, 255), (255, 160, 0), (0, 255, 0), (120, 160, 255), (255, 255, 255), (255, 120, 120), (180, 255, 120)]
for k, r in enumerate(routes):
    pts = [px(p[0], p[1]) for p in r['points_blender']]
    if r.get('loop'): pts.append(pts[0])
    dr.line(pts, fill=COLS[k % len(COLS)], width=2)
    for p in pts: dr.ellipse([p[0] - 3, p[1] - 3, p[0] + 3, p[1] + 3], outline=COLS[k % len(COLS)])
    dr.text((pts[0][0] + 4, pts[0][1] - 12), r['id'], fill=COLS[k % len(COLS)])
im.save(sys.argv[2]); print("PNG", W, H)
