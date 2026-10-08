import bpy
from bpy_extras.object_utils import world_to_camera_view as w2c
from mathutils import Vector
sc=bpy.context.scene; cam=sc.camera; rig=bpy.data.objects['Human.rig']
bones=['head','foot_l','foot_r','hand_l','hand_r','upperarm_l','upperarm_r','pelvis']
def rect(o):
    c2=[w2c(sc,cam,o.matrix_world@Vector(c)) for c in o.bound_box]; return min(c.x for c in c2),max(c.x for c in c2),min(c.y for c in c2),max(c.y for c in c2)
for f in (1,30,60,90,120,150):
    sc.frame_set(f)
    pts=[w2c(sc,cam,rig.matrix_world@rig.pose.bones[b].head) for b in bones]
    s='f%3d him %.2f-%.2f '%(f,min(p.x for p in pts),max(p.x for p in pts))
    for n in ('TelephoneBooth','PF_LanternPost','PF_Crate_Stack','PF_Crate_Hero','PF_NetRack'):
        o=bpy.data.objects.get(n)
        if o: r=rect(o); s+='%s %.2f-%.2f(y<%.2f) '%(n[3:9] if n.startswith('PF') else 'Booth',r[0],r[1],r[3])
    s+='| cand'
    for y in (18,21.5,26):
        for x in (-1.1,-0.6,0.3,1.2):
            s+=' %.0f/%.1f:%.2f'%(y,x,w2c(sc,cam,Vector((x,y,1.7))).x)
    print('C',s)
print([o.name for o in bpy.data.objects if o.name.startswith('PF_')])
