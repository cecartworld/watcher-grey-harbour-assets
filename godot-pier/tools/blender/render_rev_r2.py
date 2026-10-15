"""Look-dev check for build_revenant.py round 2: face, hands and the glide/float poses (workbench renders)."""
import bpy, sys
from mathutils import Vector
argv = sys.argv[sys.argv.index('--') + 1:]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=argv[0])
sc = bpy.context.scene
rig = [o for o in bpy.data.objects if o.type == 'ARMATURE'][0]
acts = {a.name: a for a in bpy.data.actions}
print("ACTIONS", list(acts))
for t in list(rig.animation_data.nla_tracks): rig.animation_data.nla_tracks.remove(t)
sc.render.engine = 'BLENDER_WORKBENCH'; sc.display.shading.light = 'STUDIO'; sc.display.shading.color_type = 'OBJECT'
w = bpy.data.worlds.new('w'); sc.world = w; w.color = (0.35, 0.37, 0.4)
sc.render.resolution_x, sc.render.resolution_y = 420, 420
cam = bpy.data.objects.new('cam', bpy.data.cameras.new('cam')); sc.collection.objects.link(cam); sc.camera = cam
def shot(nm, pos, tgt, lens):
    cam.data.lens = lens; cam.location = pos
    cam.rotation_euler = (tgt - pos).to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = argv[1] + '_' + nm + '.png'; bpy.ops.render.render(write_still=True)
rig.animation_data.action = None
shot('face', Vector((0.3, -1.2, 1.7)), Vector((0, 0, 1.64)), 70)
for o in bpy.data.objects:
    if o.type == 'MESH' and 'Shroud' in o.name: o.hide_render = True
for an in ('Revenant_Float', 'Revenant_Glide'):
    a = [x for n, x in acts.items() if n.startswith(an)][0]
    rig.animation_data.action = a
    if getattr(rig.animation_data, 'action_slot', None) is None and len(a.slots): rig.animation_data.action_slot = a.slots[0]
    sc.frame_set(12)
    shot(an + '_body', Vector((1.6, -3.0, 1.1)), Vector((0, 0, 0.95)), 40)
    shot(an + '_side', Vector((3.2, 0.0, 1.1)), Vector((0, 0, 0.95)), 40)
    shot(an + '_hand', Vector((0.9, -0.9, 1.0)), Vector((0.3, 0, 0.95)), 60)
