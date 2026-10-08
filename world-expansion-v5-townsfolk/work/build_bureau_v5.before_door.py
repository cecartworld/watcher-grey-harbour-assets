"""THE BUREAU OF SAND - a ~0.9 m sandcastle office run by crabs, on the shingle beach of harbour-world-v5.
Run on harbour-world-v5.blend (after build_pier_v5.py); saves it in place and writes the crab GLBs + bureau json:
  blender -b harbour-world-v5.blend -t 2 -P scripts/build_bureau_v5.py -- <V5>
Castle: BUREAU_Plinth / BUREAU_Walls / BUREAU_FrontWall (removable) / BUREAU_Roof (removable) / BUREAU_Turret_* / BUREAU_Sign / BUREAU_Interior*
Crabs: 5 skinned 'Bureau-crabs' (V5_BureauCrabs, not part of the static world GLB), each exported with Idle/Type/Shuffle/Phone clips."""
import bpy, bmesh, sys, os, json, math, random
from mathutils import Vector, Matrix, Euler, Quaternion
sys.path.insert(0, os.path.dirname(__file__))
from gh5_lib import MB, coll, mean_colour, tri_count, new_obj
V5DIR = sys.argv[sys.argv.index('--') + 1]
OUTD = os.path.join(V5DIR, 'bureau'); os.makedirs(os.path.join(OUTD, 'crabs'), exist_ok=True)
sc = bpy.context.scene; M = bpy.data.materials
# re-runnable: drop a previous bureau
for c in ('V5_Bureau', 'V5_BureauCrabs'):
    if c in bpy.data.collections:
        for o in list(bpy.data.collections[c].all_objects): bpy.data.objects.remove(o, do_unlink=True)
for n in [o.name for o in bpy.data.objects if o.name.startswith(('BUREAU_', 'COL_V5_Bureau'))]: bpy.data.objects.remove(bpy.data.objects[n], do_unlink=True)
for a_ in [a_ for a_ in bpy.data.actions if a_.name.startswith('BureauCrab_')]: bpy.data.actions.remove(a_)
for a_ in [a_ for a_ in bpy.data.armatures if a_.name.startswith('BureauCrab_')]: bpy.data.armatures.remove(a_)
for a_ in [a_ for a_ in bpy.data.meshes if a_.name.startswith(('BureauCrab_', 'BUREAU_')) and a_.users == 0]: bpy.data.meshes.remove(a_)
V5 = coll('V5'); BUR = coll('V5_Bureau', V5); CRABS = coll('V5_BureauCrabs', V5); COLS = coll('V5_Colliders', V5); SLOTS = coll('V5_Slots', V5)

mSand, mWood, mPaper, mIron = M['GH_LandRock'], M['GH_WeatheredWood'], M['GH_Note'], M['GH_IronStraps']
cBeach = mean_colour('GH_LandRock', pred=lambda c: 40 < c.x < 50 and -36 < c.y < -28)
cSand = tuple(min(1, c * 1.22) for c in cBeach); cDamp = tuple(c * 0.72 for c in cBeach); cFloor = tuple(c * 0.9 for c in cBeach)
cWood = mean_colour('GH_WeatheredWood')
print('COLOURS beach', cBeach, 'wood', cWood)

# ---------------------------------------------------------------- site
SITE_XY = (46.8, -32.6); LOOK_AT = (40.5, -28.5)
LAND = bpy.data.objects['EXP_Land']; inv = LAND.matrix_world.inverted()
def land_z(x, y):
    hit, loc, nrm, idx = LAND.ray_cast(inv @ Vector((x, y, 60.0)), (inv.to_3x3() @ Vector((0, 0, -1))).normalized())
    return (LAND.matrix_world @ loc).z if hit else None
zs = [land_z(SITE_XY[0] + dx, SITE_XY[1] + dy) for dx in (-0.8, 0, 0.8) for dy in (-0.7, 0, 0.7)]
Z0 = min(zs) + 0.02                                         # plinth base sinks into the shingle on the high side
d = Vector((LOOK_AT[0] - SITE_XY[0], LOOK_AT[1] - SITE_XY[1])).normalized()
YAW = math.atan2(d.x, -d.y)                                 # local -Y (front) faces LOOK_AT
ROOT = bpy.data.objects.new('BUREAU_OF_SAND', None); ROOT.empty_display_type = 'CUBE'; ROOT.empty_display_size = 0.5
ROOT.location = (SITE_XY[0], SITE_XY[1], Z0); ROOT.rotation_euler = (0, 0, YAW); SLOTS.objects.link(ROOT)
ROOT['what'] = 'THE BUREAU OF SAND - crab-run sandcastle office, ~0.93 m tall'; bpy.context.view_layer.update()
print('SITE', SITE_XY, 'ground', [round(z, 3) for z in zs], 'Z0', round(Z0, 3), 'yaw_deg', round(math.degrees(YAW), 1))

def obj(name, me, c=BUR, parent=ROOT):
    o = new_obj(name, me, c); o.parent = parent; o.matrix_parent_inverse = Matrix.Identity(4); return o
def colourise(me, base, jit=0.05, seed=1, attr='Color'):
    r = random.Random(seed); ca = me.color_attributes.get(attr) or me.color_attributes.new(attr, 'BYTE_COLOR', 'CORNER')
    for p in me.polygons:
        b = base[p.material_index] if isinstance(base, list) else base
        if b is None: continue
        k = 1 + r.uniform(-jit, jit)
        for li in p.loop_indices: ca.data[li].color = (min(1, b[0]*k), min(1, b[1]*k), min(1, b[2]*k), 1)
def boolean_cut(o, cutters):
    for i, ct in enumerate(cutters):
        m = o.modifiers.new(f'cut{i}', 'BOOLEAN'); m.operation = 'DIFFERENCE'; m.solver = 'EXACT'; m.object = ct
    dg = bpy.context.evaluated_depsgraph_get(); dg.update()
    me = bpy.data.meshes.new_from_object(o.evaluated_get(dg)); old = o.data; o.modifiers.clear(); o.data = me; bpy.data.meshes.remove(old)
    for ct in cutters: bpy.data.objects.remove(ct, do_unlink=True)
