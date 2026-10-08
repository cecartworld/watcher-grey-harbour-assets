"""Read-only: world bbox + tris + collection of every mesh/curve/empty in a blend (never saved)."""
import bpy, sys, json
from mathutils import Vector
out = sys.argv[sys.argv.index('--') + 1]
D = {}
for o in bpy.data.objects:
    if o.type not in ('MESH', 'CURVE', 'EMPTY', 'FONT', 'CAMERA', 'ARMATURE'): continue
    ws = [o.matrix_world @ Vector(c) for c in o.bound_box]
    t = 0
    if o.type == 'MESH': o.data.calc_loop_triangles(); t = len(o.data.loop_triangles)
    D[o.name] = dict(t=o.type, c=[c.name for c in o.users_collection], mn=[round(min(w[i] for w in ws), 2) for i in range(3)], mx=[round(max(w[i] for w in ws), 2) for i in range(3)], tris=t, me=o.data.name if o.data else None)
    if o.type == 'CAMERA': D[o.name]['loc'] = list(o.location); D[o.name]['rot'] = list(o.rotation_euler); D[o.name]['lens'] = o.data.lens
json.dump(D, open(out, 'w'), indent=0); print('DUMPED', len(D))
