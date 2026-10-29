# Headless Blender 4.5: builds Kraken Claw cabinet + 7 prize props, exports GLB (Y-up), renders.
# v2: + carved scrollwork trim + painted octopus panels (textures/octopus_panel.jpg). Node names/origins/markers unchanged.
# Usage: blender -b -P build_kraken_claw_v2.py
import bpy, bmesh, math, os, json
from mathutils import Vector, Matrix
OUT = "/workspace/harbour-finish/arcade/kraken-claw"
M, R = OUT + "/models", OUT + "/renders"
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene

def mat(name, col, rough=0.6, metal=0.0, trans=0.0, emit=None, es=0.0, alpha=1.0):
    m = bpy.data.materials.get(name)
    if m: return m
    m = bpy.data.materials.new(name); m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*col, 1); b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    b.inputs["Transmission Weight"].default_value = trans
    if alpha < 1: b.inputs["Alpha"].default_value = alpha; m.surface_render_method = 'BLENDED'
    if emit: b.inputs["Emission Color"].default_value = (*emit, 1); b.inputs["Emission Strength"].default_value = es
    return m
WOOD = mat("Wood_Dark", (0.07, 0.045, 0.03), 0.7)
WOODL = mat("Wood_Panel", (0.11, 0.075, 0.05), 0.65)
BRASS = mat("Brass_Aged", (0.55, 0.42, 0.2), 0.4, 1.0)
GLASS = mat("Glass_Cabinet", (0.75, 0.8, 0.82), 0.05, 0, 1.0, alpha=0.18)
PAINT = mat("Painted_Panel_SeaBlue", (0.25, 0.3, 0.33), 0.8)
FLOORM = mat("Prize_Floor_Felt", (0.1, 0.12, 0.13), 0.95)
BLACK = mat("Hole_Black", (0.01, 0.01, 0.01), 0.9)

def texmat(name, path):
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree
    t = nt.nodes.new("ShaderNodeTexImage"); t.image = bpy.data.images.load(path)
    b = nt.nodes["Principled BSDF"]; nt.links.new(t.outputs[0], b.inputs["Base Color"]); b.inputs["Roughness"].default_value = 0.75
    return m
PANELTEX = texmat("Painted_Octopus_Panel", OUT + "/textures/octopus_panel.jpg")
CARVE = mat("Wood_Carved", (0.09, 0.06, 0.035), 0.6)

def prim(kind, name, loc=(0,0,0), scale=(1,1,1), rotation=(0,0,0), m=None, **kw):
    f = {"cube": bpy.ops.mesh.primitive_cube_add, "cyl": bpy.ops.mesh.primitive_cylinder_add,
         "sph": bpy.ops.mesh.primitive_uv_sphere_add, "cone": bpy.ops.mesh.primitive_cone_add,
         "torus": bpy.ops.mesh.primitive_torus_add}[kind]
    f(location=loc, rotation=rotation, **kw); o = bpy.context.active_object; o.name = name
    o.scale = scale
    if m: o.data.materials.append(m)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return o
def box(name, c, s, m):
    o = prim("cube", name, c, (s[0]/2, s[1]/2, s[2]/2), m=m)
    if m is not None and m.name.startswith("Painted_Octopus"):
        bpy.context.view_layer.objects.active = o; bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
        bpy.ops.uv.reset(); bpy.ops.object.mode_set(mode='OBJECT')
    return o
def join(objs, name):
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs: o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]; bpy.ops.object.join()
    o = bpy.context.active_object; o.name = name; o.data.name = name; return o
def set_origin(o, p):
    sc.cursor.location = p; bpy.ops.object.select_all(action='DESELECT'); o.select_set(True)
    bpy.context.view_layer.objects.active = o; bpy.ops.object.origin_set(type='ORIGIN_CURSOR')
def empty(name, loc, parent=None):
    e = bpy.data.objects.new(name, None); e.empty_display_size = 0.05; e.location = loc
    sc.collection.objects.link(e)
    if parent: parent_keep(e, parent)
    return e
def parent_keep(c, p):
    mw = c.matrix_world.copy(); c.parent = p; c.matrix_parent_inverse = p.matrix_world.inverted(); c.matrix_world = mw
def smooth(o):
    for p in o.data.polygons: p.use_smooth = True

