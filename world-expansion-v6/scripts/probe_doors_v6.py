"""door positions of the building fronts in the v6 blend (Godot coords) vs the v5 blend. args: <v5.blend> <out.json>"""
import bpy, sys, json
from mathutils import Vector
V5B, OUT = sys.argv[sys.argv.index('--') + 1:]
def doors():
    d = {}
    for o in bpy.data.objects:
        n = o.name.lower()
        if o.type == 'MESH' and 'door' in n and not n.startswith('col_'):
            ws = [o.matrix_world @ v.co for v in o.data.vertices]
            c = Vector([sum(w[i] for w in ws) / len(ws) for i in range(3)]); z0 = min(w.z for w in ws)
            # facing: the larger horizontal extent is the door plane; normal = the thin axis, pointing away from the building (toward the street, -Y)
            ex = max(w.x for w in ws) - min(w.x for w in ws); ey = max(w.y for w in ws) - min(w.y for w in ws)
            nrm = (0, -1) if ex >= ey else (1 if c.x > 0 else -1, 0)
            mw = o.matrix_world.to_3x3() @ Vector((0, -1, 0))
            d[o.name] = dict(godot=[round(c.x, 3), round(z0, 3), round(-c.y, 3)], blender=[round(c.x, 3), round(c.y, 3), round(z0, 3)],
                             width=round(max(ex, ey), 3), coll=[x.name for x in o.users_collection], hidden=o.hide_render)
    return d
v6 = doors()
bpy.ops.wm.open_mainfile(filepath=V5B); v5 = doors()
out = dict(v6=v6, v5=v5, changed={n: [v5.get(n), v6.get(n)] for n in set(v5) | set(v6) if (v5.get(n) or {}).get('godot') != (v6.get(n) or {}).get('godot') or (v5.get(n) or {}).get('hidden') != (v6.get(n) or {}).get('hidden')})
json.dump(out, open(OUT, 'w'), indent=1)
print('DOORS', len(v6), 'changed', list(out['changed']))
for n, r in sorted(v6.items()): print(' ', n, r['godot'], r['width'], r['coll'], r['hidden'])
