import bpy, json
from mathutils import Vector
V6 = '/workspace/watcher-grey-harbour/world-expansion-v6/harbour-world-v6.blend'
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
with bpy.data.libraries.load(V6, link=False) as (src, dst): dst.objects = [n for n in src.objects if n.startswith('V4F_Tavern')]
for o in dst.objects: bpy.context.scene.collection.objects.link(o)
sc = bpy.context.scene; bpy.context.view_layer.update(); dg = bpy.context.evaluated_depsgraph_get()
def hit(x, y):
    h, loc, n, i, ob, m = sc.ray_cast(dg, Vector((x, -24.0, y)), Vector((0, -1, 0)), distance=6)
    if not h: return ('none', 0)
    return (ob.data.materials[ob.data.polygons[i].material_index].name.replace('GH_', ''), round(-loc.y, 2))
for y in (1.2, 1.6, 2.0):
    runs = []; cur = None
    for i in range(0, 900):
        x = -18.4 + i / 100; k = hit(x, y)
        if cur and cur[0] == k: cur[2] = round(x, 2)
        else:
            if cur: runs.append(cur)
            cur = [k, round(x, 2), round(x, 2)]
    runs.append(cur); print('ROW', y, [r for r in runs if r[2] - r[1] >= 0.04])
for x in (-10.6, -12.7, -17.05):
    col = []; cur = None
    for j in range(0, 300):
        y = j / 100; k = hit(x, y)
        if cur and cur[0] == k: cur[2] = y
        else:
            if cur: col.append(cur)
            cur = [k, y, y]
    col.append(cur); print('COL', x, [c for c in col if c[2] - c[1] >= 0.03])
