import bpy, collections
sc=bpy.context.scene
print('OBJ',len(bpy.data.objects),'MAT',len(bpy.data.materials))
cnt=collections.Counter()
for o in bpy.data.objects:
    if o.type=='MESH':
        for s in o.material_slots:
            if s.material: cnt[s.material.name]+=1
for m in bpy.data.materials:
    nt=m.node_tree
    types=[n.type for n in nt.nodes] if nt else []
    bc=None
    if nt:
        for n in nt.nodes:
            if n.type=='BSDF_PRINCIPLED': bc=tuple(round(x,3) for x in n.inputs['Base Color'].default_value[:3]); break
    print('MAT',m.name,cnt[m.name],bc,'|',','.join(sorted(set(types))))
print('CAMS',[o.name for o in bpy.data.objects if o.type=='CAMERA'])
print('LIGHTS',[(o.name,o.data.type,o.data.energy) for o in bpy.data.objects if o.type=='LIGHT'])
print('COLLS',[(c.name,len(c.all_objects)) for c in bpy.data.collections])
for o in bpy.data.objects:
    n=o.name.lower()
    if any(k in n for k in ('awning','tavern','canopy','stair','step')): print('HIT',o.name,o.type,tuple(round(x,2) for x in o.matrix_world.translation),o.parent.name if o.parent else None, len(o.data.polygons) if o.type=='MESH' else '')
print('COMP',[(n.name,n.type) for n in sc.node_tree.nodes])
print('WORLD',[(n.name,n.type) for n in sc.world.node_tree.nodes])
