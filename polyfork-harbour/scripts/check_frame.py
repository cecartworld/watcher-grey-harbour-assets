"""screen-space check: Watcher rect vs props that are nearer to camera; prints overlaps and his size/position."""
import bpy, sys
from bpy_extras.object_utils import world_to_camera_view as w2c
from mathutils import Vector
sc=bpy.context.scene; cam=sc.camera; rig=bpy.data.objects['Human.rig']
props=[o for o in bpy.data.objects if o.type=='MESH' and (o.name.startswith('PF_') or o.name=='TelephoneBooth')]
bones=['head','foot_l','foot_r','hand_l','hand_r','upperarm_l','upperarm_r','pelvis']
for f in range(1,sc.frame_end+1,10):
    sc.frame_set(f)
    pts=[w2c(sc,cam,rig.matrix_world@rig.pose.bones[b].head) for b in bones]
    top=w2c(sc,cam,rig.matrix_world@rig.pose.bones['head'].tail+Vector((0,0,0.12)))
    xs=[p.x for p in pts]; ys=[p.y for p in pts]+[top.y]; dist=min(p.z for p in pts)
    x0,x1,y0,y1=min(xs)-0.04,max(xs)+0.04,min(ys)-0.02,max(ys)
    hits=[]
    for o in props:
        cs=[w2c(sc,cam,o.matrix_world@Vector(c)) for c in o.bound_box]
        if min(c.z for c in cs)<=0: continue
        px0,px1=min(c.x for c in cs),max(c.x for c in cs); py0,py1=min(c.y for c in cs),max(c.y for c in cs)
        near=min(c.z for c in cs)<dist
        ox=max(0,min(x1,px1)-max(x0,px0)); oy=max(0,min(y1,py1)-max(y0,py0))
        if near and ox>0 and oy>0: hits.append('%s(%.2f)'%(o.name,ox*oy/((x1-x0)*(y1-y0))))
        if f==1 or f==sc.frame_end: print('   P',f,o.name,'x %.2f-%.2f y %.2f-%.2f'%(px0,px1,py0,py1))
    print('CHK f%d him x %.2f-%.2f y %.2f-%.2f h=%.2f d=%.1f  occl: %s'%(f,x0,x1,y0,y1,y1-y0,dist,' '.join(hits)))
