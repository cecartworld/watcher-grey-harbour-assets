"""Import every Polyfork GLB in polyfork/ into an empty scene and report size (Blender Z-up), tris, colours, materials."""
import bpy, glob, os, collections
from mathutils import Vector
PF = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'polyfork')
for f in sorted(glob.glob(os.path.join(PF, '*.glb'))):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=f)
    ms = [o for o in bpy.data.objects if o.type == 'MESH']
    pts = []; tris = 0; cols = collections.Counter(); mats = set()
    for o in ms:
        me = o.data; me.calc_loop_triangles(); tris += len(me.loop_triangles)
        pts += [o.matrix_world @ v.co for v in me.vertices]
        ca = me.color_attributes.get('Color')
        if ca:
            for d in list(ca.data)[::3]: cols[tuple(round(c, 1) for c in d.color[:3])] += 1
        for m in me.materials:
            if m:
                e = ''
                if m.use_nodes:
                    b = m.node_tree.nodes.get('Principled BSDF')
                    if b and b.inputs['Emission Strength'].default_value > 0 and max(b.inputs['Emission Color'].default_value[:3]) > 0: e = '*EMIT*'
                    if any(l.to_socket.name == 'Emission Color' for l in m.node_tree.links): e = '*EMITLINK*'
                mats.add(m.name + e)
    mn = Vector([min(p[i] for p in pts) for i in range(3)]); mx = Vector([max(p[i] for p in pts) for i in range(3)])
    print("PF %-34s objs=%d tris=%5d min=(%.2f,%.2f,%.2f) max=(%.2f,%.2f,%.2f) mats=%s cols=%s" % (
        os.path.basename(f)[:-4], len(ms), tris, *mn, *mx, sorted(mats), cols.most_common(5)))
