import bpy, math
from mathutils import Vector
bpy.ops.import_anim.bvh(filepath='/workspace/watcher-grey-harbour/rig-walk/mocap/91_14.bvh', global_scale=1.0, frame_start=1, use_fps_scale=False)
ob=bpy.context.object; sc=bpy.context.scene
sc.frame_set(1)
P=lambda n: ob.matrix_world@ob.pose.bones[n].head
T=lambda n: ob.matrix_world@ob.pose.bones[n].tail
for n in ['Hips','LeftUpLeg','LeftLeg','LeftFoot','LeftToeBase','LeftShoulder','LeftArm','LeftForeArm','LeftHand','LeftFingerBase','Spine','Spine1','Neck','Neck1','Head']:
    print("F1",n,tuple(round(v,2) for v in P(n)),tuple(round(v,2) for v in T(n)), round(ob.data.bones[n].length,2))
for f in range(1560,2420,20):
    sc.frame_set(f); h=P('Hips'); print("TRAJ",f,round(h.x,1),round(h.y,1),round(h.z,2), round(P('LeftToeBase').z,2), round(P('RightToeBase').z,2))
