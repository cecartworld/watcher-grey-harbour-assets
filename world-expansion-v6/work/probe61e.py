import bpy
from mathutils import Vector
sc=bpy.context.scene; dg=bpy.context.evaluated_depsgraph_get()
def hits(x,y,cols):
    o=Vector((x,y,40)); out=[]
    for _ in range(8):
        h,loc,n,i,ob,m=sc.ray_cast(dg,o,Vector((0,0,-1)))
        if not h: break
        vis = not ob.hide_render and not ob.name.startswith('COL')
        if (vis and not cols) or (cols and ob.name.startswith('COL')): out.append((round(loc.z,2),ob.name[:22],round(n.z,2)))
        o=loc+Vector((0,0,-0.005))
        if len(out)>=1: break
    return out
for x in (-28,-22,-16,-12,8,12,18):
    print('X',x)
    for k in range(0,19):
        y=-17.6+k*0.1
        print('  y%.1f'%y, hits(x,y,False), hits(x,y,True))
