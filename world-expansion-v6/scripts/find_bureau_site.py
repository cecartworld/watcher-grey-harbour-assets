"""Pick an open shingle-beach spot for THE BUREAU OF SAND: clear of the 8 reserved spots, every v5 townsfolk route,
the meeting spots, the v4 beach booth and the collider boxes; flat-ish; above the waterline."""
import json, math
w = json.load(open('../world-expansion-v4/work/walkmap.json')); g = w['grid']
R = json.load(open('routes_v5.json'))
routes = [r['points_blender'] for r in R['routes']]
def seg_d(px, py, x1, y1, x2, y2):
    dx, dy = x2 - x1, y2 - y1; L = dx * dx + dy * dy
    t = 0 if L == 0 else max(0, min(1, ((px - x1) * dx + (py - y1) * dy) / L))
    return math.hypot(px - (x1 + t * dx), py - (y1 + t * dy))
def route_d(x, y): return min(seg_d(x, y, p[0], p[1], q[0], q[1]) for r in routes for p, q in zip(r, r[1:]))
RES = [('plaza', lambda x, y: math.hypot(x, y + 24) < 5), ('stair_alley', lambda x, y: -9.5 < x < -5 and -42 < y < -28),
       ('net_alley', lambda x, y: -21 < x < -18.5 and -42 < y < -28), ('water_steps', lambda x, y: -8.4 < x < -4.8 and -16 < y < -12.7),
       ('beach_waterline', lambda x, y: 22 < x < 34 and -21 < y < -17), ('boathouse_interior', lambda x, y: -45 < x < -39 and -16 < y < -4),
       ('lookout', lambda x, y: math.hypot(x, y + 53) < 3.5)]   # 8 = stair landings (cliff, far from the beach)
def res_d(x, y, m=2.0):
    return [n for n, f in RES if any(f(x + dx, y + dy) for dx in (-m, 0, m) for dy in (-m, 0, m))]
BOOTH = (39.7, -25.3); MEET = [tuple(m['center_blender'][:2]) for m in R['meeting_spots']]
def h(x, y):
    i = round((x - g['x0']) / g['s']); j = round((y - g['y0']) / g['s'])
    if 0 <= i < g['nx'] and 0 <= j < g['ny']: return g['h'][j][i], g['who'][j][i]
    return None, None
def box_d(x, y):
    d = 99
    for b in w['boxes']:
        if b.get('ground'): continue
        mn, mx = b['mn'], b['mx']
        dx = max(mn[0] - x, 0, x - mx[0]); dy = max(mn[1] - y, 0, y - mx[1]); d = min(d, math.hypot(dx, dy))
    return d
cands = []
for xi in range(40, 121):
    for yi in range(-90, -33):
        x, y = xi * 0.5, yi * 0.5
        hh, who = h(x, y)
        if hh is None or who is None or 'Land' not in str(who) or hh < -1.2 or hh > 0.6: continue
        hs = [h(x + dx, y + dy)[0] for dx in (-1, 0, 1) for dy in (-1, 0, 1)]
        if any(v is None for v in hs): continue
        slope = max(hs) - min(hs)
        if slope > 0.35 or res_d(x, y): continue
        rd = route_d(x, y); bd = math.hypot(x - BOOTH[0], y - BOOTH[1]); md = min(math.hypot(x - a, y - b) for a, b in MEET); od = box_d(x, y)
        if rd < 3.0 or bd < 6.0 or md < 5.0 or od < 2.0: continue
        cands.append((round(min(rd, od * 1.5, bd / 2, md / 2), 2), x, y, round(hh, 3), round(slope, 3), round(rd, 2), round(od, 2), round(bd, 2), round(md, 2)))
cands.sort(reverse=True)
print('n', len(cands)); [print(c) for c in cands[:25]]
json.dump(cands[:50], open('work/bureau_sites.json', 'w'))
