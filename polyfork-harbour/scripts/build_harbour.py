"""
Dress the Watcher's pier with FREE Polyfork assets, reshaped and restyled inside Blender, plus a few
hand-built Grey Harbour landmarks (telephone booth, fog galleon, lighthouse, gulls, ground mist).
Reuses the rig, the CMU walk, fog/lighting and EEVEE setup from ../rig-walk/watcher-walk.blend.

Run:  blender -b ../rig-walk/watcher-walk.blend -P scripts/build_harbour.py -- <out.blend> [res_pct] [samples]

Camera (reference/cinematic-techniques.md):
  1. FOREGROUND INTEREST  - a rope-wrapped mooring post with a gull (ref 01 pier-sentinel) and a
     barrel cluster (ref 09 fog-galleon) sit between lens and Watcher, out of focus, at the frame edges.
  2. PARALLAX (lateral trucking move) - the camera slides ~1.3 m sideways across the pier while he walks
     toward it; foreground props race across frame, the fog galleon and lighthouse crawl.
"""
import bpy, bmesh, sys, math, random, os
from mathutils import Vector, Matrix, Euler, noise

argv = sys.argv[sys.argv.index('--') + 1:]
OUT = argv[0]; RES = int(argv[1]) if len(argv) > 1 else 100; SAMPLES = int(argv[2]) if len(argv) > 2 else 10
HERE = os.path.dirname(os.path.abspath(__file__)); PF = os.path.join(HERE, '..', 'polyfork')
random.seed(11)
sc = bpy.context.scene; NF = sc.frame_end
rig = bpy.data.objects['Human.rig']

# ------------------------------------------------------------------ remove the old procedural props
for n in ['Bollard', 'Bollard.001', 'Bollard.002', 'Crate', 'LampPost', 'LampArm', 'LanternCage',
          'LanternGlass', 'LanternCap', 'LanternLight']:
    o = bpy.data.objects.get(n)
    if o: bpy.data.objects.remove(o, do_unlink=True)
harbour = bpy.data.collections['Harbour']
setc = bpy.data.collections.new('SetDressing'); sc.collection.children.link(setc)
landc = bpy.data.collections.new('Landmarks'); sc.collection.children.link(landc)

def link(ob, coll):
    for c in list(ob.users_collection): c.objects.unlink(ob)
    coll.objects.link(ob); return ob

def apply_mods(ob):
    dg = bpy.context.evaluated_depsgraph_get()
    me = bpy.data.meshes.new_from_object(ob.evaluated_get(dg), preserve_all_data_layers=True, depsgraph=dg)
    old = ob.data; ob.modifiers.clear(); ob.data = me; me.name = old.name
    if old.users == 0: bpy.data.meshes.remove(old)

def cloud_tex(name, size, depth=2, basis='BLENDER_ORIGINAL'):
    t = bpy.data.textures.new(name, 'CLOUDS'); t.noise_scale = size; t.noise_depth = depth; t.noise_basis = basis
    return t

def weather(ob, bevel=0.0, subdiv=0, disp=0.0, disp_size=0.3, seg=2, seed=0):
    """generic wear pass: bevel the hard low-poly edges, subdivide (simple), displace with cloud noise."""
    if bevel > 0:
        m = ob.modifiers.new('Bevel', 'BEVEL'); m.width = bevel; m.segments = seg; m.limit_method = 'ANGLE'
        m.angle_limit = math.radians(35); m.harden_normals = False
    if subdiv > 0:
        m = ob.modifiers.new('Sub', 'SUBSURF'); m.subdivision_type = 'SIMPLE'; m.levels = subdiv; m.render_levels = subdiv
    if disp > 0:
        m = ob.modifiers.new('Disp', 'DISPLACE'); m.texture = cloud_tex('wear_%s' % ob.name, disp_size)
        m.strength = disp; m.mid_level = 0.5; m.texture_coords = 'OBJECT'
        # offset the noise per object so copies don't wear identically
        e = bpy.data.objects.new('dispcoord_%s' % ob.name, None); e.location = (seed * 3.7, seed * 1.3, 0)
        sc.collection.objects.link(e); m.texture_coords_object = e
    if ob.modifiers: apply_mods(ob)
    for o in [o for o in bpy.data.objects if o.name.startswith('dispcoord_')]: bpy.data.objects.remove(o)

def deform(ob, method, angle=0.0, factor=0.0, axis='Z', origin=None):
    m = ob.modifiers.new('SD', 'SIMPLE_DEFORM'); m.deform_method = method; m.deform_axis = axis
    if method in ('BEND', 'TWIST'): m.angle = angle
    else: m.factor = factor
    if origin is not None: m.origin = origin
    apply_mods(ob)

# ------------------------------------------------------------------ Polyfork import (join parts, bake transforms)
SOURCES = []
def pf_import(asset_id, name):
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=os.path.join(PF, asset_id + '.glb'))
    new = [o for o in bpy.data.objects if o not in before]
    meshes = [o for o in new if o.type == 'MESH']
    for o in meshes:
        mw = o.matrix_world.copy(); o.parent = None; o.matrix_world = mw
    for o in new:
        if o.type != 'MESH': bpy.data.objects.remove(o, do_unlink=True)
    with bpy.context.temp_override(active_object=meshes[0], object=meshes[0], selected_objects=meshes,
                                   selected_editable_objects=meshes):
        bpy.ops.object.join()
    ob = meshes[0]; ob.name = name; ob.data.name = name
    ob.data.transform(ob.matrix_world); ob.matrix_world = Matrix()
    ob.data.materials.clear(); ob.rotation_mode = 'XYZ'
    for p in ob.data.polygons: p.use_smooth = False
    link(ob, setc); ob['polyfork_id'] = asset_id
    SOURCES.append((asset_id, name))
    return ob

def dup(ob, name):
    o2 = ob.copy(); o2.data = ob.data.copy(); o2.name = name; setc.objects.link(o2); return o2

# ------------------------------------------------------------------ materials
def newmat(name):
    m = bpy.data.materials.new(name); m.use_nodes = True
    return m, m.node_tree.nodes, m.node_tree.links, m.node_tree.nodes['Principled BSDF']

def pf_mat(name, sat=0.35, val=0.6, tint=(1, 1, 1), rough=0.78, grime=0.55, grime_scale=3.0, bump=0.25,
           base_dark=0.45, zspan=1.0, wet=0.0, metal=0.0, hue=0.5):
    """Polyfork colour lives in the 'Color' attribute (glTF COLOR_0). Keep it, but desaturate/darken it,
    multiply a cool tint, cloudy grime, and a darker/wetter band toward the object's base."""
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
    m['bake'] = [sat, val, *tint, hue]      # used by export_set.py to bake the restyle into COLOR_0
    return m

def flat_mat(name, col, rough=0.8, metal=0.0, emit=None, estr=0.0, bump=0.2, alpha=None):
    m, N, L, bs = newmat(name)
    bs.inputs['Base Color'].default_value = (*col, 1); bs.inputs['Roughness'].default_value = rough
    bs.inputs['Metallic'].default_value = metal
    if emit:
        bs.inputs['Emission Color'].default_value = (*emit, 1); bs.inputs['Emission Strength'].default_value = estr
    if bump > 0:
        tc = N.new('ShaderNodeTexCoord'); n2 = N.new('ShaderNodeTexNoise'); n2.inputs['Scale'].default_value = 25
        n2.inputs['Detail'].default_value = 8
        L.new(tc.outputs['Object'], n2.inputs['Vector'])
        bp = N.new('ShaderNodeBump'); bp.inputs['Strength'].default_value = bump
        L.new(n2.outputs['Fac'], bp.inputs['Height']); L.new(bp.outputs['Normal'], bs.inputs['Normal'])
    m['bake_flat'] = list(col)
    return m

