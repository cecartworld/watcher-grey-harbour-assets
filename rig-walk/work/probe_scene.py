import bpy
sc=bpy.context.scene
print("SCENE",sc.name,sc.render.engine,sc.render.resolution_x,sc.render.resolution_y,sc.frame_start,sc.frame_end)
for o in bpy.data.objects:
    print("OBJ",o.name,o.type,o.parent.name if o.parent else None,[m.type+":"+m.name for m in getattr(o,'modifiers',[])], tuple(round(v,3) for v in o.location), o.hide_render)
arm=[o for o in bpy.data.objects if o.type=='ARMATURE'][0]
print("ARM",arm.name, arm.matrix_world)
for b in arm.data.bones:
    print("BONE",b.name,b.parent.name if b.parent else None,tuple(round(v,3) for v in b.head_local),tuple(round(v,3) for v in b.tail_local), round(b.length,3))
for c in bpy.data.collections: print("COLL",c.name,[o.name for o in c.objects])
