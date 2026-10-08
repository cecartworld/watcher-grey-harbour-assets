import bpy
sc=bpy.context.scene
print("VER",bpy.app.version_string, sc.frame_start, sc.frame_end, sc.render.engine)
for o in sc.objects: print("OBJ",o.name,o.type,[c.name for c in o.users_collection], tuple(round(v,2) for v in o.location))
rig=bpy.data.objects['Human.rig']
for f in (1,30,60,90,120,150):
    sc.frame_set(f)
    p=rig.matrix_world@rig.pose.bones['pelvis'].head
    h=rig.matrix_world@rig.pose.bones['head'].head
    print("F",f,tuple(round(v,2) for v in p),tuple(round(v,2) for v in h), tuple(round(v,2) for v in sc.camera.location))
