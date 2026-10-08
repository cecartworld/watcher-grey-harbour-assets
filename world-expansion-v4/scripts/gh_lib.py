"""
Shared helpers for the Grey Harbour world expansion (copied from v3 scripts/gh_lib.py; v4 adds PF_DIRS).
The wear / import / restyle helpers are the same approach as ../polyfork-harbour/scripts/build_harbour.py
(Polyfork COLOR_0 kept and run through desaturate/darken/tint/grime, 'bake' custom props so export bakes into COLOR_0),
plus decimation + bookkeeping for the triangle budget and the SOURCES list.
"""
import bpy, bmesh, math, random, os, json
from mathutils import Vector, Matrix, Euler, noise

HERE = os.path.dirname(os.path.abspath(__file__))
PF = os.path.join(HERE, '..', 'polyfork')
# v4: new downloads live in ./polyfork, the v3 ones are read from ../world-expansion/polyfork (read-only)
PF_DIRS = [PF, os.path.join(HERE, '..', '..', 'world-expansion', 'polyfork')]
SOURCES = {}            # asset id -> list of object names it became
_CACHE = {}

def coll(name, parent=None):
    c = bpy.data.collections.get(name)
    if c is None:
        c = bpy.data.collections.new(name)
        (parent or bpy.context.scene.collection).children.link(c)
    return c

def link(ob, c):
    for cc in list(ob.users_collection): cc.objects.unlink(ob)
    c.objects.link(ob); return ob

def apply_mods(ob):
    dg = bpy.context.evaluated_depsgraph_get()
    me = bpy.data.meshes.new_from_object(ob.evaluated_get(dg), preserve_all_data_layers=True, depsgraph=dg)
    old = ob.data; ob.modifiers.clear(); ob.data = me; me.name = old.name
    if old.users == 0: bpy.data.meshes.remove(old)

def cloud_tex(name, size, depth=2, basis='BLENDER_ORIGINAL'):
    t = bpy.data.textures.new(name, 'CLOUDS'); t.noise_scale = size; t.noise_depth = depth; t.noise_basis = basis
    return t

def weather(ob, bevel=0.0, subdiv=0, disp=0.0, disp_size=0.3, seg=1, seed=0):
    """wear pass (same as v1/v2): bevel hard edges, simple subdivision, cloud-noise displacement, applied."""
    sc = bpy.context.scene
    if bevel > 0:
        m = ob.modifiers.new('Bevel', 'BEVEL'); m.width = bevel; m.segments = seg; m.limit_method = 'ANGLE'
        m.angle_limit = math.radians(35)
    if subdiv > 0:
        m = ob.modifiers.new('Sub', 'SUBSURF'); m.subdivision_type = 'SIMPLE'; m.levels = subdiv; m.render_levels = subdiv
    e = None
    if disp > 0:
        m = ob.modifiers.new('Disp', 'DISPLACE'); m.texture = cloud_tex('wear_%s' % ob.name, disp_size)
        m.strength = disp; m.mid_level = 0.5; m.texture_coords = 'OBJECT'
        e = bpy.data.objects.new('dispcoord_%s' % ob.name, None); e.location = (seed * 3.7, seed * 1.3, seed * 0.7)
        sc.collection.objects.link(e); m.texture_coords_object = e
    if ob.modifiers: apply_mods(ob)
    if e: bpy.data.objects.remove(e)

def deform(ob, method, angle=0.0, factor=0.0, axis='Z'):
    m = ob.modifiers.new('SD', 'SIMPLE_DEFORM'); m.deform_method = method; m.deform_axis = axis
    if method in ('BEND', 'TWIST'): m.angle = angle
    else: m.factor = factor
    apply_mods(ob)

def tris(ob):
    if ob.type != 'MESH': return 0
    ob.data.calc_loop_triangles(); return len(ob.data.loop_triangles)

