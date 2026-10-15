import bpy, sys
from mathutils import Vector
argv = sys.argv[sys.argv.index('--') + 1:]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=argv[0])
sc = bpy.context.scene
for o in bpy.data.objects:
    if o.name == 'Icosphere': o.hide_render = True
rig = [o for o in bpy.data.objects if o.type == 'ARMATURE'][0]
for t in list(rig.animation_data.nla_tracks): rig.animation_data.nla_tracks.remove(t)
rig.animation_data.action = None
sc.render.engine = 'BLENDER_WORKBENCH'; sc.display.shading.light = 'STUDIO'; sc.display.shading.color_type = 'TEXTURE'
sc.render.resolution_x, sc.render.resolution_y = 500, 500
cam = bpy.data.objects.new('cam', bpy.data.cameras.new('cam')); sc.collection.objects.link(cam); sc.camera = cam
for nm, pos, tgt, lens in (('face', Vector((0.35, -1.0, 1.62)), Vector((0, 0, 1.55)), 70), ('body', Vector((1.2, -3.2, 1.2)), Vector((0, 0, 0.95)), 40)):
    cam.data.lens = lens; cam.location = pos
    cam.rotation_euler = (tgt - pos).to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = argv[1] + '_' + nm + '.png'; bpy.ops.render.render(write_still=True)