# ---------------- CABINET (Blender Z-up; X=width, -Y=front) ----------------
W, D = 1.0, 0.85
PB, PT = 0.95, 1.85   # play-area glass bottom/top
parts = []
parts.append(box("base", (0, 0, 0.475), (W, D, 0.95), WOOD))
parts.append(box("plinth", (0, 0, 0.04), (W+0.06, D+0.06, 0.08), WOOD))
parts.append(box("ledge", (0, -0.02, 0.97), (W+0.04, D+0.06, 0.04), WOOD))
for x in (-1, 1):
    for y in (-1, 1):
        parts.append(box("post", (x*(W/2-0.03), y*(D/2-0.03), (PB+PT)/2), (0.06, 0.06, PT-PB), WOOD))
parts.append(box("header", (0, 0, 1.97), (W+0.04, D+0.04, 0.24), WOOD))
parts.append(box("cornice", (0, 0, 2.105), (W+0.1, D+0.1, 0.03), WOOD))
parts.append(box("back_wall", (0, D/2-0.02, (PB+PT)/2), (W-0.06, 0.02, PT-PB), PAINT))
parts.append(box("panel_L", (-0.27, -D/2-0.005, 0.55), (0.34, 0.01, 0.5), WOODL))
parts.append(box("plaque", (0, -D/2-0.025, 1.97), (0.5, 0.01, 0.12), BRASS))
for x in (-1, 1): parts.append(box("side_panel", (x*(W/2+0.004), 0, 0.5), (0.008, D-0.2, 0.6), PANELTEX))
for x in (-1, 1): parts.append(box("side_panel_up", (x*(W/2-0.008), 0, (PB+PT)/2), (0.004, D-0.12, PT-PB-0.02), PANELTEX))
parts.append(box("panel_L_paint", (-0.27, -D/2-0.012, 0.55), (0.3, 0.004, 0.44), PANELTEX))
# carved scrollwork: spiral volutes + beads along header front and base, corner finials
def volute(cx, cz, y, r, flip, m):
    out = []
    for k in range(3):
        rr = r*(1-0.3*k)
        out.append(prim("torus", "vol", (cx+flip*k*r*0.35, y, cz+k*r*0.1), m=m, rotation=(math.pi/2, 0, 0),
                        major_radius=rr, minor_radius=r*0.18, major_segments=20, minor_segments=6))
    return out
for x in (-1, 1):
    parts += volute(x*0.36, 1.97, -D/2-0.03, 0.045, -x, CARVE)
    parts += volute(x*0.36, 0.22, -D/2-0.01, 0.04, -x, CARVE)
    for y in (-1, 1):
        parts.append(prim("sph", "finial", (x*(W/2-0.01), y*(D/2-0.01), 2.14), (0.025, 0.025, 0.035), m=BRASS, segments=12, ring_count=8))
        parts.append(prim("cyl", "capital", (x*(W/2-0.03), y*(D/2-0.03), PT-0.02), m=CARVE, radius=0.045, depth=0.04, vertices=12))
for i in range(13):
    parts.append(prim("sph", "bead", (-0.48+i*0.08, -D/2-0.035, 1.86), (0.018,)*3, m=CARVE, segments=10, ring_count=6))
    parts.append(prim("sph", "bead", (-0.48+i*0.08, -D/2-0.035, 0.1), (0.016,)*3, m=CARVE, segments=10, ring_count=6))
for x in (-1, 1): parts.append(box("pilaster", (x*(W/2-0.02), -D/2-0.012, 0.5), (0.05, 0.02, 0.8), CARVE))
body = join(parts, "Cabinet_Body"); set_origin(body, (0, 0, 0))
floor = box("Prize_Floor", (0, 0.03, PB+0.02), (W-0.08, D-0.12, 0.04), FLOORM)
set_origin(floor, (0, 0.03, PB+0.04))
# glass: front + sides as thin panes
g = [box("gf", (0, -D/2+0.015, (PB+PT)/2), (W-0.08, 0.006, PT-PB), GLASS)]
for x in (-1, 1): g.append(box("gs", (x*(W/2-0.015), 0, (PB+PT)/2), (0.006, D-0.08, PT-PB), GLASS))
glass = join(g, "Cabinet_Glass"); set_origin(glass, (0, 0, PB))
# crest: brass octopus head + curling tentacles
c = [prim("sph", "head", (0, -0.05, 2.28), (0.13, 0.11, 0.15), m=BRASS, segments=24, ring_count=12)]
for i in range(6):
    a = math.radians(-75 + i*30); r = 0.24
    c.append(prim("torus", "tent", (math.sin(a)*r*1.4, -0.05, 2.14+math.cos(a)*0.08), m=BRASS,
                  rotation=(math.pi/2, 0, 0), major_radius=0.07, minor_radius=0.018, major_segments=16, minor_segments=6))