def arch_cutter(name, cx, z0, w, h, axis, depth=0.2, seg=10, base=Vector()):
    """arched opening: rectangle w x h from z0, round top radius w/2; axis 'y' (cuts through a wall facing Y) or 'x'"""
    mb = MB(); r = w / 2
    pts = [(-r, z0 - 0.01), (r, z0 - 0.01), (r, z0 + h)] + [(r * math.cos(math.pi * i / seg), z0 + h + r * math.sin(math.pi * i / seg)) for i in range(1, seg)] + [(-r, z0 + h)]
    if axis == 'y':
        b = [(cx + u, -depth / 2, v) for u, v in pts]; t = [(cx + u, depth / 2, v) for u, v in pts]
    else:
        b = [(-depth / 2, cx + u, v) for u, v in pts]; t = [(depth / 2, cx + u, v) for u, v in pts]
    mb.prism(b, t); me = mb.to_mesh(name, []); o = new_obj(name, me, BUR); o.location = base; o.display_type = 'WIRE'
    bpy.context.view_layer.update(); return o

# ---------------------------------------------------------------- castle (local: front = -Y, ground z 0)
HX, HY, WT, ZF, ZT = 0.42, 0.30, 0.045, 0.10, 0.56     # keep half sizes, wall thickness, floor and wall-top heights
# plinth: slumped octagonal sand mound
mb = MB(); r = random.Random(2)
ring = lambda rx, ry, z, j: [(rx * math.cos(2*math.pi*i/16 + math.pi/16) * (1 + r.uniform(-j, j)), ry * math.sin(2*math.pi*i/16 + math.pi/16) * (1 + r.uniform(-j, j)), z) for i in range(16)]
mb.prism(ring(0.80, 0.66, -0.08, 0.03), ring(0.70, 0.56, ZF, 0.015), caps=(False, True))
mb.box((-0.08, -0.62, 0.0), (0.08, -0.30, 0.02), 0)                     # little sand path to the door
me = mb.to_mesh('BUREAU_Plinth', [mSand]); colourise(me, cSand, 0.04, 3); PL = obj('BUREAU_Plinth', me)
# interior floor (damp packed sand)
mb = MB(); mb.box((-HX + WT, -HY + WT, ZF), (HX - WT, HY - WT, ZF + 0.008)); me = mb.to_mesh('BUREAU_Floor', [mSand]); colourise(me, cFloor, 0.02, 4); obj('BUREAU_Floor', me)
def merlons_x(mb, x0, x1, y0, y1, z, n):
    w = (x1 - x0) / (2 * n - 1)
    for i in range(n): mb.box((x0 + 2 * i * w, y0, z), (x0 + (2 * i + 1) * w, y1, z + 0.045))
def merlons_y(mb, x0, x1, y0, y1, z, n):
    w = (y1 - y0) / (2 * n - 1)
    for i in range(n): mb.box((x0, y0 + 2 * i * w, z), (x1, y0 + (2 * i + 1) * w, z + 0.045))
# back + side walls (one object), with arched windows
mb = MB()
mb.box((-HX, HY - WT, ZF), (HX, HY, ZT)); mb.box((-HX, -HY + WT, ZF), (-HX + WT, HY - WT, ZT)); mb.box((HX - WT, -HY + WT, ZF), (HX, HY - WT, ZT))
me = mb.to_mesh('BUREAU_Walls', [mSand]); WALLS = obj('BUREAU_Walls', me)
cuts = [arch_cutter(f'cutB{i}', x, 0.24, 0.06, 0.07, 'y', base=Vector((0, HY, 0))) for i, x in enumerate((-0.22, 0.0, 0.22))]
cuts += [arch_cutter(f'cutS{i}', y, 0.24, 0.055, 0.07, 'x', base=Vector((s * HX, 0, 0))) for i, (s, y) in enumerate(((-1, -0.08), (-1, 0.12), (1, -0.08), (1, 0.12)))]
for ct in cuts: ct.location = ct.location + ROOT.location * 0     # cutters are in world space: move them into the castle frame
bpy.context.view_layer.update()
for ct in cuts: ct.matrix_world = ROOT.matrix_world @ ct.matrix_world
bpy.context.view_layer.update(); boolean_cut(WALLS, cuts)
mb = MB()
merlons_x(mb, -HX, HX, HY - WT, HY, ZT, 7); merlons_y(mb, -HX, -HX + WT, -HY + WT, HY - WT, ZT, 5); merlons_y(mb, HX - WT, HX, -HY + WT, HY - WT, ZT, 5)
bm = bmesh.new(); bm.from_mesh(WALLS.data); tmp = mb.to_mesh('tmpm', [mSand]); bm.from_mesh(tmp); bm.to_mesh(WALLS.data); bm.free(); bpy.data.meshes.remove(tmp)
colourise(WALLS.data, cSand, 0.05, 5)
# FRONT WALL (separate, removable): door, 4 windows, sign plaque, merlons
mb = MB(); mb.box((-HX, -HY, ZF), (HX, -HY + WT, ZT)); me = mb.to_mesh('BUREAU_FrontWall', [mSand]); FRONT = obj('BUREAU_FrontWall', me)
cuts = [arch_cutter('cutDoor', 0.0, ZF, 0.12, 0.15, 'y', base=Vector((0, -HY, 0)))]
cuts += [arch_cutter(f'cutW{i}', x, 0.22, 0.06, 0.075, 'y', base=Vector((0, -HY, 0))) for i, x in enumerate((-0.245, -0.155, 0.155, 0.245))]
bpy.context.view_layer.update()
for ct in cuts: ct.matrix_world = ROOT.matrix_world @ ct.matrix_world
bpy.context.view_layer.update(); boolean_cut(FRONT, cuts)
mb = MB(); merlons_x(mb, -HX, HX, -HY, -HY + WT, ZT, 7)
mb.box((-0.165, -HY - 0.012, 0.395), (0.165, -HY, 0.505))                        # sign plaque
mb.box((-0.085, -HY - 0.03, ZF), (0.085, -HY, ZF + 0.012))                      # door step
for s in (-1, 1): mb.box((s * 0.075 - 0.012, -HY - 0.016, ZF), (s * 0.075 + 0.012, -HY, 0.33))   # door pilasters
bm = bmesh.new(); bm.from_mesh(FRONT.data); tmp = mb.to_mesh('tmpf', [mSand]); bm.from_mesh(tmp); bm.to_mesh(FRONT.data); bm.free(); bpy.data.meshes.remove(tmp)
colourise(FRONT.data, cSand, 0.05, 6)
# carved sign text (embossed, damp-dark sand so it reads)
def text_mesh(name, body, size, x, z, y, depth=0.003, res=2, align='CENTER'):
    cu = bpy.data.curves.new(name, 'FONT'); cu.body = body; cu.size = size; cu.extrude = depth / 2; cu.resolution_u = res
    cu.align_x = align; cu.align_y = 'CENTER'
    t = bpy.data.objects.new(name + '_t', cu); BUR.objects.link(t); t.rotation_euler = (math.pi / 2, 0, 0); t.location = (x, y, z)
    bpy.context.view_layer.update(); dg = bpy.context.evaluated_depsgraph_get()
    me = bpy.data.meshes.new_from_object(t.evaluated_get(dg)); me.transform(t.matrix_basis); bpy.data.objects.remove(t); bpy.data.curves.remove(cu)
    return me
