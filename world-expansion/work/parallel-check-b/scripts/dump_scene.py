"""Dump every object's transform, world bounds, triangle count, collection and (for meshes) a geometry hash to JSON.
Run: blender -b <file.blend> -P scripts/dump_scene.py -- <out.json>
Used to compare v2 vs v3 (pier origin/scale check) and to count triangles. Read-only: never saves the blend."""
import bpy, sys, json, hashlib
from mathutils import Vector
out = sys.argv[sys.argv.index('--') + 1:][0]
sc = bpy.context.scene; sc.frame_set(1)
dg = bpy.context.evaluated_depsgraph_get()
res = {'file': bpy.data.filepath, 'objects': {}, 'lights': {}, 'collections': {}}
for c in bpy.data.collections:
    res['collections'][c.name] = {'objects': [o.name for o in c.objects], 'children': [ch.name for ch in c.children]}
for o in bpy.data.objects:
    d = {'type': o.type, 'coll': [c.name for c in o.users_collection], 'parent': o.parent.name if o.parent else None,
         'loc': list(o.location), 'rot': list(o.rotation_euler), 'scale': list(o.scale),
         'mw': [list(r) for r in o.matrix_world], 'hide_render': o.hide_render, 'in_scene': o.name in sc.objects}
    if o.type in ('MESH', 'CURVE', 'FONT', 'SURFACE'):
        bb = [o.matrix_world @ Vector(c) for c in o.bound_box]
        d['bb_min'] = [min(v[i] for v in bb) for i in range(3)]; d['bb_max'] = [max(v[i] for v in bb) for i in range(3)]
        try:
            ev = o.evaluated_get(dg); me = ev.to_mesh()
            me.calc_loop_triangles(); d['tris_eval'] = len(me.loop_triangles); d['verts_eval'] = len(me.vertices)
            ev.to_mesh_clear()
        except Exception as ex: d['tris_eval'] = -1
    if o.type == 'MESH':
        me = o.data; me.calc_loop_triangles(); d['tris'] = len(me.loop_triangles); d['mesh'] = me.name
        h = hashlib.md5()
        for v in me.vertices: h.update(('%.5f,%.5f,%.5f;' % tuple(v.co)).encode())
        d['geo_md5'] = h.hexdigest(); d['nverts'] = len(me.vertices)
        d['mats'] = [m.name if m else None for m in me.materials]
    if o.type == 'LIGHT':
        l = o.data; res['lights'][o.name] = {'data': l.name, 'type': l.type, 'energy': l.energy, 'color': list(l.color), 'hide_render': o.hide_render}
    res['objects'][o.name] = d
res['render'] = {'engine': sc.render.engine, 'res': [sc.render.resolution_x, sc.render.resolution_y], 'samples': sc.eevee.taa_render_samples,
                 'camera': sc.camera.name if sc.camera else None, 'use_nodes': sc.use_nodes,
                 'view': sc.view_settings.view_transform, 'look': sc.view_settings.look, 'exposure': sc.view_settings.exposure}
w = sc.world
if w and w.use_nodes:
    res['world_nodes'] = [n.bl_idname for n in w.node_tree.nodes]
# emissive materials
em = []
for m in bpy.data.materials:
    if m.use_nodes and m.users:
        for n in m.node_tree.nodes:
            if n.bl_idname == 'ShaderNodeBsdfPrincipled':
                es = n.inputs['Emission Strength'].default_value; ec = list(n.inputs['Emission Color'].default_value[:3])
                linked = n.inputs['Emission Strength'].is_linked or n.inputs['Emission Color'].is_linked
                if (es > 0 and max(ec) > 0) or linked: em.append({'mat': m.name, 'strength': es, 'color': ec, 'linked': linked, 'users': m.users})
            if n.bl_idname == 'ShaderNodeEmission': em.append({'mat': m.name, 'node': 'Emission', 'color': list(n.inputs['Color'].default_value[:3]), 'strength': n.inputs['Strength'].default_value, 'users': m.users})
res['emissive'] = em
json.dump(res, open(out, 'w'), indent=0)
print('DUMPED', len(res['objects']), 'objects ->', out)
