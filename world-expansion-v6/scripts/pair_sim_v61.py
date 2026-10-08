"""v6.1 (Watcher fix 8): kinematic re-implementation of townsfolk_manager.gd's pairing logic (pauses, pacing stretch, wait <= max_wait_s,
chat_s, cooldown) for one pairing, no steering. python3 scripts/pair_sim_v61.py [routes.json] [pair_id] [seconds]"""
import json, math, sys
RF = sys.argv[1] if len(sys.argv) > 1 else 'routes_v6.json'; PID = sys.argv[2] if len(sys.argv) > 2 else 'east_quay'; TEND = float(sys.argv[3]) if len(sys.argv) > 3 else 1800
R = json.load(open(RF)); rules = R['rules']; pair = next(p for p in R['pairings'] if p['id'] == PID)
routes = {r['id']: r for r in R['routes']}; cfg = {n['name']: n for n in R['npcs']}
class N:
    def __init__(s, name):
        c = cfg[name]; r = routes[c['route']]; s.name = name; s.v = c['move_speed_mps']; s.P = [(p[0], p[2]) for p in r['points']]
        s.loop = r['mode'] == 'loop'; s.meet = r['meet_index']; s.pz = {p['index']: p['seconds'] for p in r['pauses']}
        st = c['start']; i0 = st['index']; s.dir = st['dir']; s.idx = s.step(i0)
        a, b = s.P[i0], s.P[s.idx]; L = math.dist(a, b); u = min(1, st.get('offset_m', 0) / L) if L > 1e-3 else 0
        s.pos = (a[0] + (b[0] - a[0]) * u, a[1] + (b[1] - a[1]) * u); s.state = 'walk'; s.timer = 0.0
    def step(s, i):
        j = i + s.dir
        if s.loop: return j % len(s.P)
        if j < 0 or j >= len(s.P): s.dir = -s.dir; j = i + s.dir
        return j
    def eta(s):
        if s.state == 'wait': return 0.0
        t = 0.0; i = s.idx; d = s.dir; pos = s.pos
        if s.state != 'walk':
            t = max(s.timer, 0); pos = s.P[s.idx]; i, d = nxt(s, s.idx, d)
        for _ in range(len(s.P) * 4):
            t += math.dist(pos, s.P[i]) / s.v
            if i == s.meet: return t
            t += s.pz.get(i, 0.0); pos = s.P[i]; i, d = nxt(s, i, d)
        return 1e9
def nxt(s, i, d):
    if s.loop: return (i + d) % len(s.P), d
    if i + d < 0 or i + d >= len(s.P): return i - d, -d
    return i + d, d
A, B = N(pair['members'][0]), N(pair['members'][1]); dt = 0.05; t = 0.0; cool = 0.0; state = 'idle'; chat_end = 0
meets, timeouts, waits = [], [], []
def eta_from(n, index):
    sv = (n.idx, n.state, n.timer, n.dir); n.idx = index; n.state = 'pause'; n.timer = 0.0
    # direction after arriving at index has already been applied by the walker
    e = n.eta(); n.idx, n.state, n.timer, n.dir = sv; return e
def arrived(n, o):
    global state
    if n.idx == n.meet and t >= cool and state == 'idle':
        n.state = 'wait'; n.timer = rules['max_wait_s']; waits.append((round(t, 1), n.name)); return True
    if n.idx in n.pz:
        mine = n.pz[n.idx] + eta_from(n, n.idx); target = max(o.eta(), cool - t)
        extra = min(max(target - mine, 0.0), rules['align_max_extra_pause_s'])
        n.state = 'pause'; n.timer = n.pz[n.idx] + extra; return True
    return False
while t < TEND:
    for n, o in ((A, B), (B, A)):
        if n.state == 'walk':
            tx, tz = n.P[n.idx]; d = math.dist(n.pos, (tx, tz)); s = n.v * dt
            if d <= s:
                n.pos = (tx, tz)
                if not arrived(n, o): n.idx = n.step(n.idx)
            else: n.pos = (n.pos[0] + (tx - n.pos[0]) * s / d, n.pos[1] + (tz - n.pos[1]) * s / d)
        elif n.state in ('pause', 'wait'):
            n.timer -= dt
            if n.state == 'wait' and o.state == 'wait' and state == 'idle':
                state = 'chat'; chat_end = t + pair['chat_s']; meets.append(round(t, 1)); A.state = B.state = 'chat'
            elif n.timer <= 0 and n.state != 'chat':
                if n.state == 'wait': timeouts.append((round(t, 1), n.name))
                n.state = 'walk'; n.idx = n.step(n.idx)
    if state == 'chat' and t >= chat_end:
        state = 'idle'; cool = t + rules['cooldown_s']
        for n in (A, B): n.state = 'walk'; n.idx = n.step(n.idx)
    t += dt
def period(n):
    L = sum(math.dist(a, b) for a, b in zip(n.P, n.P[1:])); ps = sum(v * (1 if (i in (0, len(n.P) - 1)) else 2) for i, v in n.pz.items() if i != n.meet)
    return round((2 * L / n.v) + ps, 1)
gaps = [round(b - a, 1) for a, b in zip(meets, meets[1:])]
print(json.dumps(dict(routes=RF, pair=PID, seconds=TEND, nominal_cycle_s={A.name: period(A), B.name: period(B)}, meetings=meets, meeting_gaps_s=gaps,
                      wait_timeouts=timeouts, waits=len(waits))))