# grey-harbour palette (from the reference art; see NOTES.md)
M_WOOD = pf_mat('GH_WeatheredWood', sat=0.5, val=0.62, tint=(0.95, 0.95, 0.96), grime=0.6, base_dark=0.5, wet=0.35)
M_CRATE = pf_mat('GH_CrateWood', sat=0.5, val=0.66, tint=(0.9, 0.9, 0.92), grime=0.55, base_dark=0.45, zspan=0.8, wet=0.3)
M_ROPE = pf_mat('GH_Rope', sat=0.4, val=0.42, tint=(0.95, 0.95, 0.95), grime=0.5, rough=0.9, bump=0.5)
M_IRON = pf_mat('GH_Iron', sat=0.2, val=0.7, tint=(0.85, 0.88, 0.92), rough=0.55, metal=0.6, grime=0.4)
M_SACK = pf_mat('GH_Sackcloth', sat=0.42, val=0.55, tint=(0.95, 0.93, 0.9), rough=0.95, grime=0.5, base_dark=0.55, zspan=0.6, bump=0.6)
M_HUT = pf_mat('GH_Storehouse', sat=0.18, val=0.42, tint=(0.93, 0.94, 0.95), grime=0.65, base_dark=0.6, zspan=3.0, grime_scale=1.2)
M_ROCK = pf_mat('GH_SeaRock', sat=0.2, val=0.45, tint=(0.9, 0.92, 0.94), grime=0.5, base_dark=0.6, zspan=6.0, grime_scale=0.6, bump=0.6)
M_BOAT = pf_mat('GH_BoatTimber', sat=0.22, val=0.3, tint=(0.9, 0.92, 0.94), grime=0.5, base_dark=0.6, zspan=4.0, grime_scale=0.4)
M_SAIL = flat_mat('GH_RustSail', (0.12, 0.075, 0.055), rough=0.95, bump=0.4)
M_BUOY = pf_mat('GH_Buoy', sat=0.45, val=0.55, tint=(0.95, 0.9, 0.88), grime=0.5, base_dark=0.6, zspan=3.0)
M_GLASS = flat_mat('GH_LanternGlow', (1.0, 0.62, 0.3), rough=0.3, emit=(1.0, 0.55, 0.22), estr=16.0, bump=0)
M_BOTTLE = flat_mat('GH_BottleGlass', (0.03, 0.06, 0.04), rough=0.12, bump=0)
M_PAPER = flat_mat('GH_Note', (0.3, 0.27, 0.2), rough=0.9, bump=0.1)
M_PAINT = flat_mat('GH_StencilPaint', (0.012, 0.012, 0.012), rough=0.85, bump=0.1)
M_IRONF = flat_mat('GH_IronStraps', (0.02, 0.021, 0.022), rough=0.55, metal=0.7, bump=0.3)
M_VINE = flat_mat('GH_Vines', (0.07, 0.14, 0.03), rough=0.7, bump=0.3)
M_BOOTH = flat_mat('GH_BoothWood', (0.055, 0.05, 0.045), rough=0.7, bump=0.5)
M_BGLASS = flat_mat('GH_BoothGlass', (0.035, 0.04, 0.045), rough=0.05, bump=0)
M_BGLASS.node_tree.nodes['Principled BSDF'].inputs['Alpha'].default_value = 0.35
try: M_BGLASS.surface_render_method = 'DITHERED'
except Exception: M_BGLASS.blend_method = 'HASHED'
M_SIGN = flat_mat('GH_SignBoard', (0.32, 0.29, 0.24), rough=0.8, bump=0.2)
M_GALLEON = flat_mat('GH_GalleonHull', (0.025, 0.024, 0.023), rough=0.8, bump=0.4)
M_GSAIL = flat_mat('GH_GalleonSail', (0.06, 0.058, 0.055), rough=0.95, bump=0.3)
M_LH = flat_mat('GH_Lighthouse', (0.35, 0.35, 0.34), rough=0.8, bump=0.3)
M_LHLAMP = flat_mat('GH_LighthouseLamp', (0.9, 0.95, 1.0), emit=(0.85, 0.92, 1.0), estr=5.0, bump=0)
M_GULL = flat_mat('GH_GullWhite', (0.36, 0.37, 0.38), rough=0.8, bump=0.05)
M_GULLW = flat_mat('GH_GullWing', (0.16, 0.17, 0.18), rough=0.8, bump=0.05)
M_GULLK = flat_mat('GH_GullTip', (0.01, 0.01, 0.01), rough=0.8, bump=0)
M_BEAK = flat_mat('GH_GullBeak', (0.45, 0.3, 0.06), rough=0.6, bump=0)

def assign_by_colour(ob, rules, default):
    """assign materials per face from the Polyfork vertex colour: rules = [(fn(rgb)->bool, material)]"""
    me = ob.data; me.materials.clear(); me.materials.append(default)
    for _, m in rules: me.materials.append(m) if m.name not in [x.name for x in me.materials] else None
    idx = {m.name: i for i, m in enumerate(me.materials)}
    ca = me.color_attributes['Color']
    for p in me.polygons:
        c = [0, 0, 0]
        for li in p.loop_indices:
            cc = ca.data[li].color
            for k in range(3): c[k] += cc[k] / p.loop_total
        for fn, m in rules:
            if fn(c): p.material_index = idx[m.name]; break

def ground(ob, z=0.0):
    bpy.context.view_layer.update()
    zs = [(ob.matrix_world @ v.co).z for v in ob.data.vertices]
    ob.location.z += z - min(zs)

def place(ob, loc, rz=0.0, rx=0.0, ry=0.0, s=1.0):
    ob.location = loc; ob.rotation_euler = (math.radians(rx), math.radians(ry), math.radians(rz)); ob.scale = (s, s, s)

# ================================================================== POLYFORK SET PIECES (all free)
is_rope = lambda c: c[0] > 0.6 and c[1] > 0.5
is_dark = lambda c: max(c) < 0.09
is_amber = lambda c: c[0] > 0.6 and c[2] < 0.15

# ---- mooring posts (pirate cove): taller, sag-bent, split top, rope wrap kept (ref 01: rope-wrapped piling + gull)
moor = pf_import('mooring-post-2b83a4', 'PF_MooringPost_FG')
moor.data.transform(Matrix.Diagonal((0.72, 0.72, 1.18, 1)))                # slimmer, taller piling
weather(moor, bevel=0.01, subdiv=2, disp=0.035, disp_size=0.12, seed=1)
deform(moor, 'BEND', angle=math.radians(9), axis='X')                    # sagged / leaning
assign_by_colour(moor, [(is_rope, M_ROPE)], M_WOOD)
moor2 = dup(moor, 'PF_MooringPost_MG')
place(moor, (1.12, -8.0, 0), rz=20, ry=4); ground(moor, -0.02)
place(moor2, (-1.18, 7.6, 0), rz=-70, ry=-3); ground(moor2, -0.02)

# ---- barrels (pirate cove): dented, squashed out of round, one knocked over
barrel = pf_import('barrel-8d63c4', 'PF_Barrel_A')
weather(barrel, bevel=0.006, subdiv=2, disp=0.03, disp_size=0.15, seed=2)
assign_by_colour(barrel, [(is_dark, M_IRON)], M_CRATE)
b2 = dup(barrel, 'PF_Barrel_B'); b3 = dup(barrel, 'PF_Barrel_C')
b2.data.transform(Matrix.Diagonal((1.04, 0.95, 0.93, 1)))
place(barrel, (-0.95, -7.5, 0), rz=12, rx=2); ground(barrel)
place(b2, (-1.05, -6.8, 0), rz=-30); ground(b2)
place(b3, (-0.8, 3.1, 0.33), rz=20, rx=90, ry=0)                       # tipped over against the booth
ground(b3)

