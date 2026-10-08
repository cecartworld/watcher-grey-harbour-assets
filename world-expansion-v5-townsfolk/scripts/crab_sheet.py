"""Import each crab GLB in an empty scene, list its clips, render one Workbench frame per clip (sheet check)."""
import bpy, sys, os, glob, json, math
from mathutils import Vector
a = sys.argv[sys.argv.index('--') + 1:]; d, outp = a[0], a[1]
res = {}
for f in sorted(glob.glob(os.path.join(d, '*.glb'))):
    bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene
    bpy.ops.import_scene.gltf(filepath=f)
    rig = [o for o in bpy.data.objects if o.type == 'ARMATURE'][0]
    meshes = [o for o in bpy.data.objects if o.type == 'MESH' and any(m.type == 'ARMATURE' for m in o.modifiers)]
    nm = os.path.basename(f)[:-4]
    res[nm] = dict(clips={ac.name: int(ac.frame_range[1] - ac.frame_range[0] + 1) for ac in bpy.data.actions}, bones=len(rig.data.bones),
                   tris=sum(len(o.data.polygons) for o in meshes))
    sc.render.engine = 'BLENDER_WORKBENCH'; sc.display.shading.light = 'STUDIO'; sc.display.shading.color_type = 'MATERIAL'
    sc.render.resolution_x, sc.render.resolution_y = 320, 240
    cd = bpy.data.cameras.new('c'); cd.lens = 50; cd.clip_start = 0.005; cam = bpy.data.objects.new('c', cd); sc.collection.objects.link(cam); sc.camera = cam
    cam.location = (0.16, -0.22, 0.14); cam.rotation_euler = (Vector((0, -0.02, 0.04)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
    for ac in bpy.data.actions:
        rig.animation_data.action = ac
        if hasattr(rig.animation_data, 'action_slot') and ac.slots: rig.animation_data.action_slot = ac.slots[0]
        fr = int(ac.frame_range[0] + (ac.frame_range[1] - ac.frame_range[0]) * 0.3)
        sc.frame_set(fr); sc.render.filepath = f'{outp}_{ac.name}.png'; bpy.ops.render.render(write_still=True)
json.dump(res, open(outp + '.json', 'w'), indent=1); print('CRABS', json.dumps(res))