for x in (-1, 1): c.append(prim("sph", "eye", (x*0.05, -0.15, 2.3), (0.025,)*3, m=BLACK, segments=12, ring_count=6))
crest = join(c, "Cabinet_Crest"); set_origin(crest, (0, 0, 2.12))
# prize chute: front-right inside, walled box, black hole
CX, CY = 0.3, -0.24
ch = [box("cw1", (CX-0.13, CY, PB+0.14), (0.015, 0.26, 0.2), GLASS), box("cw2", (CX, CY+0.13, PB+0.14), (0.26, 0.015, 0.2), GLASS),
      box("crim", (CX, CY, PB+0.245), (0.27, 0.27, 0.01), BRASS)]
chute = join(ch, "Prize_Chute"); set_origin(chute, (CX, CY, PB+0.04))
hole = box("Prize_DropHole", (CX, CY, PB+0.042), (0.24, 0.24, 0.004), BLACK); set_origin(hole, (CX, CY, PB+0.04))
# retrieval door on front of base under chute
door = box("Prize_Door", (CX, -D/2-0.01, 0.62), (0.22, 0.02, 0.16), BRASS); set_origin(door, (CX, -D/2-0.02, 0.70))
# control box: coin slot + joystick (front, centre-right like ref)
ctrl = box("Control_Box", (0.12, -D/2-0.09, 0.82), (0.26, 0.18, 0.24), WOOD); set_origin(ctrl, (0.12, -D/2-0.09, 0.70))
coin = join([box("cplate", (0.12, -D/2-0.185, 0.80), (0.14, 0.01, 0.12), BRASS),
             box("cslot", (0.12, -D/2-0.19, 0.82), (0.012, 0.01, 0.05), BLACK)], "Coin_Slot")
set_origin(coin, (0.12, -D/2-0.19, 0.82))
js = [prim("cyl", "jbase", (0.12, -D/2-0.09, 0.95), m=BRASS, radius=0.04, depth=0.02),
      prim("cyl", "jshaft", (0.12, -D/2-0.09, 1.03), m=BRASS, radius=0.008, depth=0.15),
      prim("sph", "jball", (0.12, -D/2-0.09, 1.11), (0.025,)*3, m=BRASS, segments=16, ring_count=8)]
joy = join(js, "Joystick"); set_origin(joy, (0.12, -D/2-0.09, 0.95)); smooth(joy)
# claw rig
TOPZ = PT - 0.03
gx = box("Claw_Gantry_X", (0, 0, TOPZ), (0.04, D-0.1, 0.03), BRASS); set_origin(gx, (0, 0, TOPZ))
rails = join([box("rf", (0, -D/2+0.06, TOPZ+0.02), (W-0.1, 0.02, 0.02), BRASS),
              box("rb", (0, D/2-0.06, TOPZ+0.02), (W-0.1, 0.02, 0.02), BRASS)], "Claw_Rails_X")
set_origin(rails, (0, 0, TOPZ))
car = box("Claw_Carriage_Z", (0, 0, TOPZ-0.04), (0.1, 0.1, 0.06), BRASS); set_origin(car, (0, 0, TOPZ-0.07))
CABLE_L = 0.35
cable = prim("cyl", "Claw_Cable", (0, 0, TOPZ-0.07-CABLE_L/2), m=BLACK, radius=0.004, depth=CABLE_L)
set_origin(cable, (0, 0, TOPZ-0.07))
HZ = TOPZ-0.07-CABLE_L
head = empty("Claw_Head", (0, 0, HZ))
hub = join([prim("cyl", "hub", (0, 0, HZ-0.04), m=BRASS, radius=0.05, depth=0.08),
            prim("sph", "cap", (0, 0, HZ), (0.05, 0.05, 0.03), m=BRASS, segments=16, ring_count=8)], "Claw_Hub")