# ---- cargo crates (pirate cove): bevelled, sheared, stacked askew, iron corner straps, stencil (ref: RETURN WHEN READY still)
crate = pf_import('cargo-crate-9afc44', 'PF_Crate_Hero')
weather(crate, bevel=0.012, subdiv=1, disp=0.012, disp_size=0.2, seed=3)
# shear the crate: top slides 3 cm, like a box that has taken a knock
for v in crate.data.vertices: v.co.x += 0.04 * (v.co.z / 0.8)
assign_by_colour(crate, [], M_CRATE)
c2 = dup(crate, 'PF_Crate_Stack'); c3 = dup(crate, 'PF_Crate_Lean')
c2.data.transform(Matrix.Diagonal((0.9, 0.9, 0.85, 1)))
place(crate, (0.92, -4.5, 0), rz=-8); ground(crate)
place(c2, (0.95, -4.55, 0.8), rz=11, rx=1.5); ground(c2, 0.8)
place(c3, (0.99, -3.55, 0.0), rz=-4, rx=12); ground(c3)                   # tips back onto the hero crate
# iron corner straps on the hero crate (own geometry, parented)
def strap_box(name, size, loc, parent):
    bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0, 0)); o = bpy.context.object; o.name = name
    o.scale = size; bpy.ops.object.transform_apply(scale=True); o.location = loc
    o.data.materials.append(M_IRONF); link(o, setc); o.parent = parent; return o
for sx in (-1, 1):
    for sy in (-1, 1):
        for zz in (0.06, 0.74):
            strap_box('CrateStrap', (0.13, 0.13, 0.09), (sx * 0.37 + 0.04 * zz / 0.8, sy * 0.37, zz), crate)
# stencil (canon still: "RETURN WHEN READY"), a thin mesh on the -X face (the side facing the walker / camera)
cu = bpy.data.curves.new('Stencil', 'FONT'); cu.body = 'RETURN\nWHEN\nREADY'; cu.align_x = 'CENTER'; cu.align_y = 'CENTER'
cu.size = 0.14; cu.space_line = 0.95; cu.extrude = 0.002
st = bpy.data.objects.new('CrateStencil', cu); setc.objects.link(st)
dg = bpy.context.evaluated_depsgraph_get(); stm = bpy.data.meshes.new_from_object(st.evaluated_get(dg))
bpy.data.objects.remove(st); st = bpy.data.objects.new('CrateStencil', stm); setc.objects.link(st)
stm.materials.append(M_PAINT)
# rough up the stencil: drop a few faces for a worn, sprayed look
bm = bmesh.new(); bm.from_mesh(stm)
bmesh.ops.delete(bm, geom=[f for f in bm.faces if random.random() < 0.06], context='FACES'); bm.to_mesh(stm); bm.free()
st.parent = crate; st.rotation_euler = (math.radians(90), 0, 0); st.location = (0.02, -0.405, 0.4)

# ---- cargo sacks (pirate cove): slumped and squashed against the crates
sack = pf_import('cargo-sack-3cd3ab', 'PF_Sack_A')
weather(sack, subdiv=2, disp=0.04, disp_size=0.12, seed=4)
sack.data.transform(Matrix.Diagonal((1.15, 1.1, 0.78, 1)))
deform(sack, 'BEND', angle=math.radians(-25), axis='Y')
for p in sack.data.polygons: p.use_smooth = True
assign_by_colour(sack, [], M_SACK)
s2 = dup(sack, 'PF_Sack_B')
place(sack, (0.64, -5.1, 0), rz=35, ry=-12); ground(sack, -0.01)
place(s2, (1.05, -5.35, 0), rz=-50, rx=70); ground(s2, -0.01)                 # one lying flat

# ---- dock lantern post (pirate cove): THE one warm lantern. Post sag-bent, lantern cocked, glass glowing
lamp = pf_import('dock-lantern-post-5e58a4', 'PF_LanternPost')
weather(lamp, bevel=0.005, subdiv=1, disp=0.012, disp_size=0.2, seed=5)
deform(lamp, 'BEND', angle=math.radians(-7), axis='X')
assign_by_colour(lamp, [(is_amber, M_GLASS), (is_dark, M_IRON)], M_WOOD)
glass_pts = [lamp.data.vertices[v].co for p in lamp.data.polygons if lamp.data.materials[p.material_index] == M_GLASS for v in p.vertices]
gc = sum(glass_pts, Vector()) / len(glass_pts)
place(lamp, (1.3, 0.6, 0), rz=-90); ground(lamp)
bpy.context.view_layer.update()
lamp_world = lamp.matrix_world @ gc
ld = bpy.data.lights.new('LanternLight', 'POINT'); ld.energy = 110; ld.color = (1.0, 0.56, 0.26); ld.shadow_soft_size = 0.1
ld.use_soft_falloff = True
try: ld.volume_factor = 1.3
except Exception: pass
ll = bpy.data.objects.new('LanternLight', ld); setc.objects.link(ll); ll.location = lamp_world
ld.keyframe_insert('energy', frame=1)
fcu = ld.animation_data.action.fcurves.find('energy'); nm = fcu.modifiers.new('NOISE'); nm.scale = 6.0; nm.strength = 10.0
print("SET lantern at", tuple(round(x, 2) for x in lamp_world))
# dead (unlit) lantern posts receding up the pier, as in ref 09 - the same asset again, bent differently
for k, (yy, side) in enumerate(((13.6, -1), (25.6, 1), (37.6, -1))):
    l2 = dup(lamp, 'PF_LanternPost_Dead%d' % k)
    l2.data.materials[1 if len(l2.data.materials) > 1 else 0] = M_IRON  # glass slot -> dead iron
    for i, m in enumerate(l2.data.materials):
        if m == M_GLASS: l2.data.materials[i] = M_BOTTLE
    place(l2, (side * 1.28, yy, 0), rz=90 if side < 0 else -90, ry=random.uniform(-3, 3)); ground(l2)

# ---- drying net rack (pirate cove): net sagged and torn, rack racked sideways
net = pf_import('drying-net-rack-93ec3b', 'PF_NetRack')
weather(net, subdiv=2, disp=0.05, disp_size=0.1, seed=6)
bm = bmesh.new(); bm.from_mesh(net.data); ca = bm.loops.layers.color['Color']
for v in bm.verts:           # pull the net's middle down (sag) - only net verts (pale rope colours)
    c = v.link_loops[0][ca] if v.link_loops else (0, 0, 0, 1)
    if c[0] > 0.5 and 0.3 < v.co.z < 1.5:
        v.co.z -= 0.14 * math.exp(-(v.co.x / 0.6) ** 2); v.co.y += 0.05 * math.sin(v.co.x * 5)
bm.to_mesh(net.data); bm.free()
deform(net, 'TWIST', angle=math.radians(-6), axis='Z')
for v in net.data.vertices: v.co.x += 0.06 * v.co.z                          # racked (parallelogram)
assign_by_colour(net, [(lambda c: c[0] > 0.45, M_ROPE)], M_WOOD)
place(net, (0.98, 3.2, 0), rz=90); ground(net)

# ---- message bottle (no kit): washed up by the barrels, a note inside
bottle = pf_import('bottle-ca0f79', 'PF_MessageBottle')
weather(bottle, subdiv=1, disp=0.0)
for p in bottle.data.polygons: p.use_smooth = True
assign_by_colour(bottle, [(lambda c: c[0] > 0.7, M_PAPER)], M_BOTTLE)       # label -> paper note colour
place(bottle, (-0.5, -6.2, 0.045), rz=-35, rx=90); ground(bottle)

# ---- sailboats (no kit, a 24 cm toy!) -> two ~6.5 m moored fishing sloops: deeper hull, raked mast, rust sail, listing
boat = pf_import('sailboat-3ee283', 'PF_Sloop_A')
bm = bmesh.new(); bm.from_mesh(boat.data); ca = bm.loops.layers.color['Color']
for v in bm.verts:
    c = v.link_loops[0][ca]
    if c[0] > 0.45 and c[1] < 0.1:          # red hull: deepen and flare
        if v.co.z < 0.02: v.co.z -= 0.035
        v.co.y *= 1.25
    if v.co.z > 0.06: v.co.x += 0.10 * (v.co.z - 0.06)                         # rake the mast and sail aft
