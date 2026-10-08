import bpy
from mathutils import Vector
R=bpy.data.objects['BUREAU_OF_SAND']; M=R.matrix_world
dg=bpy.context.evaluated_depsgraph_get()
for x,z in [(0,0.15),(0,0.25),(0.03,0.2),(-0.2,0.25),(0.155,0.25),(0.0,0.36)]:
    o=M@Vector((x,-0.6,z)); d=(M.to_3x3()@Vector((0,1,0))).normalized()
    hit,loc,n,i,ob,mx=bpy.context.scene.ray_cast(dg,o,d)
    print('RAY',x,z,hit, ob.name if ob else None, tuple(round(v,3) for v in (M.inverted()@loc)) if hit else None)
fw=bpy.data.objects['BUREAU_FrontWall']; print('FW polys',len(fw.data.polygons), 'parent', fw.parent.name)