set_origin(hub, (0, 0, HZ)); smooth(hub)
fingers = []
HINGE_R, HINGE_Z = 0.045, HZ-0.08
for i in range(3):
    a = math.radians(90 + i*120)
    # local finger along +Y radial: upper segment angled out, tip curled in
    up = box("f1", (0, 0.03, -0.06), (0.018, 0.012, 0.134), BRASS); up.rotation_euler = (math.radians(26.6), 0, 0)
    tip = box("f2", (0, 0.0475, -0.155), (0.018, 0.012, 0.078), BRASS); tip.rotation_euler = (math.radians(-19.6), 0, 0)
    knuckle = prim("cyl", "k", (0, 0, 0), m=BRASS, rotation=(0, math.pi/2, 0), radius=0.012, depth=0.024)
    for o in (up, tip): 
        bpy.context.view_layer.objects.active = o; o.select_set(True)
        bpy.ops.object.transform_apply(location=False, rotation=True, scale=False)
    f = join([up, tip, knuckle], f"Claw_Finger_{i}"); set_origin(f, (0, 0, 0))
    f.location = (math.cos(a)*HINGE_R, math.sin(a)*HINGE_R, HINGE_Z); f.rotation_euler = (0, 0, a - math.pi/2)
    fingers.append(f)
# hierarchy
root = empty("KrakenClaw", (0, 0, 0))
for o in (body, glass, crest, floor, chute, door, ctrl, joy, coin, rails, gx): parent_keep(o, root)
parent_keep(hole, chute); parent_keep(car, gx); parent_keep(cable, car); parent_keep(head, car)
parent_keep(hub, head)
for f in fingers: parent_keep(f, head)
# markers for code
for n, p in {"Marker_ClawHome": (CX, CY, HZ), "Marker_DropPoint": (CX, CY, PB+0.3),
             "Marker_PlayMin": (-W/2+0.08, -D/2+0.08, PB+0.04), "Marker_PlayMax": (W/2-0.08, D/2-0.08, PB+0.04)}.items():
    empty(n, p, root)

def export(objs, path):
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs: o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=path, use_selection=True, export_yup=True, export_apply=True,
                              export_format='GLB', export_extras=True)
cab_objs = [o for o in sc.objects]
export(cab_objs, M + "/kraken_claw_cabinet.glb")
cab_coll = list(cab_objs)

# ---------------- PROPS ----------------
def pmat(n, col, r=0.95, **kw): return mat(n, col, r, **kw)
props = {}
def finalize(objs, name, x):
    o = join(objs, name); smooth(o)
    bb = [o.matrix_world @ Vector(v) for v in o.bound_box]
    mn = Vector([min(v[i] for v in bb) for i in range(3)]); mx = Vector([max(v[i] for v in bb) for i in range(3)])
    set_origin(o, ((mn.x+mx.x)/2, (mn.y+mx.y)/2, mn.z)); o.location = (x, 0, 0)
    props[name] = (o, tuple(round(v, 3) for v in (mx-mn)))
    return o
# raven
RB = pmat("Plush_Raven_Black", (0.025, 0.025, 0.03)); BTN = pmat("Button_Blue", (0.15, 0.22, 0.3), 0.5)
BTN2 = pmat("Button_Brown", (0.3, 0.18, 0.08), 0.5); BEAK = pmat("Felt_Beak_Grey", (0.25, 0.25, 0.26))
o = [prim("sph", "b", (0, 0, 0.065), (0.065, 0.06, 0.065), m=RB, segments=20, ring_count=10),
     prim("sph", "h", (0, -0.01, 0.15), (0.05,)*3, m=RB, segments=20, ring_count=10),
     prim("cone", "beak", (0, -0.065, 0.145), m=BEAK, rotation=(math.pi/2, 0, 0), radius1=0.018, depth=0.04),
     prim("cyl", "e1", (-0.022, -0.045, 0.165), m=BTN, rotation=(math.pi/2-0.3, 0, -0.4), radius=0.012, depth=0.005),
     prim("cyl", "e2", (0.022, -0.045, 0.165), m=BTN2, rotation=(math.pi/2-0.3, 0, 0.4), radius=0.012, depth=0.005)]
for x in (-1, 1):
    o.append(prim("sph", "w", (x*0.06, 0.0, 0.07), (0.02, 0.05, 0.05), m=RB, segments=12, ring_count=8))
    o.append(prim("sph", "ft", (x*0.03, -0.05, 0.012), (0.022, 0.03, 0.012), m=RB, segments=12, ring_count=6))