bm.to_mesh(boat.data); bm.free()
boat.data.transform(Matrix.Scale(27, 4))
weather(boat, subdiv=2, disp=0.12, disp_size=1.2, seed=7)
assign_by_colour(boat, [(lambda c: c[0] > 0.8 and c[2] > 0.8, M_SAIL), (lambda c: c[0] > 0.45 and c[1] < 0.1, M_BOAT)], M_WOOD)
boat2 = dup(boat, 'PF_Sloop_B')
place(boat, (3.25, 8.5, -1.7), rz=96, ry=5); ground(boat, -2.3)
place(boat2, (-3.4, 15.0, -1.7), rz=-84, ry=-7); ground(boat2, -2.35)
boat2.scale = (1.1, 1.1, 1.18)

# ---- dive marker buoy (coral reef): faded rust-red float bobbing in the harbour, chain mostly underwater
buoy = pf_import('dive-marker-buoy-21beb7', 'PF_Buoy')
weather(buoy, subdiv=1, disp=0.01, disp_size=0.1, seed=8)
for p in buoy.data.polygons: p.use_smooth = True
assign_by_colour(buoy, [(lambda c: c[0] > 0.6, M_BUOY)], M_IRON)
buoy.scale = (1.6, 1.6, 1.6)
place(buoy, (3.2, 5.0, -1.7 - 2.9 * 1.6 * 0.83), rz=0, s=1.6)
for f in range(1, NF + 1, 6):
    t = f / 24
    buoy.location.z = -1.7 - 4.2 + 0.06 * math.sin(t * 2.1); buoy.rotation_euler = (math.radians(4 * math.sin(t * 1.7)), math.radians(3 * math.cos(t * 1.3)), 0)
    buoy.keyframe_insert('location', frame=f); buoy.keyframe_insert('rotation_euler', frame=f)

# ---- beach hut (coast & boardwalk) -> a grey fish storehouse on stilts: sagging ridge, lean, stilts into the water
hut = pf_import('beach-hut-fc7649', 'PF_Storehouse')
bm = bmesh.new(); bm.from_mesh(hut.data)
for v in bm.verts:
    if v.co.z > 3.6: v.co.z -= 0.35 * math.cos(v.co.y / 2.5 * math.pi / 2) ** 2 * (v.co.z - 3.6) / 1.3 + 0.12 * math.cos(v.co.y / 2.5 * math.pi / 2)
    if v.co.z < 1.0: v.co.z -= 1.4 * (1.0 - v.co.z)                              # longer stilts
bm.to_mesh(hut.data); bm.free()
weather(hut, subdiv=1, disp=0.05, disp_size=0.6, seed=9)
deform(hut, 'TWIST', angle=math.radians(4), axis='Z')
assign_by_colour(hut, [(lambda c: 0.3 < c[2] < 0.6 and c[1] > c[0] + 0.1, M_HUT)], M_WOOD)
place(hut, (-4.3, 27.0, 0), rz=-80, ry=2.5); ground(hut, -2.3)

# ---- sea stack (pirate cove) -> the lighthouse headland: scaled x3.2, widened, eroded
rock = pf_import('sea-stack-369791', 'PF_Headland')
rock.data.transform(Matrix.Diagonal((5.0, 4.2, 2.6, 1)))
weather(rock, subdiv=2, disp=0.9, disp_size=2.0, seed=10)
for p in rock.data.polygons: p.use_smooth = True
assign_by_colour(rock, [], M_ROCK)
place(rock, (-12.5, 47.0, 0)); ground(rock, -3.5)
bpy.context.view_layer.update()
rock_top = max((rock.matrix_world @ v.co).z for v in rock.data.vertices)

