"""Measure the quay 'TAVERN' building front (V4F_Tavern_Front, harbour-world-v6.blend) for INT_ARCADE: rays from the quay (Godot z 24)
toward +Z on a grid; prints per-row runs of (material, hit z) so the door leaf, jambs, step, windows and the wall plane show up.
blender -b --factory-startup -P probe_arcade_front.py"""
import bpy, json, os
from mathutils import Vector
V6 = '/workspace/watcher-grey-harbour/world-expansion-v6/harbour-world-v6.blend'
with bpy.data.libraries.load(V6, link=False) as (src, dst):
    names = [n for n in src.objects if 'Tavern' in n or 'Arcade' in n or n.startswith('V61_') or 'Canopy' in n]
    dst.objects = names
print('LOADED', names)
sc = bpy.context.scene
for o in dst.objects:
    if o is not None: sc.collection.objects.link(o)
for o in bpy.data.objects:
    if o.name.startswith('COL_'): o.hide_viewport = True
bpy.context.view_layer.update(); dg = bpy.context.evaluated_depsgraph_get()
for o in bpy.data.objects:
    if o.type == 'MESH':
        bb = [o.matrix_world @ Vector(c) for c in o.bound_box]
        print('BBOX', o.name, 'godot x %.2f..%.2f y %.2f..%.2f z %.2f..%.2f' % (min(v.x for v in bb), max(v.x for v in bb), min(v.z for v in bb), max(v.z for v in bb), min(-v.y for v in bb), max(-v.y for v in bb)), 'hidden', o.hide_render, 'mats', [m.name for m in o.data.materials][:12])
def g(x, y, z): return Vector((x, -z, y))
def hit(x, y, z0=24.0, d=(0, -1, 0)):
    h, loc, n, i, ob, m = sc.ray_cast(dg, g(x, y, z0), Vector(d), distance=8.0)
    if not h: return None
    mat = ob.data.materials[ob.data.polygons[i].material_index].name if ob.data.materials else '-'
    return (ob.name, mat, round(-loc.y, 2))
res = {}
for y in (0.05, 0.2, 0.6, 1.2, 1.8, 2.2, 2.5, 2.8, 3.2):
    runs = []; cur = None
    for i in range(0, 1101):
        x = -19.5 + i / 100; h = hit(x, y); key = (h[1], round(h[2], 1)) if h else ('none', 0)
        if cur and cur[0] == key: cur[2] = round(x, 2)
        else:
            if cur: runs.append(cur)
            cur = [key, round(x, 2), round(x, 2)]
    runs.append(cur); res['row_y%.2f' % y] = [[k[0], k[1], a, b] for k, a, b in runs]
for x in (-16.2, -15.5, -14.8):
    col = []; cur = None
    for j in range(0, 400):
        y = j / 100; h = hit(x, y); key = (h[1], round(h[2], 1)) if h else ('none', 0)
        if cur and cur[0] == key: cur[2] = y
        else:
            if cur: col.append(cur)
            cur = [key, y, y]
    col.append(cur); res['col_x%.2f' % x] = [[k[0], k[1], a, b] for k, a, b in col]
json.dump(res, open('/workspace/watcher-grey-harbour/interiors/scripts/int_arcade_front_probe.json', 'w'), indent=1)
for k, v in res.items(): print('PROBE', k, json.dumps(v))
