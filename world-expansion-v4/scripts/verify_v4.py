"""Re-import the v4 GLBs in empty scenes and check: ORIGIN/SCALE vs v2 harbour-set.glb (every v2 mesh must reappear with
the same vertex count and world bounding box, as verify_v3.py did), triangle budget vs v3, collider naming, and the
townsfolk GLBs (tris, skin, clips).
Run: blender -b -t 2 -P scripts/verify_v4.py -- <v2 harbour-set.glb> <v3 world.glb> <v4 world.glb> <v4 colliders.glb> <townsfolk dir> <out.json>"""
import bpy, sys, json, os, glob
a = sys.argv[sys.argv.index('--') + 1:]
def load(f):
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=f)
    d = {}; tot = 0
    for o in bpy.data.objects:
        if o.type != 'MESH': continue
        me = o.data; me.calc_loop_triangles(); t = len(me.loop_triangles); tot += t
        ws = [o.matrix_world @ v.co for v in me.vertices]
        mn = [min(w[i] for w in ws) for i in range(3)]; mx = [max(w[i] for w in ws) for i in range(3)]
        d[o.name] = dict(v=len(me.vertices), t=t, mn=mn, mx=mx, coll=o.get('gh_collection', ''), sub=o.get('gh_sub', ''), col=bool(me.color_attributes))
    return d, tot
v2, t2 = load(a[0]); v3, t3 = load(a[1]); v4, t4 = load(a[2]); vc, tc = load(a[3])
worst = 0.0; missing = []; vdiff = []
for n, r in v2.items():
    s = v4.get(n)
    if s is None: missing.append(n); continue
    if s['v'] != r['v']: vdiff.append(n)
    worst = max(worst, max(abs(s['mn'][i] - r['mn'][i]) for i in range(3)), max(abs(s['mx'][i] - r['mx'][i]) for i in range(3)))
cols = {n: r for n, r in v4.items() if n.endswith(('-colonly', '-convcolonly'))}
new = {n: r for n, r in v4.items() if r['coll'] == 'V4' and n not in cols}
by_sub = {}
for n, r in new.items(): by_sub[r['sub']] = by_sub.get(r['sub'], 0) + r['t']
removed = sorted(n for n in v3 if n not in v4)
removed_tris = sum(v3[n]['t'] for n in removed)
res = dict(v2_meshes=len(v2), v2_tris=t2, v3_world_tris=t3, v4_world_meshes=len(v4), v4_world_tris=t4,
           v4_world_tris_without_colliders=t4 - sum(r['t'] for r in cols.values()),
           v4_new_visual_tris=sum(r['t'] for r in new.values()), v4_new_visual_by_collection=by_sub,
           v3_parts_retired=len(removed), v3_retired_tris=removed_tris,
           net_visual_change_vs_v3=t4 - sum(r['t'] for r in cols.values()) - t3,
           colliders_in_world=len(cols), collider_tris_in_world=sum(r['t'] for r in cols.values()),
           colliders_glb_nodes=len(vc), colliders_glb_tris=tc,
           colliders_glb_bad_names=[n for n in vc if not n.endswith(('-colonly', '-convcolonly'))],
           no_colour=[n for n, r in v4.items() if not r['col'] and n not in cols][:10],
           origin_check=dict(v2_meshes_missing_in_v4=missing, vertex_count_mismatch=vdiff, max_bbox_delta_m=worst,
                             pier_deck_v2=v2.get('GH_PierDeck') and (v2['GH_PierDeck']['mn'], v2['GH_PierDeck']['mx']),
                             pier_deck_v4=v4.get('GH_PierDeck') and (v4['GH_PierDeck']['mn'], v4['GH_PierDeck']['mx'])))
tf = {}
for f in sorted(glob.glob(os.path.join(a[4], '*.glb'))):
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=f)
    t = 0; skinned = 0; base = os.path.basename(f)[:-4]
    meshes = [o for o in bpy.data.objects if o.type == 'MESH' and o.name.startswith(base)]   # (the importer adds a bone-shape icosphere)
    for o in meshes:
        if True:
            o.data.calc_loop_triangles(); t += len(o.data.loop_triangles)
            skinned += any(m.type == 'ARMATURE' for m in o.modifiers)
    arm = [o for o in bpy.data.objects if o.type == 'ARMATURE']
    zs = [(o.matrix_world @ v.co).z for o in meshes for v in o.data.vertices]
    tf[os.path.basename(f)] = dict(tris=t, meshes=len(meshes), skinned_meshes=skinned,
                                   bones=len(arm[0].data.bones) if arm else 0, clips={ac.name: round(ac.frame_range[1] - ac.frame_range[0] + 1) for ac in bpy.data.actions},
                                   rest_height_m=round(max(zs), 3), rest_min_z=round(min(zs), 3), size_kb=os.path.getsize(f) // 1024)
res['townsfolk'] = tf
json.dump(res, open(a[5], 'w'), indent=1); print('VERIFY', json.dumps(res))
