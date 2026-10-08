import bpy
w=bpy.context.scene.world
for l in w.node_tree.links: print('WL', l.from_node.name, l.from_socket.name,'->', l.to_node.name, l.to_socket.name)
r=[n for n in w.node_tree.nodes if n.type=='VALTORGB'][0]
print('RAMP',[(round(e.position,2),tuple(round(c,3) for c in e.color)) for e in r.color_ramp.elements])
mats=set()
for o in bpy.data.objects:
    if o.name.startswith('BUREAU_') and o.type=='MESH':
        for s in o.material_slots:
            if s.material: mats.add(s.material)
for m in mats:
    b=[n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED'] if m.use_nodes else []
    print('MAT', m.name, [tuple(round(c,3) for c in n.inputs['Base Color'].default_value) for n in b], [n.type for n in m.node_tree.nodes][:8])
