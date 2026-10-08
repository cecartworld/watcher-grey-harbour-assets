"""Hand poke-through check: blender -b <retarget.blend> -P pokethrough.py -- <out.json> <action> [frames...]
For every hand/finger vertex of the evaluated body (and the coat sleeve cuff ring is ignored), cast a ray from the vertex
horizontally outward (away from the pelvis axis) and count hits on the evaluated Coat + CoatPocketBags: 0 hits = the
vertex is outside the coat (visible) ; >=1 = under the coat / inside the pocket. Reported per side per frame."""
import bpy, sys, json
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
a = sys.argv[sys.argv.index('--') + 1:]
OUT, ACT = a[0], a[1]
rig = bpy.data.objects['Human.rig']; sc = bpy.context.scene
act = bpy.data.actions[ACT]; rig.animation_data.action = act
f0, f1 = int(act.frame_range[0]), int(act.frame_range[1])
FR = [int(x) for x in a[2:]] or list(range(f0, f1 + 1))
body = bpy.data.objects['Human']
for m in body.modifiers:
    if m.type == 'MASK': m.show_viewport = False; m.show_render = False   # keep vertex indices (check-only, not saved)
gi = {g.index: g.name for g in body.vertex_groups}
HV = {'l': [], 'r': []}
for v in body.data.vertices:
    w = {}
    for g in v.groups:
        n = gi[g.group]
        if n.startswith(('hand_', 'thumb_', 'index_', 'middle_', 'ring_', 'pinky_')): w[n[-1]] = w.get(n[-1], 0) + g.weight
    for sd, x in w.items():
        if x > 0.6: HV[sd].append(v.index)
# check-only (never saved): drop the coat sleeves so a hand hanging inside its own cuff/sleeve does not count as hidden
import bmesh
coat = bpy.data.objects['Coat']; cgi = {g.index: g.name for g in coat.vertex_groups}
bm = bmesh.new(); bm.from_mesh(coat.data); dl = bm.verts.layers.deform.verify()
arm = [v for v in bm.verts if sum(w for k, w in v[dl].items() if cgi[k].startswith(('upperarm', 'lowerarm', 'hand', 'clavicle'))) > 0.3]
bmesh.ops.delete(bm, geom=arm, context='VERTS'); bm.to_mesh(coat.data); bm.free()
res = {}
for f in FR:
    sc.frame_set(f); dg = bpy.context.evaluated_depsgraph_get()
    trees = [BVHTree.FromObject(bpy.data.objects[n], dg) for n in ('Coat', 'CoatPocketBags')]
    ev = body.evaluated_get(dg); me = ev.to_mesh()
    pel = (rig.matrix_world @ rig.pose.bones['pelvis'].matrix).to_translation()
    row = {}
    for sd in 'lr':
        out = 0
        for vi in HV[sd]:
            p = ev.matrix_world @ me.vertices[vi].co
            d = Vector((p.x - pel.x, p.y - pel.y, 0))
            if d.length < 1e-6: continue
            d.normalize()
            hit = False
            for t in trees:
                h = t.ray_cast(p + d * 1e-4, d, 1.0)
                if h[0] is not None: hit = True; break
            if not hit: out += 1
        row[sd] = round(out / max(1, len(HV[sd])), 3)
    ev.to_mesh_clear()
    res[f] = row
json.dump(dict(action=ACT, n_verts={k: len(v) for k, v in HV.items()}, visible_fraction=res), open(OUT, 'w'), indent=0)
print("POKE", ACT, json.dumps({f: res[f] for f in FR[::max(1, len(FR) // 12)]}))
