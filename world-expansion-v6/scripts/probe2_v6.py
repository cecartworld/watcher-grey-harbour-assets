import bpy
sc=bpy.context.scene
def dump(nt,title):
    print('==',title)
    for n in nt.nodes:
        vals=[]
        for i in n.inputs:
            if not i.is_linked and hasattr(i,'default_value'):
                v=i.default_value
                try: v=tuple(round(x,3) for x in v)
                except TypeError: v=round(v,3) if isinstance(v,float) else v
                vals.append(f'{i.name}={v}')
        extra=''
        if n.type=='VALTORGB': extra=' RAMP '+str([(round(e.position,3),tuple(round(c,3) for c in e.color)) for e in n.color_ramp.elements])+' '+n.color_ramp.interpolation
        if n.type in('MIX_RGB','MIX'): extra=' blend='+getattr(n,'blend_type','')
        if n.type=='MATH': extra=' op='+n.operation
        if n.type=='ATTRIBUTE': extra=' attr='+n.attribute_name
        print(' N',n.name,n.type,extra,' '.join(vals)[:300])
    for l in nt.links: print(' L',l.from_node.name,l.from_socket.name,'->',l.to_node.name,l.to_socket.name)
dump(bpy.data.materials['GH_WeatheredWood'].node_tree,'WW')
dump(bpy.data.materials['HarbourWater'].node_tree,'WATER')
dump(sc.node_tree,'COMP')
dump(sc.world.node_tree,'WORLD')
print('VIEW',sc.view_settings.view_transform,sc.view_settings.look,sc.view_settings.exposure,sc.view_settings.gamma)
for n in ('PF_TavernPorch_0','PF_TavernPorch_3','PF_Tavern_Body','V4F_Tavern_Front','PF_TavernDoor'):
    o=bpy.data.objects[n]; import mathutils
    bb=[o.matrix_world@mathutils.Vector(c) for c in o.bound_box]
    print('BB',n,[round(min(v[i] for v in bb),2) for i in range(3)],[round(max(v[i] for v in bb),2) for i in range(3)],[s.material.name for s in o.material_slots if s.material],[c.name for c in o.users_collection])
