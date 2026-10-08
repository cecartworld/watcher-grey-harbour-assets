import bpy
from bpy_extras.object_utils import world_to_camera_view as w2c
sc=bpy.context.scene; rig=bpy.data.objects['Human.rig']
for f in (1,60,100,132,150):
    sc.frame_set(f); p=w2c(sc,sc.camera,rig.matrix_world@rig.pose.bones['head'].tail)
    q=w2c(sc,sc.camera,rig.matrix_world@rig.pose.bones['head'].head)
    print("FACE",f,round(p.x*1080),round((1-p.y)*1920),round(q.x*1080),round((1-q.y)*1920))
