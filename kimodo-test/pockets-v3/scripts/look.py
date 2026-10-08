"""Workbench stills from a baked per-motion file. blender -b sim/v3_X.blend -P look.py -- <out_dir> <frames,comma> <views: q s f c r b>"""
import bpy, sys, os
from mathutils import Vector
OUT, FRS, VIEWS = sys.argv[sys.argv.index('--') + 1:][:3]
os.makedirs(OUT, exist_ok=True)
sc = bpy.context.scene; rig = bpy.data.objects['Human.rig']
for n in ('Cyclorama', 'KeyLight'):
    o = bpy.data.objects.get(n)
    if o: o.hide_render = True
for m in bpy.data.objects['Coat'].modifiers:
    if m.type == 'SUBSURF': m.render_levels = 1
sc.render.engine = 'BLENDER_WORKBENCH'; sh = sc.display.shading
sh.light = 'STUDIO'; sh.color_type = 'MATERIAL'; sh.show_shadows = False
sc.render.resolution_x = 700; sc.render.resolution_y = 900
cd = bpy.data.cameras.new('C'); cam = bpy.data.objects.new('C', cd); sc.collection.objects.link(cam); sc.camera = cam
V = {'q': (Vector((1.9, -2.7, 0.35)), Vector((0, 0, -0.1)), 35), 's': (Vector((3.3, 0, 0.3)), Vector((0, 0, -0.1)), 35),
     'f': (Vector((0, -3.3, 0.3)), Vector((0, 0, -0.1)), 35), 'b': (Vector((0, 3.3, 0.3)), Vector((0, 0, -0.1)), 35),
     'c': (Vector((0.95, -1.05, 0.2)), Vector((0.12, -0.08, -0.05)), 50), 'r': (Vector((-0.95, -1.05, 0.2)), Vector((-0.12, -0.08, -0.05)), 50)}
for f in [int(x) for x in FRS.split(',')]:
    sc.frame_set(f)
    pel = (rig.matrix_world @ rig.pose.bones['pelvis'].matrix).to_translation(); pel.z = 1.05
    for vw in VIEWS:
        off, aim, cd.lens = V[vw]
        cam.location = pel + off; d = (pel + aim) - cam.location
        cam.rotation_euler = d.to_track_quat('-Z', 'Y').to_euler()
        sc.render.filepath = os.path.join(OUT, 'f%03d_%s.png' % (f, vw)); bpy.ops.render.render(write_still=True)
print('LOOK done')
