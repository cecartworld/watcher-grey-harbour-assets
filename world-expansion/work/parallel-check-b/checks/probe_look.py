import bpy
sc=bpy.context.scene
w=sc.world
for n in w.node_tree.nodes:
    print('WN',n.name,n.bl_idname,[(i.name,round(i.default_value,4) if isinstance(i.default_value,float) else None, i.is_linked) for i in n.inputs if hasattr(i,'default_value') and not hasattr(i.default_value,'__len__')])
    if n.bl_idname=='ShaderNodeValToRGB': print('  ramp',[(round(e.position,3),tuple(round(c,3) for c in e.color)) for e in n.color_ramp.elements])
    if n.bl_idname=='ShaderNodeMapRange': print('  mr',[round(i.default_value,3) for i in n.inputs[1:5]])
e=sc.eevee
print('EEVEE vol', e.volumetric_tile_size, e.volumetric_samples, e.volumetric_start, e.volumetric_end, e.use_volumetric_shadows, 'shadows', getattr(e,'shadow_ray_count',None))
nt=sc.node_tree
for n in nt.nodes: print('CN',n.name,n.bl_idname, n.label)
for l in nt.links: print('CL',l.from_node.name,l.from_socket.name,'->',l.to_node.name,l.to_socket.name)
gm=bpy.data.objects['GroundMist']; print('mist',[tuple(round(v,1) for v in gm.dimensions)], tuple(gm.location))
cam=sc.camera; print('cam',cam.data.dof.use_dof, cam.data.clip_end)
for o in bpy.data.objects:
    if o.animation_data and o.animation_data.action: pass
print('Water',bpy.data.objects['Water'].dimensions, bpy.data.objects['Water'].location)
print('vl passes', sc.view_layers[0].use_pass_normal, sc.view_layers[0].use_pass_z)