me1 = text_mesh('sign1', 'THE BUREAU', 0.036, 0, 0.472, -HY - 0.0135); me2 = text_mesh('sign2', 'OF SAND', 0.036, 0, 0.428, -HY - 0.0135)
bm = bmesh.new(); bm.from_mesh(me1); bm.from_mesh(me2); me = bpy.data.meshes.new('BUREAU_Sign'); bm.to_mesh(me); bm.free()
bpy.data.meshes.remove(me1); bpy.data.meshes.remove(me2); me.materials.append(mSand); colourise(me, cDamp, 0.0, 7)
SIGN = obj('BUREAU_Sign', me); SIGN.parent = FRONT; SIGN.matrix_parent_inverse = Matrix.Identity(4)   # comes off with the front wall
# little 'QUEUE HERE' stake by the door
mb = MB(); mb.box((0.17, -0.47, -0.02), (0.18, -0.46, 0.20), 0); mb.box((0.12, -0.472, 0.15), (0.23, -0.462, 0.21), 0)
me = mb.to_mesh('BUREAU_QueueSign', [mWood]); colourise(me, cWood, 0.0, 8)
bm = bmesh.new(); bm.from_mesh(me); tq = text_mesh('q', 'QUEUE HERE', 0.0125, 0.175, 0.18, -0.4735, depth=0.0015, res=1); bm.from_mesh(tq)
bm.to_mesh(me); bm.free(); bpy.data.meshes.remove(tq)
if len(me.materials) < 2: me.materials.append(mIron)
nfaces_board = 12
for i, p in enumerate(me.polygons): p.material_index = 0 if i < nfaces_board else 1
colourise(me, [cWood, None], 0.0, 8); obj('BUREAU_QueueSign', me)
# ROOF (separate, removable): slab inside the parapet + central tower with merlons + a paper pennant
mb = MB(); mb.box((-HX + WT, -HY + WT, ZT - 0.04), (HX - WT, HY - WT, ZT))
rr = random.Random(9)
tb = [(0.125 * math.cos(2*math.pi*i/20), 0.125 * math.sin(2*math.pi*i/20), ZT) for i in range(20)]
tt = [(0.112 * math.cos(2*math.pi*i/20), 0.112 * math.sin(2*math.pi*i/20), 0.80) for i in range(20)]
mb.prism(tb, tt, caps=(False, True))
for i in range(8):
    a = 2 * math.pi * i / 8; mb.box((-0.018, -0.018, 0.80), (0.018, 0.018, 0.85), m=Matrix.Translation((0.098 * math.cos(a), 0.098 * math.sin(a), 0)) @ Matrix.Rotation(a, 4, 'Z'))
mb.cyl((0, 0), 0.004, 0.80, 0.93, 6, 1)                                         # driftwood flag stick
mb.box((0.004, -0.0008, 0.875), (0.075, 0.0008, 0.925), 2)                      # pennant = a paper form
for i in range(3): mb.box((0.012, -0.0012, 0.915 - 0.012 * i), (0.06 - 0.01 * i, 0.0012, 0.917 - 0.012 * i), 3)
me = mb.to_mesh('BUREAU_Roof', [mSand, mWood, mPaper, mIron]); colourise(me, [cSand, cWood, None, None], 0.05, 10); ROOF = obj('BUREAU_Roof', me)
# corner turrets (bucket shapes) with merlons and arrow slits
turrets = []
for k, (sx, sy) in enumerate(((-1, -1), (1, -1), (1, 1), (-1, 1))):
    mb = MB(); cx, cy = sx * HX, sy * HY
    mb.prism([(cx + 0.13 * math.cos(2*math.pi*i/20), cy + 0.13 * math.sin(2*math.pi*i/20), 0.06) for i in range(20)],
             [(cx + 0.112 * math.cos(2*math.pi*i/20), cy + 0.112 * math.sin(2*math.pi*i/20), 0.70) for i in range(20)], caps=(False, True))
    for i in range(8):
        a = 2 * math.pi * (i + 0.5) / 8
        mb.box((-0.02, -0.02, 0.70), (0.02, 0.02, 0.75), m=Matrix.Translation((cx + 0.095 * math.cos(a), cy + 0.095 * math.sin(a), 0)) @ Matrix.Rotation(a, 4, 'Z'))
    a = math.atan2(sy * 0.3 - 0.0, sx * 0.3); a = math.atan2(sy, sx)
    for z in (0.34, 0.52):
        mb.box((-0.003, -0.009, z), (0.003, 0.009, z + 0.06), 1, m=Matrix.Translation((cx + 0.118 * math.cos(a), cy + 0.118 * math.sin(a), 0)) @ Matrix.Rotation(a, 4, 'Z'))
    me = mb.to_mesh(f'BUREAU_Turret_{k}', [mSand, mIron]); colourise(me, [cSand, None], 0.05, 11 + k); turrets.append(obj(f'BUREAU_Turret_{k}', me))
