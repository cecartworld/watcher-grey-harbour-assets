import bpy, sys, importlib, math
from mathutils import Vector
def di(p,k):
    for m in list(sys.modules):
        if m.endswith(p): return getattr(importlib.import_module(m),k)
HumanService=di("mpfb.services.humanservice","HumanService")
TargetService=di("mpfb.services.targetservice","TargetService")
HOP=di("mpfb.entities.objectproperties","HumanObjectProperties")
for ob in list(bpy.data.objects): bpy.data.objects.remove(ob)
b=HumanService.create_human()
for k,v in dict(gender=1.0,age=0.73,muscle=0.3,weight=0.25,height=0.85,proportions=0.6).items():
    HOP.set_value(k,v,entity_reference=b)
TargetService.reapply_macro_details(b)
rig=HumanService.add_builtin_rig(b,"game_engine")
print("BONES",[x.name for x in rig.data.bones])
for n in ["upperarm_l","lowerarm_l","hand_l","upperarm_r","clavicle_l","head","neck_01","thigh_l","calf_l","foot_l","pelvis","spine_03"]:
    bb=rig.data.bones.get(n)
    if bb:
        d=(bb.tail_local-bb.head_local).normalized()
        print(n,tuple(round(x,3) for x in bb.head_local),tuple(round(x,3) for x in bb.tail_local),"angle_from_down",round(math.degrees(d.angle(Vector((0,0,-1)))),1))
print("VG",[g.name for g in b.vertex_groups][:200])
print("MW",rig.matrix_world, b.matrix_world, b.parent)
dg=bpy.context.evaluated_depsgraph_get()
e=b.evaluated_get(dg); zs=[ (b.matrix_world@v.co).z for v in e.data.vertices]; print("H",min(zs),max(zs), len(e.data.vertices))
print("MODS",[(m.name,m.type) for m in b.modifiers])