# ================================================================== HAND-BUILT LANDMARKS (nothing close on Polyfork)
def cyl(name, r1, r2, h, loc, mat, seg=12, coll=landc, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cone_add(vertices=seg, radius1=r1, radius2=r2, depth=h, location=loc, rotation=rot)
    o = bpy.context.object; o.name = name; o.data.materials.append(mat); link(o, coll); return o
def box(name, size, loc, mat, coll=landc, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc, rotation=rot); o = bpy.context.object; o.name = name
    o.scale = size; bpy.ops.object.transform_apply(scale=True); o.data.materials.append(mat); link(o, coll); return o

# ---- telephone booth (ref 08): weathered wood, dark glazing bars, TELEPHONE sign, vines = the green anomaly
BO = Vector((-0.97, 1.7, 0))
booth_parts = []
W_, D_, H_ = 0.92, 0.92, 2.35
for sx in (-1, 1):
    for sy in (-1, 1):
        booth_parts.append(box('BoothPost', (0.09, 0.09, H_), BO + Vector((sx * W_ / 2, sy * D_ / 2, H_ / 2)), M_BOOTH))
booth_parts.append(box('BoothBase', (W_ + 0.12, D_ + 0.12, 0.1), BO + Vector((0, 0, 0.05)), M_BOOTH))
booth_parts.append(box('BoothRoof', (W_ + 0.16, D_ + 0.16, 0.12), BO + Vector((0, 0, H_ + 0.06)), M_BOOTH))
booth_parts.append(box('BoothCap', (W_ + 0.02, D_ + 0.02, 0.22), BO + Vector((0, 0, H_ + 0.23)), M_BOOTH))
booth_parts.append(box('BoothRoofTop', (W_ + 0.2, D_ + 0.2, 0.06), BO + Vector((0, 0, H_ + 0.37)), M_BOOTH))
for side, (nx, ny) in enumerate(((1, 0), (-1, 0), (0, 1), (0, -1))):
    # each wall: glass pane + mullion grid + lower wooden panel
    if nx:
        pane = box('BoothGlass', (0.012, D_ - 0.1, H_ - 0.9), BO + Vector((nx * W_ / 2, 0, 0.75 + (H_ - 0.9) / 2 + 0.05)), M_BGLASS)
        panel = box('BoothPanel', (0.05, D_ - 0.06, 0.7), BO + Vector((nx * W_ / 2, 0, 0.45)), M_BOOTH)
        for k in range(1, 4):
            booth_parts.append(box('BoothBar', (0.04, D_ - 0.08, 0.035), BO + Vector((nx * (W_ / 2 + 0.01), 0, 0.8 + k * (H_ - 0.9) / 4)), M_BOOTH))
        booth_parts.append(box('BoothBarV', (0.04, 0.035, H_ - 0.9), BO + Vector((nx * (W_ / 2 + 0.01), 0, 0.8 + (H_ - 0.9) / 2)), M_BOOTH))
    else:
        pane = box('BoothGlass', (W_ - 0.1, 0.012, H_ - 0.9), BO + Vector((0, ny * D_ / 2, 0.75 + (H_ - 0.9) / 2 + 0.05)), M_BGLASS)
        panel = box('BoothPanel', (W_ - 0.06, 0.05, 0.7), BO + Vector((0, ny * D_ / 2, 0.45)), M_BOOTH)
        for k in range(1, 4):
            booth_parts.append(box('BoothBar', (W_ - 0.08, 0.04, 0.035), BO + Vector((0, ny * (D_ / 2 + 0.01), 0.8 + k * (H_ - 0.9) / 4)), M_BOOTH))
        booth_parts.append(box('BoothBarV', (0.035, 0.04, H_ - 0.9), BO + Vector((0, ny * (D_ / 2 + 0.01), 0.8 + (H_ - 0.9) / 2)), M_BOOTH))
    booth_parts += [pane, panel]
# TELEPHONE signs on the two faces the camera sees (+X toward the walkway, -Y toward camera)
for rot, off in (((math.radians(90), 0, math.radians(90)), Vector((W_ / 2 + 0.02, 0, H_ + 0.23))),
                 ((math.radians(90), 0, 0), Vector((0, -D_ / 2 - 0.02, H_ + 0.23)))):
    sb = box('BoothSignBoard', (0.72, 0.012, 0.15), BO + off, M_SIGN, rot=(0, 0, rot[2] - (math.radians(90) if rot[2] else 0)))
    booth_parts.append(sb)
    tc_ = bpy.data.curves.new('TelText', 'FONT'); tc_.body = 'TELEPHONE'; tc_.align_x = 'CENTER'; tc_.align_y = 'CENTER'
    tc_.size = 0.095; tc_.extrude = 0.002
    to = bpy.data.objects.new('BoothSignText', tc_); landc.objects.link(to)
    dg = bpy.context.evaluated_depsgraph_get(); tm = bpy.data.meshes.new_from_object(to.evaluated_get(dg))
    bpy.data.objects.remove(to); to = bpy.data.objects.new('BoothSignText', tm); landc.objects.link(to); tm.materials.append(M_PAINT)
    to.rotation_euler = rot
    n = Vector((1, 0, 0)) if rot[2] else Vector((0, -1, 0))
    to.location = BO + off + n * 0.012
    booth_parts.append(to)
# wall phone inside (old candlestick-box type)
booth_parts.append(box('WallPhone', (0.06, 0.2, 0.3), BO + Vector((-W_ / 2 + 0.08, 0.0, 1.45)), M_IRONF))
booth_parts.append(cyl('Receiver', 0.03, 0.03, 0.22, BO + Vector((-W_ / 2 + 0.13, 0.13, 1.45)), M_IRONF, seg=8))
# join the booth into one object, weather it, lean it 2 degrees
for o in booth_parts: o.select_set(False)
with bpy.context.temp_override(active_object=booth_parts[0], object=booth_parts[0], selected_objects=booth_parts,
                               selected_editable_objects=booth_parts):
    bpy.ops.object.join()
booth = booth_parts[0]; booth.name = 'TelephoneBooth'
booth.data.transform(Matrix.Translation(-BO)); booth.location = BO
weather(booth, bevel=0.006, seg=1)
booth.rotation_euler = (math.radians(1.2), math.radians(-2.0), math.radians(4))
# vines: random-walk curves climbing the corner posts and over the roof
vc = bpy.data.curves.new('BoothVines', 'CURVE'); vc.dimensions = '3D'; vc.bevel_depth = 0.012; vc.bevel_resolution = 1
for k in range(14):
    sp = vc.splines.new('POLY')
    sx, sy = random.choice(((-1, -1), (1, -1), (1, 1), (-1, 1)))
    p = Vector((sx * (W_ / 2 + 0.05), sy * (D_ / 2 + 0.05), 0.08)); pts = [p.copy()]
    for i in range(random.randint(18, 34)):
        p = p + Vector((random.uniform(-0.06, 0.06), random.uniform(-0.06, 0.06), random.uniform(0.04, 0.12)))
        p.x = max(-W_ / 2 - 0.08, min(W_ / 2 + 0.08, p.x)); p.y = max(-D_ / 2 - 0.08, min(D_ / 2 + 0.08, p.y))
        # stay on the outside skin of the booth
        if abs(p.x) < W_ / 2 + 0.02 and abs(p.y) < D_ / 2 + 0.02:
            if abs(p.x) / W_ > abs(p.y) / D_: p.x = math.copysign(W_ / 2 + 0.04, p.x)
            else: p.y = math.copysign(D_ / 2 + 0.04, p.y)
        p.z = min(p.z, H_ + 0.42); pts.append(p.copy())
    sp.points.add(len(pts) - 1)
    for pt, c in zip(sp.points, pts): pt.co = (*c, 1)
vines = bpy.data.objects.new('BoothVines', vc); landc.objects.link(vines); vc.materials.append(M_VINE)
vines.parent = booth
# leaves: small flat quads scattered along the vines
bm = bmesh.new()
for sp in vc.splines:
    for ip in range(2, len(sp.points), 2):
        c = Vector(sp.points[ip].co[:3])
        for j in range(2):
            ret = bmesh.ops.create_grid(bm, x_segments=1, y_segments=1, size=random.uniform(0.025, 0.045))
            R = Euler((random.uniform(0, 3), random.uniform(0, 3), random.uniform(0, 6))).to_matrix().to_4x4()
            bmesh.ops.transform(bm, matrix=Matrix.Translation(c + Vector((random.uniform(-.03, .03), random.uniform(-.03, .03), 0))) @ R, verts=ret['verts'])
lm = bpy.data.meshes.new('BoothLeaves'); bm.to_mesh(lm); bm.free(); lm.materials.append(M_VINE)
leaves = bpy.data.objects.new('BoothLeaves', lm); landc.objects.link(leaves); leaves.parent = booth

# ---- fog galleon (ref 09): lofted hull, 3 masts, tattered sails, bowsprit; drifts in from the fog during the shot
def loft_hull(L=22.0, B=6.2, D=5.4, n_len=24, n_sec=10):
    bm = bmesh.new(); rings = []
    for i in range(n_len + 1):
        u = i / n_len                         # 0 stern .. 1 bow
        x = (u - 0.5) * L
        half = B / 2 * (math.sin(math.pi * min(1, (u * 0.85 + 0.15))) ** 0.6) * (1 if u < 0.7 else max(0.0, 1 - (u - 0.7) / 0.3) ** 0.8 + 0.02)
        sheer = 3.2 + 1.8 * (1 - u) ** 5 * 1.8 + 1.4 * u ** 6            # stern castle + raised bow
        depth = D * (0.4 + 0.6 * math.sin(math.pi * min(1, u * 0.9 + 0.1)) ** 0.5)
        ring = []
        for j in range(n_sec + 1):
            t = math.pi * j / n_sec
            ring.append(bm.verts.new((x, math.cos(t) * half * (1 - 0.15 * math.sin(t)), sheer - max(0.0, math.sin(t)) ** 1.4 * depth)))
        rings.append(ring)
    for i in range(n_len):
        for j in range(n_sec):
            bm.faces.new((rings[i][j], rings[i + 1][j], rings[i + 1][j + 1], rings[i][j + 1]))
    bm.faces.new([r[0] for r in rings] + [r[-1] for r in rings][::-1])   # deck (n-gon)
    bm.faces.new(rings[0])                                                 # transom
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new('GalleonHull'); bm.to_mesh(me); bm.free(); return me
gal_root = bpy.data.objects.new('FogGalleon', None); landc.objects.link(gal_root)
hull = bpy.data.objects.new('GalleonHull', loft_hull()); landc.objects.link(hull); hull.data.materials.append(M_GALLEON)
m = hull.modifiers.new('Sol', 'SOLIDIFY'); m.thickness = 0.25; apply_mods(hull)
weather(hull, subdiv=1, disp=0.25, disp_size=1.5, seed=12)
hull.parent = gal_root
castle = box('GalleonStern', (4.5, 5.2, 2.6), (-8.6, 0, 6.3), M_GALLEON); castle.parent = gal_root
rail = box('GalleonRail', (15, 5.6, 0.5), (0.5, 0, 3.6), M_GALLEON); rail.parent = gal_root
gparts = [castle, rail]
def sail(name, w, h, loc, holes=0.1, belly=0.6, seed=0):
    rnd = random.Random(seed); bm = bmesh.new()
    ret = bmesh.ops.create_grid(bm, x_segments=12, y_segments=12, size=0.5)
    for v in bm.verts:
        u, vv = v.co.x + 0.5, v.co.y + 0.5
        v.co = Vector((belly * math.sin(math.pi * u) * math.sin(math.pi * (vv * 0.9 + 0.05)) + rnd.uniform(-.05, .05), (u - 0.5) * w * (1 - 0.12 * (1 - vv)), (vv - 0.5) * h))
    for v in bm.verts:                                  # ragged, torn hem
        if v.co.z < -h / 2 + 1e-3: v.co.z += rnd.uniform(0, 0.22) * h
    kill = [f for f in bm.faces if f.calc_center_median().z < 0 and rnd.random() < holes * 0.35]
    bmesh.ops.delete(bm, geom=kill, context='FACES')
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free(); o = bpy.data.objects.new(name, me)
    landc.objects.link(o); me.materials.append(M_GSAIL); o.location = loc; o.parent = gal_root
    for p in me.polygons: p.use_smooth = True
    return o
for k, (mx, mh) in enumerate(((-5.5, 20.0), (1.0, 25.0), (7.0, 19.0))):
    ms = cyl('GalleonMast', 0.32, 0.18, mh, (mx, 0, 3 + mh / 2), M_GALLEON, seg=8); ms.parent = gal_root; gparts.append(ms)
    for j, (yz, yw, sh) in enumerate(((0.45, 1.0, 0.36), (0.78, 0.75, 0.26))):
        yard = cyl('GalleonYard', 0.14, 0.14, 11 * yw, (mx + 0.3, 0, 3 + mh * yz + sh * mh / 2 + 0.3), M_GALLEON, seg=6, rot=(math.radians(90), 0, 0))
        yard.parent = gal_root; gparts.append(yard)
        sail('GalleonSail', 10 * yw, sh * mh, (mx + 0.4, 0, 3 + mh * yz), holes=0.12 + 0.08 * j, belly=1.6, seed=k * 10 + j)
bs_ = cyl('GalleonBowsprit', 0.25, 0.1, 12, (14.5, 0, 6.2), M_GALLEON, seg=8, rot=(0, math.radians(65), 0)); bs_.parent = gal_root
# rigging lines
rc = bpy.data.curves.new('GalleonRigging', 'CURVE'); rc.dimensions = '3D'; rc.bevel_depth = 0.035
for a, b in (((-5.5, 0, 23), (-11, 0, 7.5)), ((1, 0, 28), (-5.5, 0, 23)), ((7, 0, 22), (1, 0, 28)), ((7, 0, 22), (19.5, 0, 8.5)),
             ((1, 0, 28), (19.5, 0, 8.5)), ((1, 0, 27), (1, 2.8, 3.6)), ((1, 0, 27), (1, -2.8, 3.6)), ((-5.5, 0, 22), (-5.5, 2.8, 3.6)),
             ((-5.5, 0, 22), (-5.5, -2.8, 3.6)), ((7, 0, 21), (7, 2.6, 3.6)), ((7, 0, 21), (7, -2.6, 3.6))):
    sp = rc.splines.new('POLY'); sp.points.add(1); sp.points[0].co = (*a, 1); sp.points[1].co = (*b, 1)
rg = bpy.data.objects.new('GalleonRigging', rc); landc.objects.link(rg); rc.materials.append(M_GALLEON); rg.parent = gal_root
# serpent emblem (ref 09) on the main course: an S-curve a shade darker than the sail
ec = bpy.data.curves.new('SerpentEmblem', 'CURVE'); ec.dimensions = '3D'; ec.bevel_depth = 0.22
sp = ec.splines.new('POLY'); pts = []
for i in range(40):
    t = i / 39; pts.append((0, 2.6 * math.sin(t * 2.6 * math.pi) * (0.4 + 0.6 * t), 3 + 25 * 0.45 + (t - 0.5) * 7.0))
sp.points.add(len(pts) - 1)
for pt, c in zip(sp.points, pts): pt.co = (*c, 1)
em = bpy.data.objects.new('SerpentEmblem', ec); landc.objects.link(em); ec.materials.append(M_GALLEON); em.parent = gal_root
em.location = (1.0 + 0.4 + 0.95, 0, 0)
GAL0, GAL1 = Vector((10.5, 43.0, -1.7 - 1.2)), Vector((9.6, 40.0, -1.7 - 1.2))
gal_root.rotation_euler = (0, math.radians(-3), math.radians(-118))
gal_root.location = GAL0; gal_root.keyframe_insert('location', frame=1)
gal_root.location = GAL1; gal_root.keyframe_insert('location', frame=NF)
for f_ in (1, 75, NF):
    gal_root.rotation_euler.x = math.radians(1.5 * math.sin(f_ / 24 * 0.9)); gal_root.keyframe_insert('rotation_euler', index=0, frame=f_)

# ---- lighthouse (world bible: "lighthouse memory keeper"; ref 04 prompt) on the Polyfork headland
LH = Vector((-12.5, 47.0, rock_top - 0.8))
lh_parts = [cyl('LHTower', 2.0, 1.35, 14.0, LH + Vector((0, 0, 7.0)), M_LH, seg=16),
            cyl('LHGallery', 1.9, 1.9, 0.35, LH + Vector((0, 0, 14.2)), M_IRONF, seg=16),
            cyl('LHCap', 1.35, 0.15, 1.6, LH + Vector((0, 0, 16.7)), M_IRONF, seg=16)]
for b in (3.0, 6.5, 10.0):
    lh_parts.append(cyl('LHBand', 1.95 - b * 0.046, 1.9 - b * 0.046, 0.9, LH + Vector((0, 0, b)), M_IRONF, seg=16))
lamp_room = cyl('LHLampRoom', 1.1, 1.1, 1.5, LH + Vector((0, 0, 15.15)), M_LHLAMP, seg=12)
# (a rotating spot beam was tried here; at this fog depth it did not read and cost render time, so it was dropped)

# ---- gulls (motif: gulls as gossip/omens): one perched on the foreground piling, one crossing the fog
def gull(name, spread=False):
    parts = []
    body = bpy.data.meshes.new(name + 'Body'); bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=10, v_segments=7, radius=1.0)
    bmesh.ops.scale(bm, vec=(0.065, 0.21, 0.068), verts=bm.verts)
    for v in bm.verts:
        if v.co.y < 0: v.co.z += 0.25 * v.co.y * -0.3; v.co.x *= 1 + 0.6 * v.co.y      # taper to the tail
    head = bmesh.ops.create_uvsphere(bm, u_segments=8, v_segments=6, radius=0.055)
    bmesh.ops.translate(bm, vec=(0, 0.2, 0.07), verts=head['verts'])
    bm.to_mesh(body); bm.free()
    b = bpy.data.objects.new(name, body); landc.objects.link(b); body.materials.append(M_GULL)
    for p in body.polygons: p.use_smooth = True
    beak = cyl(name + 'Beak', 0.014, 0.003, 0.07, (0, 0.28, 0.065), M_BEAK, seg=6, rot=(math.radians(-95), 0, 0)); beak.parent = b
    wings = []
    for s in (-1, 1):
        wm = bpy.data.meshes.new(name + 'Wing'); bm = bmesh.new()
        span = 0.5 if spread else 0.22
        vs = [bm.verts.new(v) for v in ((0, 0.08, 0), (s * span, -0.02, 0), (s * span * 0.9, -0.1, 0), (0, -0.12, 0))]
        bm.faces.new(vs if s > 0 else vs[::-1])
        tip = [bm.verts.new(v) for v in ((s * span, -0.02, 0), (s * span * 1.25, -0.06, 0), (s * span * 0.9, -0.1, 0))]
        bm.faces.new(tip if s > 0 else tip[::-1])
        bm.to_mesh(wm); bm.free()
        w = bpy.data.objects.new(name + 'Wing', wm); landc.objects.link(w); wm.materials.append(M_GULLW); w.parent = b
        wm.materials.append(M_GULLK); wm.polygons[1].material_index = 1
        m = w.modifiers.new('Sol', 'SOLIDIFY'); m.thickness = 0.008
        if not spread: w.location = (s * 0.068, 0.07, 0.045); w.rotation_euler = (0, math.radians(s * 12), math.radians(-s * 82))
        else: w.location = (s * 0.05, 0.02, 0.03)
        wings.append((s, w))
    return b, wings
