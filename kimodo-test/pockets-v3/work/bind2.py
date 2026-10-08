import bpy, bmesh
sc = bpy.context.scene
# build a fresh tri sim from current Coat if CoatSim exists use it
sim = bpy.data.objects.get('CoatSim')
print('sim faces', len(sim.data.polygons), 'verts', len(sim.data.vertices))
bm = bmesh.new(); bm.from_mesh(sim.data)
print('concave before', sum(1 for f in bm.faces if not f.calc_area() or len(f.verts)>3))
bmesh.ops.triangulate(bm, faces=bm.faces[:])
print('faces after', len(bm.faces), 'ngon', sum(1 for f in bm.faces if len(f.verts)>3))
bm.to_mesh(sim.data); bm.free()
ob = bpy.data.objects['Coat']
# remove old
for n in ('FollowCloth','SD2'):
    m = ob.modifiers.get(n)
    if m: ob.modifiers.remove(m)
# also remove armature? coat still has armature in the OLD file? check
print('coat mods', [m.type for m in ob.modifiers])
sd = ob.modifiers.new('FollowCloth','SURFACE_DEFORM'); sd.target = sim
bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True)
bpy.context.view_layer.objects.active = ob
r = bpy.ops.object.surfacedeform_bind(modifier='FollowCloth')
print('result', r, 'bound', sd.is_bound)
rig = bpy.data.objects['Human.rig']
for pp, clon in (('REST', True), ('REST', False), ('POSE', False)):
    rig.data.pose_position = pp; sim.modifiers['ClothSim'].show_viewport = clon
    bpy.context.view_layer.update()
    r = bpy.ops.object.surfacedeform_bind(modifier='FollowCloth')  # unbind
    r = bpy.ops.object.surfacedeform_bind(modifier='FollowCloth')
    print(pp, 'cloth', clon, 'bound', sd.is_bound)
