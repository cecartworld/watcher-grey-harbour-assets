"""Plan townsfolk walking routes on the v4 walk map (work/walkmap.json, dumped from the colliders by dump_walkmap.py).
A* on a 0.25 m grid with body clearance, slope/step limits and a cost penalty inside the reserved character spots
(routes may pass through, never pause there), then line-of-sight simplification.  Writes work/routes_planned.json.
python3 plan_routes.py"""
import json, math, heapq, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(HERE)
W = json.load(open(os.path.join(ROOT, 'work/walkmap.json'))); g = W['grid']
BB = json.load(open(os.path.join(ROOT, 'work/bbox_v3.json')))
H = np.array(g['h']); X0, Y0, S = g['x0'], g['y0'], g['s']
WHO = g['who']
def who(x, y):
    i = min(max(int(round((x - X0) / S)), 0), g['nx'] - 1); j = min(max(int(round((y - Y0) / S)), 0), g['ny'] - 1)
    return WHO[j][i]
RAMPS = ('CliffStair', 'BeachStepBridge', 'WaterSteps', 'StairTopRamp', 'BeachBoardwalk')
def hgt(x, y):
    i = min(max(int(round((x - X0) / S)), 0), g['nx'] - 1); j = min(max(int(round((y - Y0) / S)), 0), g['ny'] - 1)
    return H[j, i]
# ---- blockers: collider hulls (non-ground) + pier props as main.gd sees them (aabb * 0.9 in xz)
blk = []
for b in W['boxes']:
    if b['ground'] or b['name'].startswith('COL_Land'): continue
    hull = b['hull'] or [(b['mn'][0], b['mn'][1]), (b['mx'][0], b['mn'][1]), (b['mx'][0], b['mx'][1]), (b['mn'][0], b['mx'][1])]
    blk.append((b['name'], hull, b['zmin'], b['zmax'], 0.42))
for k, v in BB.items():
    if v['t'] != 'MESH' or not (k.startswith('PF_') or k == 'TelephoneBooth' or k.startswith('PierThing')): continue
    cx, cy = (v['mn'][0] + v['mx'][0]) / 2, (v['mn'][1] + v['mx'][1]) / 2
    if abs(cx) < 1.7 and -16 < cy < 46 and v['mn'][2] < 0.6 and v['mx'][2] > 0.1:
        hx, hy = (v['mx'][0] - v['mn'][0]) * 0.45, (v['mx'][1] - v['mn'][1]) * 0.45
        blk.append((k, [(cx - hx, cy - hy), (cx + hx, cy - hy), (cx + hx, cy + hy), (cx - hx, cy + hy)], v['mn'][2], v['mx'][2], 0.24))
def seg_d(px, py, ax, ay, bx, by):
    dx, dy = bx - ax, by - ay; L = dx * dx + dy * dy
    t = 0 if L == 0 else max(0, min(1, ((px - ax) * dx + (py - ay) * dy) / L))
    return math.hypot(px - ax - t * dx, py - ay - t * dy)
def inside(px, py, poly):
    c = False; n = len(poly)
    for i in range(n):
        (x1, y1), (x2, y2) = poly[i], poly[(i + 1) % n]
        if (y1 > py) != (y2 > py) and px < (x2 - x1) * (py - y1) / (y2 - y1 + 1e-12) + x1: c = not c
    return c
BLK_BB = [(min(p[0] for p in poly) - r - 0.3, max(p[0] for p in poly) + r + 0.3, min(p[1] for p in poly) - r - 0.3, max(p[1] for p in poly) + r + 0.3) for nm, poly, z0, z1, r in blk]
def blocked(x, y, h, extra=0.0):
    for (bx0, bx1, by0, by1), (nm, poly, z0, z1, r) in zip(BLK_BB, blk):
        if x < bx0 or x > bx1 or y < by0 or y > by1: continue
        if z1 < h + 0.25 or z0 > h + 1.8: continue
        if inside(x, y, poly): return nm
        rr = r + extra
        if min(seg_d(x, y, *poly[i], *poly[(i + 1) % len(poly)]) for i in range(len(poly))) < rr: return nm
    return None
