import bpy, sys, math, json
from bpy_extras.object_utils import world_to_camera_view
from mathutils import Vector
sc = bpy.context.scene
cam = bpy.data.objects['PreviewCam_Water']; sc.camera = cam
cam.rotation_euler.z += math.radians(float(sys.argv[-4]))
sc.render.engine = 'BLENDER_WORKBENCH'
sc.display.shading.light = 'FLAT'; sc.display.shading.color_type = 'RANDOM'
sc.render.resolution_x, sc.render.resolution_y = int(sys.argv[-3]), int(sys.argv[-2]); sc.render.resolution_percentage = 100
sc.render.use_freestyle = False
for o in bpy.data.objects:
    if o.name.startswith(('COL_', 'GroundMist')) or o.name == 'Water': o.hide_render = True
dg = bpy.context.evaluated_depsgraph_get()
rows = []
for o in bpy.data.objects:
    if o.type != 'MESH' or o.hide_render or not o.visible_get(): continue
    pts = [world_to_camera_view(sc, cam, o.matrix_world @ Vector(c)) for c in o.bound_box]
    if all(p.z < 0 for p in pts): continue
    xs = [p.x for p in pts]; ys = [p.y for p in pts]; z = min(p.z for p in pts)
    if max(xs) < 0 or min(xs) > 1 or max(ys) < 0 or min(ys) > 1 or z > 120: continue
    bb = [o.matrix_world @ Vector(c) for c in o.bound_box]
    rows.append((o.name, round(min(xs), 2), round(max(xs), 2), round(min(ys), 2), round(max(ys), 2), round(z, 1), [round(min(v[i] for v in bb), 1) for i in range(3)], [round(max(v[i] for v in bb), 1) for i in range(3)]))
json.dump(rows, open(sys.argv[-1] + '.json', 'w'), indent=0)
sc.render.filepath = sys.argv[-1]
bpy.ops.render.render(write_still=True)
