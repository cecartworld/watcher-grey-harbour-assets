"""Grey Harbour v6: gull_spots.json from ray casts on harbour-world-v6.blend (run headless in Blender).
Godot coordinates (x, y, z) = Blender (x, z, -y). Landing spots are measured surfaces; sky paths are checked for clearance."""
import bpy, json, math, os, random
from mathutils import Vector
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sc = bpy.context.scene; dg = bpy.context.evaluated_depsgraph_get()
SKIP = ('COL_', 'GroundMist', 'Gull', 'PierThing', 'Fog', 'Mist')
def cast(o, d, maxd=1e4):
    o = Vector(o); d = Vector(d).normalized(); travelled = 0.0
    for _ in range(12):
        hit, loc, n, i, ob, m = sc.ray_cast(dg, o, d, distance=maxd - travelled)
        if not hit: return None
        if ob.hide_render or any(ob.name.startswith(s) or s in ob.name for s in SKIP):
            travelled += (loc - o).length + 0.01; o = loc + d * 0.01; continue
        return dict(z=loc.z, loc=loc, n=n, ob=ob.name, mat=(ob.active_material.name if ob.active_material else ''))
    return None
def down(x, y, z0=40.0): return cast((x, y, z0), (0, 0, -1))
def G(v): return [round(v[0], 3), round(v[2], 3), round(-v[1], 3)]
spots = []; food = []
# 1) pier rail posts (top ~1.03) - scan along both rails
for s in (1, -1):
    y = -15.0; last = -99
    while y < 46.0:
        h = down(s * 1.415, y, 5.0)
        if h and 0.95 < h['z'] < 1.3 and y - last > 5.5 and h['n'].z > 0.8:
            # centre on the post: walk forward while still on the top
            y0 = y
            while True:
                h2 = down(s * 1.415, y + 0.05, 5.0)
                if not (h2 and abs(h2['z'] - h['z']) < 0.02): break
                y += 0.05
            yc = (y0 + y) / 2; hc = down(s * 1.415, yc, 5.0)
            spots.append(dict(id='rail_%s_%d' % ('E' if s > 0 else 'W', len([p for p in spots if p['kind'] == 'rail_post'])),
                              kind='rail_post', pos=G((s * 1.415, yc, hc['z'])), walkable=False, surface=hc['ob'])); last = yc
        y += 0.1
# 2) pier deck: open boards away from props
for y in range(-12, 45, 5):
    for x in (-0.65, 0.55):
        h = down(x, y + 0.5, 6.0)
        if h and abs(h['z']) < 0.05 and h['ob'].startswith('PierDeck'):
            clear = all((lambda q: q and abs(q['z']) < 0.05)(down(x + dx, y + 0.5 + dy, 6.0)) for dx in (-0.4, 0.4) for dy in (-0.6, 0.6))
            if clear: spots.append(dict(id='deck_%d' % len([p for p in spots if p['kind'] == 'deck']), kind='deck',
                                        pos=G((x, y + 0.5, h['z'])), walkable=True, walk_radius=1.2, surface=h['ob']))
# 3) beach (sand / shingle above the tide line, gentle slope, clear of nets/sheds/booth)
random.seed(6)
cand = [(x + random.uniform(-1, 1), y + random.uniform(-1, 1)) for x in range(23, 47, 3) for y in range(-38, -18, 3)]
for x, y in cand:
    h = down(x, y)
    if not h or h['z'] < -1.55 or h['z'] > 0.4 or h['n'].z < 0.93: continue
    if not (h['ob'].startswith('EXP_Land') or 'Shingle' in h['ob'] or 'Sand' in h['mat'] or 'Shingle' in h['mat']): continue
    if math.hypot(x - 39.7, y + 25.3) < 3.5 or math.hypot(x - 46.8, y + 32.6) < 6.0: continue   # booth / Bureau of Sand
    ok = True
    for dx, dy in ((1.2, 0), (-1.2, 0), (0, 1.2), (0, -1.2)):
        q = down(x + dx, y + dy)
        if not q or abs(q['z'] - h['z']) > 0.35 or q['ob'] != h['ob'] and not ('Shingle' in q['ob'] or q['ob'].startswith('EXP_Land')): ok = False
    if ok and all(math.dist(G((x, y, h['z'])), p['pos']) > 3.0 for p in spots if p['kind'] == 'beach'):
        spots.append(dict(id='beach_%d' % len([p for p in spots if p['kind'] == 'beach']), kind='beach', pos=G((x, y, h['z'])),
                          walkable=True, walk_radius=2.0, surface=h['ob']))
