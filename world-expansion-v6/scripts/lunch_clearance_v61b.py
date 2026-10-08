"""Post-step after build_bureau_v5.py: clearances of the crab lunch spot + both lunch paths from the townsfolk routes,
meeting spots, reserved character spots and the beach booth (same data/tests as find_bureau_site.py). Writes them into
bureau/crab_lunch_route.json and bureau/bureau_of_sand.json.  Run from the V5 dir: python3 scripts/lunch_clearance_v5.py"""
import json, math
src = open('scripts/find_bureau_site.py').read().split('cands = []')[0].replace("open('routes_v5.json')", "open('routes_v6.json')"); exec(src)
L = json.load(open('bureau/crab_lunch_route.json')); B = json.load(open('bureau/bureau_of_sand.json'))
def bxy(g): return g[0], -g[2]
def clear(x, y):
    return dict(route_m=round(route_d(x, y), 2), meeting_spot_m=round(min(math.hypot(x - a, y - b) for a, b in MEET), 2),
                booth_m=round(math.hypot(x - BOOTH[0], y - BOOTH[1]), 2), reserved_spots_within_2m=res_d(x, y, 2.0))
spot = clear(*bxy(L['lunch_spot']['godot']))
paths = {}
for nm, c in L['crabs'].items():
    pts = [bxy(s['godot']) for s in c['samples']]
    paths[nm] = dict(min_route_m=round(min(route_d(x, y) for x, y in pts), 2), min_meeting_spot_m=round(min(math.hypot(x - a, y - b) for x, y in pts for a, b in MEET), 2),
                     reserved_hits=sorted({r for x, y in pts for r in res_d(x, y, 0.0)}))
L['clearances'] = dict(lunch_spot=spot, paths=paths, note='blender-xy metres; routes = every routes_v6.json route (v6.1 re-run); reserved = the 8 reserved character spots')
B['lunch_break']['clearances'] = L['clearances']
json.dump(L, open('bureau/crab_lunch_route.json', 'w'), indent=1); json.dump(B, open('bureau/bureau_of_sand.json', 'w'), indent=1)
print(json.dumps(L['clearances'], indent=1))
