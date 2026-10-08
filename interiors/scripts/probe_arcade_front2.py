"""INT_ARCADE door check part 2: canopy / marquee / bulbs / porch hidden, so the door leaf, its head and the window openings show.
Rays from the quay (z 24 -> +Z) and from inside the shell (z 30 -> -Z, x -> +-X, z -> +Z) give the wall planes."""
import bpy, json
from mathutils import Vector
V6 = '/workspace/watcher-grey-harbour/world-expansion-v6/harbour-world-v6.blend'
with bpy.data.libraries.load(V6, link=False) as (src, dst):
    dst.objects = [n for n in src.objects if n.startswith('V4F_Tavern') or n.startswith('PF_Tavern_') or n == 'PF_TavernDoor' or n.startswith('V61_Salvoltar')]
sc = bpy.context.scene
for o in dst.objects: sc.collection.objects.link(o)
for o in list(bpy.data.objects):
    if o.name in ('Cube', 'Camera', 'Light'): bpy.data.objects.remove(o)
bpy.context.view_layer.update(); dg = bpy.context.evaluated_depsgraph_get()
def g(x, y, z): return Vector((x, -z, y))
def hit(p, d):
    h, loc, n, i, ob, m = sc.ray_cast(dg, g(*p), Vector((d[0], -d[2], d[1])), distance=20.0)
    if not h: return None
    mat = ob.data.materials[ob.data.polygons[i].material_index].name if ob.data.materials else '-'
    return (ob.name, mat, round(loc.x, 3), round(loc.z, 3), round(-loc.y, 3))
R = {}
# door leaf extents: columns from the quay
for x in (-16.3, -16.15, -16.05, -15.9, -15.5, -15.1, -14.95, -14.85):
    col = []; cur = None
    for j in range(0, 320, 2):
        y = j / 100; h = hit((x, y, 24.0), (0, 0, 1)); key = (h[0], h[1], round(h[4], 2)) if h else ('none',)
        if cur and cur[0] == key: cur[2] = y
        else:
            if cur: col.append(cur)
            cur = [key, y, y]
    col.append(cur); R['quay_col_x%.2f' % x] = col
for y in (0.5, 1.0, 1.5, 2.0):
    row = []; cur = None
    for i in range(0, 1001, 2):
        x = -18.6 + i / 100; h = hit((x, y, 24.0), (0, 0, 1)); key = (h[1], round(h[4], 2)) if h else ('none',)
        if cur and cur[0] == key: cur[2] = round(x, 2)
        else:
            if cur: row.append(cur)
            cur = [key, round(x, 2), round(x, 2)]
    row.append(cur); R['quay_row_y%.1f' % y] = row
# inner planes from inside
for y in (0.3, 1.5, 2.6, 3.4, 4.5, 6.0):
    R['inner_y%.1f' % y] = {'front(-z)': hit((-13.9, y, 30.5), (0, 0, -1)), 'back(+z)': hit((-13.9, y, 30.5), (0, 0, 1)), 'west(-x)': hit((-13.9, y, 30.5), (-1, 0, 0)),
                            'east(+x)': hit((-13.9, y, 30.5), (1, 0, 0)), 'up': hit((-13.9, y, 30.5), (0, 1, 0)), 'front_at_door': hit((-15.5, y, 30.5), (0, 0, -1))}
R['floor'] = hit((-13.9, 1.0, 30.5), (0, -1, 0))
for k, v in R.items(): print('P2', k, json.dumps(v))
json.dump(R, open('/workspace/watcher-grey-harbour/interiors/scripts/int_arcade_front_probe2.json', 'w'), indent=1)
