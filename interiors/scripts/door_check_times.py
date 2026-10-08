"""Measured door check for INT_TIMES: loads the v6 exterior front (V4F_GreyHarbourTimes_Front, harbour-world-v6.blend) next to the interior
and casts rays from inside the room toward -Z at several heights: inside the interior's door opening the first hit must be the exterior
door leaf (z ~26.42..26.47), elsewhere the interior front wall (z 26.85). Also checks the press window and the boarded window openings.
blender -b blend/INT_TIMES.blend -P door_check_times.py"""
import bpy, json, os
from mathutils import Vector
V6 = '/workspace/watcher-grey-harbour/world-expansion-v6/harbour-world-v6.blend'
with bpy.data.libraries.load(V6, link=False) as (src, dst): dst.objects = ['V4F_GreyHarbourTimes_Front']
for o in dst.objects: bpy.context.scene.collection.objects.link(o)
for o in bpy.data.objects:
    if o.name.startswith('COL_') or o.name.endswith('WindowCards'): o.hide_viewport = True
sc = bpy.context.scene; bpy.context.view_layer.update(); dg = bpy.context.evaluated_depsgraph_get()
def g(x, y, z): return Vector((x, -z, y))
def hit(x, y, z0=27.2):
    h, loc, n, i, ob, m = sc.ray_cast(dg, g(x, y, z0), Vector((0, 1, 0)), distance=3.0)     # toward Godot -Z
    return (round(-loc.y, 3), ob.name) if h else (None, None)
res = {}
for y in (0.5, 1.0, 1.5, 2.0):
    runs = []; cur = None
    for i in range(1300, 1650):
        x = i / 100; z, n = hit(x, y); key = ('EXT' if n == 'V4F_GreyHarbourTimes_Front' else ('INT' if n else 'none'))
        if cur and cur[0] == key: cur[2] = x
        else:
            if cur: runs.append(cur)
            cur = [key, x, x]
    runs.append(cur); res['door_row_y%.1f' % y] = [(k, a, b) for k, a, b in runs]
for x in (14.7, 15.18, 15.65):
    col = []; cur = None
    for j in range(0, 260):
        y = j / 100; z, n = hit(x, y); key = 'EXT' if n == 'V4F_GreyHarbourTimes_Front' else ('INT' if n else 'none')
        if cur and cur[0] == key: cur[2] = y
        else:
            if cur: col.append(cur)
            cur = [key, y, y]
    col.append(cur); res['door_col_x%.2f' % x] = col
for y in (1.2, 1.8):
    runs = []; cur = None
    for i in range(1050, 1320):
        x = i / 100; z, n = hit(x, y); key = 'EXT' if n == 'V4F_GreyHarbourTimes_Front' else ('INT' if n else 'none')
        if cur and cur[0] == key: cur[2] = x
        else:
            if cur: runs.append(cur)
            cur = [key, x, x]
    runs.append(cur); res['presswindow_row_y%.1f' % y] = runs
# second pass: start the rays at z 26.58, between the interior's own (shut) door leaf (z 26.60..26.67) and the exterior leaf (z 26.42..26.47).
# Inside the interior door opening the first hit must be the exterior leaf; outside it the ray starts inside the interior front wall and
# hits the wall's outer face (z 26.5) -> INT. So the EXT run = the interior opening, and it must sit inside the exterior jambs (14.655 / 15.705).
for y in (0.3, 1.0, 1.5, 2.05):
    runs = []; cur = None
    for i in range(1400, 1600):
        x = i / 200 * 2 / 2 if False else 14.0 + (i - 1400) / 100
        z, n = hit(x, y, 26.58); key = ('EXT' if n == 'V4F_GreyHarbourTimes_Front' else ('INT' if n else 'none'))
        if cur and cur[0] == key: cur[2] = round(x, 2)
        else:
            if cur: runs.append(cur)
            cur = [key, round(x, 2), round(x, 2)]
    runs.append(cur); res['opening_row_y%.2f_from_z26.58' % y] = runs
print('DOORCHECK', json.dumps(res))
json.dump(res, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'int_times_doorcheck.json'), 'w'), indent=1)
