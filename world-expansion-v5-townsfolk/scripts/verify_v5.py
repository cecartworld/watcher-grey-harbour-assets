"""Re-import the v5 GLBs in empty scenes: v2 origin/scale check vs harbour-set.glb, triangle delta vs v4, collider naming,
empties vs piers_berths.json, pier kit + bureau GLBs.
Run: blender -b -t 2 -P scripts/verify_v5.py -- <v2 harbour-set.glb> <v4 world.glb> <V5 dir> <out.json>"""
import bpy, sys, json, os
a = sys.argv[sys.argv.index('--') + 1:]
V2G, V4G, D, OUT = a
def load(f):
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=f)
    d = {}; tot = 0; emp = {}
    for o in bpy.data.objects:
        if o.type == 'EMPTY' and not o.children: emp[o.name] = list(o.matrix_world.translation)
        if o.type != 'MESH': continue
        me = o.data; me.calc_loop_triangles(); t = len(me.loop_triangles); tot += t
        ws = [o.matrix_world @ v.co for v in me.vertices]
        mn = [min(w[i] for w in ws) for i in range(3)]; mx = [max(w[i] for w in ws) for i in range(3)]
        d[o.name] = dict(v=len(me.vertices), t=t, mn=mn, mx=mx, coll=o.get('gh_collection', ''), sub=o.get('gh_sub', ''))
    return d, tot, emp
v2, t2, _ = load(V2G); v4, t4, _ = load(V4G); v5, t5, e5 = load(os.path.join(D, 'harbour-world-v5.glb'))
vc, tc, _ = load(os.path.join(D, 'harbour-world-v5-colliders.glb')); vx, tx, ex = load(os.path.join(D, 'harbour-world-v5-expansion.glb'))
kit, tk, _ = load(os.path.join(D, 'pier_kit_v5.glb')); bur, tb, _ = load(os.path.join(D, 'bureau', 'bureau_of_sand.glb'))
worst = 0.0; missing = []; vdiff = []
for n, r in v2.items():
    s = v5.get(n)
    if s is None: missing.append(n); continue
    if s['v'] != r['v']: vdiff.append(n)
    worst = max(worst, max(abs(s['mn'][i] - r['mn'][i]) for i in range(3)), max(abs(s['mx'][i] - r['mx'][i]) for i in range(3)))
iscol = lambda n: n.endswith(('-colonly', '-convcolonly'))
def vis(d): return sum(r['t'] for n, r in d.items() if not iscol(n))
def cols(d): return {n: r for n, r in d.items() if iscol(n)}
added = sorted(n for n in v5 if n not in v4); removed = sorted(n for n in v4 if n not in v5)
by = {}
for n in added:
    k = 'colliders' if iscol(n) else v5[n]['sub']; by[k] = by.get(k, 0) + v5[n]['t']
rem_by = {}
for n in removed:
    k = 'colliders' if iscol(n) else v4[n]['sub']; rem_by[k] = rem_by.get(k, 0) + v4[n]['t']
pb = json.load(open(os.path.join(D, 'piers_berths.json')))
emp_err = 0.0; emp_missing = []
for s in pb['pier_slots'] + pb['berths']:
    p = e5.get(s['name'])
    if p is None: emp_missing.append(s['name']); continue
    want = s.get('root_blender') or s.get('centre_blender')
    emp_err = max(emp_err, max(abs(p[i] - want[i]) for i in range(3)))
changed = [n for n in v2 if n in v5 and (v5[n]['t'] != v4.get(n, v5[n])['t'])]
res = dict(v2_meshes=len(v2), v4_world_tris=t4, v5_world_tris=t5, world_tri_delta=t5 - t4,
           v4_visual_tris=vis(v4), v5_visual_tris=vis(v5), visual_tri_delta=vis(v5) - vis(v4),
           v4_collider_nodes=len(cols(v4)), v5_collider_nodes=len(cols(v5)), collider_tri_delta=sum(r['t'] for r in cols(v5).values()) - sum(r['t'] for r in cols(v4).values()),
           added_tris_by_collection=by, removed_tris_by_collection=rem_by, added=len(added), removed=removed,
           colliders_glb=dict(nodes=len(vc), tris=tc, bad_names=[n for n in vc if not iscol(n)], new=[n for n in vc if 'V5' in n]),
           expansion_glb=dict(nodes=len(vx), tris=tx, empties=len(ex), has_v2=[n for n in v2 if n in vx][:5]),
           pier_kit_glb={n: r['t'] for n, r in kit.items()}, bureau_glb=dict(nodes=sorted(bur), tris=tb),
           empties=dict(in_world_glb=len(e5), missing=emp_missing, max_pos_error_m=round(emp_err, 5), bureau=e5.get('BUREAU_OF_SAND')),
           origin_check=dict(v2_meshes_missing_in_v5=missing, vertex_count_mismatch=vdiff, max_bbox_delta_m=worst,
                             pier_deck_v2=(v2['GH_PierDeck']['mn'], v2['GH_PierDeck']['mx']), pier_deck_v5=(v5['GH_PierDeck']['mn'], v5['GH_PierDeck']['mx']),
                             pier_posts_v2=(v2['GH_PierPosts']['mn'], v2['GH_PierPosts']['mx']), pier_posts_v5=(v5['GH_PierPosts']['mn'], v5['GH_PierPosts']['mx'])))
json.dump(res, open(OUT, 'w'), indent=1); print('VERIFY', json.dumps(res))
