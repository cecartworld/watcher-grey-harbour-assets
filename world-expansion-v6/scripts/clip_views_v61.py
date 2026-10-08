"""quick workbench views of a townsfolk walk cycle (front, side, back) for clipping checks -> work/clip61/<Name>_<tag>.png"""
import bpy, sys, math, os
from mathutils import Vector
a = sys.argv[sys.argv.index('--') + 1:]; NAME, TAG = a[0], a[1]; FR = [int(x) for x in a[2].split(',')]; CLIP = a[3] if len(a) > 3 else 'Walk'
sc = bpy.context.scene; rig = [o for o in bpy.data.objects if o.type == 'ARMATURE'][0]; ad = rig.animation_data
act = [t for t in ad.nla_tracks if t.name == f'{NAME}_{CLIP}'][0].strips[0].action
for t in ad.nla_tracks: t.mute = True
ad.action = act
if hasattr(ad, 'action_slot') and act.slots: ad.action_slot = act.slots[0]
HL = a[4].split(',') if len(a) > 4 else []
cols = [(0.9, 0.1, 0.1, 1), (0.1, 0.5, 0.95, 1), (0.95, 0.8, 0.1, 1)]
for k, h in enumerate(HL):
    o = bpy.data.objects.get(NAME + '_' + h)
    if o:
        m = bpy.data.materials.new('hl%d' % k); m.diffuse_color = cols[k % 3]; o.data.materials.clear(); o.data.materials.append(m)
sc.render.engine = 'BLENDER_WORKBENCH'; sc.display.shading.light = 'STUDIO'; sc.display.shading.color_type = 'MATERIAL'
sc.display.shading.show_cavity = True; sc.display.shading.show_object_outline = True
sc.render.resolution_x = 320; sc.render.resolution_y = 480; sc.render.film_transparent = False
cam = bpy.data.objects.new('qc', bpy.data.cameras.new('qc')); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = 'ORTHO'; H = max((o.matrix_world @ Vector(c)).z for o in rig.children if o.type == 'MESH' for c in o.bound_box)
cam.data.ortho_scale = H * 1.08
import subprocess
outs = []
for f in FR:
    sc.frame_set(f); pel = rig.matrix_world @ rig.pose.bones['pelvis'].head
    for vn, d in (('front', Vector((0, -1, 0))), ('side', Vector((1, 0, 0))), ('back', Vector((0, 1, 0)))):
        cam.location = Vector((pel.x, pel.y, H / 2)) + d * 5
        cam.rotation_euler = (-d).to_track_quat('-Z', 'Y').to_euler()
        p = f'/tmp/qc_{NAME}_{f}_{vn}.png'; sc.render.filepath = p; bpy.ops.render.render(write_still=True); outs.append(p)
print('VIEWS', ' '.join(outs))