# 4) sea-wall coping on the quay edge (perch, not walk). v6.1: the v6 scan took the first (seaward-edge) sample of the
#    highest block, so a gull's body hung over a lower stone (it 'floated' 0.26-0.42 m over the visible top). Now: search
#    x +-0.6 / y -17.6..-16.0 for the HIGHEST flat stone top that carries the whole gull footprint (0.30 x 0.20 m, 9
#    samples within 2.5 cm, normal z > 0.93) and take its centre; mark it snap_ground=false (the quay collider top is a flat
#    0.85, above every coping stone, so a ray-snap would lift the gull off the stone).
FOOT = [(dx, dy) for dx in (-0.15, 0.0, 0.15) for dy in (-0.1, 0.0, 0.1)]
for x in (-28, -22, -16, -12, 8, 12, 18):
    best = None
    for ix in range(-14, 15):
        for iy in range(0, 33):
            cx, cy = x + ix * 0.07, -17.6 + iy * 0.05
            hs = [down(cx + dx, cy + dy) for dx, dy in FOOT]
            if not all(h and 'SeaWall' in h['ob'] and h['n'].z > 0.93 for h in hs): continue
            zs = [h['z'] for h in hs]
            if max(zs) - min(zs) > 0.025: continue
            sc_ = (round(max(zs), 2), -abs(ix))          # highest flat top, then nearest the nominal x
            if best is None or sc_ > best[0]: best = (sc_, cx, cy, max(zs), hs[4]['ob'], max(zs) - min(zs))
    if best: spots.append(dict(id='seawall_%d' % len([p for p in spots if p['kind'] == 'seawall']), kind='seawall',
                               pos=G((best[1], best[2], best[3])), walkable=False, snap_ground=False, surface=best[4],
                               footprint_flatness_m=round(best[5], 4), surface_ref='visual stone top (PF_SeaWall_*), not the collider'))
# 5) food: a few scraps on the deck and beach, beside landing spots
TYPES = ['Food_FishBit', 'Food_BreadCrust', 'Food_FishHead', 'Food_BreadCrustSmall']
ground = [p for p in spots if p['walkable']]
random.seed(11)
for i, p in enumerate(random.sample(ground, min(8, len(ground)))):
    bx, bz = p['pos'][0], p['pos'][2]
    for _ in range(20):
        ang = random.uniform(0, 2 * math.pi); r = random.uniform(0.6, 1.4)
        fx, fz = bx + r * math.cos(ang), bz + r * math.sin(ang)
        if p['kind'] == 'deck': fx = max(-1.05, min(1.05, fx))
        h = down(fx, -fz)
        if h and abs(h['z'] - p['pos'][1]) < 0.3 and h['n'].z > 0.9:
            food.append(dict(id='food_%d' % i, type=TYPES[i % len(TYPES)], pos=G((fx, -fz, h['z'])), yaw_deg=round(random.uniform(0, 360), 1),
                             near_spot=p['id'], respawn_s=[45, 120])); break
# 6) sky: spawn ring, fly-through paths, circle centres (Godot coords), clearance-checked against the world
def seg_clear(a, b):
    A = Vector((a[0], -a[2], a[1])); B = Vector((b[0], -b[2], b[1])); d = B - A
    h = cast(A, d, d.length)
    return h is None
