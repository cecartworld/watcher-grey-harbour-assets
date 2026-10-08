import bpy, sys
from bpy_extras.object_utils import world_to_camera_view as w2c
from mathutils import Vector
sc=bpy.context.scene; cam=sc.camera; rig=bpy.data.objects['Human.rig']
parts=[o for o in bpy.data.objects if o.name.startswith('PierThing_') and o.type=='MESH']
props=[o for o in bpy.data.objects if o.type=='MESH' and not o.name.startswith('PierThing') and o.name not in ('Human',) and not (o.parent==rig)]
bones=['head','foot_l','foot_r','hand_l','hand_r','upperarm_l','upperarm_r','pelvis']
for f in (1,20,40,60,80,100,120,150):
    sc.frame_set(f)
    cs=[]
    for o in parts:
        cs+=[w2c(sc,cam,o.matrix_world@Vector(c)) for c in o.bound_box]
    x0,x1,y0,y1=min(c.x for c in cs),max(c.x for c in cs),min(c.y for c in cs),max(c.y for c in cs); d=min(c.z for c in cs)
    pts=[w2c(sc,cam,rig.matrix_world@rig.pose.bones[b].head) for b in bones]
    top=w2c(sc,cam,rig.matrix_world@rig.pose.bones['head'].tail+Vector((0,0,0.12)))
    hx0,hx1=min(p.x for p in pts)-0.04,max(p.x for p in pts)+0.04; hy1=top.y
    e=[w2c(sc,cam,bpy.data.objects[n].matrix_world.translation) for n in ('PierThing_Eye_L','PierThing_Eye_R')]
    hits=[]
    for o in props:
        c2=[w2c(sc,cam,o.matrix_world@Vector(c)) for c in o.bound_box]
        if min(c.z for c in c2)<=0 or min(c.z for c in c2)>d: continue
        px0,px1=min(c.x for c in c2),max(c.x for c in c2); py0,py1=min(c.y for c in c2),max(c.y for c in c2)
        ox=max(0,min(x1,px1)-max(x0,px0)); oy=max(0,min(y1,py1)-max(y0,py0))
        if ox*oy>0.02*(x1-x0)*(y1-y0): hits.append('%s(%.2f)'%(o.name,ox*oy/((x1-x0)*(y1-y0))))
    print('PT f%d thing x %.3f-%.3f y %.3f-%.3f h=%.3f d=%.1f | him x %.3f-%.3f top %.3f | eyes (%.3f,%.3f) | occ: %s'%(f,x0,x1,y0,y1,y1-y0,d,hx0,hx1,hy1,e[0].x,e[0].y,' '.join(hits)))
