"""geometric check: for every *Chair_* node, the back = centroid of its verts above 0.6 m; FACES = opposite of the back (Godot x,z)."""
import bpy, sys, json, re
from mathutils import Vector
out = sys.argv[sys.argv.index('--') + 1]; R = []
for o in bpy.context.scene.objects:
    if o.type != 'MESH' or not re.search(r'_Chair_\d+$', o.name): continue
    org = o.matrix_world.translation; hi = [o.matrix_world @ v.co for v in o.data.vertices if (o.matrix_world @ v.co).z > 0.6]
    c = sum(hi, Vector()) / len(hi); b = Vector((c.x - org.x, -(c.y - org.y))).normalized()   # Godot (x, z)
    R.append(dict(name=o.name, origin_godot=[round(org.x, 3), 0, round(-org.y, 3)], back_dir_godot=[round(b.x, 3), round(b.y, 3)], faces_godot=[round(-b.x, 3), round(-b.y, 3)]))
json.dump(R, open(out, 'w'), indent=1); print('CHAIRS', len(R))
