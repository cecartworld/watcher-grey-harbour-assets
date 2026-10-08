import bpy, sys, math, glob, os
from mathutils import Vector
for f in sorted(glob.glob('/workspace/watcher-grey-harbour/rig-walk/mocap/*.bvh')):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_anim.bvh(filepath=f, global_scale=1.0, frame_start=1, use_fps_scale=False, rotate_mode='NATIVE', axis_forward='-Z', axis_up='Y')
    ob=bpy.context.object; act=ob.animation_data.action
    fr=act.frame_range; n=int(fr[1])
    sc=bpy.context.scene
    pts=[]; feet=[]
    step=4
    for i in range(1,n+1,step):
        sc.frame_set(i)
        h=ob.matrix_world@ob.pose.bones['Hips'].head
        lf=ob.matrix_world@ob.pose.bones['LeftToeBase'].head
        rf=ob.matrix_world@ob.pose.bones['RightToeBase'].head
        pts.append(h.copy()); feet.append((lf.z,rf.z))
    # scale
    sc.frame_set(1)
    hh=(ob.matrix_world@ob.pose.bones['Hips'].head).z
    # speed per second in windows of 1s (120 frames)
    w=120//step
    segs=[]
    for k in range(0,len(pts)-w,w):
        d=(pts[k+w]-pts[k]); d.z=0
        segs.append((round(d.length,2), round(math.degrees(math.atan2(d.y,d.x))) ))
    print("BVH",os.path.basename(f),"frames",n,"hipZ_f1",round(hh,2),"minHipZ",round(min(p.z for p in pts),2),"maxHipZ",round(max(p.z for p in pts),2))
    print("  per-sec (dist,heading):",segs)
