"""Top-down orthographic CHECK render of an interior blend (Workbench, vertex colours), camera just under the ceiling.
blender -b X.blend -P render_topdown.py -- out.png max_px hide_regex [y_cam]
Writes out.png + out.json (Godot->pixel mapping: px = ox + x*s, py = oy + z*s) for annotation."""
import bpy, sys, re, json, math
from mathutils import Vector
a = sys.argv[sys.argv.index('--') + 1:]; out, mpx, hide = a[0], int(a[1]), re.compile(a[2]); ycam = float(a[3]) if len(a) > 3 else None
sc = bpy.context.scene
ms = [o for o in sc.objects if o.type == 'MESH' and not o.name.startswith('COL_')]
for o in ms:
    ca = o.data.color_attributes
    if len(ca): ca.active_color = ca[0]; ca.render_color_index = 0
sc.world = sc.world or bpy.data.worlds.new('W'); sc.world.color = (0.02, 0.02, 0.02)
for o in sc.objects:
    if o.type == 'MESH' and (o.name.startswith('COL_') or hide.search(o.name)): o.hide_render = True
P = [o.matrix_world @ Vector(c) for o in ms if not o.hide_render for c in o.bound_box]
x0, x1 = min(p.x for p in P), max(p.x for p in P); y0, y1 = min(p.y for p in P), max(p.y for p in P); ztop = max(p.z for p in P)
w, h = x1 - x0, y1 - y0; pad = 0.15
cam_d = bpy.data.cameras.new('TD'); cam_d.type = 'ORTHO'; cam_d.ortho_scale = max(w, h) + 2 * pad; cam_d.clip_start = 0.01; cam_d.clip_end = 50
cam = bpy.data.objects.new('TD', cam_d); sc.collection.objects.link(cam); sc.camera = cam
zc = ycam if ycam is not None else ztop - 0.05
cam.location = ((x0 + x1) / 2, (y0 + y1) / 2, zc); cam.rotation_euler = (0, 0, 0)
r = sc.render; r.engine = 'BLENDER_WORKBENCH'
if w >= h: r.resolution_x = mpx; r.resolution_y = int(mpx * (h + 2 * pad) / (w + 2 * pad))
else: r.resolution_y = mpx; r.resolution_x = int(mpx * (w + 2 * pad) / (h + 2 * pad))
cam_d.sensor_fit = 'HORIZONTAL' if w >= h else 'VERTICAL'
r.resolution_percentage = 100; r.filepath = out
s = sc.display.shading; s.light = 'FLAT'; s.color_type = 'VERTEX'; s.show_shadows = False
sc.view_settings.view_transform = 'Standard'
bpy.ops.render.render(write_still=True)
S = (r.resolution_x if w >= h else r.resolution_y) / cam_d.ortho_scale
# Blender x = Godot x, Blender y = -Godot z; image up = Blender +y
json.dump(dict(s=S, ox=r.resolution_x / 2 - (x0 + x1) / 2 * S, oy=r.resolution_y / 2 + (y0 + y1) / 2 * S, W=r.resolution_x, H=r.resolution_y, cam_y_godot=zc), open(out[:-4] + '.json', 'w'))
print('TOPDOWN', out, r.resolution_x, r.resolution_y)
