"""Workbench still(s) for checking. blender -b X.blend -P still.py -- out_prefix action|- frame "camx,camy,camz" "tx,ty,tz" lens [hide,obj,names] [views...]"""
import bpy, sys, os
from mathutils import Vector
a = sys.argv[sys.argv.index('--') + 1:]
OUT, ACT, FR = a[0], a[1], int(a[2])
views = []
rest = a[3:]
while rest:
    cam, tgt, lens = rest[0], rest[1], float(rest[2]); hide = rest[3].split(',') if len(rest) > 3 and rest[3] != '-' else []
    views.append((Vector([float(x) for x in cam.split(',')]), Vector([float(x) for x in tgt.split(',')]), lens, hide)); rest = rest[4:]
sc = bpy.context.scene; rig = bpy.data.objects['Human.rig']
for n in ('Cyclorama', 'KeyLight'):
    o = bpy.data.objects.get(n)
    if o: o.hide_render = True
if ACT != '-':
    rig.animation_data.action = bpy.data.actions[ACT]
sc.frame_set(FR)
sc.render.engine = 'BLENDER_WORKBENCH'; sh = sc.display.shading
sh.light = 'STUDIO'; sh.color_type = 'MATERIAL'
if os.environ.get('DEBUGCOL'):
    sh.color_type = 'OBJECT'
    for o in bpy.data.objects:
        o.color = {'CoatPocketBags': (1, 0, 0, 1), 'CoatButtonsFlaps': (0.2, 0.4, 1, 1), 'Coat': (0.8, 0.8, 0.8, 1), 'Human.male_casualsuit01': (0.2, 0.8, 0.2, 1)}.get(o.name, (0.9, 0.75, 0.6, 1)); sh.show_shadows = False; sh.show_cavity = True
sc.render.resolution_x = 900; sc.render.resolution_y = 900
cd = bpy.data.cameras.new('C'); cam = bpy.data.objects.new('C', cd); sc.collection.objects.link(cam); sc.camera = cam
pel = (rig.matrix_world @ rig.pose.bones['pelvis'].matrix).to_translation(); pel.z = 0
for i, (c, t, lens, hide) in enumerate(views):
    for o in bpy.data.objects:
        if o.type == 'MESH' and o.name not in ('Cyclorama',): o.hide_render = any(o.name == h for h in hide)
    cd.lens = lens; cam.location = c + pel; d = (t + pel) - cam.location
    cam.rotation_euler = d.to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = '%s_%d.png' % (OUT, i); bpy.ops.render.render(write_still=True)
