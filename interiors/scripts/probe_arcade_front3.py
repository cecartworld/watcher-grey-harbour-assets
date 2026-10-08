"""INT_ARCADE door check part 3: only what the game exports (GH_ nodes: V4F_Tavern_*, PF_Tavern_Body/Roof, V6 canopy hidden for the head).
PF_TavernDoor is hide_render and is NOT in harbour-world-v6.glb, so the real door is whatever V4F_Tavern_Front / PF_Tavern_Body show."""
import bpy, json
from mathutils import Vector
V6 = '/workspace/watcher-grey-harbour/world-expansion-v6/harbour-world-v6.blend'
with bpy.data.libraries.load(V6, link=False) as (src, dst):
    dst.objects = [n for n in src.objects if n.startswith('V4F_Tavern') or n in ('PF_Tavern_Body', 'PF_Tavern_Roof')]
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
    return (ob.name.replace('V4F_Tavern_', '').replace('PF_Tavern_', 'PF_'), mat.replace('GH_', ''), round(-loc.y, 3))
R = {}
for y in (0.05, 0.5, 1.0, 1.5, 1.9, 2.05, 2.15, 2.3):
    row = []; cur = None
    for i in range(0, 241):
        x = -16.7 + i / 100; h = hit((x, y, 24.0), (0, 0, 1)); key = (h[0], h[1], round(h[2], 2)) if h else ('none',)
        if cur and cur[0] == key: cur[2] = round(x, 2)
        else:
            if cur: row.append(cur)
            cur = [key, round(x, 2), round(x, 2)]
    row.append(cur); R['row_y%.2f' % y] = row
for x in (-15.95, -15.5, -15.05):
    col = []; cur = None
    for j in range(0, 301):
        y = j / 100; h = hit((x, y, 24.0), (0, 0, 1)); key = (h[0], h[1], round(h[2], 2)) if h else ('none',)
        if cur and cur[0] == key: cur[2] = y
        else:
            if cur: col.append(cur)
            cur = [key, y, y]
    col.append(cur); R['col_x%.2f' % x] = col
# depth of the opening: from inside the door looking out
for y in (0.5, 1.5): R['door_from_inside_y%.1f' % y] = hit((-15.5, y, 27.6), (0, 0, -1))
R['step'] = [hit((-15.5, 1.0, z), (0, -1, 0)) for z in (26.0, 26.2, 26.4, 26.6, 26.8, 27.0)]
for k, v in R.items(): print('P3', k, json.dumps(v))
json.dump(R, open('/workspace/watcher-grey-harbour/interiors/scripts/int_arcade_front_probe3.json', 'w'), indent=1)
