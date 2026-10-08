"""Open-check of harbour-world-v3.blend: collections, triangle counts, materials missing, lights, peak memory."""
import bpy, resource
sc = bpy.context.scene
def tris(o):
    if o.type != 'MESH': return 0
    o.data.calc_loop_triangles(); return len(o.data.loop_triangles)
for c in bpy.data.collections:
    print('COLL %-16s objs=%4d tris=%7d' % (c.name, len(c.all_objects), sum(tris(o) for o in c.all_objects)))
exp = bpy.data.collections['Expansion']
nomat = [o.name for o in exp.all_objects if o.type == 'MESH' and (not o.data.materials or any(m is None for m in o.data.materials))]
nocol = [o.name for o in exp.all_objects if o.type == 'MESH' and 'Color' not in o.data.color_attributes and any(m and 'bake' in m for m in o.data.materials)]
print('NOMAT', len(nomat), nomat[:20]); print('PFMAT_NO_COLOR_ATTR', len(nocol), nocol[:20])
print('LIGHTS', [(o.name, o.data.type, round(o.data.energy, 1), tuple(round(c, 2) for c in o.data.color)) for o in bpy.data.objects if o.type == 'LIGHT'])
emis = []
for o in exp.all_objects:
    if o.type != 'MESH': continue
    for m in o.data.materials:
        if m and m.use_nodes:
            b = m.node_tree.nodes.get('Principled BSDF')
            if b and b.inputs['Emission Strength'].default_value > 0 and max(b.inputs['Emission Color'].default_value[:3]) > 0: emis.append((o.name, m.name))
print('EXP_EMISSIVE', emis[:10])
print('CAMS', [o.name for o in bpy.data.objects if o.type == 'CAMERA'], 'scene cam', sc.camera.name)
for n in ('PierDeck', 'PierPosts', 'TelephoneBooth', 'PF_Crate_Hero', 'LHTower', 'PF_LanternPost'):
    o = bpy.data.objects[n]; print('XFORM', n, tuple(round(x, 4) for x in o.matrix_world.translation), tuple(round(x, 4) for x in o.scale))
print('MAXRSS_MB', resource.getrusage(resource.RUSAGE_SELF).ru_maxrss // 1024)
