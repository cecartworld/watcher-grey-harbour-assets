"""
Game GLB export for v4 (copied from v3's export_v3.py) - same method as ../polyfork-harbour/scripts/export_set.py (restyle BAKED into COLOR_0,
one vertex-colour material + one emissive material for the amber lantern / cold lighthouse glass), but the collection
list is a parameter so we can write the whole world or the expansion only. No character, Pier Thing, cameras, lights, water, fog.
World transforms are baked exactly as v2 did (export_yup=True, frame 1), so the pier keeps v2's origin and scale.
v4 additions: objects in V4_Retired (v3 parts replaced in v4) are never exported; collider nodes keep their Godot
suffix (-colonly / -convcolonly) after the GH_ prefix; townsfolk, waypoints and path curves are not in any exported collection.
Run: blender -b harbour-world-v4.blend -t 2 -P scripts/export_v4.py -- <out.glb> <Coll1,Coll2,...>
"""
import bpy, sys, colorsys
a = sys.argv[sys.argv.index('--') + 1:]
out = a[0]; KEEP_COLL = tuple(a[1].split(','))
sc = bpy.context.scene
SKIP = ('Water', 'GroundMist')
sc.frame_set(1)
dg = bpy.context.evaluated_depsgraph_get()

vc_mat = bpy.data.materials.new('GH_Set_VertexColour'); vc_mat.use_nodes = True
N = vc_mat.node_tree.nodes; bs = N['Principled BSDF']; ca = N.new('ShaderNodeVertexColor'); ca.layer_name = 'Col'
vc_mat.node_tree.links.new(ca.outputs['Color'], bs.inputs['Base Color']); bs.inputs['Roughness'].default_value = 0.85
glow_mat = bpy.data.materials.new('GH_Set_Glow'); glow_mat.use_nodes = True
g = glow_mat.node_tree.nodes['Principled BSDF']; g.inputs['Base Color'].default_value = (1.0, 0.6, 0.28, 1)
g.inputs['Emission Color'].default_value = (1.0, 0.55, 0.22, 1); g.inputs['Emission Strength'].default_value = 6.0
GLOW = ('GH_LanternGlow', 'GH_LighthouseLamp')

def bake_colour(mat, src):
    if mat is None: return (0.5, 0.5, 0.5)
    if 'bake' in mat and src is not None:
        sat, val, tr, tg, tb, hue = mat['bake']
        h, s, v = colorsys.rgb_to_hsv(*src[:3])
        r, g_, b = colorsys.hsv_to_rgb((h + hue - 0.5) % 1.0, min(1, s * sat), v * val)
        return (r * tr * 0.85, g_ * tg * 0.85, b * tb * 0.85)
    if 'bake_flat' in mat: return tuple(mat['bake_flat'])
    n = mat.node_tree.nodes.get('Principled BSDF') if mat.use_nodes else None
    if mat.name == 'PierWood': return (0.05, 0.048, 0.045)
    return tuple(n.inputs['Base Color'].default_value[:3]) if n else (0.5, 0.5, 0.5)

exported = []; seen = set()
out_coll = bpy.data.collections.new('GH_Export'); sc.collection.children.link(out_coll)
for coll in KEEP_COLL:
    for ob in bpy.data.collections[coll].all_objects:
        if ob.name in seen or ob.name in SKIP or ob.type not in ('MESH', 'CURVE', 'FONT'): continue
        if any(c.name == 'V4_Retired' for c in ob.users_collection): continue
        seen.add(ob.name)
        me = bpy.data.meshes.new_from_object(ob.evaluated_get(dg), preserve_all_data_layers=True, depsgraph=dg)
        me.transform(ob.matrix_world)
        mats = [ms for ms in me.materials]
        src = me.color_attributes.get('Color'); tint = me.color_attributes.get('plank_tint')
        srcv = [tuple(d.color) for d in src.data] if src and src.domain == 'CORNER' else None
        tintv = [tuple(d.color) for d in tint.data] if tint and tint.domain == 'CORNER' else None
        for c_ in list(me.color_attributes): me.color_attributes.remove(c_)
        col = me.color_attributes.new('Col', 'BYTE_COLOR', 'CORNER')
        for p in me.polygons:
            m = mats[p.material_index] if mats else None
            for li in p.loop_indices:
                c = bake_colour(m, srcv[li] if srcv else None)
                if tintv: c = tuple(c[k] * tintv[li][k] for k in range(3))
                col.data[li].color = (*c, 1.0)
        glow_idx = [i for i, m in enumerate(mats) if m and m.name in GLOW]
        me.materials.clear(); me.materials.append(vc_mat)
        if glow_idx:
            me.materials.append(glow_mat)
            for p in me.polygons: p.material_index = 1 if p.material_index in glow_idx else 0
        else:
            for p in me.polygons: p.material_index = 0
        o2 = bpy.data.objects.new('GH_' + ob.name.replace('.', '_'), me); out_coll.objects.link(o2)
        o2['source'] = ob.get('polyfork_id', 'hand-built in Blender (Grey Harbour set)')
        o2['gh_collection'] = coll
        o2['gh_sub'] = ob.users_collection[0].name if ob.users_collection else ''
        if ob.get('collider'): o2['collider'] = ob['collider']
        exported.append(o2)
for o in bpy.data.objects: o.select_set(False)
for o in exported: o.select_set(True)
bpy.context.view_layer.objects.active = exported[0]
bpy.ops.export_scene.gltf(filepath=out, export_format='GLB', use_selection=True, export_apply=True,
                          export_animations=False, export_extras=True, export_yup=True, export_lights=False, export_cameras=False)
print("EXPORT objects:", len(exported), "colls", KEEP_COLL, "->", out)
