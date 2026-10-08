"""Workbench frame strip: blender -b X.blend -P strip.py -- out_dir action f1,f2,.. "cx,cy,cz" "tx,ty,tz" lens [res]
Camera offsets are relative to the pelvis ground point of each frame (camera follows the character)."""
import bpy, sys, os
from mathutils import Vector
a = sys.argv[sys.argv.index('--') + 1:]
OUT, ACT, FRS = a[0], a[1], [int(x) for x in a[2].split(',')]
C = Vector([float(x) for x in a[3].split(',')]); T = Vector([float(x) for x in a[4].split(',')]); LENS = float(a[5])
RES = int(a[6]) if len(a) > 6 else 600
os.makedirs(OUT, exist_ok=True)
sc = bpy.context.scene; rig = bpy.data.objects['Human.rig']
for n in ('Cyclorama', 'KeyLight'):
    o = bpy.data.objects.get(n)
    if o: o.hide_render = True
rig.animation_data.action = bpy.data.actions[ACT]
sc.render.engine = 'BLENDER_WORKBENCH'; sh = sc.display.shading
sh.light = 'STUDIO'; sh.color_type = 'MATERIAL'; sh.show_shadows = False; sh.show_cavity = False
if os.environ.get('DEBUGCOL'):
    sh.color_type = 'OBJECT'
    for o in bpy.data.objects:
        o.color = {'CoatPocketBags': (1, 0, 0, 1), 'CoatButtonsFlaps': (0.2, 0.4, 1, 1), 'Coat': (0.8, 0.8, 0.8, 1), 'Human.male_casualsuit01': (0.2, 0.8, 0.2, 1)}.get(o.name, (0.95, 0.6, 0.45, 1))
sc.render.resolution_x = RES; sc.render.resolution_y = RES
cd = bpy.data.cameras.new('C'); cd.lens = LENS; cam = bpy.data.objects.new('C', cd); sc.collection.objects.link(cam); sc.camera = cam
for f in FRS:
    sc.frame_set(f)
    pel = (rig.matrix_world @ rig.pose.bones['pelvis'].matrix).to_translation(); pel.z = 0
    cam.location = C + pel; d = (T + pel) - cam.location
    cam.rotation_euler = d.to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = os.path.join(OUT, '%s_%04d.png' % (ACT, f)); bpy.ops.render.render(write_still=True)
