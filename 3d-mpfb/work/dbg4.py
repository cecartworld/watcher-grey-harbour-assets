import bpy
ob=bpy.data.objects["Human.low-poly"]
for s in ob.material_slots:
    m=s.material; print("MAT",m.name)
    for n in m.node_tree.nodes:
        print("  ",n.type,n.name, getattr(n,'image',None) and n.image.name, getattr(n,'image',None) and n.image.filepath)
