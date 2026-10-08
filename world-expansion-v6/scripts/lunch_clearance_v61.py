"""v6.1: crab-crab clearance of the lunch break (Nipper + Pinchley) over the whole loop, for Pinchley start delays 0..3.5 s
(godot-pier used LUNCH_DELAY 3.5 s), plus the distance from each walking lunch crab to the 3 seated desk crabs. Castle-local metres
(full 24 fps timelines from work/crab_timelines_v61.json). Also checks 'never cross': the two paths' order along the shared
door/ramp lane never swaps while both are on it. Writes clearance_v61 into bureau/crab_lunch_route.json."""
import json, math
T = json.load(open('work/crab_timelines_v61.json')); L = json.load(open('bureau/crab_lunch_route.json'))
N, P = T['BureauCrab_Nipper'], T['BureauCrab_Pinchley']; desks = T['desks']; n = len(N); FPS = 24
others = {k: v for k, v in desks.items() if k not in ('BureauCrab_Nipper', 'BureauCrab_Pinchley')}
def lane_s(p):   # position along the shared lane (desk side 0 -> lunch side 1) if on it, else None
    x, y = p[0], p[1]
    return (-0.24 - y) if abs(x) < 0.03 and -0.90 <= y <= -0.24 else None
res = {}
for k in range(0, 15):
    dly = k * 0.25; sh = int(round(dly * FPS)); dmin = 9; at = None; swaps = 0; prev = None
    for f in range(n + sh):                        # one full cycle each, Pinchley started `dly` later; before/after = at desk
        a = N[min(f, n - 1)] if f < n else N[0]; b = P[f - sh] if 0 <= f - sh < n else P[0]
        d = math.dist(a[:2], b[:2])
        if d < dmin: dmin, at = d, (round(f / FPS, 2), a[2], b[2])
        sa, sb = lane_s(a), lane_s(b)
        if sa is not None and sb is not None:
            o = sa > sb
            if prev is not None and o != prev: swaps += 1
            prev = o
    res['%.2f' % dly] = dict(min_crab_crab_m=round(dmin, 3), at_s_states=at, lane_order_swaps=swaps)
desk = {}
for nm, tl in (('BureauCrab_Nipper', N), ('BureauCrab_Pinchley', P)):
    desk[nm] = {o: round(min(math.dist(p[:2], xy) for p in tl if p[2].startswith('walk')), 3) for o, xy in others.items()}
seat_gap = round(math.dist(L['lunch_spot']['seats']['BureauCrab_Nipper']['local'][:2], L['lunch_spot']['seats']['BureauCrab_Pinchley']['local'][:2]), 3)
worst = min(v['min_crab_crab_m'] for v in res.values())
L['clearance_v61'] = dict(required_m=0.15, worst_min_crab_crab_m=worst, seat_to_seat_m=seat_gap, by_pinchley_start_delay_s=res,
                          walking_crab_to_desk_crabs_min_m=desk, method='centre-to-centre, every 1/24 s over the loop, castle-local metres')
json.dump(L, open('bureau/crab_lunch_route.json', 'w'), indent=1)
print(json.dumps(L['clearance_v61'], indent=1))
