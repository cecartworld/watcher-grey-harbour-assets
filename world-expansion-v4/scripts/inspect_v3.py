"""Read-only dump of harbour-world-v3.blend (never saved)."""
import bpy, sys, json
from mathutils import Vector
out = sys.argv[sys.argv.index('--') + 1]
D = {}
def bb(o):
    ws = [o.matrix_world @ Vector(c) for c in o.bound_box]
    return [[round(min(w[i] for w in ws), 2) for i in range(3)], [round(max(w[i] for w in ws), 2) for i in range(3)]]
def tris(o):
    if o.type != 'MESH': return 0
    o.data.calc_loop_triangles(); return len(o.data.loop_triangles)
D['collections'] = {c.name: dict(n=len(c.all_objects), children=[k.name for k in c.children]) for c in bpy.data.collections}
D['scene_children'] = [c.name for c in bpy.context.scene.collection.children]
keys = ('Warehouse', 'Tavern', 'Chandlery', 'Times', 'Telephone', 'Booth', 'QuayFlag', 'PlazaSett', 'Lantern', 'Galleon', 'Lighthouse', 'Crate', 'Shingle', 'Land', 'Sign', 'Window', 'Door', 'Porch', 'Awning', 'Shutter', 'Watcher', 'Pier', 'Cam', 'Mist', 'Water')
objs = {}
for o in bpy.data.objects:
    if any(k in o.name for k in keys) and not o.name.startswith('PF_QuayFlag_') or o.name in ('PF_QuayFlag_0_0',):
        e = dict(type=o.type, bb=bb(o) if o.type in ('MESH','CURVE','FONT','EMPTY','ARMATURE') else None, tris=tris(o), coll=[c.name for c in o.users_collection], loc=[round(x,2) for x in o.location])
        if o.type == 'MESH':
            cnt = {}
            for p in o.data.polygons:
                m = o.data.materials[p.material_index].name if o.data.materials and o.data.materials[p.material_index] else None
                cnt[m] = cnt.get(m, 0) + 1
            e['mats'] = cnt; e['parent'] = o.parent.name if o.parent else None
        objs[o.name] = e
D['objs'] = objs
D['lights'] = {o.name: dict(type=o.data.type, col=list(o.data.color), energy=o.data.energy, loc=list(o.location)) for o in bpy.data.objects if o.type == 'LIGHT'}
sc = bpy.context.scene
D['render'] = dict(engine=sc.render.engine, camera=sc.camera.name if sc.camera else None, frames=[sc.frame_start, sc.frame_end], res=[sc.render.resolution_x, sc.render.resolution_y], view=sc.view_settings.view_transform, look=sc.view_settings.look, exposure=sc.view_settings.exposure, use_nodes=sc.use_nodes)
D['world_nodes'] = [(n.name, n.type) for n in sc.world.node_tree.nodes]
D['comp_nodes'] = [(n.name, n.type, n.label) for n in sc.node_tree.nodes] if sc.node_tree else None
D['view_layer_passes'] = dict(z=bpy.context.view_layer.use_pass_z, normal=bpy.context.view_layer.use_pass_normal)
D['emissive_materials'] = [m.name for m in bpy.data.materials if m.use_nodes and any(n.type=='BSDF_PRINCIPLED' and n.inputs['Emission Strength'].default_value>0 and max(n.inputs['Emission Color'].default_value[:3])>0 for n in m.node_tree.nodes) or (m.use_nodes and any(n.type=='EMISSION' for n in m.node_tree.nodes))]
D['actions'] = [a.name for a in bpy.data.actions]
D['armatures'] = [(o.name, o.data.name, len(o.data.bones)) for o in bpy.data.objects if o.type=='ARMATURE']
json.dump(D, open(out, 'w'), indent=1)
print('INSPECT done', len(objs))
