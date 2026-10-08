import bpy
from mathutils import Quaternion, Vector
rig=bpy.data.objects['Human.rig']; act=rig.animation_data.action; print('ACT',act.name,act.frame_range)
for fc in act.fcurves:
    if '"head"' in fc.data_path or '"neck_01"' in fc.data_path: print(fc.data_path,fc.array_index,len(fc.keyframe_points))
print([b.name for b in rig.pose.bones if 'neck' in b.name or 'head' in b.name])
print('rotmode',rig.pose.bones['head'].rotation_mode)
eye=bpy.data.objects['Human.high-poly']
sc=bpy.context.scene
def eyec():
    dg=bpy.context.evaluated_depsgraph_get(); e=eye.evaluated_get(dg); m=e.to_mesh()
    c=sum((e.matrix_world@v.co for v in m.vertices),Vector())/len(m.vertices); e.to_mesh_clear(); return c
sc.frame_set(60); h=rig.matrix_world@rig.pose.bones['head'].head; print('head',h,'eye',eyec())
pb=rig.pose.bones['head']; q0=pb.rotation_quaternion.copy()
for s in (1,-1):
    pb.rotation_quaternion=q0@Quaternion((1,0,0),s*0.12); bpy.context.view_layer.update(); print('sign',s,'eye',eyec())
pb.rotation_quaternion=q0
print([o.name for o in bpy.data.objects if o.parent==rig or (o.parent and o.parent.parent==rig)])
print('fp',sc.render.filepath, sc.frame_start, sc.frame_end)
for o in bpy.data.objects:
    if o.type=='LIGHT': print('L',o.name,o.data.type,o.data.energy,tuple(o.data.color),o.parent.name if o.parent else None)