RES = [('plaza', lambda x, y: math.hypot(x, y + 24) < 5), ('stair_alley', lambda x, y: -9.5 < x < -5 and -42 < y < -28),
       ('net_alley', lambda x, y: -21 < x < -18.5 and -42 < y < -28), ('water_steps', lambda x, y: -8.4 < x < -4.8 and -16 < y < -12.7),
       ('beach_waterline', lambda x, y: 22 < x < 34 and -21 < y < -17), ('boathouse_interior', lambda x, y: -45 < x < -39 and -16 < y < -4),
       ('lookout', lambda x, y: math.hypot(x, y + 53) < 3.5)]
def reserved(x, y): return [n for n, f in RES if f(x, y)]
# ---- fine grid
R = 0.25; FX0, FX1, FY0, FY1 = -48.0, 47.0, -58.0, 46.0
NX, NY = int((FX1 - FX0) / R) + 1, int((FY1 - FY0) / R) + 1
WATER = -1.62
HF = np.zeros((NX, NY)); OK = np.zeros((NX, NY), bool); RS = np.zeros((NX, NY), bool); RP = np.zeros((NX, NY), bool)
for i in range(NX):
    x = FX0 + i * R
    for j in range(NY):
        y = FY0 + j * R; h = hgt(x, y); HF[i, j] = h
        OK[i, j] = (h >= WATER) and h > -8 and blocked(x, y, h) is None
        RS[i, j] = bool(reserved(x, y)); RP[i, j] = any(k in who(x, y) for k in RAMPS)
def ok(i, j): return 0 <= i < NX and 0 <= j < NY and OK[i, j]
# connected components (8-neighbour, step limit) so unreachable goals fail fast
COMP = -np.ones((NX, NY), int); nc = 0
from collections import deque
for i0 in range(NX):
    for j0 in range(NY):
        if not OK[i0, j0] or COMP[i0, j0] >= 0: continue
        q = deque([(i0, j0)]); COMP[i0, j0] = nc
        while q:
            i, j = q.popleft()
            for di in (-1, 0, 1):
                for dj in (-1, 0, 1):
                    a, b = i + di, j + dj
                    if (di or dj) and ok(a, b) and COMP[a, b] < 0 and abs(HF[a, b] - HF[i, j]) <= (0.45 if RP[a, b] or RP[i, j] else 0.21):
                        COMP[a, b] = nc; q.append((a, b))
        nc += 1
print("COMPONENTS", nc)
def cell(x, y): return int(round((x - FX0) / R)), int(round((y - FY0) / R))
def xy(i, j): return FX0 + i * R, FY0 + j * R
def astar(a, b):
    sa, sb = cell(*a), cell(*b)
    if not ok(*sa): raise SystemExit("start blocked %s %s" % (a, blocked(a[0], a[1], hgt(*a))))
    if not ok(*sb): raise SystemExit("goal blocked %s %s" % (b, blocked(b[0], b[1], hgt(*b))))
    if COMP[sa] != COMP[sb]: raise SystemExit("unreachable %s (comp %d) -> %s (comp %d)" % (a, COMP[sa], b, COMP[sb]))
    openq = [(0, sa)]; gc = {sa: 0}; par = {}
    while openq:
        _, c = heapq.heappop(openq)
        if c == sb: break
        hc = HF[c]
        for di in (-1, 0, 1):
            for dj in (-1, 0, 1):
                if not di and not dj: continue
                n = (c[0] + di, c[1] + dj)
                if not ok(*n): continue
                hn = HF[n]; step = (1.41421 if di and dj else 1.0) * R
                if abs(hn - hc) > (0.45 if RP[n] or RP[c] else 0.21): continue
                cost = step * (4.0 if RS[n] else 1.0) * (1 + 0.6 * abs(hn - hc) / step)
                ng = gc[c] + cost
                if ng < gc.get(n, 1e18):
                    gc[n] = ng; par[n] = c
                    heapq.heappush(openq, (ng + math.hypot(sb[0] - n[0], sb[1] - n[1]) * R, n))
    if sb not in par: raise SystemExit("no path %s -> %s" % (a, b))
    p = [sb]
    while p[-1] != sa: p.append(par[p[-1]])
    return [xy(*c) for c in reversed(p)]
