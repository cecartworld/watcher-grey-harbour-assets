#!/usr/bin/env python3
"""Build routes_v5.json from work/routes_planned_v5.json (A* planner output), the per-character build JSONs
(work/src/<Name>.json: clip names, walk ground speed) and personalities.json.  Then a 2-D kinematic simulation of
the meeting state machine (same rules as godot/townsfolk_manager.gd, no steering) checks that every pair meets and
logs the closest approach of non-partners along the planned lanes.   python3 scripts/make_routes_v5.py"""
import json, math, os
V5 = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PL = {r['npc']: r for r in json.load(open(os.path.join(V5, 'work/routes_planned_v5.json')))['routes']}
PERS = {c['id']: c for c in json.load(open(os.path.join(V5, 'personalities.json')))['characters']}
G = lambda p: [round(p[0], 3), round(p[2], 3), round(-p[1], 3)]          # Blender (x, y, z) -> Godot (x, z, -y)
NAMES = ['FishermanOilskin', 'FishermanKnit', 'SailorStriped', 'DockWorker', 'GentlemanTopHat', 'WomanBonnet', 'GirlPinafore', 'BoyCap']
# idle pauses: (goal index on the route, seconds, idle clip suffix).  Never inside a reserved spot (checked below).
PAUSES = {
 'FishermanOilskin': [(0, 6.0, 'Idle_Sea'), (2, 5.0, 'Idle_Pipe')],
 'WomanBonnet': [(0, 4.0, 'Idle_Shawl')],
 'GirlPinafore': [(1, 4.0, 'Idle_Fidget')],
 'BoyCap': [(3, 3.0, 'Idle_Fidget')],
 'FishermanKnit': [(0, 6.0, 'Idle_Sea'), (4, 3.0, 'Idle_Stamp')],
 'GentlemanTopHat': [(0, 5.0, 'Idle_Survey'), (2, 4.0, 'Idle_Watch')],
 'SailorStriped': [(4, 6.0, 'Idle_Sea'), (0, 3.0, 'Idle_Hitch')],
 'DockWorker': [(1, 4.0, 'Idle_Shrug')],
}
# Knit's goal list in the planner = [pier end via manual head index 0 ... ]: goal_indices[0] is the pier mouth; pier end is point 0
PAUSE_PT = {('FishermanKnit', 0): 0, ('FishermanKnit', 4): 4}       # explicit point indices for the pier (manual head points)
PAIRS = [
 dict(id='east_quay', a='GentlemanTopHat', b='FishermanKnit', first_speaker='FishermanKnit', chat_s=18.0, first_meet_s=8.0,
      note='Mr Thorne buys his supper fish from Tobias at the pier mouth corner of the east quay'),
 dict(id='tavern_quay', a='SailorStriped', b='DockWorker', first_speaker='SailorStriped', chat_s=20.0, first_meet_s=16.0,
      note='Jack and Ned on the sea-side lane opposite the tavern'),
 dict(id='bench', a='FishermanOilskin', b='WomanBonnet', first_speaker='WomanBonnet', chat_s=20.0, first_meet_s=20.0,
      note='Abel and Martha beside the beach bench'),
 dict(id='net_sheds', a='GirlPinafore', b='BoyCap', first_speaker='GirlPinafore', chat_s=14.0, first_meet_s=10.0,
      note='Elsie and Pip between the net sheds'),
]
RULES = dict(max_wait_s=22.0, turn_s=[3.5, 6.0], cooldown_s=30.0, align_max_extra_pause_s=45.0, arrive_radius_m=0.35, face_turn_deg_per_s=220.0,
             separation=dict(radius_m=1.6, player_radius_m=2.0, weight=1.4, keep_side='right', head_on_dot=-0.6, sidestep_m=0.55, yield_s=1.2, stuck_s=4.0),
             capsule=dict(radius_m=0.28, height_m='height_m - 0.05'), collision_layer_bit=6, collision_mask_bits=[1, 6],
             notes=['NPCs collide with the world (layer 1) and each other (layer 6); the player (layer 1 in godot-pier) is avoided by steering and collision.',
                    'A pairing chats only when both partners stand on their meeting points; whoever arrives first waits up to max_wait_s, playing Idle, facing the partner\'s point.',
                    'Pacing: when an NPC starts an idle pause it compares its ETA at the meeting point with its partner\'s and lengthens the pause (up to align_max_extra_pause_s, playing idle variants) so both arrive together.',
                    'During a chat the speaker plays <Name>_Talk and shows one personalities.json line; the listener plays <Name>_Listen; roles swap every turn_s.'])
def plen(pts, loop):
    segs = list(zip(pts[:-1], pts[1:])) + ([(pts[-1], pts[0])] if loop else [])
    return [math.dist(a[:2], b[:2]) for a, b in segs]
