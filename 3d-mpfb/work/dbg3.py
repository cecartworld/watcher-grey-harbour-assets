import bpy, numpy as np
ob=bpy.data.objects["Coat"]; suit=bpy.data.objects["Human.male_elegantsuit01"]
def ev(o, upto=None):
    dg=bpy.context.evaluated_depsgraph_get(); e=o.evaluated_get(dg); me=e.to_mesh()
    c=np.array([v.co[:] for v in me.vertices]); e.to_mesh_clear(); return c
raw=np.array([v.co[:] for v in ob.data.vertices])
for m in ob.modifiers: m.show_viewport = (m.name=="Armature")
arm=ev(ob)
d=np.linalg.norm(arm-raw,axis=1); print("armature disp max",d.max(), "n>2cm",(d>0.02).sum())
bad=np.where(d>0.02)[0]; print("bad z range", raw[bad][:,2].min() if len(bad) else None, raw[bad][:,2].max() if len(bad) else None)
for z in [0.75,0.8,0.85,0.9,0.95,1.0]:
    s=ev(suit); sl=s[np.abs(s[:,2]-z)<0.01]; cl=raw[np.abs(raw[:,2]-z)<0.008]
    print(z,"suit front y min %.3f  coat front y min %.3f | suit x %.3f %.3f coat x %.3f %.3f"%(sl[:,1].min(),cl[:,1].min(),sl[:,0].min(),sl[:,0].max(),cl[:,0].min(),cl[:,0].max()))
