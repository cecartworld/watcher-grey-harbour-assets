"""pose check sheet for the v6 gull (Workbench; no lights added anywhere). args: out_dir [view=side|top|front]"""
import bpy, sys, os, math
from mathutils import Vector
a = sys.argv[sys.argv.index('--') + 1:]; OUT = a[0]; VIEW = a[1] if len(a) > 1 else 'q'
os.makedirs(OUT, exist_ok=True)
sc = bpy.context.scene; rig = bpy.data.objects['SeagullRig']
for o in bpy.data.objects:
    if o.name.startswith('Food_'): o.hide_render = True
sc.render.engine = 'BLENDER_WORKBENCH'; sc.display.shading.light = 'STUDIO'; sc.display.shading.color_type = 'MATERIAL'
sc.display.shading.show_object_outline = True
sc.render.resolution_x, sc.render.resolution_y = 320, 240
cam = bpy.data.objects.new('Cam', bpy.data.cameras.new('Cam')); sc.collection.objects.link(cam); sc.camera = cam
cam.data.lens = 50
pos = dict(q=(1.6, 1.3, 0.9), side=(2.2, 0, 0.25), top=(0, -0.01, 2.6), front=(0, 2.2, 0.3), back=(0.8, -2.0, 0.8))[VIEW]
tgt = Vector((0, 0, 0.18)); cam.location = pos
cam.rotation_euler = (tgt - Vector(pos)).to_track_quat('-Z', 'Y').to_euler()
ad = rig.animation_data
for t in ad.nla_tracks: t.mute = True
for name in ('Flap', 'Glide', 'Land', 'IdleLook', 'Hop', 'PeckEat', 'TakeOff'):
    act = bpy.data.actions[name]
    for t in ad.nla_tracks: t.mute = t.name != name
    f0, f1 = int(act.frame_range[0]), int(act.frame_range[1])
    for k, f in enumerate([f0 + round((f1 - f0) * s) for s in (0, 0.25, 0.5, 0.75)]):
        sc.frame_set(f); sc.render.filepath = os.path.join(OUT, '%s_%d.png' % (name, k)); bpy.ops.render.render(write_still=True)
