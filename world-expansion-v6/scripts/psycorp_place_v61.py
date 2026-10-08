"""PSY-CORP rig placement check (Godot x/z) vs piers_berths.json + whale_band.json; writes psycorp/psycorp_rig_v6.json"""
import json, os
from shapely.geometry import box, Polygon, LineString, Point
from shapely.ops import unary_union
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
pb = json.load(open(os.path.join(ROOT, 'piers_berths.json'))); wb = json.load(open(os.path.join(ROOT, 'whale_band.json')))
b = json.load(open(os.path.join(ROOT, 'work', 'psycorp_build_v61.json')))
(x0, y0, z0), (x1, y1, z1) = b['bbox_blender_world']
rig = box(x0, -y1, x1, -y0)                       # Blender (x, y) -> Godot (x, z=-y)
res = {}
for p in pb['piers'] + pb['pier_slots']:
    res['pier:' + p['name']] = LineString([(p['root_godot'][0], p['root_godot'][2]), (p['end_godot'][0], p['end_godot'][2])]).buffer(p.get('width_m', 3) / 2, cap_style=2)
for br in pb['berths']: res['berth:' + br['name']] = Polygon([(c[0], c[2]) for c in br['corners_godot']])
for l in pb['lanes']: res['lane:' + l['name']] = LineString([(q[0], q[2]) for q in l['points_godot']]).buffer(l['width_m'] / 2)
for i, s in enumerate(wb['segments']): res['whale_band_%d' % i] = box(s['x'][0], s['z'][0], s['x'][1], s['z'][1])
d = {k: round(rig.distance(g), 2) for k, g in res.items()}
near = sorted(d.items(), key=lambda kv: kv[1])
lanes_ = [(k, v) for k, v in near if k.startswith('lane')]
# lane-mouth corridors recomputed with the v6.1 lane widths (same rule as make_whale_band_v6.py: lane half-width + 15 m)
cor = []
for l in pb['lanes']:
    q = l['points_godot']; s0, s1 = q[0], q[-1]
    if min(s0[2], s1[2]) <= -139:
        xs = s0[0] if s0[2] < s1[2] else s1[0]; cor.append([l['name'], round(xs - l['width_m'] / 2 - 15, 1), round(xs + l['width_m'] / 2 + 15, 1)])
corr_d = {n: round(max(a - rig.bounds[2], rig.bounds[0] - bb, 0) if not (rig.bounds[2] > a and rig.bounds[0] < bb) else -1, 2) for n, a, bb in cor}
out = dict(
    version='v6.1', file='psycorp/psycorp_rig_v6.glb',
    godot=dict(position=[2.0, -1.7, -236.0], yaw_deg=0.0, scale=1.0,
               note='GLB origin = waterline centre of the rig; the sign / accommodation front faces Godot +Z (the shore). '
                    'Place the root at water level y -1.7. Legs go to 6 m below the waterline.'),
    blender_world=dict(location=[2.0, 236.0, -1.7], yaw_deg=0.0),
    tris=b['tris'], tris_total=b['tris_total'],
    nodes=['PSYCORP_Rig (vertex colour, material GH_PsyCorp_VC)', 'PSYCORP_Rig_Glow (emissive, vertex colour = emission colour, material GH_PsyCorp_Glow: lit windows, PSY-CORP letters, flare, derrick beacon)'],
    footprint_godot=dict(x=[round(rig.bounds[0], 2), round(rig.bounds[2], 2)], z=[round(rig.bounds[1], 2), round(rig.bounds[3], 2)], height_above_water=round(z1 + 1.7, 1)),
    clearance_m=dict(nearest=near[:6], nearest_lane=lanes_[0], whale_band=min(v for k, v in d.items() if k.startswith('whale')),
                     lane_mouth_corridors=cor, corridor_gap_m=corr_d),
    why_here='Straight out from the Arcade (quay x ~-14) is the LANE_Fairway mouth corridor (x -52..-8) and in front of it the whale band '
             '(z -215..-170): a rig there would sit in the ships\' approach and in the whale\'s water. The rig therefore stands BEYOND the band '
             '(z < -215), in the clear water between the Fairway and LANE_East corridors (x -8..12), 16 m east of the Arcade line - from the quay and '
             'the pier it still reads as "off the Arcade / out past the pier". Inside-band alternative rejected: the only gaps between the band segments '
             'are the lane corridors themselves.',
    fog='Like the whale it is ~250 m from the beach: with the Environment fog (fog_pier 0.024) it vanishes. Give its materials fog off and fade '
        'them by distance as main.gd does for the whale; manual density ~0.0045 reads as a grey silhouette with the glows showing, 0.0062 (the whale value) leaves ~20 %.',
    lights='none - only *_Glow emissive (no OmniLights)')
json.dump(out, open(os.path.join(ROOT, 'psycorp', 'psycorp_rig_v6.json'), 'w'), indent=1)
print(json.dumps(out['footprint_godot']), json.dumps(out['clearance_m']))