def decimate(ob, cap):
    """game budget: collapse-decimate a mesh down to roughly `cap` triangles (no-op if already under)."""
    t = tris(ob)
    if t > cap:
        m = ob.modifiers.new('Dec', 'DECIMATE'); m.decimate_type = 'COLLAPSE'; m.ratio = max(0.02, cap / t)
        m.use_collapse_triangulate = False
        apply_mods(ob)
    return tris(ob)

def _load(asset_id):
    """import a Polyfork GLB once, join its parts, bake transforms; keep an unlinked master mesh."""
    if asset_id in _CACHE: return _CACHE[asset_id]
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=next(os.path.join(d, asset_id + '.glb') for d in PF_DIRS if os.path.exists(os.path.join(d, asset_id + '.glb'))))
    new = [o for o in bpy.data.objects if o not in before]
    meshes = [o for o in new if o.type == 'MESH']
    for o in meshes:
        mw = o.matrix_world.copy(); o.parent = None; o.matrix_world = mw
    for o in new:
        if o.type != 'MESH': bpy.data.objects.remove(o, do_unlink=True)
    if len(meshes) > 1:
        with bpy.context.temp_override(active_object=meshes[0], object=meshes[0], selected_objects=meshes,
                                       selected_editable_objects=meshes):
            bpy.ops.object.join()
    ob = meshes[0]
    ob.data.transform(ob.matrix_world); ob.matrix_world = Matrix()
    ob.data.materials.clear()
    for p in ob.data.polygons: p.use_smooth = False
    me = ob.data; me.name = 'PFMASTER_' + asset_id
    bpy.data.objects.remove(ob, do_unlink=True)
    _CACHE[asset_id] = me
    return me

def pf(asset_id, name, c, share=False):
    """new object from a Polyfork asset (own mesh copy unless share=True, for identical repeats like tiles)."""
    me = _load(asset_id)
    if share:
        key = 'PFSHARED_' + asset_id
        me2 = bpy.data.meshes.get(key) or me.copy()
        me2.name = key
    else:
        me2 = me.copy(); me2.name = name
    ob = bpy.data.objects.new(name, me2); c.objects.link(ob); ob.rotation_mode = 'XYZ'
    ob['polyfork_id'] = asset_id
    SOURCES.setdefault(asset_id, []).append(name)
    return ob

def newmat(name):
    m = bpy.data.materials.new(name); m.use_nodes = True
    return m, m.node_tree.nodes, m.node_tree.links, m.node_tree.nodes['Principled BSDF']