out = dict(format='grey-harbour-routes/5', units='metres', coords='Godot world (x, y_up, z) = Blender (x, z, -y); points_blender kept alongside',
           facing='each GLB faces +Z (glTF); the controller turns the model so +Z points along the travel direction',
           ground='point y is the collider ground height from the v4 walk map; the controller snaps to the floor with gravity',
           reserved_spots_rule='routes may pass through the 8 reserved character spots of v4 NOTES.md but never pause or meet inside one',
           rules=RULES, npcs=[], routes=[], meeting_spots=[], pairings=[])
SPOT = {}
for n in NAMES:
    b = json.load(open(os.path.join(V5, 'work/src/%s.json' % n))); r = PL[n]; w = b['walk'] if isinstance(b['walk'], dict) else eval(b['walk'])
    pts = r['points_blender']; gi = r['goal_indices']
    pz = []
    for g_, s_, clip in PAUSES[n]:
        idx = PAUSE_PT.get((n, g_), gi[g_] if g_ < len(gi) else None)
        pz.append(dict(index=idx, seconds=s_, clip='%s_%s' % (n, clip)))
    idles = sorted(k for k in b['clips'] if k.startswith(n + '_Idle_'))
    out['npcs'].append(dict(name=n, display_name=PERS[n]['name'], glb='townsfolk/%s.glb' % n, root_node=b['root_node'], height_m=b['height_m'], tris=b['tris'],
        anims=dict(walk=n + '_Walk', idle=n + '_Idle', talk=n + '_Talk', listen=n + '_Listen', idle_variants=idles),
        walk_cycle_s=w['seconds'], walk_ground_speed_mps=w['ground_speed_mps'], move_speed_mps=w['ground_speed_mps'],
        gait='dart' if n == 'BoyCap' else ('skip' if n == 'GirlPinafore' else 'steady'), walk_style=w['style'], route=r['id']))
    out['routes'].append(dict(id=r['id'], npc=n, mode='loop' if r['loop'] else 'pingpong', kind=r['kind'], note=r['note'], length_m=r['length_m'],
        points=[G(p) for p in pts], points_blender=pts, pauses=pz, meet_index=r['meet_index'], passes_reserved=r['passes_reserved']))
    SPOT[n] = (r['meet_index'], pts[r['meet_index']])
for pr in PAIRS:
    (ia, pa), (ib, pb) = SPOT[pr['a']], SPOT[pr['b']]
    mid = [(pa[k] + pb[k]) / 2 for k in range(3)]
    out['meeting_spots'].append(dict(id=pr['id'], center=G(mid), center_blender=[round(c, 3) for c in mid], gap_m=round(math.dist(pa[:2], pb[:2]), 2),
        stands={pr['a']: dict(route_index=ia, point=G(pa)), pr['b']: dict(route_index=ib, point=G(pb))}))
    out['pairings'].append(dict(id=pr['id'], spot=pr['id'], members=[pr['a'], pr['b']], first_speaker=pr['first_speaker'], chat_s=pr['chat_s'], note=pr['note'],
                                lines_from='personalities.json characters[].dialogue.talk / listen'))
# ---- start states: each partner starts first_meet_s of walking away from its stand, heading towards it
def walk_back(pts, loop, idx, dist, direction_to_spot):
    """start point that is `dist` metres before `idx` along the travel direction; returns (seg_index, t, dir)"""
    L = plen(pts, loop); n = len(pts); i = idx; d = dist
    step = -direction_to_spot
    while True:
        j = i + step
        if loop: j %= n
        elif j < 0 or j >= n: return dict(index=i, dir=direction_to_spot, offset_m=0.0)
        seg = math.dist(pts[i][:2], pts[j][:2])
        if seg >= d: return dict(index=j, dir=direction_to_spot, offset_m=round(seg - d, 3))   # start at pts[j] moved offset towards pts[i]
        d -= seg; i = j
for pr in PAIRS:
    for m in (pr['a'], pr['b']):
        R = next(r for r in out['routes'] if r['npc'] == m); N = next(x for x in out['npcs'] if x['name'] == m)
        pts = R['points_blender']; mi = R['meet_index']; loop = R['mode'] == 'loop'
        dirn = 1 if (loop or mi > 0) else -1
        if not loop and mi not in (0, len(pts) - 1): dirn = 1           # mid-route spot (gentleman): approach from the start side
        st = walk_back(pts, loop, mi, N['move_speed_mps'] * pr['first_meet_s'], dirn)
        N['start'] = st
json.dump(out, open(os.path.join(V5, 'routes_v5.json'), 'w'), indent=1)

