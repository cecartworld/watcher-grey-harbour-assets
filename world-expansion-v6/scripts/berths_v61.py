"""v6.1 (Watcher fix 7): godot-pier's Market pier (scripts/market_pier.gd: deck x 1.39..13.7, z 2.7..9.3) overlapped BERTH_Main_E2 and
BERTH_SlotE1_W. The pier is godot-pier's, so the berths move (and LANE_East, whose inner end (7, 8) lay on the Market pier deck, is re-aimed
at the Market pier's seaward face). Re-checks every berth / lane against every structure and each other; writes piers_berths.json (v6.1)
and work/berths_v61_blender.json (empty positions for the blend). python3 scripts/berths_v61.py [--write]"""
import json, math, sys, os, shutil
from shapely.geometry import Polygon, LineString, box
from shapely.ops import unary_union
D = json.load(open('work/piers_berths_pre61.json')); W = '--write' in sys.argv   # always start from the v6 file; W = '--write' in sys.argv
MARKET = dict(name='MarketPier (godot-pier scripts/market_pier.gd)', x=[1.39, 13.7], z=[2.7, 9.3])
def rect_xz(cx, cz, L, B, yaw=0.0):
    # berth: length along heading (yaw 0 = -Z), beam across
    hx, hz = (B / 2, L / 2) if abs(yaw) < 45 else (L / 2, B / 2)
    return box(cx - hx, cz - hz, cx + hx, cz + hz)
STRUCT = {'PierMain': box(-1.39, -46.0, 1.39, 16.0), MARKET['name']: box(MARKET['x'][0], MARKET['z'][0], MARKET['x'][1], MARKET['z'][1]),
          'QuaySeaWall': box(-70, 16.0, 70, 19.0),
          'PierShack+Gangway (v6.1)': box(-7.3, -29.0, -1.39, -24.5)}
for s in D['pier_slots']:
    x = s['root_godot'][0]; STRUCT[s['name'] + ' (reserved)'] = box(x - 1.39, min(s['root_godot'][2], s['end_godot'][2]), x + 1.39, max(s['root_godot'][2], s['end_godot'][2]))
NEW = {'BERTH_Main_E2': dict(centre=(3.65, -1.0), L=6.0, B=3.2, note='v6.1: moved 4.0 m seaward and shortened 10 -> 6 m (it lay under the Market pier); between the mooring buoy PF_Buoy (z -4.7) and the Market pier (z 2.7), small boats only'),
       'BERTH_SlotE1_W': dict(centre=(11.95, -0.95), L=6.0, B=3.3, note='v6.1: moved 3.95 m seaward and shortened 12 -> 6 m (it lay under the Market pier); along PIER_SLOT_E1 west face, seaward of the Market pier, needs PIER_SLOT_E1 built')}
OLD_LANE_E = None
for b in D['berths']:
    if b['name'] in NEW:
        n = NEW[b['name']]; b['v6_centre_godot'] = b['centre_godot']; b['v6_length_m'] = b['length_m']
        b['centre_godot'] = [n['centre'][0], -1.7, n['centre'][1]]; b['centre_blender'] = [n['centre'][0], -n['centre'][1], -1.7]
        b['length_m'] = n['L']; b['beam_m'] = n['B']; b['note'] = n['note']
        r = rect_xz(n['centre'][0], n['centre'][1], n['L'], n['B']); x0, z0, x1, z1 = r.bounds
        b['corners_godot'] = [[x0, -1.7, z1], [x0, -1.7, z0], [x1, -1.7, z0], [x1, -1.7, z1]]
for l in D['lanes']:
    if l['name'] == 'LANE_East':
        OLD_LANE_E = l['points_godot']
        l['v6_points_godot'] = OLD_LANE_E
        l['points_godot'] = [[30.0, -1.7, -140.0], [28.0, -1.7, -40.0], [22.0, -1.7, -16.0], [8.4, -1.7, -11.0]]
        l['width_m'] = 6.0
        l['note'] = ('v6.1: the old inner end (7, 8) lay on the Market pier deck; the lane now ends off the Market pier / main pier east berths at '
                     '(8.4, -11), 6 m wide (was 8): boats turn from here into BERTH_Main_E1/E2/E3 or BERTH_SlotE1_W')
BER = {b['name']: rect_xz(b['centre_godot'][0], b['centre_godot'][2], b['length_m'], b['beam_m'], b['yaw_deg_godot']) for b in D['berths']}
LAN = {l['name']: LineString([(p[0], p[2]) for p in l['points_godot']]).buffer(l['width_m'] / 2, cap_style=2) for l in D['lanes']}
OBST = {'PF_Buoy': box(2.9, -5.3, 3.7, -4.7)}
def dist(a, b): return 0.0 if a.intersects(b) and a.intersection(b).area > 1e-6 else round(a.distance(b), 2)
chk = dict(berths={}, lanes={})
for n, r in BER.items():
    st = {k: dist(r, s) for k, s in STRUCT.items()}; ob = {k: dist(r, s) for k, s in BER.items() if k != n}; oo = {k: dist(r, s) for k, s in OBST.items()}
    bn = next(b for b in D['berths'] if b['name'] == n)
    own_slot = bn['moor_to'].split('_west')[0].split('_east')[0] if bn['moor_to'].startswith('PIER_SLOT') else None
    hard = {k: v for k, v in st.items() if not (own_slot and k.startswith(own_slot))}
    chk['berths'][n] = dict(min_to_structure_m=min(hard.values()), nearest_structure=min(hard, key=hard.get), min_to_other_berth_m=min(ob.values()),
                            nearest_berth=min(ob, key=ob.get), to_market_pier_m=st[MARKET['name']], to_PF_Buoy_m=oo['PF_Buoy'], overlaps=[k for k, v in {**hard, **ob}.items() if v == 0.0])
for n, r in LAN.items():
    st = {k: dist(r, s) for k, s in STRUCT.items()}; ob = {k: dist(r, s) for k, s in BER.items()}
    chk['lanes'][n] = dict(min_to_structure_m=min(st.values()), nearest_structure=min(st, key=st.get), to_market_pier_m=st[MARKET['name']],
                           berths_touched=[k for k, v in ob.items() if v == 0.0], min_to_untouched_berth_m=min([v for v in ob.values() if v > 0] or [99]))
over = [n for n, c in chk['berths'].items() if c['overlaps']] + [n for n, c in chk['lanes'].items() if c['min_to_structure_m'] == 0.0]
print(json.dumps(chk, indent=1)); print('OVERLAPS', over)
if W:
    D['version'] = 'v6.1'; D['market_pier'] = MARKET
    D['clearance_check_v61'] = dict(method='2-D footprints (shapely): berths = length x beam rectangles, lanes = width buffers, structures = PierMain, '
                                    'godot-pier MarketPier, the sea wall/quay and the reserved PIER_SLOT_* corridors (a berth may touch its own slot).',
                                    results=chk, overlaps=over)
    json.dump(D, open('piers_berths.json', 'w'), indent=1)
    json.dump({n: dict(centre_blender=[NEW[n]['centre'][0], -NEW[n]['centre'][1], -1.7], length_m=NEW[n]['L'], beam_m=NEW[n]['B']) for n in NEW},
              open('work/berths_v61_blender.json', 'w'), indent=1)
    print('WROTE piers_berths.json')
