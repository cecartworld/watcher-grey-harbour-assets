import bpy, numpy as np
dg=bpy.context.evaluated_depsgraph_get()
for n in ['Human.shoes03','Coat','Human']:
    ob=bpy.data.objects[n]; e=ob.evaluated_get(dg); me=e.to_mesh()
    co=np.array([ob.matrix_world@v.co for v in me.vertices])
    print("BB",n,co.min(0).round(3),co.max(0).round(3), len(co))
    if n=='Human.shoes03':
        L=co[co[:,0]>0]
        print(" left shoe min z",L[:,2].min(), "y range",L[:,1].min(),L[:,1].max())
        low=L[L[:,2]<L[:,2].min()+0.01]; print(" sole pts y range", low[:,1].min(), low[:,1].max())
    e.to_mesh_clear()
coat=bpy.data.objects['Coat']
print("COAT VG",[g.name for g in coat.vertex_groups])
for o in bpy.data.objects:
    if o.type=='MESH':
        print("MAT",o.name,[m.name for m in o.data.materials])