# a few shells pressed into the walls (decoration)
mb = MB()
for i, (x, y, z) in enumerate(((-0.30, -HY - 0.004, 0.47), (0.30, -HY - 0.004, 0.47), (-HX - 0.004, 0.0, 0.42), (HX + 0.004, 0.02, 0.44), (0.0, HY + 0.004, 0.45))):
    n = Vector((0, -1, 0)) if abs(y) > 0.29 and y < 0 else (Vector((0, 1, 0)) if y > 0.29 else Vector((math.copysign(1, x), 0, 0)))
    m = Matrix.Translation((x, y, z)) @ n.to_track_quat('Z', 'Y').to_matrix().to_4x4()
    pts_b = [m @ Vector((0.018 * math.cos(2*math.pi*j/7), 0.014 * math.sin(2*math.pi*j/7), 0)) for j in range(7)]
    pts_t = [m @ Vector((0.004 * math.cos(2*math.pi*j/7), 0.003 * math.sin(2*math.pi*j/7), 0.01)) for j in range(7)]
    mb.prism(pts_b, pts_t, caps=(False, True))
me = mb.to_mesh('BUREAU_Shells', [mPaper]); obj('BUREAU_Shells', me)

# ---------------------------------------------------------------- interior office
FZ = ZF + 0.008
mb = MB(); rr = random.Random(12)
DESKS = [(-0.25, -0.14), (0.25, -0.14), (-0.12, 0.07), (0.15, 0.07)]
def desk(mb, x, y):
    mb.box((x - 0.065, y - 0.04, FZ + 0.05), (x + 0.065, y + 0.04, FZ + 0.058), 0)
    for sx in (-1, 1):
        for sy in (-1, 1): mb.box((x + sx * 0.058 - 0.004, y + sy * 0.033 - 0.004, FZ), (x + sx * 0.058 + 0.004, y + sy * 0.033 + 0.004, FZ + 0.05), 0)
    mb.box((x - 0.06, y - 0.036, FZ + 0.012), (x + 0.06, y - 0.033, FZ + 0.05), 0)          # modesty panel (faces the windows)
def paper_stack(mb, x, y, z, n, folder=False):
    for i in range(n):
        dx, dy, a = rr.uniform(-0.003, 0.003), rr.uniform(-0.003, 0.003), rr.uniform(-0.15, 0.15)
        t = 0.004 if folder else 0.0018
        mb.box((-0.016, -0.021, 0), (0.016, 0.021, t), 1 if not folder else 0,
               m=Matrix.Translation((x + dx, y + dy, z + i * (t + 0.0004))) @ Matrix.Rotation(a, 4, 'Z'))
def typewriter(mb, x, y, z):
    TOP = z + 0.022
    mb.prism([(x - 0.026, y - 0.02, z), (x + 0.026, y - 0.02, z), (x + 0.026, y + 0.016, z), (x - 0.026, y + 0.016, z)],
             [(x - 0.024, y - 0.018, z + 0.008), (x + 0.024, y - 0.018, z + 0.008), (x + 0.024, y + 0.014, TOP), (x - 0.024, y + 0.014, TOP)], 2)
    mb.cyl((0, 0), 0.006, -0.032, 0.032, 8, 2) if False else None
    mb.beam((x - 0.032, y + 0.016, TOP + 0.004), (x + 0.032, y + 0.016, TOP + 0.004), 0.012, 0.012, 2)          # platen
    mb.box((x - 0.02, y + 0.012, TOP + 0.006), (x + 0.02, y + 0.016, TOP + 0.042), 1)                        # sheet in the machine
    for i in range(3): mb.box((x - 0.02, y - 0.016 + i * 0.008, z + 0.008 + i * 0.004), (x + 0.02, y - 0.012 + i * 0.008, z + 0.011 + i * 0.004), 2)  # key rows
def phone(mb, x, y, z, receiver=True):
    mb.cyl((x, y), 0.011, z, z + 0.004, 10, 2); mb.cyl((x, y), 0.0028, z + 0.004, z + 0.045, 6, 2)
    mb.cyl((x, y - 0.002), 0.0045, z + 0.045, z + 0.05, 8, 2, r_top=0.008)                                   # mouthpiece
    mb.box((x + 0.003, y - 0.001, z + 0.036), (x + 0.009, y + 0.001, z + 0.038), 2)                          # hook
    if receiver: mb.cyl((x + 0.009, y), 0.0035, z + 0.016, z + 0.036, 6, 2, r_top=0.0045)
def cabinet(mb, x, y, a=0.0):
    m = Matrix.Translation((x, y, FZ)) @ Matrix.Rotation(a, 4, 'Z')
    mb.box((-0.035, -0.03, 0), (0.035, 0.03, 0.15), 2, m=m)
    for i in range(3):
        mb.box((-0.03, -0.034, 0.008 + i * 0.048), (0.03, -0.03, 0.05 + i * 0.048), 2, m=m)
        mb.box((-0.008, -0.037, 0.034 + i * 0.048), (0.008, -0.034, 0.039 + i * 0.048), 1, m=m)                # label/handle
