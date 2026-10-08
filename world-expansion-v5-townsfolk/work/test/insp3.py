import bpy
nt=bpy.context.scene.node_tree
for n in nt.nodes:
    d={}
    for k in ('blend_type','operation','filter_type','glare_type','mix','size','threshold','use_clamp'):
        if hasattr(n,k): d[k]=getattr(n,k)
    ins=[(i.name, round(i.default_value,3) if isinstance(i.default_value,float) else None) for i in n.inputs if hasattr(i,'default_value') and not i.is_linked and isinstance(getattr(i,'default_value',None),float)]
    print('N', n.name, d, ins)
