import bpy
from mathutils import Vector
S=bpy.data.objects['PF_Storehouse']
print('MATS',[m.name for m in S.data.materials], 'parent', S.parent, 'loc', S.location[:], 'rot', S.rotation_euler[:], 'scale', S.scale[:], S.get('polyfork_id'))
for o in bpy.data.objects:
    if o.type!='MESH' or o.hide_render or o.name!='PF_Storehouse': o.hide_viewport=True
bpy.context.view_layer.update(); dg=bpy.context.evaluated_depsgraph_get(); sc=bpy.context.scene
print('EAST FACE x (ray from x=+1 toward -x) rows z / cols y')
for z in (-1.5,-0.5,0.2,0.6,1.0,1.5,2.2,3.0,3.8):
    row=[]
    for k in range(12):
        y=24.3+k*0.45; h,loc,n,*_=sc.ray_cast(dg,Vector((1.0,y,z)),Vector((-1,0,0))); row.append('%6.2f'%loc.x if h else '   .  ')
    print('%5.1f'%z,' '.join(row))
print('TOP z (down rays) rows x / cols y')
for k2 in range(12):
    x=-7.5+k2*0.5; row=[]
    for k in range(12):
        y=24.3+k*0.45; h,loc,n,*_=sc.ray_cast(dg,Vector((x,y,10)),Vector((0,0,-1))); row.append('%6.2f'%loc.z if h else '   .  ')
    print('%5.1f'%x,' '.join(row))
# floor: rays up from below inside
print('UNDERSIDE (up rays from z=-1)')
for k2 in range(12):
    x=-7.5+k2*0.5; row=[]
    for k in range(12):
        y=24.3+k*0.45; h,loc,n,*_=sc.ray_cast(dg,Vector((x,y,-1.0)),Vector((0,0,1))); row.append('%6.2f'%loc.z if h else '   .  ')
    print('%5.1f'%x,' '.join(row))
for o in bpy.data.objects:
    if o.name.startswith('COL') and 'Store' in o.name: print('COLS', o.name)
