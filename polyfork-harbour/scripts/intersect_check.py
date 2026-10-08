"""count Watcher (body+coat) vertices that fall inside any prop's world bounding box, sampled every 5 frames."""
import bpy
from mathutils import Vector
sc=bpy.context.scene
props=[o for o in bpy.data.objects if o.type=='MESH' and (o.name.startswith('PF_') or o.name=='TelephoneBooth')]
boxes=[]
for o in props:
    ws=[o.matrix_world@v.co for v in o.data.vertices]
    boxes.append((o.name,Vector([min(w[i] for w in ws) for i in range(3)]),Vector([max(w[i] for w in ws) for i in range(3)])))
chars=[bpy.data.objects[n] for n in ('Human','Coat','Human.shoes03','CoatButtonsFlaps') if n in bpy.data.objects]
worst={}
mind={}
for f in range(1,sc.frame_end+1,5):
    sc.frame_set(f); dg=bpy.context.evaluated_depsgraph_get()
    for c in chars:
        me=c.evaluated_get(dg).to_mesh(); M=c.matrix_world
        pts=[M@me.vertices[i].co for i in range(0,len(me.vertices),7)]
        for n,a,b in boxes:
            if a.y-1>max(p.y for p in pts) or b.y+1<min(p.y for p in pts): continue
            k=sum(1 for p in pts if a.x<p.x<b.x and a.y<p.y<b.y and a.z<p.z<b.z)
            if k: worst[n]=max(worst.get(n,0),k)
            # horizontal gap
            dx=min(max(a.x-p.x,p.x-b.x,0)+0*max(a.y-p.y,p.y-b.y,0) for p in pts if a.y-0.05<p.y<b.y+0.05 and p.z<b.z) if any(a.y-0.05<p.y<b.y+0.05 and p.z<b.z for p in pts) else None
            if dx is not None: mind[n]=min(mind.get(n,9),dx)
        c.evaluated_get(dg).to_mesh_clear()
print("INTERSECT inside-bbox counts:",worst)
print("INTERSECT min x-gap where overlapping in y:",{k:round(v,3) for k,v in mind.items()})
# gull on post / props resting on deck
