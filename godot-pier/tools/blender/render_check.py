import bpy, sys, math
from mathutils import Vector
argv = sys.argv[sys.argv.index('--') + 1:]
src, out, action = argv[0], argv[1], argv[2]
frames = [int(x) for x in argv[3].split(',')]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=src)
sc = bpy.context.scene
rig = [o for o in bpy.data.objects if o.type == 'ARMATURE'][0]
for t in list(rig.animation_data.nla_tracks): rig.animation_data.nla_tracks.remove(t)
rig.animation_data.action = bpy.data.actions[action]
sc.render.engine = 'BLENDER_WORKBENCH'
sc.display.shading.light = 'STUDIO'; sc.display.shading.color_type = 'TEXTURE'
sc.render.resolution_x, sc.render.resolution_y = 360, 640
cam = bpy.data.objects.new('cam', bpy.data.cameras.new('cam')); sc.collection.objects.link(cam); sc.camera = cam
cam.data.lens = 50
bpy.context.scene.world = bpy.data.worlds.new('w') ; sc.world.color = (0.5,0.5,0.55)
for f in frames:
    sc.frame_set(f)
    for name, pos in (('front', Vector((0, -3.4, 1.1))), ('side', Vector((3.4, 0, 1.1)))):
        cam.location = pos
        d = Vector((0, 0, 0.95)) - pos
        cam.rotation_euler = d.to_track_quat('-Z', 'Y').to_euler()
        sc.render.filepath = f"{out}_{action}_{f:03d}_{name}.png"
        bpy.ops.render.render(write_still=True)
