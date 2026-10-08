import bpy
from mathutils import Vector
sc=bpy.context.scene
S=bpy.data.objects['PF_Storehouse']
for o in bpy.data.objects:
    if o.type!='MESH' or o.hide_render or o.name.startswith('COL'): o.hide_viewport=True
bpy.context.view_layer.update(); dg=bpy.context.evaluated_depsgraph_get()
def ray(o,d,skip=('Water',)):
    o=Vector(o); d=Vector(d)
    for _ in range(10):
        h,loc,n,i,ob,m=sc.ray_cast(dg,o,d)
        if not h: return None
        if ob.name in skip: o=loc+d*0.003; continue
        return loc,ob.name,n
print('EAST WALL fine (z=1.0, z=0.4)')
for k in range(0,40):
    y=24.9+k*0.05
    r1=ray((-1.5,y,1.0),(-1,0,0)); r2=ray((-1.5,y,0.4),(-1,0,0))
    print(' y%.2f'%y, (round(r1[0].x,3),r1[1][:14]) if r1 else None, (round(r2[0].x,3),r2[1][:14]) if r2 else None)
print('FLOOR inside (down from z 1.2)')
for p in ((-2.5,25.8),(-2.6,26.2),(-3.0,26.0),(-2.4,26.6),(-3.5,27.0)):
    r=ray((p[0],p[1],1.2),(0,0,-1)); print(' ',p, round(r[0].z,3), r[1])
print('SEABED / under deck')
for p in ((-1.6,24.7),(-1.6,26.8),(-2.05,24.7),(-2.05,26.8),(-2.1,25.4),(-1.2,25.8)):
    r=ray((p[0],p[1],-0.3),(0,0,-1)); print(' ',p, (round(r[0].z,3), r[1]) if r else None)
print('PIER west posts (tops)')
last=-9
for k in range(0,400):
    y=18+k*0.05; r=ray((-1.415,y,3.0),(0,0,-1))
    if r and r[0].z>0.5 and y-last>0.5: print('  post y%.2f top %.2f %s'%(y,r[0].z,r[1])); last=y
for o in bpy.data.objects:
    if 'Rope' in o.name or 'Rail' in o.name: print('ROPEOBJ',o.name,o.type,len(o.data.polygons) if o.type=='MESH' else '', [c.name for c in o.users_collection])
for o in bpy.data.objects:
    if o.name.startswith('COL') and o.type=='MESH':
        cs=[o.matrix_world@Vector(c) for c in o.bound_box]; mn=[min(c[i] for c in cs) for i in range(3)]; mx=[max(c[i] for c in cs) for i in range(3)]
        if mx[0]>-8 and mn[0]<-1.2 and mx[1]>23 and mn[1]<30: print('COLNEAR',o.name,[round(v,2) for v in mn],[round(v,2) for v in mx])