def los(a, b):
    n = max(2, int(math.hypot(b[0] - a[0], b[1] - a[1]) / 0.1))
    prev = hgt(*a)
    for k in range(n + 1):
        x = a[0] + (b[0] - a[0]) * k / n; y = a[1] + (b[1] - a[1]) * k / n; h = hgt(x, y)
        lim = 0.45 if any(k in who(x, y) for k in RAMPS) else 0.3
        if h < WATER or blocked(x, y, h, extra=0.05) or abs(h - prev) > lim: return False
        prev = h
    return True
def simplify(pts):
    out = [pts[0]]; i = 0
    while i < len(pts) - 1:
        j = i + 1
        while j + 1 < len(pts) and los(pts[i], pts[j + 1]): j += 1
        out.append(pts[j]); i = j
    return out
def densify(pts, step=2.0):
    """re-sample so every leg <= step and carries its own ground height (Godot snaps anyway)"""
    out = []
    for a, b in zip(pts[:-1], pts[1:]):
        L = math.hypot(b[0] - a[0], b[1] - a[1]); n = max(1, int(math.ceil(L / step)))
        for k in range(n): out.append((a[0] + (b[0] - a[0]) * k / n, a[1] + (b[1] - a[1]) * k / n))
    out.append(pts[-1]); return out
