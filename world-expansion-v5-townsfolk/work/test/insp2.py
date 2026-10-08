import bpy
sc=bpy.context.scene
print('FREESTYLE', sc.render.use_freestyle, 'compositing', sc.render.use_compositing)
for n in sc.node_tree.nodes: print('CN', n.type, n.name, n.label)
for l in sc.node_tree.links: print('CL', l.from_node.name, l.from_socket.name, '->', l.to_node.name, l.to_socket.name)
vol=[n for n in sc.world.node_tree.nodes if n.type=='PRINCIPLED_VOLUME'][0]
print('VOL', [(i.name, tuple(i.default_value) if hasattr(i.default_value,'__len__') else i.default_value) for i in vol.inputs if hasattr(i,'default_value') and i.name in ('Absorption Color','Anisotropy','Emission Strength','Color','Blackbody Intensity')])
