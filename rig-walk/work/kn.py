import bpy, math
sc=bpy.context.scene; rig=bpy.data.objects['Human.rig']; P=rig.pose.bones
for f in range(1,157,3):
    sc.frame_set(f)
    def ang(s):
        a=(P['thigh_'+s].tail-P['thigh_'+s].head); b=(P['calf_'+s].tail-P['calf_'+s].head); return round(math.degrees(a.angle(b)))
    print("K",f, round(P['pelvis'].head.z,3), ang('l'), ang('r'), round(P['foot_l'].head.z,3), round(P['foot_r'].head.z,3))
