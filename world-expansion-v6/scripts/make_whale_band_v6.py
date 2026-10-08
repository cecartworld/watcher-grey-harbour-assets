"""Grey Harbour v6: whale_band.json - where a distant whale may appear (Godot coordinates, metres).
Derived from piers_berths.json (piers, pier slots, berths, boat lanes) and the 400 x 400 m Water plane
(Blender x -200..200, y -160..240 -> Godot x -200..200, z -240..160). Pure python."""
import json, math, os
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
pb = json.load(open(os.path.join(ROOT, 'piers_berths.json')))
pts = []   # every harbour-use point in Godot (x, z)
for p in pb['piers']: pts += [(p['root_godot'][0], p['root_godot'][2]), (p['end_godot'][0], p['end_godot'][2])]
for p in pb['pier_slots']: pts += [(p['root_godot'][0], p['root_godot'][2]), (p['end_godot'][0], p['end_godot'][2])]
for b in pb['berths']: pts += [(c[0], c[2]) for c in b['corners_godot']]
lanes = [(l['name'], [(q[0], q[2]) for q in l['points_godot']], l['width_m']) for l in pb['lanes']]
for _, q, _ in lanes: pts += q
use_min_z = min(z for x, z in pts)                 # furthest seaward harbour use (Godot -Z is out to sea)
WATER = dict(x=[-200.0, 200.0], z=[-240.0, 160.0])
EDGE = 25.0; LANE_CLEAR = 30.0; CORRIDOR = 15.0
z_near = round(use_min_z - LANE_CLEAR, 1); z_far = WATER['z'][0] + EDGE
# boats enter the lanes from the open sea: keep the lanes' seaward ends' extensions clear too
blocked_x = []
for name, q, w in lanes:
    (x0, z0), (x1, z1) = q[0], q[-1]
    if min(z0, z1) <= use_min_z + 1:                 # a lane that reaches the open sea
        xs = x0 if z0 < z1 else x1
        blocked_x.append([round(xs - w / 2 - CORRIDOR, 1), round(xs + w / 2 + CORRIDOR, 1), name])
xr = [[-150.0, 150.0]]
for a, b, _ in sorted(blocked_x):
    nxt = []
    for lo, hi in xr:
        if b <= lo or a >= hi: nxt.append([lo, hi]); continue
        if a > lo: nxt.append([lo, a])
        if b < hi: nxt.append([b, hi])
    xr = nxt
segments = [dict(x=[lo, hi], z=[z_far, z_near]) for lo, hi in xr if hi - lo >= 10]
def seg_dist(p, a, b):
    ax, az = a; bx, bz = b; px, pz = p; dx, dz = bx - ax, bz - az
    t = max(0, min(1, ((px - ax) * dx + (pz - az) * dz) / max(dx * dx + dz * dz, 1e-9)))
    return math.hypot(px - ax - t * dx, pz - az - t * dz)
# clearance check on a grid over the band
worst = (1e9, None)
for s in segments:
    for i in range(21):
        for j in range(11):
            p = (s['x'][0] + (s['x'][1] - s['x'][0]) * i / 20, s['z'][0] + (s['z'][1] - s['z'][0]) * j / 10)
            d = min([seg_dist(p, a, b) - w / 2 for _, q, w in lanes for a, b in zip(q, q[1:])] + [math.hypot(p[0] - x, p[1] - z) for x, z in pts])
            if d < worst[0]: worst = (round(d, 1), [round(p[0], 1), round(p[1], 1)])
out = dict(version='v6', coordinates='Godot (x, y, z); y up; water surface y -1.7; whale origin = water surface at mid-body',
           water_y=-1.7, segments=segments, heading_deg=dict(note='yaw so the whale swims roughly along the coast (+-X) +- 35 deg', base=[90, -90], jitter=35),
           derived_from=dict(furthest_harbour_use_z=use_min_z, lane_clearance_m=LANE_CLEAR, lane_mouth_corridors=blocked_x, water_edge_margin_m=EDGE,
                             water_extent_godot=WATER),
           checks=dict(min_clearance_to_any_pier_berth_lane_m=worst[0], at=worst[1],
                       distance_from_pier_end_m=[round(abs(z_near - (-46.0)), 1), round(abs(z_far - (-46.0)), 1)]),
           schedule=dict(interval_s=[150, 360], breach_chance=0.15, note='suggestion only - Watcher places and times the whale'),
           clips=dict(Surface=dict(s=8.0, start='hidden', end='hidden', root_end_forward_m=14.5), Blow=dict(s=3.6, start='hidden', end='surface', root_end_forward_m=2.9),
                      FlukeDive=dict(s=6.0, start='surface', end='hidden', root_end_forward_m=3.8), Breach=dict(s=7.0, start='hidden', end='hidden', root_end_forward_m=7.0)),
           sequences=[['Surface'], ['Blow', 'FlukeDive'], ['Surface', 'Blow', 'FlukeDive'], ['Blow', 'FlukeDive', 'Surface'], ['Breach'], ['Blow', 'FlukeDive', 'Breach']])
json.dump(out, open(os.path.join(ROOT, 'whale_band.json'), 'w'), indent=1)
print(json.dumps(dict(segments=segments, checks=out['checks'], blocked=blocked_x)))
