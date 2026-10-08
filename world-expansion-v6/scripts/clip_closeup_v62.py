"""workbench close-up of the torso (front + 3/4 front-left) at one clip frame -> <out_prefix>_front.png / _q.png
blender -b <blend> -P clip_closeup_v62.py -- <Name> <Clip> <frame> <out_prefix> <zc> <scale>"""
import bpy, sys, math
from mathutils import Vector
a = sys.argv[sys.argv.index('--') + 1:]; NAME, CLIP, FR, OUT, ZC, SC_ = a[0], a[1], int(a[2]), a[3], float(a[4]), float(a[5])
sc = bpy.context.scene; rig = [o for o in bpy.data.objects if o.type == 'ARMATURE'][0]; ad = rig.animation_data
act = [t for t in ad.nla_tracks if t.name == f'{NAME}_{CLIP}'][0].strips[0].action
for t in ad.nla_tracks: t.mute = True
ad.action = act
if hasattr(ad, 'action_slot') and act.slots: ad.action_slot = act.slots[0]
sc.render.engine = 'BLENDER_WORKBENCH'; sc.display.shading.light = 'STUDIO'; sc.display.shading.color_type = 'MATERIAL'
sc.display.shading.show_cavity = True; sc.display.shading.show_object_outline = True
sc.render.resolution_x = 420; sc.render.resolution_y = 420
cam = bpy.data.objects.new('qc', bpy.data.cameras.new('qc')); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = 'ORTHO'; cam.data.ortho_scale = SC_
sc.frame_set(FR); pel = rig.matrix_world @ rig.pose.bones['pelvis'].head
for vn, d in (('front', Vector((0, -1, 0))), ('q', Vector((0.7, -0.7, 0.15)).normalized()), ('side', Vector((1, 0, 0)))):
    cam.location = Vector((pel.x, pel.y, ZC)) + d * 5; cam.rotation_euler = (-d).to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = f'{OUT}_{vn}.png'; bpy.ops.render.render(write_still=True)
print('DONE')