for (x, y) in DESKS: desk(mb, x, y)
TOPZ = FZ + 0.058
typewriter(mb, -0.25, -0.15, TOPZ); paper_stack(mb, -0.295, -0.14, TOPZ, 6); paper_stack(mb, -0.205, -0.135, TOPZ, 3, True)
phone(mb, 0.21, -0.15, TOPZ, receiver=False); paper_stack(mb, 0.27, -0.14, TOPZ, 8); paper_stack(mb, 0.3, -0.13, TOPZ + 0.0, 4, True)
typewriter(mb, -0.12, 0.06, TOPZ); paper_stack(mb, -0.165, 0.075, TOPZ, 9); phone(mb, -0.075, 0.08, TOPZ)
paper_stack(mb, 0.11, 0.07, TOPZ, 12); paper_stack(mb, 0.15, 0.065, TOPZ, 5, True); phone(mb, 0.195, 0.08, TOPZ)
for i, x in enumerate((-0.33, -0.255, -0.18)): cabinet(mb, x, 0.215, math.pi)
cabinet(mb, -0.335, 0.05, -math.pi / 2); cabinet(mb, 0.335, 0.2, math.pi)
paper_stack(mb, 0.335, 0.2, FZ + 0.15, 7, True); paper_stack(mb, -0.255, 0.215, FZ + 0.15, 10)
for i in range(4): paper_stack(mb, -0.33 + 0.012 * i, -0.21, FZ, 5 + i, True)                                  # the backlog on the floor
me = mb.to_mesh('BUREAU_Interior', [mWood, mPaper, mIron]); colourise(me, [cWood, None, None], 0.06, 13); INTERIOR = obj('BUREAU_Interior', me)

# ---------------------------------------------------------------- colliders (exterior only, convex)
def col_hull(name, pts):
    bm = bmesh.new(); [bm.verts.new(ROOT.matrix_world @ Vector(p)) for p in pts]; bmesh.ops.convex_hull(bm, input=bm.verts)
    me = bpy.data.meshes.new('COL_' + name); bm.to_mesh(me); bm.free()
    if M.get('GH_V4_Collider'): me.materials.append(M['GH_V4_Collider'])
    o = new_obj('COL_' + name + '-convcolonly', me, COLS); o.hide_render = True; o.hide_set(True); o['collider'] = 'convcolonly'; return o
cols = [col_hull('V5_Bureau_Plinth', ring(0.80, 0.66, -0.08, 0.0) + ring(0.70, 0.56, ZF, 0.0)),
        col_hull('V5_Bureau_Keep', [(x, y, z) for x in (-HX, HX) for y in (-HY, HY) for z in (0.0, ZT + 0.045)]),
        col_hull('V5_Bureau_Tower', [(0.125 * math.cos(2*math.pi*i/10), 0.125 * math.sin(2*math.pi*i/10), z) for i in range(10) for z in (ZT, 0.85)])]
for k, (sx, sy) in enumerate(((-1, -1), (1, -1), (1, 1), (-1, 1))):
    cols.append(col_hull(f'V5_Bureau_Turret_{k}', [(sx * HX + 0.13 * math.cos(2*math.pi*i/10), sy * HY + 0.13 * math.sin(2*math.pi*i/10), z) for i in range(10) for z in (0.0, 0.75)]))

# ---------------------------------------------------------------- Bureau-crabs (rigged, 4 looping clips)
cShell = (0.17, 0.185, 0.20)
def flat_mat(name, rgb):
    m = M.get(name) or M.new(name); m.use_nodes = True; b = m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = (*rgb, 1); b.inputs['Roughness'].default_value = 0.8; m['bake_flat'] = list(rgb); return m
