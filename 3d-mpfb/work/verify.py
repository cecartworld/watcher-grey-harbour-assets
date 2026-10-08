import bpy, sys, numpy as np
from mathutils import Vector
path=sys.argv[sys.argv.index("--")+1]
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
if path.endswith(".glb"): bpy.ops.import_scene.gltf(filepath=path)
elif path.endswith(".fbx"): bpy.ops.import_scene.fbx(filepath=path)
else:
    bpy.ops.wm.open_mainfile(filepath=path)
    unpacked=[i.name for i in bpy.data.images if i.packed_file is None and i.source=='FILE']
    print("UNPACKED images:", unpacked, "total images", len(bpy.data.images))
dg=bpy.context.evaluated_depsgraph_get()
for o in bpy.data.objects:
    if o.type=='ARMATURE': print("ARM",o.name,len(o.data.bones))
    if o.type=='MESH':
        e=o.evaluated_get(dg); me=e.to_mesh()
        co=np.array([o.matrix_world@v.co for v in me.vertices]) if len(me.vertices) else np.zeros((1,3))
        print("MESH %-40s v=%6d mats=%s z=[%.2f,%.2f] x=[%.2f,%.2f]"%(o.name,len(me.vertices),[m.name for m in o.data.materials][:3],co[:,2].min(),co[:,2].max(),co[:,0].min(),co[:,0].max()))
        e.to_mesh_clear()
