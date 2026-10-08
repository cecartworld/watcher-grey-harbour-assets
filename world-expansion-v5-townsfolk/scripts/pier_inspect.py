import bpy, json, re, sys
from mathutils import Vector
out = []
for o in bpy.data.objects:
    if o.type != 'MESH': continue
    nm = o.name
    if not re.search(r'(?i)pier|board|walk|deck|plank|jetty|landing|dock|post|pile|wharf|stage|staith|pontoon|seabed|sand|beach|land|terrain|water|sea', nm): continue
    bb = [o.matrix_world @ Vector(c) for c in o.bound_box]
    mn = [min(v[i] for v in bb) for i in range(3)]; mx = [max(v[i] for v in bb) for i in range(3)]
    cols = [c.name for c in o.users_collection]
    out.append(dict(name=nm, cols=cols, mn=[round(a, 2) for a in mn], mx=[round(a, 2) for a in mx], tris=sum(len(p.vertices) - 2 for p in o.data.polygons), hide=o.hide_render, data=o.data.name, users=o.data.users))
cam = bpy.data.objects.get('PreviewCam_Water')
res = dict(objects=out, cam=dict(loc=list(cam.location), rot=list(cam.rotation_euler), lens=cam.data.lens) if cam else None,
           collections={c.name: [x.name for x in c.children] for c in bpy.data.collections if c.children},
           top=[c.name for c in bpy.context.scene.collection.children])
json.dump(res, open(sys.argv[-1], 'w'), indent=0)
print('N', len(out))
