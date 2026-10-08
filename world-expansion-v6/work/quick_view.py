import bpy, sys
from mathutils import Vector
a = sys.argv[sys.argv.index('--') + 1:]
sc = bpy.context.scene
p = Vector([float(v) for v in a[1].split(',')]); t = Vector([float(v) for v in a[2].split(',')])
cd = bpy.data.cameras.new('qv'); cd.lens = float(a[3]) if len(a) > 3 else 28; cd.clip_start = 0.05
o = bpy.data.objects.new('qv', cd); sc.collection.objects.link(o); o.location = p; o.rotation_euler = (t - p).to_track_quat('-Z', 'Y').to_euler(); sc.camera = o
sc.render.engine = 'BLENDER_WORKBENCH'; sc.display.shading.light = 'STUDIO'; sc.display.shading.color_type = 'MATERIAL'
sc.display.shading.show_cavity = True
sc.render.resolution_x, sc.render.resolution_y = (int(a[5]), int(a[6])) if len(a) > 6 else (800, 500); sc.render.use_compositing = False
for ob in bpy.data.objects:
    if ob.name.startswith(('COL_', 'GroundMist')) or 'Fog' in ob.name: ob.hide_render = True
if len(a) > 4 and a[4] == 'cols':
    for ob in bpy.data.objects:
        if ob.name.startswith('COL_'): ob.hide_render = False
sc.world.use_nodes = False
sc.render.filepath = a[0]; bpy.ops.render.render(write_still=True)
