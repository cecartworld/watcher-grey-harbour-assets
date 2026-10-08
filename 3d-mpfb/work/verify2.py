import bpy, sys, numpy as np
path=sys.argv[sys.argv.index("--")+1]
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
if path.endswith(".glb"): bpy.ops.import_scene.gltf(filepath=path)
else: bpy.ops.import_scene.fbx(filepath=path)
o=bpy.data.objects["Human_export"]
co=np.array([v.co[:] for v in o.data.vertices]); print("RAW z hist", np.histogram(co[:,2],bins=[0,0.3,0.6,0.9,1.2,1.5,2.0])[0])
dg=bpy.context.evaluated_depsgraph_get(); e=o.evaluated_get(dg); me=e.to_mesh()
co2=np.array([o.matrix_world@v.co for v in me.vertices]); print("EVAL z hist", np.histogram(co2[:,2],bins=[0,0.3,0.6,0.9,1.2,1.5,2.0])[0])
r=[x for x in bpy.data.objects if x.type=='ARMATURE'][0]
for n in ["hand_l","index_02_l","lowerarm_l"]:
    pb=r.pose.bones[n]; print(n,"pose rot",[round(x,3) for x in pb.rotation_quaternion], "head", [round(x,3) for x in (r.matrix_world@pb.head)])
print("mods",[(m.type, getattr(m,'object',None) and m.object.name) for m in o.modifiers], "parent", o.parent and o.parent.name)
