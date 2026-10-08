import bpy
for n in ('EXP_Land', 'PF_SeaWall_2_0', 'PF_Moss_6', 'PF_Bollard_0', 'PierDeck', 'PierPosts', 'PF_BeachBoardwalk_0', 'EXP_QuayFlagStreet', 'PF_BureauOfSandKiosk'):
    o = bpy.data.objects[n]; me = o.data
    print(n, [(m.name, dict((k, list(m[k]) if hasattr(m[k], '__len__') else m[k]) for k in m.keys()) if m else None) for m in me.materials],
          [(a.name, a.domain, a.data_type) for a in me.color_attributes])
for m in bpy.data.materials:
    if m.name.startswith(('PierWood', 'PierPost', 'GH_')):
        n = m.node_tree.nodes.get('Principled BSDF') if m.use_nodes else None
        print('MAT', m.name, tuple(round(c, 3) for c in n.inputs['Base Color'].default_value) if n else None, [x.type for x in m.node_tree.nodes] if m.use_nodes else None, dict(m.items()) if m.keys() else '')
print('SCENE', bpy.context.scene.render.engine, [o.name for o in bpy.data.objects if o.type == 'LIGHT'])
