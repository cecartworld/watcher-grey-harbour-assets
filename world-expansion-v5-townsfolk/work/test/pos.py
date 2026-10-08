import bpy
bpy.context.scene.frame_set(12)
for ob in bpy.data.objects:
    if ob.type=='ARMATURE' or ob.name.startswith('TF_'):
        print('OBJ', ob.name, ob.type, tuple(round(v,2) for v in ob.matrix_world.translation), [c.name for c in ob.users_collection])
for n in ['PreviewCam_V5Group']:
    o=bpy.data.objects[n]; print('CAM', tuple(round(v,2) for v in o.location))
