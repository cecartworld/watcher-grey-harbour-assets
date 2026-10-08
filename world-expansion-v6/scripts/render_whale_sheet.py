"""whale clip check sheet (Workbench, ortho side view, water plane at z=0; nothing is saved). args: out_dir"""
import bpy, sys, os, math
a = sys.argv[sys.argv.index('--') + 1:]; OUT = a[0]; os.makedirs(OUT, exist_ok=True)
sc = bpy.context.scene; rig = bpy.data.objects['WhaleRig']
sc.render.engine = 'BLENDER_WORKBENCH'; sc.display.shading.light = 'STUDIO'; sc.display.shading.color_type = 'MATERIAL'
sc.display.shading.show_object_outline = True
sc.render.resolution_x, sc.render.resolution_y = 400, 240
bpy.ops.mesh.primitive_plane_add(size=300, location=(0, 4, 0)); wp = bpy.context.object
wm = bpy.data.materials.new('W'); wm.diffuse_color = (0.25, 0.3, 0.36, 1); wp.data.materials.append(wm)
cam = bpy.data.objects.new('Cam', bpy.data.cameras.new('Cam')); sc.collection.objects.link(cam); sc.camera = cam
cam.data.lens = 50
from mathutils import Vector
cam.location = (48, 2, 3.5); cam.rotation_euler = (Vector((0, 5, 1.5)) - Vector(cam.location)).to_track_quat('-Z', 'Y').to_euler()
ad = rig.animation_data
for name in ('Surface', 'Blow', 'FlukeDive', 'Breach'):
    for t in ad.nla_tracks: t.mute = t.name != name
    act = bpy.data.actions[name]; f0, f1 = int(act.frame_range[0]), int(act.frame_range[1])
    for k, s in enumerate((0, 0.2, 0.4, 0.6, 0.8, 1.0)):
        sc.frame_set(f0 + round((f1 - f0) * s)); sc.render.filepath = os.path.join(OUT, '%s_%d.png' % (name, k))
        bpy.ops.render.render(write_still=True)