mShell = flat_mat('V5_CrabShell', cShell); mShellDark = flat_mat('V5_CrabShellDark', (0.11, 0.12, 0.13)); mEye = M['GH_GullTip']
mVisor = flat_mat('V5_CrabVisor', (0.07, 0.085, 0.08))
FPS = 24
CRAB_SPECS = [
    dict(name='BureauCrab_Pinchley', role='typist', clip='Type', acc=('visor',), place=(-0.25, -0.075, 0.0), scale=1.0),
    dict(name='BureauCrab_Scuttle', role='telephonist', clip='Phone', acc=('spectacles', 'receiver'), place=(0.25, -0.075, 0.0), scale=0.95),
    dict(name='BureauCrab_Carapace', role='senior clerk (types in triplicate)', clip='Type', acc=('visor', 'spectacles'), place=(-0.12, 0.135, 0.0), scale=1.12),
    dict(name='BureauCrab_Nipper', role='junior filing clerk', clip='Shuffle', acc=('visor', 'papers'), place=(0.15, 0.135, 0.0), scale=0.85),
    dict(name='BureauCrab_Hermitage', role='archivist at the cabinets', clip='Shuffle', acc=('spectacles', 'papers'), place=(-0.255, 0.15, math.pi), scale=1.0),
]
BODY_Z = 0.034
def make_crab(spec):
    nm = spec['name']
    arm_d = bpy.data.armatures.new(nm + '_rig'); rig = bpy.data.objects.new(nm + '.rig', arm_d); CRABS.objects.link(rig)
    bpy.context.view_layer.objects.active = rig
    for o in bpy.context.selected_objects: o.select_set(False)
    rig.select_set(True); bpy.ops.object.mode_set(mode='EDIT'); eb = arm_d.edit_bones
    def bone(n, h, t, parent=None):
        b = eb.new(n); b.head = h; b.tail = t; b.roll = 0
        if parent: b.parent = eb[parent]
        return b
    bone('root', (0, 0, 0), (0, 0.03, 0)); bone('body', (0, 0, BODY_Z), (0, 0, BODY_Z + 0.02), 'root')
    for s, sd in ((-1, 'L'), (1, 'R')):
        bone(f'claw_{sd}', (s * 0.022, -0.02, BODY_Z), (s * 0.03, -0.042, BODY_Z + 0.004), 'body')
        bone(f'pincer_{sd}', (s * 0.03, -0.042, BODY_Z + 0.004), (s * 0.03, -0.072, BODY_Z + 0.006), f'claw_{sd}')
        bone(f'dactyl_{sd}', (s * 0.034, -0.058, BODY_Z + 0.009), (s * 0.034, -0.074, BODY_Z + 0.009), f'pincer_{sd}')
        bone(f'eye_{sd}', (s * 0.011, -0.016, BODY_Z + 0.01), (s * 0.013, -0.02, BODY_Z + 0.036), 'body')
        for k in range(4):
            yk = -0.012 + 0.009 * k
            bone(f'leg_{sd}{k}', (s * 0.028, yk, BODY_Z - 0.002), (s * 0.068, yk + 0.006 * (k - 1.5), 0.0), 'body')
    bpy.ops.object.mode_set(mode='OBJECT')
    # meshes, one vertex group per part
    parts = []   # (bmesh-builder, bone, material index)
    mb = MB(); groups = []
    def add(fn, grp):
        n0 = len(mb.bm.verts); fn(); groups.append((grp, range(n0, len(mb.bm.verts))))
    def carapace():
        rings = []
        for j in range(8):
            v = -math.pi / 2 + math.pi * (j + 0.5) / 8
            rings.append([(0.036 * math.cos(v) * math.cos(2*math.pi*i/20), 0.026 * math.cos(v) * math.sin(2*math.pi*i/20) * (1.06 if math.sin(2*math.pi*i/20) < 0 else 1.0),
                           BODY_Z + 0.014 * math.sin(v) + (0.003 if v > 0 else 0)) for i in range(20)])
        for a_, b_ in zip(rings, rings[1:]): mb.prism(a_, b_, 0, caps=(False, False))
        mb.prism(rings[0], rings[0], 0, caps=(True, False)); mb.prism(rings[-1], rings[-1], 0, caps=(False, True))
        for s in (-1, 1): mb.box((-0.004, -0.0022, 0), (0.004, 0.0022, 0.003), 1, m=Matrix.Translation((s * 0.026, -0.022, BODY_Z + 0.004)) @ Matrix.Rotation(s * 0.6, 4, 'Z'))  # rim spines
    add(carapace, 'body')
    for s, sd in ((-1, 'L'), (1, 'R')):
        add(lambda s=s: mb.beam((s * 0.022, -0.02, BODY_Z), (s * 0.03, -0.042, BODY_Z + 0.004), 0.008, 0.007, 0), f'claw_{sd}')
        def pincer(s=s):
            mb.beam((s * 0.03, -0.04, BODY_Z + 0.004), (s * 0.031, -0.062, BODY_Z + 0.006), 0.014 * spec['scale'], 0.011, 0)
            mb.beam((s * 0.029, -0.062, BODY_Z + 0.003), (s * 0.027, -0.075, BODY_Z + 0.002), 0.006, 0.005, 1)   # fixed finger
        add(pincer, f'pincer_{sd}')
        add(lambda s=s: mb.beam((s * 0.034, -0.06, BODY_Z + 0.009), (s * 0.033, -0.075, BODY_Z + 0.008), 0.005, 0.004, 1), f'dactyl_{sd}')
        def eye(s=s):
            mb.beam((s * 0.011, -0.016, BODY_Z + 0.008), (s * 0.013, -0.02, BODY_Z + 0.032), 0.003, 0.003, 0)
            mb.cyl((s * 0.013, -0.02), 0.0042, BODY_Z + 0.031, BODY_Z + 0.039, 8, 2, r_top=0.0035)
            if 'spectacles' in spec['acc']:
                c = Vector((s * 0.013, -0.0255, BODY_Z + 0.035))
                rg = [c + Vector((0.0062 * math.cos(2*math.pi*i/10), 0, 0.0062 * math.sin(2*math.pi*i/10))) for i in range(10)]
                for p, q in zip(rg, rg[1:] + rg[:1]): mb.beam(p, q, 0.0012, 0.0012, 3, up=(0, 1, 0))
                mb.beam((s * 0.0192, -0.0255, BODY_Z + 0.035), (s * 0.02, -0.012, BODY_Z + 0.032), 0.001, 0.001, 3)   # arm
        add(eye, f'eye_{sd}')
        for k in range(4):
            yk = -0.012 + 0.009 * k; tip = (s * 0.068, yk + 0.006 * (k - 1.5), 0.0); knee = (s * 0.052, yk + 0.003 * (k - 1.5), BODY_Z + 0.008)
            def leg(s=s, yk=yk, tip=tip, knee=knee):
                mb.beam((s * 0.028, yk, BODY_Z - 0.002), knee, 0.0045, 0.0035, 0); mb.beam(knee, tip, 0.0035, 0.003, 1)
            add(leg, f'leg_{sd}{k}')
    if 'visor' in spec['acc']:
        def visor():
            pts = [(0.024 * math.cos(a_), -0.006 + 0.022 * math.sin(a_)) for a_ in [math.pi + i * math.pi / 8 for i in range(9)]]
            for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
                mb.beam((x0, y0, BODY_Z + 0.018), (x1, y1, BODY_Z + 0.018), 0.0015, 0.007, 4, up=(0, 0, 1))
            mb.prism([(-0.02, -0.024, BODY_Z + 0.021), (0.02, -0.024, BODY_Z + 0.021), (0.016, -0.04, BODY_Z + 0.016), (-0.016, -0.04, BODY_Z + 0.016)],
                     [(-0.02, -0.024, BODY_Z + 0.0225), (0.02, -0.024, BODY_Z + 0.0225), (0.016, -0.04, BODY_Z + 0.0175), (-0.016, -0.04, BODY_Z + 0.0175)], 4)  # brim
        add(visor, 'body')
    if 'receiver' in spec['acc']:
        add(lambda: mb.cyl((0.031, -0.07), 0.0034, BODY_Z - 0.004, BODY_Z + 0.016, 6, 3, r_top=0.0045), 'pincer_R')
    if 'papers' in spec['acc']:
        def papers():
            for i in range(5): mb.box((-0.02 + 0.0015 * i, -0.082, BODY_Z + 0.0 + i * 0.0022), (0.02 - 0.001 * i, -0.06, BODY_Z + 0.0016 + i * 0.0022), 5)
        add(papers, 'pincer_R')
    me = mb.to_mesh(nm, [mShell, mShellDark, mEye, mIron, mVisor, mPaper])
    if spec['scale'] != 1.0: me.transform(Matrix.Scale(spec['scale'], 4))
    body = bpy.data.objects.new(nm + '_Body', me); CRABS.objects.link(body); body.parent = rig
    for g, rng in groups:
        vg = body.vertex_groups.get(g) or body.vertex_groups.new(name=g); vg.add(list(rng), 1.0, 'REPLACE')
    body.modifiers.new('Armature', 'ARMATURE').object = rig
    if spec['scale'] != 1.0:
        bpy.context.view_layer.objects.active = rig; bpy.ops.object.mode_set(mode='EDIT')
        for b in arm_d.edit_bones: b.head = b.head * spec['scale']; b.tail = b.tail * spec['scale']
        bpy.ops.object.mode_set(mode='OBJECT')
    return rig, body

