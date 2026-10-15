# Export only the Pier Thing from harbour-set-v2.blend to a game GLB.
# Read-only use of the .blend: everything else is removed IN MEMORY and the file is never saved.
# blender -b harbour-set-v2.blend -P export_pier_thing.py -- out.glb
import bpy, sys
out = sys.argv[sys.argv.index('--') + 1]
keep = set(o.name for o in bpy.data.collections['PierThing'].all_objects)
for o in list(bpy.data.objects):
    if o.name not in keep:
        bpy.data.objects.remove(o, do_unlink=True)
root = bpy.data.objects['PierThing_Root']
root.location = (0, 0, 0)          # origin between the feet; placed in Godot instead
print('KEEP', sorted(keep))
bpy.ops.export_scene.gltf(filepath=out, export_format='GLB', export_animations=True,
    export_animation_mode='SCENE', export_apply=True, export_yup=True, export_cameras=False, export_lights=False)
print('EXPORTED', out)
