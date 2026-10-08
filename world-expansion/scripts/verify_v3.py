"""Re-import the GLBs in an empty scene: triangle counts, COLOR_0 present, and the ORIGIN/SCALE check against v2's
harbour-set.glb (every v2 mesh must reappear in v3 with the same vertex count and the same world bounding box).
Run: blender -b -P scripts/verify_v3.py -- <v2 harbour-set.glb> <v3.glb> <v3-expansion.glb> <out.json>"""
import bpy, sys, json
from mathutils import Vector
a = sys.argv[sys.argv.index('--') + 1:]
def load(f):
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=f)
    d = {}; tot = 0; nocol = 0
    for o in bpy.data.objects:
        if o.type != 'MESH': continue
        me = o.data; me.calc_loop_triangles(); t = len(me.loop_triangles); tot += t
        if not me.color_attributes: nocol += 1
        ws = [o.matrix_world @ v.co for v in me.vertices]
        mn = [min(w[i] for w in ws) for i in range(3)]; mx = [max(w[i] for w in ws) for i in range(3)]
        d[o.name] = dict(v=len(me.vertices), t=t, mn=mn, mx=mx, src=o.get('source', ''), coll=o.get('gh_collection', ''))
    return d, tot, nocol
v2, t2, n2 = load(a[0]); v3, t3, n3 = load(a[1]); ve, te, ne = load(a[2])
worst = 0.0; missing = []; vdiff = []
for n, r in v2.items():
    s = v3.get(n)
    if s is None: missing.append(n); continue
    if s['v'] != r['v']: vdiff.append(n)
    worst = max(worst, max(abs(s['mn'][i] - r['mn'][i]) for i in range(3)), max(abs(s['mx'][i] - r['mx'][i]) for i in range(3)))
pd2, pd3 = v2.get('GH_PierDeck'), v3.get('GH_PierDeck')
exp_in_full = sum(r['t'] for n, r in v3.items() if r['coll'] == 'Expansion')
res = dict(v2_meshes=len(v2), v2_tris=t2, v3_meshes=len(v3), v3_tris=t3, v3_no_colour=n3,
           expansion_glb_meshes=len(ve), expansion_glb_tris=te, expansion_no_colour=ne, expansion_tris_inside_full=exp_in_full,
           origin_check=dict(v2_meshes_missing_in_v3=missing, vertex_count_mismatch=vdiff, max_bbox_delta_m=worst,
                             pier_deck_v2=pd2 and (pd2['mn'], pd2['mx']), pier_deck_v3=pd3 and (pd3['mn'], pd3['mx'])),
           expansion_bbox=[[min(r['mn'][i] for r in ve.values()) for i in range(3)], [max(r['mx'][i] for r in ve.values()) for i in range(3)]])
json.dump(res, open(a[3], 'w'), indent=1); print('VERIFY', json.dumps(res))
