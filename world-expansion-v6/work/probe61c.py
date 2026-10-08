import bpy
from mathutils import Vector
for o in bpy.data.objects:
    if o.name not in ('PF_TavernSignPost',): o.hide_viewport=True
bpy.context.view_layer.update(); dg=bpy.context.evaluated_depsgraph_get(); sc=bpy.context.scene
for k in range(20):
    z=1.75-k*0.06; row=''
    for i in range(30):
        x=-10.0+i*0.05
        h,loc,*_=sc.ray_cast(dg,Vector((x,-24.0,z)),Vector((0,-1,0)))
        row+= '#' if h else '.'
    print(round(z,2),row, 'y' , )
o=bpy.data.objects['EXP_SignText_Tavern_b']; print('verts', len(o.data.vertices), o.location[:], o.matrix_world.to_3x3()[0][:])
