import bpy
from mathutils import Vector
lip=bpy.data.objects['COL_StairTopLip-convcolonly']
for o in bpy.data.objects:
    o.hide_viewport = not o.name.startswith('COL') or o==lip
bpy.context.view_layer.update(); dg=bpy.context.evaluated_depsgraph_get(); sc=bpy.context.scene
def top(x,y,excl=()):
    p=Vector((x,y,30)); 
    h,loc,n,i,ob,m=sc.ray_cast(dg,p,Vector((0,0,-1)))
    return (round(loc.z,3),ob.name[:34]) if h else None
X0,X1,Y0,Y1=-7.96,-6.24,-52.21,-50.91
print('lip verts z', sorted(set(round((lip.matrix_world@v.co).z,3) for v in lip.data.vertices)))
for face,pts in (('N(+y, Godot -Z)',[(X0+f*(X1-X0),Y1+d) for f in (0.1,0.5,0.9) for d in (0.05,0.3,0.6)]),
                 ('S(-y, Godot +Z)',[(X0+f*(X1-X0),Y0-d) for f in (0.1,0.5,0.9) for d in (0.05,0.3,0.6)]),
                 ('W(-x)',[(X0-d,Y0+f*(Y1-Y0)) for f in (0.1,0.5,0.9) for d in (0.05,0.3,0.6)]),
                 ('E(+x)',[(X1+d,Y0+f*(Y1-Y0)) for f in (0.1,0.5,0.9) for d in (0.05,0.3,0.6)])):
    print(face); [print('  ',tuple(round(c,2) for c in p),top(*p)) for p in pts]
# visual mesh ground near
for o in bpy.data.objects:
    o.hide_viewport = o.name.startswith('COL') or o.hide_render
bpy.context.view_layer.update(); dg=bpy.context.evaluated_depsgraph_get()
print('VISUAL'); 
for p in [(-7.1,-50.7),(-7.1,-50.3),(-8.2,-51.5),(-8.6,-51.5),(-7.1,-51.5)]:
    h,loc,n,i,ob,m=sc.ray_cast(dg,Vector((p[0],p[1],30)),Vector((0,0,-1))); print(p, round(loc.z,3), ob.name)