spawn = []
for k in range(12):
    ang = 2 * math.pi * k / 12; r = 85
    z = -12 + r * math.sin(ang)   # the south (z > 0) is land with 13-14 m cliffs: spawn / exit high there
    spawn.append([round(5 + r * math.cos(ang), 1), (14 + 6 * (k % 3)) if z < -5 else (26 + 2 * (k % 3)), round(z, 1)])
circles = [dict(id='pier_end', centre=[-3, 11, -40], radius=6, height=[8, 14]), dict(id='pier_mid', centre=[0, 9, -12], radius=7, height=[7, 12]),
           dict(id='beach', centre=[34, 10, 28], radius=8, height=[7, 13]), dict(id='quay', centre=[-4, 15, 22], radius=9, height=[13, 18]),
           dict(id='harbour', centre=[-14, 12, -6], radius=14, height=[9, 16])]
paths = [
    [[-85, 16, -60], [-30, 12, -30], [0, 9, -14], [26, 12, 10], [80, 26, 30]],
    [[90, 18, -40], [30, 12, -20], [2, 8, -2], [-20, 10, 8], [-85, 16, 20]],
    [[0, 20, -95], [-3, 12, -45], [1, 10, -10], [8, 16, 20], [60, 22, 60]],
    [[70, 26, 50], [38, 12, 30], [22, 10, 14], [0, 12, -20], [-40, 16, -80]],
    [[-80, 20, 30], [-30, 16, 18], [0, 15, 24], [30, 13, 26], [85, 18, 10]],
    [[60, 18, -80], [20, 10, -40], [-10, 9, -20], [-30, 12, 0], [-70, 20, 50]],
]
blocked = []
for i, pth in enumerate(paths):
    for a, b in zip(pth, pth[1:]):
        if not seg_clear(a, b): blocked.append([i, a, b])
for c in circles:
    for k in range(16):
        a0, a1 = 2 * math.pi * k / 16, 2 * math.pi * (k + 1) / 16
        for hgt in c['height']:
            A = [c['centre'][0] + c['radius'] * math.cos(a0), hgt, c['centre'][2] + c['radius'] * math.sin(a0)]
            B = [c['centre'][0] + c['radius'] * math.cos(a1), hgt, c['centre'][2] + c['radius'] * math.sin(a1)]
            if not seg_clear(A, B): blocked.append([c['id'], A, B])
# approach clearance: straight glide from 8 m above / 10 m out to each spot
for p in spots:
    P = p['pos']; ok = False
    for ang in range(0, 360, 30):
        A = [P[0] + 10 * math.cos(math.radians(ang)), P[1] + 6, P[2] + 10 * math.sin(math.radians(ang))]
        if seg_clear(A, [P[0], P[1] + 0.6, P[2]]): p.setdefault('approach_dirs_deg', []).append(ang); ok = True
    p['approach_ok'] = ok
out = dict(version='v6.1', coordinates='Godot (x, y, z) = Blender (x, z, -y); y up; metres; gull forward = -Z',
           params=dict(flee_radius=3.0, food_notice_radius=5.0, walk_speed=0.45, fly_speed=7.5, glide_speed=8.5, turn_rate_deg=110,
                       ground_time_s=[6, 22], idle_look_s=[2, 6], circle_laps=[1, 3], land_chance=0.6, max_gulls=8, respawn_delay_s=[4, 18]),
           sky=dict(spawn_points=spawn, flythrough_paths=paths, circles=circles), landing_spots=spots, food_spots=food,
           checks=dict(blocked_segments=blocked, spots=len(spots), by_kind={k: len([p for p in spots if p['kind'] == k]) for k in set(p['kind'] for p in spots)},
                       spots_without_clear_approach=[p['id'] for p in spots if not p['approach_ok']]))
json.dump(out, open(os.path.join(ROOT, 'gull_spots.json'), 'w'), indent=1)
print('SPOTS', json.dumps(out['checks']), 'food', len(food))