g1, _ = gull('GullPerched')
bpy.context.view_layer.update()
post_top = max((moor.matrix_world @ v.co) for v in moor.data.vertices if True).z if False else max((moor.matrix_world @ v.co).z for v in moor.data.vertices)
top_xy = [moor.matrix_world @ v.co for v in moor.data.vertices]; top_xy = [p for p in top_xy if p.z > post_top - 0.05]
tc_ = sum(top_xy, Vector()) / len(top_xy)
g1.location = (tc_.x, tc_.y, post_top + 0.06); g1.rotation_euler = (0, 0, math.radians(150)); g1.scale = (0.85, 0.85, 0.85)
for f_, a in ((1, 150), (40, 150), (46, 190), (100, 190), (106, 160), (NF, 160)):    # head turns = whole-bird yaw ticks
    g1.rotation_euler.z = math.radians(a); g1.keyframe_insert('rotation_euler', index=2, frame=f_)
g2, wings2 = gull('GullFlying', spread=True)
g2.scale = (1.3, 1.3, 1.3)
for f_, (x, y, z) in ((1, (-9, 22, 7.5)), (NF, (6, 25, 9.0))):
    g2.location = (x, y, z); g2.keyframe_insert('location', frame=f_)
g2.rotation_euler = (0, 0, math.radians(-78))
for s, w in wings2:
    for f_ in range(1, NF + 1, 4):
        w.rotation_euler.y = math.radians(s * 28 * math.sin(f_ / 24 * 2 * math.pi * 2.2)); w.keyframe_insert('rotation_euler', index=1, frame=f_)
