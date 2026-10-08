import bpy, bmesh
from mathutils import Vector
for name in ('Coat','CoatButtonsFlaps'):
    o = bpy.data.objects[name]; me = o.data
    bm = bmesh.new(); bm.from_mesh(me)
    mats = [m.name for m in me.materials]
    # connected components of faces with CoatButton material
    bi = [i for i,m in enumerate(mats) if m=='CoatButton']
    fs = [f for f in bm.faces if f.material_index in bi]
    seen=set(); comps=[]
    for f in fs:
        if f.index in seen: continue
        st=[f]; seen.add(f.index); comp=[]
        while st:
            g=st.pop(); comp.append(g)
            for e in g.edges:
                for h in e.link_faces:
                    if h.material_index in bi and h.index not in seen:
                        seen.add(h.index); st.append(h)
        comps.append(comp)
    print(name, 'button comps', len(comps))
    for c in comps:
        cen = sum((f.calc_center_median() for f in c), Vector())/len(c)
        print('   n=%d c=(%.3f,%.3f,%.3f)' % (len(c), *cen))
