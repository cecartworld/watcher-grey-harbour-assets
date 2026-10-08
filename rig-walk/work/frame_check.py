import bpy
from bpy_extras.object_utils import world_to_camera_view
sc=bpy.context.scene; cam=sc.camera; dg=bpy.context.evaluated_depsgraph_get()
obs=[bpy.data.objects[n] for n in ('Coat','Beanie','Human.shoes03','Human')]
worst=[1,0,1,0]
for f in range(1,151,10):
    sc.frame_set(f); dg=bpy.context.evaluated_depsgraph_get()
    xs=[];ys=[]
    for o in obs:
        e=o.evaluated_get(dg); me=e.to_mesh()
        for v in list(me.vertices)[::25]:
            c=world_to_camera_view(sc,cam,e.matrix_world@v.co); xs.append(c.x); ys.append(c.y)
        e.to_mesh_clear()
    print("FRAME",f,"x %.3f..%.3f  y %.3f..%.3f"%(min(xs),max(xs),min(ys),max(ys)))