for ob in (g2,):
    for fc in ob.animation_data.action.fcurves:
        for kp in fc.keyframe_points: kp.interpolation = 'LINEAR'

# ---- low ground mist over the water and deck (ref 09: fog pooling at the waterline), drifting 4-D noise
mist_m = bpy.data.materials.new('GH_GroundMist'); mist_m.use_nodes = True
N = mist_m.node_tree.nodes; Lk = mist_m.node_tree.links
for n in list(N):
    if n.type != 'OUTPUT_MATERIAL': N.remove(n)
outm = [n for n in N if n.type == 'OUTPUT_MATERIAL'][0]
pv = N.new('ShaderNodeVolumePrincipled'); pv.inputs['Color'].default_value = (0.62, 0.68, 0.75, 1); pv.inputs['Anisotropy'].default_value = 0.3
tcm = N.new('ShaderNodeTexCoord'); nzm = N.new('ShaderNodeTexNoise'); nzm.noise_dimensions = '4D'
nzm.inputs['Scale'].default_value = 0.18; nzm.inputs['Detail'].default_value = 3
mpm = N.new('ShaderNodeMapping'); mpm.inputs['Scale'].default_value = (1.0, 0.6, 2.5)
Lk.new(tcm.outputs['Object'], mpm.inputs['Vector']); Lk.new(mpm.outputs['Vector'], nzm.inputs['Vector'])
drv = nzm.inputs['W'].driver_add('default_value'); drv.driver.expression = 'frame/140'
sepm = N.new('ShaderNodeSeparateXYZ'); Lk.new(tcm.outputs['Generated'], sepm.inputs[0])
hz = N.new('ShaderNodeMapRange'); hz.inputs['From Min'].default_value = 1.0; hz.inputs['From Max'].default_value = 0.0
hz.inputs['To Min'].default_value = 0.0; hz.inputs['To Max'].default_value = 1.0; Lk.new(sepm.outputs['Z'], hz.inputs['Value'])
dn = N.new('ShaderNodeMapRange'); dn.inputs['From Min'].default_value = 0.42; dn.inputs['From Max'].default_value = 0.72
dn.inputs['To Min'].default_value = 0.0; dn.inputs['To Max'].default_value = 0.08; Lk.new(nzm.outputs['Fac'], dn.inputs['Value'])
mm = N.new('ShaderNodeMath'); mm.operation = 'MULTIPLY'; Lk.new(dn.outputs['Result'], mm.inputs[0]); Lk.new(hz.outputs['Result'], mm.inputs[1])
Lk.new(mm.outputs[0], pv.inputs['Density']); Lk.new(pv.outputs['Volume'], outm.inputs['Volume'])
bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 25, -1.7 + 0.6)); mist = bpy.context.object; mist.name = 'GroundMist'
mist.scale = (70, 80, 1.5); bpy.ops.object.transform_apply(scale=True); mist.data.materials.append(mist_m); link(mist, harbour)
mist.visible_shadow = False

# ================================================================== restyle the existing pier / water / fog / sky
wood = bpy.data.materials['PierWood']; N = wood.node_tree.nodes
for n in N:
    if n.type == 'VALTORGB':
        n.color_ramp.elements[0].color = (0.022, 0.022, 0.023, 1); n.color_ramp.elements[1].color = (0.085, 0.08, 0.075, 1)
    if n.type == 'MAP_RANGE' and n.inputs['To Min'].default_value == 0.38:
        n.inputs['To Min'].default_value = 0.18; n.inputs['To Max'].default_value = 0.72      # wet planks (ref 08/09)
post_m = bpy.data.materials['PierPost']; post_m.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (0.03, 0.03, 0.031, 1)
rope_m = bpy.data.materials['Rope']; rope_m.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (0.11, 0.1, 0.085, 1)
water_m = bpy.data.materials['HarbourWater']; bsw = water_m.node_tree.nodes['Principled BSDF']
bsw.inputs['Base Color'].default_value = (0.008, 0.016, 0.018, 1); bsw.inputs['Roughness'].default_value = 0.1
for n in water_m.node_tree.nodes:
    if n.type == 'BUMP': n.inputs['Strength'].default_value = 0.3
world = sc.world; WN = world.node_tree.nodes
for n in WN:
    if n.type == 'PRINCIPLED_VOLUME':
        n.inputs['Density'].default_value = 0.034; n.inputs['Color'].default_value = (0.61, 0.645, 0.69, 1)
        n.inputs['Emission Strength'].default_value = 0.016; n.inputs['Emission Color'].default_value = (0.38, 0.41, 0.45, 1)
    if n.type == 'VALTORGB':
        n.color_ramp.elements[0].color = (0.065, 0.066, 0.07, 1); n.color_ramp.elements[1].color = (0.2, 0.2, 0.205, 1)

# ================================================================== CAMERA: foreground interest + parallax truck
cam = sc.camera; cd = cam.data
cam.animation_data_clear(); cam.constraints.clear()
cd.lens = 30; cd.dof.use_dof = True; cd.dof.aperture_fstop = 2.8; cd.dof.focus_object = rig; cd.dof.focus_subtarget = 'spine_03'
cd.clip_end = 250
aim = bpy.data.objects.new('CamAim', None); sc.collection.objects.link(aim)
sc.frame_set(1); p1 = rig.matrix_world @ rig.pose.bones['spine_03'].head
sc.frame_set(NF); p2 = rig.matrix_world @ rig.pose.bones['spine_03'].head
aim.location = (p1.x + 0.3, p1.y, p1.z + 0.6); aim.keyframe_insert('location', frame=1)
aim.location = (p2.x - 0.05, p2.y, p2.z + 0.2); aim.keyframe_insert('location', frame=NF)
C0, C1 = Vector((0.75, -9.9, 1.35)), Vector((-0.55, -10.1, 1.3))
cam.location = C0; cam.keyframe_insert('location', frame=1)
cam.location = C1; cam.keyframe_insert('location', frame=NF)
for ob in (aim, cam):
    for fc in ob.animation_data.action.fcurves:
        for kp in fc.keyframe_points: kp.interpolation = 'BEZIER'; kp.handle_left_type = kp.handle_right_type = 'AUTO_CLAMPED'