def pf_mat(name, sat=0.35, val=0.6, tint=(1, 1, 1), rough=0.78, grime=0.55, grime_scale=3.0, bump=0.25,
           base_dark=0.45, zspan=1.0, wet=0.0, metal=0.0, hue=0.5):
    """identical node recipe to v1/v2 pf_mat: Polyfork 'Color' attribute -> HSV (desat/darken) -> tint -> grime -> wet base."""
    if name in bpy.data.materials: return bpy.data.materials[name]
    m, N, L, bs = newmat(name)
    att = N.new('ShaderNodeAttribute'); att.attribute_name = 'Color'
    hs = N.new('ShaderNodeHueSaturation'); hs.inputs['Hue'].default_value = hue
    hs.inputs['Saturation'].default_value = sat; hs.inputs['Value'].default_value = val
    L.new(att.outputs['Color'], hs.inputs['Color'])
    tc = N.new('ShaderNodeTexCoord')
    nz = N.new('ShaderNodeTexNoise'); nz.inputs['Scale'].default_value = grime_scale; nz.inputs['Detail'].default_value = 10
    nz.inputs['Roughness'].default_value = 0.65
    L.new(tc.outputs['Object'], nz.inputs['Vector'])
    gr = N.new('ShaderNodeMapRange'); gr.inputs['From Min'].default_value = 0.35; gr.inputs['From Max'].default_value = 0.7
    gr.inputs['To Min'].default_value = 1 - grime; gr.inputs['To Max'].default_value = 1.0
    L.new(nz.outputs['Fac'], gr.inputs['Value'])
    sepz = N.new('ShaderNodeSeparateXYZ'); L.new(tc.outputs['Object'], sepz.inputs[0])
    bd = N.new('ShaderNodeMapRange'); bd.inputs['From Min'].default_value = 0.0; bd.inputs['From Max'].default_value = zspan
    bd.inputs['To Min'].default_value = 1 - base_dark; bd.inputs['To Max'].default_value = 1.0
    L.new(sepz.outputs['Z'], bd.inputs['Value'])
    mul = N.new('ShaderNodeMath'); mul.operation = 'MULTIPLY'
    L.new(gr.outputs['Result'], mul.inputs[0]); L.new(bd.outputs['Result'], mul.inputs[1])
    c1 = N.new('ShaderNodeMix'); c1.data_type = 'RGBA'; c1.blend_type = 'MULTIPLY'; c1.inputs[0].default_value = 1
    L.new(hs.outputs['Color'], c1.inputs[6]); c1.inputs[7].default_value = (*tint, 1)
    c2 = N.new('ShaderNodeMix'); c2.data_type = 'RGBA'; c2.blend_type = 'MULTIPLY'; c2.inputs[0].default_value = 1
    L.new(c1.outputs[2], c2.inputs[6]); L.new(mul.outputs[0], c2.inputs[7])
    L.new(c2.outputs[2], bs.inputs['Base Color'])
    rr = N.new('ShaderNodeMapRange'); rr.inputs['To Min'].default_value = rough - wet; rr.inputs['To Max'].default_value = rough
    L.new(bd.outputs['Result'], rr.inputs['Value']); rr.inputs['From Min'].default_value = 1 - base_dark
    L.new(rr.outputs['Result'], bs.inputs['Roughness'])
    bs.inputs['Metallic'].default_value = metal
    if bump > 0:
        n2 = N.new('ShaderNodeTexNoise'); n2.inputs['Scale'].default_value = 40; n2.inputs['Detail'].default_value = 6
        L.new(tc.outputs['Object'], n2.inputs['Vector'])
        bp = N.new('ShaderNodeBump'); bp.inputs['Strength'].default_value = bump
        L.new(n2.outputs['Fac'], bp.inputs['Height']); L.new(bp.outputs['Normal'], bs.inputs['Normal'])
    m['bake'] = [sat, val, *tint, hue]
    return m

def flat_mat(name, col, rough=0.8, metal=0.0, bump=0.2):
    if name in bpy.data.materials: return bpy.data.materials[name]
    m, N, L, bs = newmat(name)
    bs.inputs['Base Color'].default_value = (*col, 1); bs.inputs['Roughness'].default_value = rough
    bs.inputs['Metallic'].default_value = metal
    if bump > 0:
        tc = N.new('ShaderNodeTexCoord'); n2 = N.new('ShaderNodeTexNoise'); n2.inputs['Scale'].default_value = 25
        n2.inputs['Detail'].default_value = 8
        L.new(tc.outputs['Object'], n2.inputs['Vector'])
        bp = N.new('ShaderNodeBump'); bp.inputs['Strength'].default_value = bump
        L.new(n2.outputs['Fac'], bp.inputs['Height']); L.new(bp.outputs['Normal'], bs.inputs['Normal'])
    m['bake_flat'] = list(col)
    return m

def assign_by_colour(ob, rules, default, zmin=None):
    """per-face material from the Polyfork vertex colour: rules = [(fn(rgb, face_centre)->bool, material)]"""
    me = ob.data; me.materials.clear(); me.materials.append(default)
    for _, m in rules:
        if m.name not in [x.name for x in me.materials]: me.materials.append(m)
    idx = {m.name: i for i, m in enumerate(me.materials)}
    ca = me.color_attributes.get('Color')
    if ca is None: return
    for p in me.polygons:
        c = [0, 0, 0]
        for li in p.loop_indices:
            cc = ca.data[li].color
            for k in range(3): c[k] += cc[k] / p.loop_total
        for fn, m in rules:
            if fn(c, p.center): p.material_index = idx[m.name]; break

