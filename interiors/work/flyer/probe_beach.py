import bpy, json
from mathutils import Vector
sc = bpy.context.scene; dg = bpy.context.evaluated_depsgraph_get(); out = []
for o in bpy.data.objects:
    if o.name.startswith('COL_'): o.hide_viewport = True
bpy.context.view_layer.update(); dg = bpy.context.evaluated_depsgraph_get()
for xi in range(19, 48):
    for zi in range(18, 41):
        x, z = xi + 0.0, zi + 0.0
        h, loc, n, i, ob, m = sc.ray_cast(dg, Vector((x, -z, 12.0)), Vector((0, 0, -1)), distance=30.0)
        if h: out.append([x, round(loc.z, 3), z, ob.name, round(n.z, 3)])
json.dump(out, open('/workspace/watcher-grey-harbour/interiors/work/flyer/beach_probe.json', 'w'))
print('PROBE', len(out))
