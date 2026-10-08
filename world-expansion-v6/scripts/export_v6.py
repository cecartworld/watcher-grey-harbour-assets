"""Game GLB export for v6 (= export_v5.py + V6_Retired never exported, v6 palette tint on PierWood).
Game GLB export for v5 (v4's export_v4.py + v5 options). Colour baked into COLOR_0, one vertex-colour material
(+ the v2 glow material), world transforms baked with export_yup=True at frame 1, so v2 keeps its origin and scale.
Never exported: V4_Retired, V5_Retired, V5_PierKit_Library (unless asked for), V5_BureauCrabs (animated, own GLBs),
townsfolk, cameras, lights, water, fog.
Run: blender -b harbour-world-v6.blend -t 2 -P scripts/export_v6.py -- <out.glb> <Coll1,Coll2,...> [opt=val ...]
  options: prefix=0 (keep object names, no GH_), relative=<empty> (coordinates relative to that empty),
           empties=1 (also write the empties of the listed collections as plain nodes with their custom props),
           names=<prefix> (also export every object whose name starts with prefix)"""
import bpy, sys, colorsys, json
from mathutils import Matrix
a = sys.argv[sys.argv.index('--') + 1:]
out = a[0]; KEEP_COLL = tuple(c for c in a[1].split(',') if c)
OPT = dict(x.split('=', 1) for x in a[2:])
PREFIX = 'GH_' if OPT.get('prefix', '1') != '0' else ''
REL = bpy.data.objects[OPT['relative']].matrix_world.inverted() if 'relative' in OPT else Matrix.Identity(4)
NEVER = ('V4_Retired', 'V5_Retired', 'V6_Retired', 'V5_BureauCrabs', 'V6_Gulls', 'V6_Whale', 'V6_GullFood') + (() if 'V5_PierKit_Library' in KEEP_COLL else ('V5_PierKit_Library',))
sc = bpy.context.scene
def lc(name, root=None):
    root = root or bpy.context.view_layer.layer_collection
    if root.collection.name == name: return root
    for ch in root.children:
        r = lc(name, ch)
        if r: return r
for c in KEEP_COLL:
    l = lc(c)
    if l and l.exclude: l.exclude = False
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
    if mat.name == 'PierWood': return tuple(c * t for c, t in zip((0.05, 0.048, 0.045), mat.get('v6_tint', (1, 1, 1))))
    return tuple(n.inputs['Base Color'].default_value[:3]) if n else (0.5, 0.5, 0.5)
# v6 (Watcher): no gulls in the world GLB - the static v2 GullFlying / GullPerched landmark birds stay in the blend but are not exported
def never(ob): return any(c.name in NEVER for c in ob.users_collection) or ob.name.startswith('Gull')
cands = []
for coll in KEEP_COLL:
    for ob in bpy.data.collections[coll].all_objects: cands.append((coll, ob))
if 'names' in OPT:
    for ob in bpy.data.objects:
        if ob.name.startswith(OPT['names']): cands.append(('names', ob))
# names the new nodes will take must be free (the empties keep their exact names)
exported = []; seen = set(); empties = []
out_coll = bpy.data.collections.new('GH_Export'); sc.collection.children.link(out_coll)
for coll, ob in cands:
    if ob.name in seen or ob.name in SKIP or never(ob): continue
    if ob.type == 'EMPTY' and OPT.get('empties') == '1': seen.add(ob.name); empties.append(ob); continue
    if ob.type not in ('MESH', 'CURVE', 'FONT'): continue
    seen.add(ob.name)
    me = bpy.data.meshes.new_from_object(ob.evaluated_get(dg), preserve_all_data_layers=True, depsgraph=dg)
    me.transform(REL @ ob.matrix_world)
    mats = [ms for ms in me.materials]
    src = me.color_attributes.get('Color'); tint = me.color_attributes.get('plank_tint')
    srcv = [tuple(d.color) for d in src.data] if src and src.domain == 'CORNER' else None
    tintv = [tuple(d.color) for d in tint.data] if tint and tint.domain == 'CORNER' else None
    for c_ in list(me.color_attributes): me.color_attributes.remove(c_)
    col = me.color_attributes.new('Col', 'BYTE_COLOR', 'CORNER')
    for p in me.polygons:
        m = mats[p.material_index] if mats and p.material_index < len(mats) else None
        for li in p.loop_indices:
            c = bake_colour(m, srcv[li] if srcv else None)
            if tintv and m is not None and m.name == 'PierWood': c = tuple(c[k] * tintv[li][k] for k in range(3))
            col.data[li].color = (*c, 1.0)
    glow_idx = [i for i, m in enumerate(mats) if m and m.name in GLOW]
    me.materials.clear(); me.materials.append(vc_mat)
    if glow_idx:
        me.materials.append(glow_mat)
        for p in me.polygons: p.material_index = 1 if p.material_index in glow_idx else 0
    else:
        for p in me.polygons: p.material_index = 0
    nm = PREFIX + ob.name.replace('.', '_')
    if nm in bpy.data.objects: bpy.data.objects[nm].name = nm + '__src'        # keep exact node names when prefix=0
    o2 = bpy.data.objects.new(nm, me); out_coll.objects.link(o2)
    o2['source'] = ob.get('polyfork_id', 'hand-built in Blender (Grey Harbour set)')
    o2['gh_collection'] = coll
    o2['gh_sub'] = ob.users_collection[0].name if ob.users_collection else ''
    for k in ('collider', 'kit_piece', 'kit_master'):
        if ob.get(k): o2[k] = ob[k]
    exported.append(o2)
for e in empties:
    nm = e.name; e.name = nm + '__src'
    e2 = bpy.data.objects.new(nm, None); e2.matrix_world = REL @ e.matrix_world; out_coll.objects.link(e2)
    for k in e.keys():
        if k.startswith('_'): continue
        v = e[k]; e2[k] = v if isinstance(v, (int, float, str)) else json.dumps(list(v)) if hasattr(v, '__len__') else str(v)
    exported.append(e2)
for o in bpy.data.objects: o.select_set(False)
for o in exported: o.select_set(True)
bpy.context.view_layer.objects.active = exported[0]
bpy.ops.export_scene.gltf(filepath=out, export_format='GLB', use_selection=True, export_apply=True,
                          export_animations=False, export_extras=True, export_yup=True, export_lights=False, export_cameras=False)
print("EXPORT objects:", len(exported) - len(empties), "empties", len(empties), "colls", KEEP_COLL, "->", out)
