import bpy, numpy as np
ob=bpy.data.objects["Coat"]
co=np.array([v.co[:] for v in ob.data.vertices]); print("RAW",len(co),co.min(0).round(2),co.max(0).round(2))
far=np.where(co[:,2]>2.1)[0]; print("far raw",len(far))
print([m.name for m in ob.modifiers], [g.name for g in ob.vertex_groups][:10], len(ob.vertex_groups))
for mname in [m.name for m in ob.modifiers]:
    for m in ob.modifiers: m.show_viewport = True
    idx=[m.name for m in ob.modifiers].index(mname)
    for m in ob.modifiers[idx+1:]: m.show_viewport=False
    dg=bpy.context.evaluated_depsgraph_get(); e=ob.evaluated_get(dg); me=e.to_mesh()
    c=np.array([v.co[:] for v in me.vertices]); print("upto",mname,c.min(0).round(2),c.max(0).round(2)); e.to_mesh_clear()
# weight sums
ws=np.array([sum(g.weight for g in v.groups) for v in ob.data.vertices]); print("wsum min/max",ws.min(),ws.max(), (ws<0.01).sum())
