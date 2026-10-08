"""building-front door probe: faces using door materials in each V4F_*_Front (and EXP fronts), centre / width / facing,
v6 blend vs v5 blend, plus a vertex-hash of each front mesh to prove it is unchanged. args: <v5.blend> <out.json>"""
import bpy, sys, json, hashlib
from mathutils import Vector
V5B, OUT = sys.argv[sys.argv.index('--') + 1:]
def probe():
    r = {}
    for o in bpy.data.objects:
        if o.type != 'MESH' or not (o.name.startswith('V4F_') or o.name.startswith('EXP_') or o.name.startswith('PF_')): continue
        mats = [m.name if m else '' for m in o.data.materials]
        dm = [i for i, n in enumerate(mats) if 'door' in n.lower()]
        h = hashlib.md5(b''.join(bytes(str([round(c, 4) for c in (o.matrix_world @ v.co)]), 'ascii') for v in o.data.vertices)).hexdigest()[:10]
        ent = dict(hash=h)
        if dm:
            groups = []
            for p in o.data.polygons:
                if p.material_index in dm:
                    ws = [o.matrix_world @ o.data.vertices[i].co for i in p.vertices]; n = (o.matrix_world.to_3x3() @ p.normal).normalized()
                    groups.append((ws, n))
            if groups:
                ws = [w for g in groups for w in g[0]]
                # facing = area-weighted mean normal of the door faces that point mostly horizontally
                nn = Vector(); [nn.__iadd__(g[1]) for g in groups if abs(g[1].z) < 0.5]
                nn.z = 0
                if nn.length: nn.normalize()
                c = Vector([sum(w[i] for w in ws) / len(ws) for i in range(3)])
                ent['door'] = dict(mats=[mats[i] for i in dm], centre_godot=[round(c.x, 3), round(min(w.z for w in ws), 3), round(-c.y, 3)],
                                   width=round(max(max(w.x for w in ws) - min(w.x for w in ws), max(w.y for w in ws) - min(w.y for w in ws)), 3),
                                   height=round(max(w.z for w in ws) - min(w.z for w in ws), 3), facing_godot=[round(nn.x, 3), 0.0, round(-nn.y, 3)],
                                   hidden=o.hide_render)
        r[o.name] = ent
    return r
v6 = probe(); bpy.ops.wm.open_mainfile(filepath=V5B); v5 = probe()
doors = {n: dict(v5=v5.get(n, {}).get('door'), v6=v6[n].get('door'), mesh_changed=(v5.get(n, {}).get('hash') != v6[n]['hash'])) for n in v6 if 'door' in v6[n] or 'door' in v5.get(n, {})}
changed_meshes = sorted(n for n in v6 if n in v5 and v5[n]['hash'] != v6[n]['hash'])
json.dump(dict(doors=doors, changed_meshes=changed_meshes, new=sorted(n for n in v6 if n not in v5), gone=sorted(n for n in v5 if n not in v6)), open(OUT, 'w'), indent=1)
print('FRONTS changed meshes', changed_meshes)
for n, d in sorted(doors.items()): print(' ', n, json.dumps(d))
