import bpy, bmesh
for fn_obj in ('Coat',):
    o = bpy.data.objects[fn_obj]
    bm = bmesh.new(); bm.from_mesh(o.data)
    print(fn_obj, 'edges>2faces', sum(1 for e in bm.edges if len(e.link_faces) > 2),
          'wire edges', sum(1 for e in bm.edges if not e.link_faces),
          'dup verts in face', sum(1 for f in bm.faces if len(set(f.verts)) != len(f.verts)),
          'faces', len(bm.faces), 'ngons', sum(1 for f in bm.faces if len(f.verts) > 4))
    # duplicate faces sharing same vertex set
    keys = {}
    dup = 0
    for f in bm.faces:
        k = tuple(sorted(v.index for v in f.verts))
        if k in keys: dup += 1
        keys[k] = 1
    print('duplicate faces', dup)
    # zero length edges
    print('zero-len edges', sum(1 for e in bm.edges if e.calc_length() < 1e-7))
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    print('after tri: edges>2faces', sum(1 for e in bm.edges if len(e.link_faces) > 2), 'zero area', sum(1 for f in bm.faces if f.calc_area() < 1e-12))