def rest_rot(rig, bn): return rig.data.bones[bn].matrix_local.to_3x3()
def set_rot(rig, bn, eul_arm):
    """rotation given in armature axes (at rest) -> pose-bone local quaternion"""
    Rb = rest_rot(rig, bn); R = Euler(eul_arm, 'XYZ').to_matrix()
    pb = rig.pose.bones[bn]; pb.rotation_mode = 'QUATERNION'; pb.rotation_quaternion = (Rb.transposed() @ R @ Rb).to_quaternion()
def set_loc(rig, bn, d_arm):
    Rb = rest_rot(rig, bn); rig.pose.bones[bn].location = Rb.transposed() @ Vector(d_arm)
LEGS = [f'leg_{sd}{k}' for sd in 'LR' for k in range(4)]
def pose_fn(clip, t):
    """t in [0,1) -> {bone: (euler_arm, loc_arm)}; every clip loops (t=0 == t=1)"""
    S = math.sin; C = math.cos; tau = 2 * math.pi; P = {}
    if clip == 'Idle':
        P['body'] = ((0, 0, 0.03 * S(tau * t)), (0, 0, 0.0012 * S(tau * 2 * t)))
        for sd, ph in (('L', 0), ('R', 0.37)):
            P[f'eye_{sd}'] = ((0.12 * S(tau * (t + ph)), 0.15 * S(tau * (2 * t + ph)), 0), None)
            P[f'dactyl_{sd}'] = ((0.25 * max(0, S(tau * (2 * t + ph))), 0, 0), None)
            P[f'claw_{sd}'] = ((0.05 * S(tau * (t + ph)), 0, 0), None)
    elif clip == 'Type':
        P['body'] = ((0.05, 0, 0), (0, 0, 0.0008 * S(tau * 4 * t)))
        for sd, ph in (('L', 0.0), ('R', 0.5)):
            tap = max(0.0, S(tau * (4 * t + ph)))
            P[f'claw_{sd}'] = ((-0.25 + 0.35 * tap, 0, (0.15 if sd == 'L' else -0.15)), None)
            P[f'pincer_{sd}'] = ((0.25 * tap, 0, 0), None)
            P[f'eye_{sd}'] = ((0.35 + 0.05 * S(tau * 2 * t), 0.08 * S(tau * t), 0), None)
            P[f'dactyl_{sd}'] = ((0.1, 0, 0), None)
    elif clip == 'Shuffle':
        sway = S(tau * t)
        P['body'] = ((0, 0, 0.08 * sway), (0.004 * sway, 0, 0.001 * abs(S(tau * 2 * t))))
        for sd, s in (('L', -1), ('R', 1)):
            P[f'claw_{sd}'] = ((-0.35 + 0.15 * abs(S(tau * 2 * t)), 0, -s * 0.35 + 0.25 * sway), None)
            P[f'pincer_{sd}'] = ((0.0, 0.25 * S(tau * 2 * t + (0 if s < 0 else math.pi)), 0), None)
            P[f'dactyl_{sd}'] = ((-0.3, 0, 0), None)
            P[f'eye_{sd}'] = ((0.3, 0.12 * sway, 0), None)
            for k in range(4):
                ph = (k % 2) * 0.5 + (0.25 if s > 0 else 0)
                P[f'leg_{sd}{k}'] = ((0.0, s * 0.18 * max(0, S(tau * (2 * t + ph))), 0.12 * S(tau * (2 * t + ph))), None)
    elif clip == 'Phone':
        nod = S(tau * 3 * t)
        P['body'] = ((0, 0.04 * nod, 0.03 * S(tau * t)), (0, 0, 0.0008 * nod))
        P['claw_R'] = ((-1.2, 0.0, -0.5), None)              # raised to the right eye-stalk
        P['pincer_R'] = ((-0.35, 0, -0.25), None)
        P['dactyl_R'] = ((-0.2, 0, 0), None)
        P['eye_R'] = ((-0.15 + 0.06 * nod, -0.25, 0), None)   # the stalk leans into the receiver
        tap = max(0.0, S(tau * 6 * t)) if t > 0.5 else 0.0
        P['claw_L'] = ((-0.2 + 0.3 * tap, 0, 0.1), None); P['pincer_L'] = ((0.2 * tap, 0, 0), None)
        P['eye_L'] = ((0.2 * S(tau * t), 0.2 * S(tau * 2 * t), 0), None)
    return P
