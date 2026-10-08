import bpy
from bpy_extras.object_utils import world_to_camera_view as w2c
from mathutils import Vector
sc=bpy.context.scene; cam=sc.camera; rig=bpy.data.objects['Human.rig']
FR=list(range(1,151,8))+[150]
him=[]
for f in FR:
    sc.frame_set(f)
    xs=[]
    for b in ('head','spine_03','pelvis','upperarm_l','upperarm_r','hand_l','hand_r'):
        xs.append(w2c(sc,cam,rig.matrix_world@rig.pose.bones[b].head).x)
    pts=[w2c(sc,cam,cam.matrix_world.translation*0+ (rig.matrix_world@rig.pose.bones[b].head)) for b in ('head',)]
    him.append((min(xs),max(xs)))
import itertools
res=[]
for y in (6,9,12,15,18,21):
    for x in (-1.2,-0.9,-0.6,-0.3,0,0.3,0.6,0.9,1.2):
        clear=0; seq=[]
        for i,f in enumerate(FR):
            sc.frame_set(f); p=w2c(sc,cam,Vector((x,y,1.8))).x; seq.append(p)
            if p<him[i][0]-0.03 or p>him[i][1]+0.03: clear+=1
        res.append((clear,y,x,seq[0],seq[len(seq)//2],seq[-1]))
for r in sorted(res,reverse=True)[:20]: print('G clear %d/%d y=%g x=%g  scr %.2f %.2f %.2f'%(r[0],len(FR),r[1],r[2],r[3],r[4],r[5]))
print('G him',[('%.2f-%.2f'%h) for h in him])