# ---- routes: goals the walker passes (A* links them); loop=True closes back to the first goal
ROUTES = [
    dict(id='beach_shore', loop=True, kind='beach', goals=[(27.0, -31.8), (30.0, -27.8), (29.8, -23.4), (38.0, -22.8), (44.3, -23.8), (45.4, -27.6), (39.5, -29.6), (33.5, -32.2)],
         pause=[(3, 4.0), (5, 3.0)], note='shingle beach loop: between the net sheds, along the tide line past the new drowned booth, back by the bench'),
    dict(id='beach_quay_link', loop=False, kind='beach+quay', goals=[(13.5, -21.6), (18.0, -27.5), (18.2, -33.2), (23.0, -33.0), (24.0, -31.2), (35.0, -32.3), (38.6, -30.0)],
         pause=[(6, 5.0)], note='quay -> beach step-bridge -> beach boardwalk -> bench; walks back the same way'),
    dict(id='beach_children', loop=True, kind='beach', goals=[(29.6, -22.4), (34.6, -22.1), (35.4, -24.8), (30.0, -24.6)],
         pause=[], note='small loop just above the tide line between the net sheds (children)'),
    dict(id='pier_stroll', loop=False, kind='pier', manual=[(0.1, -17.6), (0.0, -15.0), (0.05, -9.0), (-0.1, -6.6), (-0.3, -5.6), (-0.3, -3.0), (0.22, -0.6), (0.22, 1.0),
         (0.22, 4.5), (0.1, 6.5), (0.25, 9.0), (0.1, 12.0), (0.2, 17.0)], pause=[(12, 6.0)],
         note='pier deck out to y=17 (stops 4 m short of the Watcher/PierThing at y~21) and back; threads x~0.22 between the booth and the net rack'),
    dict(id='quay_front', loop=False, kind='quay', goals=[(-33.0, -21.4), (-12.0, -21.6), (12.0, -21.6), (16.5, -22.0)], pause=[(0, 4.0), (3, 4.0)],
         note='quay street in front of the town row; crosses the plaza edge (passing only)'),
    dict(id='boathouse_walk', loop=False, kind='jetty', goals=[(-30.0, -20.6), (-43.0, -19.6), (-45.0, -15.4), (-45.0, -4.8)], pause=[(0, 4.0)],
         note='west quay -> boathouse east walkway (a jetty over the water) to its end and back; passes the boathouse spot without stopping'),
    dict(id='cliff_stairs', loop=False, kind='stairs', goals=[(-3.0, -21.8), (-5.6, -31.0), (-13.3, -43.2), (-7.1, -43.7), (-12.9, -45.1), (-7.1, -48.5), (-5.6, -52.8)],
         pause=[(6, 6.0)], note='quay -> Stair Alley -> cliff stairs (3 flights) -> cliff top east of the lookout; UNVERIFIED in Godot: depends on the stair ramps'),
]
out = {'routes': []}
for r in ROUTES:
    if 'manual' in r:
        pts = r['manual']
        bad = [(p, blocked(p[0], p[1], hgt(*p), extra=-0.18)) for p in pts if blocked(p[0], p[1], hgt(*p), extra=-0.18)]
        legs = [los(a, b) for a, b in zip(pts[:-1], pts[1:])]
        print(r['id'], 'manual; blocked pts', bad, 'legs los', legs)
        wp = densify(pts, 2.5)
    else:
        try:
            wp = []
            gl = r['goals'] + ([r['goals'][0]] if r['loop'] else [])
            for a, b in zip(gl[:-1], gl[1:]):              # simplify per leg so every goal is really visited
                seg = densify(simplify(astar(a, b)), 2.5); wp += seg if not wp else seg[1:]
            if r['loop']: wp = wp[:-1]
        except SystemExit as e:
            print("ROUTE FAIL", r['id'], e); continue
    # waypoints on stairs / landings / ramps: keep them >= 0.2 m inside that collider's footprint (grid snapping can
    # leave a corner point hanging just off a flight)
    GH = {b['name']: b['hull'] for b in W['boxes'] if b['ground'] and b['hull'] and not b['name'].startswith('COL_Land')}
    def inset_ok(x, y, hull):
        return inside(x, y, hull) and min(seg_d(x, y, *hull[i], *hull[(i + 1) % len(hull)]) for i in range(len(hull))) >= 0.2
    fixed = []
    for x, y in wp:
        w_ = who(x, y)
        if w_ in GH and any(k in w_ for k in RAMPS + ('StairLanding',)):
            hull = GH[w_]; cx = sum(q[0] for q in hull) / len(hull); cy = sum(q[1] for q in hull) / len(hull)
            for _ in range(20):
                if inset_ok(x, y, hull): break
                x, y = x + (cx - x) * 0.15, y + (cy - y) * 0.15
        fixed.append((x, y))
    wp = fixed
    pts3 = [(round(x, 2), round(y, 2), round(float(hgt(x, y)), 2)) for x, y in wp]
    L = sum(math.dist(a[:2], b[:2]) for a, b in zip(pts3[:-1] + ([pts3[-1]] if r['loop'] else []), pts3[1:] + ([pts3[0]] if r['loop'] else [])))
    res = sorted(set(n for p in pts3 for n in reserved(p[0], p[1])))
    out['routes'].append(dict(id=r['id'], loop=r['loop'], kind=r['kind'], note=r['note'], points_blender=pts3, length_m=round(L, 1),
                              passes_reserved=res, goals=r.get('goals', r.get('manual')), pause_goals=r['pause']))
    print("ROUTE %-16s pts %3d len %6.1f reserved %s" % (r['id'], len(pts3), L, res))
json.dump(out, open(os.path.join(ROOT, 'work/routes_planned.json'), 'w'), indent=1)
np.save(os.path.join(ROOT, 'work/route_comp.npy'), COMP)