CLIP_LEN = dict(Idle=48, Type=24, Shuffle=48, Phone=72)
def bake_clip(rig, nm, clip):
    act = bpy.data.actions.new(f'{nm}_{clip}'); rig.animation_data_create(); rig.animation_data.action = act
    if hasattr(rig.animation_data, 'action_slot') and act.slots: rig.animation_data.action_slot = act.slots[0]
    n = CLIP_LEN[clip]
    for f in range(n + 1):
        for pb in rig.pose.bones: pb.rotation_mode = 'QUATERNION'; pb.rotation_quaternion = (1, 0, 0, 0); pb.location = (0, 0, 0)
        for bn, (e, l) in pose_fn(clip, (f % n) / n).items():
            set_rot(rig, bn, e)
            if l is not None: set_loc(rig, bn, l)
        for pb in rig.pose.bones:
            pb.keyframe_insert('rotation_quaternion', frame=f + 1); pb.keyframe_insert('location', frame=f + 1)
    rig.animation_data.action = None
    return act
crab_meta = []
for spec in CRAB_SPECS:
    rig, body = make_crab(spec); nm = spec['name']
    acts = [bake_clip(rig, nm, c) for c in ('Idle', 'Type', 'Shuffle', 'Phone')]
    for tr in list(rig.animation_data.nla_tracks): rig.animation_data.nla_tracks.remove(tr)
    for act in acts:
        tr = rig.animation_data.nla_tracks.new(); tr.name = act.name; tr.strips.new(act.name, 1, act); tr.mute = True
    tris = tri_count(body)
    for o in bpy.context.selected_objects: o.select_set(False)
    rig.select_set(True); body.select_set(True); bpy.context.view_layer.objects.active = rig
    glb = os.path.join(OUTD, 'crabs', nm + '.glb')
    bpy.ops.export_scene.gltf(filepath=glb, export_format='GLB', use_selection=True, export_animations=True, export_animation_mode='NLA_TRACKS',
                              export_force_sampling=True, export_def_bones=False, export_optimize_animation_size=True, export_extras=True, export_yup=True)
    # now seat it in the office: parent to the castle root, play its working clip (active action for the blend / previews)
    rig.parent = ROOT; rig.matrix_parent_inverse = Matrix.Identity(4)
    rig.location = (spec['place'][0], spec['place'][1], FZ); rig.rotation_euler = (0, 0, spec['place'][2])
    rig.animation_data.action = bpy.data.actions[f'{nm}_{spec["clip"]}']
    if hasattr(rig.animation_data, 'action_slot') and rig.animation_data.action.slots: rig.animation_data.action_slot = rig.animation_data.action.slots[0]
    for tr in rig.animation_data.nla_tracks: tr.mute = True
    rig['bureau_crab'] = nm; rig['role'] = spec['role']; rig['default_clip'] = f'{nm}_{spec["clip"]}'
    bpy.context.view_layer.update()
    wm = rig.matrix_world; p = wm.translation; fwd = wm.to_3x3() @ Vector((0, -1, 0))
    crab_meta.append(dict(name=nm, role=spec['role'], glb=f'bureau/crabs/{nm}.glb', root_node=nm + '.rig', tris=tris, accessories=list(spec['acc']),
                          clips={f'{nm}_{c}': dict(frames=CLIP_LEN[c], seconds=round(CLIP_LEN[c] / FPS, 3), loop=True) for c in ('Idle', 'Type', 'Shuffle', 'Phone')},
                          default_clip=f'{nm}_{spec["clip"]}', scale=spec['scale'],
                          position_godot=[round(p.x, 4), round(p.z, 4), round(-p.y, 4)], yaw_deg_godot=round(math.degrees(math.atan2(fwd.x, -fwd.y)) if False else math.degrees(YAW + spec['place'][2]), 2),
                          local_in_bureau_blender=[spec['place'][0], spec['place'][1], round(FZ, 4)], facing='crab front = local -Y in Blender = +Z in Godot (townsfolk convention)'))
    print('CRAB', nm, tris, glb)

# ---------------------------------------------------------------- report
castle = [o for o in BUR.objects if o.type == 'MESH']
tr = {o.name: tri_count(o) for o in castle}; crab_tris = sum(c['tris'] for c in crab_meta)
bpy.context.view_layer.update()
tops = max((o.matrix_world @ Vector(c)).z for o in castle for c in o.bound_box)
p = ROOT.matrix_world.translation
meta = dict(name='THE BUREAU OF SAND', what='a crab-run bureaucratic office in a sandcastle on the shingle beach',
            root_empty='BUREAU_OF_SAND', position_blender=[round(p.x, 3), round(p.y, 3), round(p.z, 3)], position_godot=[round(p.x, 3), round(p.z, 3), round(-p.y, 3)],
            yaw_deg_godot=round(math.degrees(YAW), 2), front='faces Blender (%.2f, %.2f) / the bench path' % (d.x, d.y),
            height_m=round(tops - p.z, 3), footprint_m=[1.6, 1.32], ground_z_samples=[round(z, 3) for z in zs],
            peek_nodes=dict(roof='BUREAU_Roof (GH_BUREAU_Roof in the world GLB)', front_wall='BUREAU_FrontWall (GH_BUREAU_FrontWall; the sign BUREAU_Sign is its child in the blend and a separate GH_BUREAU_Sign node in the GLB - hide both)'),
            castle_objects=tr, castle_tris=sum(tr.values()), crabs=crab_meta, crab_tris=crab_tris, total_tris=sum(tr.values()) + crab_tris,
            colliders=[c.name for c in cols], lights_added=0, emissive_materials=0)
json.dump(meta, open(os.path.join(OUTD, 'bureau_of_sand.json'), 'w'), indent=1)
print('BUREAU', json.dumps({k: meta[k] for k in ('position_godot', 'yaw_deg_godot', 'height_m', 'castle_tris', 'crab_tris', 'total_tris')}))
print('CASTLE TRIS', tr)
sc.frame_set(1)
bpy.ops.wm.save_as_mainfile(filepath=bpy.data.filepath, compress=True)
print('SAVED', bpy.data.filepath)
