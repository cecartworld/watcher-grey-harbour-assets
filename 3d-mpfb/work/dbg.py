import bpy
from mathutils import Vector
dg=bpy.context.evaluated_depsgraph_get()
for ob in bpy.data.objects:
    if ob.type!='MESH': continue
    e=ob.evaluated_get(dg); me=e.to_mesh()
    import numpy as np
    co=np.array([ob.matrix_world@v.co for v in me.vertices])
    print("OB",ob.name,len(co),co.min(0).round(2),co.max(0).round(2))
    e.to_mesh_clear()
