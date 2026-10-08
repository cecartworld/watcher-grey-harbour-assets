"""Compare v2 and v3 dumps (from dump_scene.py): pier origin/scale/bounds/geometry, every v2 object's transform, tri counts, lights.
Run: python3 scripts/compare_v2_v3.py work/checks/v2_dump.json work/checks/v3_dump.json > work/checks/compare.txt"""
import json, sys
a = json.load(open(sys.argv[1])); b = json.load(open(sys.argv[2]))
A, B = a['objects'], b['objects']
PIER = ['PierDeck', 'PierPosts', 'RopeRail']
def mdiff(x, y): return max(abs(x[i][j] - y[i][j]) for i in range(4) for j in range(4))
def vdiff(x, y): return max(abs(p - q) for p, q in zip(x, y))
print('== PIER CHECK (v2 -> v3) ==')
ok = True
for n in PIER:
    o2, o3 = A.get(n), B.get(n)
    if not o3: print(n, 'MISSING IN v3'); ok = False; continue
    md = mdiff(o2['mw'], o3['mw']); bd = max(vdiff(o2['bb_min'], o3['bb_min']), vdiff(o2['bb_max'], o3['bb_max']))
    geo = (o2.get('geo_md5') == o3.get('geo_md5')) if 'geo_md5' in o2 else None
    print('%-10s loc=%s rot=%s scale=%s | matrix_world maxdiff=%.2e  bounds maxdiff=%.2e  geometry identical=%s  tris v2=%s v3=%s' % (
        n, [round(v, 4) for v in o3['loc']], [round(v, 4) for v in o3['rot']], [round(v, 4) for v in o3['scale']], md, bd, geo,
        o2.get('tris_eval'), o3.get('tris_eval')))
    print('           bounds min=%s max=%s' % ([round(v, 3) for v in o3['bb_min']], [round(v, 3) for v in o3['bb_max']]))
    if md > 1e-6 or bd > 1e-6 or geo is False: ok = False
print('PIER RESULT:', 'IDENTICAL' if ok else 'DIFFERENT')
print('\n== ALL v2 OBJECTS ==')
miss = [n for n in A if n not in B]; moved = []; geoch = []
for n, o2 in A.items():
    o3 = B.get(n)
    if not o3: continue
    if mdiff(o2['mw'], o3['mw']) > 1e-5: moved.append((n, mdiff(o2['mw'], o3['mw'])))
    if o2.get('geo_md5') and o2.get('geo_md5') != o3.get('geo_md5'): geoch.append(n)
print('v2 objects: %d, missing in v3: %s' % (len(A), miss))
print('v2 objects with changed world matrix at frame 1: %s' % moved)
print('v2 meshes with changed geometry: %s' % geoch)
new = [n for n in B if n not in A]
print('new objects in v3: %d' % len(new))
def tri(o): return o.get('tris_eval', 0) if o.get('tris_eval', 0) > 0 else 0
def in_coll(o, names): return any(c in names for c in o['coll'])
EXPC = [c for c in b['collections'] if c.startswith('EXP_') and c != 'EXP_PreviewCams'] + ['Expansion']
exp_t = sum(tri(o) for n, o in B.items() if in_coll(o, EXPC))
per = {}
for n, o in B.items():
    if in_coll(o, EXPC): k = [c for c in o['coll'] if c in EXPC][0]; per[k] = per.get(k, 0) + tri(o)
tot_scene = sum(tri(o) for o in B.values() if o['in_scene'])
tot_render = sum(tri(o) for o in B.values() if o['in_scene'] and not o['hide_render'])
old_t = sum(tri(o) for n, o in B.items() if o['in_scene'] and n in A)
char = sum(tri(o) for n, o in B.items() if o['in_scene'] and (in_coll(o, ['Collection']) or n in ('Coat', 'InnerKnitCollar', 'Beanie')))
creature = sum(tri(o) for n, o in B.items() if in_coll(o, ['PierThing']))
print('\n== TRIANGLES (evaluated, frame 1) ==')
print('expansion (new parts): %d  %s' % (exp_t, per))
print('v2 objects carried over: %d  (of which Watcher character %d, Pier Thing %d, set %d)' % (old_t, char, creature, old_t - char - creature))
print('whole scene: %d' % tot_scene)
print('\n== LIGHTS v3 ==')
for n, l in b['lights'].items(): print(n, l)
print('\n== EMISSIVE MATERIALS v3 ==')
for e in b['emissive']: print(e)
print('\nrender', b['render'])