tt = cam.constraints.new('TRACK_TO'); tt.target = aim; tt.track_axis = 'TRACK_NEGATIVE_Z'; tt.up_axis = 'UP_Y'
fill = bpy.data.objects.get('SkyFill')
if fill: fill.parent = cam; fill.location = (1.3, 1.9, -0.3); fill.data.energy = 150
# eye light (lighting appendix: 'Eye Light'): a narrow, soft, cold spot from beside the lens, aimed at his head,
# so the white eyes read without flattening the fog
ed = bpy.data.lights.new('EyeLight', 'SPOT'); ed.energy = 200; ed.color = (0.75, 0.82, 0.95); ed.spot_size = math.radians(8)
ed.spot_blend = 1.0; ed.shadow_soft_size = 0.4; ed.use_shadow = False
try: ed.volume_factor = 0.0
except Exception: pass
eye = bpy.data.objects.new('EyeLight', ed); sc.collection.objects.link(eye); eye.parent = cam; eye.location = (-0.35, 0.25, 0.0)
et = eye.constraints.new('TRACK_TO'); et.target = rig; et.subtarget = 'head'; et.track_axis = 'TRACK_NEGATIVE_Z'; et.up_axis = 'UP_Y'
# booth: a weak cold bulb inside so the glazing bars read against it (ref 08) - not warm, so the lantern stays the one warm source
bd_ = bpy.data.lights.new('BoothBulb', 'POINT'); bd_.energy = 7; bd_.color = (0.72, 0.8, 0.9); bd_.shadow_soft_size = 0.1
try: bd_.volume_factor = 0.0
except Exception: pass
bb_ = bpy.data.objects.new('BoothBulb', bd_); landc.objects.link(bb_); bb_.location = BO + Vector((0, 0, 2.1))

# ================================================================== render settings + ink compositor
ee = sc.eevee; ee.taa_render_samples = SAMPLES
ee.volumetric_end = 120; ee.volumetric_samples = 32; ee.volumetric_tile_size = '8'
sc.render.resolution_percentage = RES
vl = sc.view_layers[0]; vl.use_pass_normal = True; vl.use_pass_z = True
nt = sc.node_tree
rl = [n for n in nt.nodes if n.type == 'R_LAYERS'][0]; comp = [n for n in nt.nodes if n.type == 'COMPOSITE'][0]
last = comp.inputs['Image'].links[0].from_socket
# ink lines: Sobel on the normal pass + on inverse depth, faded with distance and in the defocused foreground
sob_n = nt.nodes.new('CompositorNodeFilter'); sob_n.filter_type = 'SOBEL'; nt.links.new(rl.outputs['Normal'], sob_n.inputs['Image'])
bw_n = nt.nodes.new('CompositorNodeRGBToBW'); nt.links.new(sob_n.outputs['Image'], bw_n.inputs['Image'])
thr_n = nt.nodes.new('CompositorNodeMapRange'); thr_n.inputs['From Min'].default_value = 0.9; thr_n.inputs['From Max'].default_value = 2.2
thr_n.use_clamp = True; nt.links.new(bw_n.outputs['Val'], thr_n.inputs['Value'])
inv = nt.nodes.new('CompositorNodeMath'); inv.operation = 'DIVIDE'; inv.inputs[0].default_value = 1.0; nt.links.new(rl.outputs['Depth'], inv.inputs[1])
sob_d = nt.nodes.new('CompositorNodeFilter'); sob_d.filter_type = 'SOBEL'; nt.links.new(inv.outputs[0], sob_d.inputs['Image'])
bw_d = nt.nodes.new('CompositorNodeRGBToBW'); nt.links.new(sob_d.outputs['Image'], bw_d.inputs['Image'])
thr_d = nt.nodes.new('CompositorNodeMapRange'); thr_d.inputs['From Min'].default_value = 0.012; thr_d.inputs['From Max'].default_value = 0.04
thr_d.use_clamp = True; nt.links.new(bw_d.outputs['Val'], thr_d.inputs['Value'])
mx = nt.nodes.new('CompositorNodeMath'); mx.operation = 'MAXIMUM'; nt.links.new(thr_n.outputs['Value'], mx.inputs[0]); nt.links.new(thr_d.outputs['Value'], mx.inputs[1])
dnorm = nt.nodes.new('CompositorNodeMapRange'); dnorm.inputs['From Min'].default_value = 0; dnorm.inputs['From Max'].default_value = 40
dnorm.use_clamp = True; nt.links.new(rl.outputs['Depth'], dnorm.inputs['Value'])
wr = nt.nodes.new('CompositorNodeValToRGB'); e = wr.color_ramp.elements
e[0].position = 0.0; e[0].color = (0, 0, 0, 1); e[1].position = 0.12; e[1].color = (1, 1, 1, 1)
e3 = e.new(0.35); e3.color = (0.7, 0.7, 0.7, 1); e4 = e.new(0.9); e4.color = (0.0, 0.0, 0.0, 1)
nt.links.new(dnorm.outputs['Value'], wr.inputs['Fac'])
wbw = nt.nodes.new('CompositorNodeRGBToBW'); nt.links.new(wr.outputs['Image'], wbw.inputs['Image'])
ink = nt.nodes.new('CompositorNodeMath'); ink.operation = 'MULTIPLY'; nt.links.new(mx.outputs[0], ink.inputs[0]); nt.links.new(wbw.outputs['Val'], ink.inputs[1])
inkb = nt.nodes.new('CompositorNodeBlur'); inkb.size_x = 1; inkb.size_y = 1; inkb.filter_type = 'GAUSS'; nt.links.new(ink.outputs[0], inkb.inputs['Image'])
ink_s = nt.nodes.new('CompositorNodeMath'); ink_s.operation = 'MULTIPLY'; ink_s.inputs[1].default_value = 0.7; ink_s.use_clamp = True
nt.links.new(inkb.outputs['Image'], ink_s.inputs[0])
inv2 = nt.nodes.new('CompositorNodeMath'); inv2.operation = 'SUBTRACT'; inv2.inputs[0].default_value = 1.0; nt.links.new(ink_s.outputs[0], inv2.inputs[1])
mulc = nt.nodes.new('CompositorNodeMixRGB'); mulc.blend_type = 'MULTIPLY'; mulc.inputs[0].default_value = 1.0
nt.links.new(last, mulc.inputs[1]); nt.links.new(inv2.outputs[0], mulc.inputs[2])
# slight overall desaturation toward Grey Harbour's muted palette
crv = nt.nodes.new('CompositorNodeCurveRGB'); cm = crv.mapping.curves[3]
cm.points[0].location = (0.0, 0.0); cm.points[1].location = (1.0, 1.0); cm.points.new(0.25, 0.2); cm.points.new(0.7, 0.76)
bcur = crv.mapping.curves[2]; bcur.points.new(0.5, 0.49)          # pull a little blue out of the mids -> neutral slate greys
crv.mapping.update(); nt.links.new(mulc.outputs['Image'], crv.inputs['Image'])
hsv = nt.nodes.new('CompositorNodeHueSat'); hsv.inputs['Saturation'].default_value = 0.95
nt.links.new(crv.outputs['Image'], hsv.inputs['Image'])
nt.links.new(hsv.outputs['Image'], comp.inputs['Image'])
viewer = nt.nodes.new('CompositorNodeViewer'); nt.links.new(hsv.outputs['Image'], viewer.inputs['Image'])
sc.render.filepath = '//work/frames/f_'
for o in bpy.data.objects:
    if o.type == 'MESH' and o.name.startswith(('PF_', 'Crate', 'Booth', 'Telephone', 'Galleon', 'LH', 'Gull')): o.visible_volume_scatter = False if hasattr(o, 'visible_volume_scatter') else None
sc.frame_set(1)
with open(os.path.join(HERE, '..', 'work', 'sources_used.txt'), 'w') as f:
    for a, n in SOURCES: f.write('%s\t%s\n' % (a, n))
try: bpy.ops.file.pack_all()
except Exception as ex: print('SET pack failed', ex)
bpy.ops.wm.save_as_mainfile(filepath=OUT)
print("SET saved", OUT, "polyfork assets:", len(set(a for a, _ in SOURCES)))