finalize(o, "Prop_PlushRaven", -0.75)
# octopus
PL = pmat("Plush_Octopus_Plum", (0.28, 0.13, 0.22)); EY = pmat("Eye_Black", (0.01, 0.01, 0.01), 0.3)
o = [prim("sph", "h", (0, 0, 0.1), (0.07, 0.07, 0.075), m=PL, segments=20, ring_count=10)]
for i in range(8):
    a = i*math.pi/4
    o.append(prim("sph", "arm", (math.cos(a)*0.075, math.sin(a)*0.075, 0.022), (0.045, 0.018, 0.018), m=PL,
                  rotation=(0, 0, a), segments=12, ring_count=6))
for x in (-1, 1): o.append(prim("sph", "e", (x*0.025, -0.064, 0.11), (0.009,)*3, m=EY, segments=8, ring_count=4))
finalize(o, "Prop_PlushOctopus", -0.5)
# whale
WB = pmat("Plush_Whale_GreyBlue", (0.2, 0.25, 0.32)); WW = pmat("Plush_Whale_Belly", (0.6, 0.58, 0.52))
o = [prim("sph", "b", (0, 0, 0.055), (0.11, 0.06, 0.055), m=WB, segments=24, ring_count=12),
     prim("sph", "belly", (-0.01, 0, 0.04), (0.1, 0.055, 0.04), m=WW, segments=20, ring_count=10),
     prim("cone", "tail", (0.13, 0, 0.07), (1, 1, 1), m=WB, rotation=(0, math.pi/2+0.4, 0), radius1=0.025, depth=0.07),
     prim("sph", "fl", (0.152, 0, 0.098), (0.015, 0.05, 0.01), m=WB, segments=12, ring_count=6)]
for y in (-1, 1):
    o.append(prim("sph", "fin", (-0.03, y*0.06, 0.02), (0.03, 0.02, 0.006), m=WB, segments=12, ring_count=6))
    o.append(prim("sph", "e", (-0.07, y*0.05, 0.07), (0.007,)*3, m=EY, segments=8, ring_count=4))
finalize(o, "Prop_PlushWhale", -0.25)
# silver kelp (emissive)
K = pmat("Kelp_Silver_Glow", (0.6, 0.66, 0.64), 0.35, metal=0.4, emit=(0.6, 0.75, 0.75), es=0.6)
o = [prim("cyl", "stem", (0, 0, 0.1), m=K, radius=0.006, depth=0.2)]
for i in range(10):
    z = 0.04 + i*0.017; s = 1 if i % 2 else -1; L = 0.07 - i*0.004
    o.append(prim("sph", "fr", (s*L*0.5, 0, z+0.02), (L*0.5, 0.012, 0.006), m=K,
                  rotation=(0, -s*0.6, 0), segments=10, ring_count=5))
finalize(o, "Prop_SilverKelp", 0.0)
# bottle (lying)
GG = pmat("Glass_Green_Old", (0.25, 0.4, 0.25), 0.15, alpha=0.45); CORK = pmat("Cork", (0.4, 0.27, 0.15))
PAP = pmat("Paper_Scroll", (0.7, 0.62, 0.45), 0.9)
r = math.pi/2
o = [prim("cyl", "body", (0, 0, 0.038), m=GG, rotation=(0, r, 0), radius=0.038, depth=0.14, vertices=24),
     prim("cone", "sh", (0.09, 0, 0.038), m=GG, rotation=(0, r, 0), radius1=0.038, radius2=0.014, depth=0.04, vertices=24),
     prim("cyl", "neck", (0.13, 0, 0.038), m=GG, rotation=(0, r, 0), radius=0.014, depth=0.05, vertices=16),
     prim("cyl", "cork", (0.165, 0, 0.038), m=CORK, rotation=(0, r, 0), radius=0.013, depth=0.025, vertices=12),
     prim("cyl", "note", (0, 0, 0.035), m=PAP, rotation=(0, r, 0), radius=0.016, depth=0.1, vertices=12)]
