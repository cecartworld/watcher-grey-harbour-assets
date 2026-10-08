"""Measured door check for INT_ARCADE: loads the exported v6 quay front of the arcade building (V4F_Tavern_Front, harbour-world-v6.blend)
next to the interior. Pass A (interior hidden): rays toward Godot -Z from z 26.91 map where the exterior leaf / frame is. Pass B (interior shown):
rays start at z 26.91, just inside the interior front wall's outer face (26.90) and in front of the interior's own shut leaf (26.92..26.97);
inside the interior's door opening the first hit must be the exterior (leaf at z ~26.80), elsewhere the wall's own outer face (INT).
So the EXT run of pass B = the interior opening, and it must sit on the exterior leaf (x -15.74..-14.69). Same for the glazed and boarded windows.
blender -b blend/INT_ARCADE.blend -P door_check_arcade.py"""
import bpy, json, os
from mathutils import Vector
V6 = '/workspace/watcher-grey-harbour/world-expansion-v6/harbour-world-v6.blend'; EXT = 'V4F_Tavern_Front'
with bpy.data.libraries.load(V6, link=False) as (src, dst): dst.objects = [EXT]
for o in dst.objects: bpy.context.scene.collection.objects.link(o)
INTOBJ = [o for o in bpy.data.objects if o.type == 'MESH' and o.name != EXT]
for o in bpy.data.objects:
    if o.name.startswith('COL_') or o.name.endswith('WindowCards') or 'Glass' in o.name: o.hide_viewport = True
sc = bpy.context.scene
def g(x, y, z): return Vector((x, -z, y))
def runs_x(y, xa, xb, z0, hide_int):
    for o in INTOBJ:
        if not (o.name.startswith('COL_') or o.name.endswith('WindowCards') or 'Glass' in o.name): o.hide_viewport = hide_int
    bpy.context.view_layer.update(); dg = bpy.context.evaluated_depsgraph_get(); out = []; cur = None; zs = []
    for i in range(int(round((xb - xa) * 100)) + 1):
        x = round(xa + i / 100, 2); h, loc, n, _, ob, _ = sc.ray_cast(dg, g(x, y, z0), Vector((0, 1, 0)), distance=3.0)
        key = ('EXT' if ob and ob.name == EXT else ('INT' if h else 'none'))
        if key == 'EXT': zs.append(round(-loc.y, 3))
        if cur and cur[0] == key: cur[2] = x
        else:
            if cur: out.append(cur)
            cur = [key, x, x]
    out.append(cur); return out, (min(zs), max(zs)) if zs else None
res = {}
for y in (0.3, 1.0, 1.5, 2.0):
    res['A_exterior_only_y%.1f' % y], res['A_ext_hit_z_y%.1f' % y] = runs_x(y, -16.5, -14.0, 26.91, True)
    res['B_opening_y%.1f' % y], res['B_ext_hit_z_y%.1f' % y] = runs_x(y, -16.5, -14.0, 26.91, False)
for y in (1.2, 1.8):
    res['B_windows_y%.1f' % y], _ = runs_x(y, -18.2, -9.5, 26.91, False)
print('DOORCHECK', json.dumps(res))
json.dump(res, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'int_arcade_doorcheck.json'), 'w'), indent=1)