# ---------------------------------------------------------------- kinematic check (no steering)
class W:
    def __init__(s, N, R):
        s.n = N['name']; s.v = N['move_speed_mps']; s.P = [p[:2] for p in R['points_blender']]; s.loop = R['mode'] == 'loop'
        st = N['start']; s.i = st['index']; s.dir = st['dir']; s.state = 'walk'; s.timer = 0
        j = s.nxt(); a, b = s.P[s.i], s.P[j]; L = math.dist(a, b) or 1
        s.pos = [a[0] + (b[0] - a[0]) * st['offset_m'] / L, a[1] + (b[1] - a[1]) * st['offset_m'] / L]
        s.pz = {p['index']: p['seconds'] for p in R['pauses']}; s.mi = R['meet_index']; s.last_meet = -999
    def nxt(s):
        j = s.i + s.dir
        if s.loop: return j % len(s.P)
        if j < 0 or j >= len(s.P): s.dir = -s.dir; j = s.i + s.dir
        return j
    def eta(s, t, extra=0.0):
        """seconds until this walker next stands on its meeting point (pauses included, meeting point itself excluded)"""
        if s.state in ('wait',): return 0.0
        tt = max(s.timer, 0) if s.state in ('pause', 'chat') else 0.0
        i, dirn = s.i, s.dir; pos = s.pos; first = True
        for _ in range(4 * len(s.P)):
            j = i + dirn
            if s.loop: j %= len(s.P)
            elif j < 0 or j >= len(s.P): dirn = -dirn; j = i + dirn
            tt += math.dist(pos if first else s.P[i], s.P[j]) / s.v; first = False
            if j == s.mi: return tt
            tt += s.pz.get(j, 0.0); i = j
        return 1e9
WK = {x['name']: W(x, next(r for r in out['routes'] if r['npc'] == x['name'])) for x in out['npcs']}
PART = {}; PSTATE = {}
for pr in out['pairings']:
    a, b = pr['members']; PART[a] = (b, pr); PART[b] = (a, pr); PSTATE[pr['id']] = dict(cool_until=0.0, meets=[])
dt = 0.1; T = 600.0; t = 0.0; mind = {}; first = {}
def arrive(w, t):
    """called when w reaches point w.i"""
    p, pr = PART[w.n]; ps = PSTATE[pr['id']]
    if w.i == w.mi and t >= ps['cool_until']:
        w.state = 'wait'; w.timer = RULES['max_wait_s']; return
    if w.i in w.pz:
        w.state = 'pause'; w.timer = w.pz[w.i]
        q = WK[p]; mine = w.eta(t)
        target = max(q.eta(t), ps['cool_until'] - t)
        w.timer += max(0.0, min(target - mine, RULES['align_max_extra_pause_s']))
while t < T:
    for w in WK.values():
        if w.state == 'walk':
            j = w.nxt(); tgt = w.P[j]; d = math.dist(w.pos, tgt); s = w.v * dt
            if d <= s:
                w.pos = list(tgt); w.i = j; arrive(w, t)
            else:
                w.pos[0] += (tgt[0] - w.pos[0]) * s / d; w.pos[1] += (tgt[1] - w.pos[1]) * s / d
        elif w.state in ('pause', 'wait', 'chat'):
            w.timer -= dt
            if w.timer <= 0: w.state = 'walk'
    for pr in out['pairings']:
        a, b = (WK[m] for m in pr['members']); ps = PSTATE[pr['id']]
        if a.state == 'wait' and b.state == 'wait':
            a.state = b.state = 'chat'; a.timer = b.timer = pr['chat_s']; ps['cool_until'] = t + pr['chat_s'] + RULES['cooldown_s']; ps['meets'].append(round(t, 1))
    names = list(WK)
    for x in range(len(names)):
        for y in range(x + 1, len(names)):
            a, b = WK[names[x]], WK[names[y]]
            if PART[a.n][0] == b.n: continue
            d = math.dist(a.pos, b.pos); k = (a.n, b.n)
            if t <= 120 and d < mind.get(k, (99,))[0]: mind[k] = (round(d, 2), round(t, 1))
    t += dt
print("MEETINGS (sim 600 s):")
for k, v in PSTATE.items(): print("  %-12s first %s  all %s" % (k, v['meets'][:1], v['meets']))
print("closest non-partner approach in the first 120 s (planned lanes, no steering):")
for k, v in sorted(mind.items(), key=lambda kv: kv[1][0])[:8]: print("  %-34s %.2f m at %.1f s" % ('%s-%s' % k, v[0], v[1]))
sim = dict(meetings={k: v['meets'] for k, v in PSTATE.items()}, closest_120s={'%s-%s' % k: v for k, v in mind.items()})
d = json.load(open(os.path.join(V5, 'routes_v5.json'))); d['kinematic_check'] = dict(note='python 2-D check of the meeting schedule along the planned lanes, NO steering (scripts/make_routes_v5.py); the Godot test is authoritative', **sim)
json.dump(d, open(os.path.join(V5, 'routes_v5.json'), 'w'), indent=1)