def add_vcol(ob, fn):
    """hand-built meshes get a procedural 'Color' corner attribute so the same pf_mat restyle (and the GLB bake) works."""
    me = ob.data
    ca = me.color_attributes.get('Color') or me.color_attributes.new('Color', 'FLOAT_COLOR', 'CORNER')
    for p in me.polygons:
        for li in p.loop_indices:
            v = me.vertices[me.loops[li].vertex_index].co
            ca.data[li].color = (*fn(ob.matrix_world @ v, p), 1.0)

def lowest(ob):
    bpy.context.view_layer.update()
    return min((ob.matrix_world @ v.co).z for v in ob.data.vertices)

def ground(ob, z=0.0):
    ob.location.z += z - lowest(ob)

def place(ob, loc, rz=0.0, rx=0.0, ry=0.0, s=None):
    ob.location = loc; ob.rotation_euler = (math.radians(rx), math.radians(ry), math.radians(rz))
    if s is not None: ob.scale = (s, s, s) if not isinstance(s, (tuple, list)) else s

def box(name, size, loc, mat, c, rot=(0, 0, 0)):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=size, verts=bm.verts)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free(); me.materials.append(mat)
    o = bpy.data.objects.new(name, me); c.objects.link(o); o.location = loc; o.rotation_euler = rot
    return o

def text_mesh(name, body, size, mat, c, extrude=0.004):
    cu = bpy.data.curves.new(name, 'FONT'); cu.body = body; cu.align_x = 'CENTER'; cu.align_y = 'CENTER'
    cu.size = size; cu.extrude = extrude
    to = bpy.data.objects.new(name, cu); c.objects.link(to)
    dg = bpy.context.evaluated_depsgraph_get(); tm = bpy.data.meshes.new_from_object(to.evaluated_get(dg))
    bpy.data.objects.remove(to); bpy.data.curves.remove(cu)
    o = bpy.data.objects.new(name, tm); c.objects.link(o); tm.materials.append(mat)
    return o

def wire(name, a, b, sag, mat, c, r=0.012, n=14):
    """a sagging cable (catenary-ish parabola) as a thin mesh tube."""
    cu = bpy.data.curves.new(name, 'CURVE'); cu.dimensions = '3D'; cu.bevel_depth = r; cu.bevel_resolution = 0
    sp = cu.splines.new('POLY'); sp.points.add(n - 1)
    for i in range(n):
        t = i / (n - 1); p = a.lerp(b, t); p.z -= sag * 4 * t * (1 - t)
        sp.points[i].co = (*p, 1)
    o = bpy.data.objects.new(name, cu); c.objects.link(o); cu.materials.append(mat)
    dg = bpy.context.evaluated_depsgraph_get(); me = bpy.data.meshes.new_from_object(o.evaluated_get(dg))
    bpy.data.objects.remove(o); bpy.data.curves.remove(cu)
    o = bpy.data.objects.new(name, me); c.objects.link(o); return o

def join(objs, name):
    objs = [o for o in objs if o]
    with bpy.context.temp_override(active_object=objs[0], object=objs[0], selected_objects=objs,
                                   selected_editable_objects=objs):
        bpy.ops.object.join()
    objs[0].name = name; return objs[0]

def bake_xform(ob):
    """apply loc/rot/scale into the mesh (for objects we want to join or deform in world space)."""
    if ob.data.users > 1: ob.data = ob.data.copy()
    ob.data.transform(ob.matrix_world); ob.matrix_world = Matrix()

def smoothstep(e0, e1, x):
    t = max(0.0, min(1.0, (x - e0) / (e1 - e0))); return t * t * (3 - 2 * t)

def fbm(x, y, z=0.0, oct=4):
    v = 0.0; a = 1.0; f = 1.0
    for _ in range(oct):
        v += a * noise.noise(Vector((x * f, y * f, z * f + 3.1))); a *= 0.5; f *= 2.03
    return v
