import bpy, math
sc=bpy.context.scene; rig=bpy.data.objects['Human.rig']; P=rig.pose.bones
out=[]
for f in range(1,151,6):
    sc.frame_set(f)
    d=(P['head'].tail-P['head'].head).normalized(); s=(P['spine_03'].tail-P['spine_03'].head).normalized()
    out.append(f"{f}:{math.degrees(math.atan2(-d.y,d.z)):.0f}/{math.degrees(math.atan2(-s.y,s.z)):.0f}")
print("HP"," ".join(out))
bpy.ops.import_anim.bvh(filepath='/workspace/watcher-grey-harbour/rig-walk/mocap/91_14.bvh', global_scale=1.0, frame_start=1, use_fps_scale=False)
ob=bpy.context.object; Q=ob.pose.bones; out=[]
for f in range(1580,2330,30):
    sc.frame_set(f)
    h=ob.matrix_world@Q['Head'].head; n=ob.matrix_world@Q['Neck'].head; t=ob.matrix_world@Q['Head'].tail
    d=(t-h).normalized(); 
    out.append(f"{f}:{math.degrees(math.atan2(-d.y,d.z)):.0f}")
print("SRC"," ".join(out))
