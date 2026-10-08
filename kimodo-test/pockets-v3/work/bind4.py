import bpy, bmesh
src = bpy.data.objects['Coat']
sim = src.copy(); sim.data = src.data.copy(); sim.name='SIM2'
bpy.context.scene.collection.objects.link(sim)
bm=bmesh.new(); bm.from_mesh(sim.data)
bmesh.ops.triangulate(bm, faces=bm.faces[:])
areas=sorted(f.calc_area() for f in bm.faces)
print('tris', len(bm.faces), 'min area', areas[0], 'under 1e-10', sum(a<1e-10 for a in areas))
bad=[f for f in bm.faces if f.calc_area()<1e-10]
bmesh.ops.delete(bm, geom=bad, context='FACES')
bmesh.ops.dissolve_degenerate(bm, edges=bm.edges[:], dist=1e-6)
bm.to_mesh(sim.data); bm.free(); sim.data.update()
# drop armature on render coat and bind
ob=src
for m in list(ob.modifiers):
    if m.type=='ARMATURE': ob.modifiers.remove(m)
sd=ob.modifiers.new('FollowCloth','SURFACE_DEFORM'); sd.target=sim
bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active=ob
r=bpy.ops.object.surfacedeform_bind(modifier='FollowCloth')
print('bind', r, sd.is_bound)
