import bpy
from mathutils import Vector
for o in bpy.data.objects:
    if o.name.startswith('COL') or o.hide_render: o.hide_viewport=True
bpy.context.view_layer.update()
dg=bpy.context.evaluated_depsgraph_get(); sc=bpy.context.scene
for z in (3.0,3.1,3.5,3.6,3.65,3.7,3.75,3.8):
    row=[]
    for i in range(0,47):
        x=-18.3+i*0.2
        h,loc,nrm,idx,ob,mat=sc.ray_cast(dg,Vector((x,-23.0,z)),Vector((0,-1,0)))
        if not h: row.append('.'); continue
        m=ob.data.materials[ob.data.polygons[idx].material_index].name if ob.type=='MESH' and ob.data.materials else '?'
        row.append({'GH_DeadGlass':'G','GH_TownTimber':'T','GH_QuayStone':'S','GH_TownPlaster':'P','GH_V4_Weatherboard':'W','GH_V4_OldPaint':'O','GH_IronStraps':'I','GH_WeatheredWood':'w'}.get(m,m[3:5]) if ob.name=='V4F_Tavern_Front' else (ob.name[:3]))
    print(z,' '.join(row))
print('x ticks from -18.3 step .2')