finalize(o, "Prop_MessageBottle", 0.25)
# dream helmet
o = [prim("sph", "dome", (0, 0, 0.0), (0.09, 0.09, 0.08), m=BRASS, segments=24, ring_count=12, ),
     prim("torus", "rim", (0, 0, 0.0), m=BRASS, major_radius=0.09, minor_radius=0.007),
     prim("torus", "hoop", (0, 0.0, 0.13), m=BRASS, rotation=(math.pi/2-0.3, 0, 0), major_radius=0.05, minor_radius=0.004),
     prim("cyl", "dial", (0.0, -0.08, 0.04), m=BLACK, rotation=(math.pi/2-0.5, 0, 0), radius=0.018, depth=0.01)]
dm = o[0]; bm = bmesh.new(); bm.from_mesh(dm.data)
bmesh.ops.bisect_plane(bm, geom=bm.verts[:]+bm.edges[:]+bm.faces[:], plane_co=(0,0,0), plane_no=(0,0,-1), clear_outer=True)
bm.to_mesh(dm.data); bm.free()
FE = pmat("Feather_Grey", (0.15, 0.15, 0.16))
for x in (-1, 1): o.append(prim("sph", "fe", (x*0.088, -0.02, -0.035), (0.012, 0.004, 0.045), m=FE, segments=8, ring_count=6))
h = finalize(o, "Prop_DreamHelmet", 0.5)
# cut lower half of dome: simple—leave as full sphere scaled? Instead bisect.
bpy.ops.object.select_all(action='DESELECT'); h.select_set(True); bpy.context.view_layer.objects.active = h
# slate
SL = pmat("Slate_Black", (0.04, 0.045, 0.05), 0.9); FR = pmat("Wood_Frame_Light", (0.25, 0.17, 0.1), 0.7)
o = [box("sl", (0, 0, 0.01), (0.2, 0.15, 0.008), SL)]
for (cx, cy, sx, sy) in ((0, 0.07, 0.21, 0.015), (0, -0.07, 0.21, 0.015), (0.1, 0, 0.015, 0.155), (-0.1, 0, 0.015, 0.155)):
    o.append(box("fr", (cx, cy, 0.01), (sx, sy, 0.02), FR))
o.append(prim("cyl", "marker", (0.03, -0.1, 0.008), m=pmat("Marker_Black", (0.03, 0.03, 0.03), 0.5),
              rotation=(0, math.pi/2, 0.3), radius=0.008, depth=0.11))
finalize(o, "Prop_ThorneSlate", 0.78)
for n, (ob, dims) in props.items():
    loc = ob.location.copy(); ob.location = (0, 0, 0)
    export([ob], "/tmp/scratch" + f"/{n.lower().replace('prop_', 'prop_')}.glb"); ob.location = loc
json.dump({n: {"dims_xyz_blender_m": d} for n, (o_, d) in props.items()}, open("/tmp/scratch/props_dims_v2.json", "w"), indent=1)
bpy.ops.wm.save_as_mainfile(filepath="/tmp/scratch/kraken_claw_build_v2.blend")

# ---------------- RENDER ----------------
sc.render.engine = 'CYCLES'; sc.cycles.samples = 48; sc.cycles.device = 'CPU'; sc.cycles.use_denoising = True
sc.render.resolution_x, sc.render.resolution_y = 900, 900
w = bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (0.32, 0.33, 0.35, 1); w.node_tree.nodes["Background"].inputs[1].default_value = 0.8
fl = box("GroundPlane", (0, 0, -0.005), (12, 12, 0.01), mat("Ground", (0.28, 0.28, 0.29), 0.9))
sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", 'SUN')); sun.data.energy = 3
sun.rotation_euler = (math.radians(50), 0, math.radians(30)); sc.collection.objects.link(sun)
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam
def look(loc, tgt, lens=50):
    cam.location = loc; cam.data.lens = lens
    cam.rotation_euler = (Vector(tgt) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
def render(path): sc.render.filepath = path; bpy.ops.render.render(write_still=True)
def hide(objs, v):
    for o in objs: o.hide_render = v
pobjs = [p[0] for p in props.values()]
# 4-view cabinet
hide(pobjs, True)
for name, loc in {"front": (0, -5, 1.25), "side": (5, 0, 1.25), "back": (0, 5, 1.25), "34": (3.6, -3.6, 1.9)}.items():
    look(loc, (0, 0, 1.15), 42); render(f"/tmp/scratch/kc2_{name}.png")
print("DONE_BUILD")
