"""
Grey Harbour v3: expand the v2 pier set into a foggy, crooked harbour town, kitbashed from FREE Polyfork assets.

Run (headless, CPU box):
  blender -b ../polyfork-harbour/harbour-set-v2.blend -t 2 -P scripts/build_world_v3.py -- harbour-world-v3.blend
It OPENS v2 read-only and SAVES AS a new file; nothing in ../polyfork-harbour is written.
Every existing v2 object keeps its transform (pier origin/scale untouched). All new geometry goes into the
'Expansion' collection (children EXP_*), so it can be exported on its own.

Coordinates (Blender, Z up, metres) - same frame as v2: pier deck x -1.4..1.4, y -16..46, deck top z=0, water z=-1.7.
The sea is +Y; the pier's landward end is y=-16, which is where the new quay / town attaches.
"""
import bpy, bmesh, sys, math, random, os, json
from mathutils import Vector, Matrix, Euler, noise
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gh_lib as G
from gh_lib import pf, weather, deform, decimate, assign_by_colour, place, ground, smoothstep, fbm, bake_xform

argv = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
OUT = os.path.abspath(argv[0]) if argv else os.path.join(G.HERE, '..', 'harbour-world-v3.blend')
assert 'polyfork-harbour' not in OUT, 'refusing to write into the read-only v2 folder'
random.seed(303); noise.seed_set(303) if hasattr(noise, 'seed_set') else None
sc = bpy.context.scene
sc.frame_set(1)

# ------------------------------------------------------------------ collections
EXP = G.coll('Expansion')
C_GROUND = G.coll('EXP_Ground', EXP); C_WALL = G.coll('EXP_SeaWall', EXP); C_BLD = G.coll('EXP_Buildings', EXP)
C_BOAT = G.coll('EXP_Boathouse', EXP); C_CLIFF = G.coll('EXP_Cliff', EXP); C_PROP = G.coll('EXP_Props', EXP)
C_LAMP = G.coll('EXP_Lamps', EXP); C_SIGN = G.coll('EXP_Signs', EXP)
C_CAM = G.coll('EXP_PreviewCams')          # NOT under Expansion: cameras are never exported

# ------------------------------------------------------------------ materials (v2's own where they exist, same recipe for new ones)
MAT = bpy.data.materials
M_WOOD = MAT['GH_WeatheredWood']; M_CRATE = MAT['GH_CrateWood']; M_ROPE = MAT['GH_Rope']; M_IRON = MAT['GH_Iron']
M_SACK = MAT['GH_Sackcloth']; M_HUT = MAT['GH_Storehouse']; M_ROCK = MAT['GH_SeaRock']; M_BOAT = MAT['GH_BoatTimber']
M_SAIL = MAT['GH_RustSail']; M_BUOY = MAT['GH_Buoy']; M_IRONF = MAT['GH_IronStraps']; M_PAINT = MAT['GH_StencilPaint']
M_BOTTLE = MAT['GH_BottleGlass']; M_PAPER = MAT['GH_Note']
M_PLASTER = G.pf_mat('GH_TownPlaster', sat=0.12, val=0.46, tint=(0.9, 0.93, 0.97), grime=0.65, base_dark=0.55, zspan=5.0, grime_scale=0.9, bump=0.3, wet=0.2)
M_TIMBER = G.pf_mat('GH_TownTimber', sat=0.22, val=0.5, tint=(0.92, 0.94, 0.97), grime=0.6, base_dark=0.5, zspan=2.5, wet=0.3)
M_SLATE = G.pf_mat('GH_SlateRoof', sat=0.08, val=0.42, tint=(0.86, 0.9, 0.95), rough=0.5, grime=0.5, grime_scale=1.5, base_dark=0.2, wet=0.25, bump=0.35)
M_STONE = G.pf_mat('GH_QuayStone', sat=0.1, val=0.62, tint=(0.88, 0.91, 0.95), rough=0.7, grime=0.6, grime_scale=1.2, base_dark=0.55, zspan=2.0, wet=0.45, bump=0.45)
M_PAVE = G.pf_mat('GH_Paving', sat=0.08, val=0.5, tint=(0.88, 0.9, 0.94), rough=0.55, grime=0.5, grime_scale=2.0, base_dark=0.2, zspan=0.06, wet=0.3, bump=0.3)
M_NET = G.pf_mat('GH_NetTwine', sat=0.1, val=0.5, tint=(0.93, 0.94, 0.95), rough=0.95, grime=0.45, bump=0.5)
M_GREYGREEN = G.pf_mat('GH_MossGrass', sat=0.25, val=0.38, tint=(0.88, 0.93, 0.92), rough=0.9, grime=0.5, bump=0.4)
M_LAND = G.pf_mat('GH_LandRock', sat=0.6, val=1.0, tint=(1, 1, 1), rough=0.8, grime=0.5, grime_scale=0.35, base_dark=0.35, zspan=4.0, wet=0.35, bump=0.5)
M_DEADGLASS = G.flat_mat('GH_DeadGlass', (0.028, 0.032, 0.037), rough=0.12, bump=0)       # unlit lamp / window glass: no emission
M_BOARDS = G.flat_mat('GH_BoardWall', (0.055, 0.056, 0.058), rough=0.85, bump=0.5)
M_SIGNB = G.flat_mat('GH_SignBoardCold', (0.2, 0.205, 0.21), rough=0.8, bump=0.2)
M_FLAG = G.flat_mat('GH_TatteredFlag', (0.03, 0.03, 0.032), rough=0.95, bump=0.2)

is_blueglass = lambda c, p: c[2] > c[0] + 0.06 and c[2] > 0.25          # bluish window / glass faces
is_dark = lambda c, p: max(c) < 0.09
is_bright = lambda c, p: min(c) > 0.55
is_rope = lambda c, p: c[0] > 0.6 and c[1] > 0.5

# ------------------------------------------------------------------ TERRAIN: quay, shingle beach, cliff (hand-sculpted heightfield)
def ycliff(x):
    """y of the cliff foot: wobbles, is pushed back where the stairs climb, and curves out to sea at both ends (a cove)."""
    y = -44.5 + 1.8 * math.sin(x / 7.0) + 0.9 * math.sin(x / 3.1 + 1.0)
    w = smoothstep(-20, -16, x) * (1 - smoothstep(-4, 0, x))                # stair notch (x -16..-4)
    y = y * (1 - w) + (-47.0) * w
    if x < -46: y += (-46 - x) * 1.25
    if x > 40: y += (x - 40) * 1.3
    return y

BEACH_X = 18.5
def H(x, y):
    yc = ycliff(x)
    t = smoothstep(yc, yc - 3.8, y)
    top = 13.0 + 1.1 * fbm(x * 0.06, y * 0.06, 0, 3)
    if x >= BEACH_X and y > -34.0:
        low = -0.04 + (y + 34.0) / 24.0 * -2.56 + 0.12 * fbm(x * 0.4, y * 0.4, 1.0, 2)
    else:
        low = -0.04 if y <= -16.0 else -3.0
    notch = smoothstep(-20, -16, x) * (1 - smoothstep(-4, 0, x))
    face = (1.6 - 1.1 * notch) * fbm(x * 0.22, y * 0.22, 5.0, 4) * 4 * t * (1 - t)
    return low * (1 - t) + top * t + face

xs = sorted(set([i * 1.0 for i in range(-74, 63)] + [BEACH_X - 0.05, BEACH_X + 0.05]))
ys = [-4.0, -6.0, -8.0, -10.0, -12.0, -14.0, -15.95] + [-16.0 - 0.5 * i for i in range(0, 8)] + [-20.0 - 1.0 * i for i in range(1, 61)]
bm = bmesh.new(); grid = []
for y in ys:
    row = [bm.verts.new((x, y, H(x, y))) for x in xs]; grid.append(row)
for j in range(len(ys) - 1):
    for i in range(len(xs) - 1):
        q = (grid[j][i], grid[j][i + 1], grid[j + 1][i + 1], grid[j + 1][i])
        if max(v.co.z for v in q) < -2.6: continue                          # under the water: drop
        bm.faces.new(q)
bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
for f in bm.faces:
    if f.normal.z < -0.01: f.normal_flip()
land_me = bpy.data.meshes.new('EXP_Land'); bm.to_mesh(land_me); bm.free()
land = bpy.data.objects.new('EXP_Land', land_me); C_GROUND.objects.link(land)
land['source'] = 'hand-sculpted heightfield (quay, shingle beach, cliff)'
def land_col(p, poly):
    n = poly.normal; g = 0.5 + 0.5 * fbm(p.x * 0.3, p.y * 0.3, p.z * 0.3, 3)
    if n.z < 0.55:   c = (0.30 + 0.08 * g, 0.31 + 0.08 * g, 0.33 + 0.08 * g)           # cliff rock / quay face
    elif p.z > 9:    c = (0.20 + 0.06 * g, 0.23 + 0.06 * g, 0.21 + 0.05 * g)           # moor grass on the cliff top (grey-green)
    elif p.x > BEACH_X and p.y > -34: c = (0.33 + 0.1 * g, 0.325 + 0.1 * g, 0.31 + 0.09 * g)   # shingle
    else:            c = (0.22 + 0.06 * g, 0.225 + 0.06 * g, 0.235 + 0.06 * g)           # quay setts
    return c
G.add_vcol(land, land_col)
land_me.materials.append(M_LAND)
for p in land_me.polygons: p.use_smooth = p.normal.z < 0.9
print('LAND tris raw', G.tris(land))
decimate(land, 9000)

# ------------------------------------------------------------------ SEA WALL (Pirate Cove 'Battery Wall Section', the free stone wall)
bw_master = None
def wall_run(x0, x1, yfront, name, rot=180):
    n = max(1, round((x1 - x0) / 4.0)); w = (x1 - x0) / n; out = []
    for k in range(n):
        o = pf('battery-wall-section-51b723', '%s_%d' % (name, k), C_WALL)
        o.data.transform(Matrix.Diagonal((w / 4.0 * 1.01, 1.0, 1.18, 1)))
        weather(o, subdiv=1, disp=0.08, disp_size=0.5, seed=k + int(x0))
        assign_by_colour(o, [], M_STONE)
        cx = x0 + (k + 0.5) * w
        place(o, (cx, yfront - 0.75, 0), rz=rot + random.uniform(-1.2, 1.2), ry=random.uniform(-1.5, 1.5))
        bpy.context.view_layer.update()
        top = max((o.matrix_world @ v.co).z for v in o.data.vertices)
        o.location.z += 0.85 + random.uniform(-0.08, 0.05) - top
        decimate(o, 1100); out.append(o)
    return out
walls = []
for (a, b) in ((-66.0, -46.2), (-37.8, -8.4), (-4.8, -2.2), (2.2, BEACH_X)):
    walls += wall_run(a, b, -16.0, 'PF_SeaWall_%d' % int(a))
# retaining wall where the quay steps down to the shingle beach (faces east)
for k in range(4):
    o = pf('battery-wall-section-51b723', 'PF_BeachRetainingWall_%d' % k, C_WALL)
    o.data.transform(Matrix.Diagonal((1.0, 1.0, 1.1, 1)))
    weather(o, subdiv=1, disp=0.08, disp_size=0.5, seed=40 + k); assign_by_colour(o, [], M_STONE)
    yy = -18.0 - 4.0 * k
    place(o, (BEACH_X + 0.75, yy, 0), rz=-90 + random.uniform(-1.5, 1.5))
    bpy.context.view_layer.update(); top = max((o.matrix_world @ v.co).z for v in o.data.vertices)
    o.location.z += 0.75 - 0.12 * k - top; decimate(o, 1100); walls.append(o)

# water steps down to the harbour in the wall gap at x -8.4..-4.8 (stone blocks + Polyfork flagstone treads)
steps = []
for k in range(6):
    ztop = -0.32 * (k + 1); y0 = -16.0 + 0.55 * k
    blk = G.box('EXP_WaterStep_%d' % k, (3.4, 0.56, ztop + 2.6), (-6.6, y0 + 0.28, (ztop - 2.6) / 2), M_STONE, C_WALL)
    G.add_vcol(blk, lambda p, poly: (0.3, 0.31, 0.32)); steps.append(blk)
    tr = pf('flagstone-floor-tile-2a04ea', 'PF_WaterStepTread_%d' % k, C_WALL, share=True)
    tr.data.materials.clear() if tr.data.users == 1 else None
    place(tr, (-6.6, y0 + 0.28, ztop - 0.03), rz=random.choice((0, 180)), rx=random.uniform(-1, 1), s=(1.72, 0.29, 1.0))
    steps.append(tr)
fl_master = bpy.data.meshes['PFSHARED_flagstone-floor-tile-2a04ea']
if not fl_master.materials: fl_master.materials.append(M_PAVE)

# ------------------------------------------------------------------ PAVING: quay street (flagstones) + pier-head plaza (stone setts)
pave = []
for ix in range(-18, 10):                     # x -36 .. 18, 2 m tiles
    for iy, yy in enumerate((-18.5, -20.5, -22.5, -24.5)):
        x = ix * 2 + 1.0
        if x > BEACH_X - 1: continue
        t = pf('flagstone-floor-tile-2a04ea', 'PF_QuayFlag_%d_%d' % (ix, iy), C_GROUND, share=True)
        place(t, (x + random.uniform(-.03, .03), yy + random.uniform(-.03, .03), -0.04 + random.uniform(-0.015, 0.012)),
              rz=random.choice((0, 90, 180, 270)) + random.uniform(-1.5, 1.5), rx=random.uniform(-0.8, 0.8), ry=random.uniform(-0.8, 0.8))
        pave.append(t)
for x in (-1.0, 1.0):                         # the joint where the pier deck meets the quay
    t = pf('flagstone-floor-tile-2a04ea', 'PF_PierJointFlag_%d' % x, C_GROUND, share=True)
    place(t, (x, -16.85, -0.045), rz=random.choice((0, 90)), s=(1.0, 0.85, 1.0)); pave.append(t)
pv = pf('stone-paving-tile-5af0d1', 'PFSRC_PlazaSett', C_GROUND)
decimate(pv, 220); assign_by_colour(pv, [], M_PAVE); plaza_me = pv.data; plaza_me.name = 'PFSHARED_stone-paving'
bpy.data.objects.remove(pv)
G.SOURCES['stone-paving-tile-5af0d1'] = []
for ix in range(-3, 3):
    for iy in range(4):
        o = bpy.data.objects.new('PF_PlazaSett_%d_%d' % (ix, iy), plaza_me); C_GROUND.objects.link(o)
        o['polyfork_id'] = 'stone-paving-tile-5af0d1'; G.SOURCES['stone-paving-tile-5af0d1'].append(o.name)
        place(o, (ix * 2 + 1.0, -26.5 - 2 * iy, -0.035 + random.uniform(-0.012, 0.01)), rz=random.choice((0, 90, 180, 270)) + random.uniform(-2, 2),
              rx=random.uniform(-1, 1), ry=random.uniform(-1, 1))

# ------------------------------------------------------------------ BUILDINGS (Polyfork shells reshaped: stretched, sagged, leaned, re-roofed)
def roof_pieces(W, D, roof_h, ridge, over=0.45):
    """gable roof from Pirate-free 'Tiled Roof Section' (Little Tokyo kit): two mirrored slopes per bay; returns objects in LOCAL coords."""
    out = []
    L, S = (W, D) if ridge == 'x' else (D, W)            # L: along ridge, S: span across
    n = max(1, round(L / 4.0)); half = S / 2 + over
    for k in range(n):
        for side in (-1, 1):
            o = pf('tiled-roof-section-6f1121', 'PF_RoofSlope', C_BLD)
            o.data.transform(Matrix.Diagonal(((L + 2 * over) / n / 4.0 * 1.02, half / 1.8, roof_h / 1.56, 1)))
            along = -L / 2 - over + (k + 0.5) * (L + 2 * over) / n
            rz = 0 if side < 0 else 180
            pos = Vector((along, side * half / 2, 0)) if ridge == 'x' else Vector((side * half / 2, along, 0))
            if ridge != 'x': rz += 90
            place(o, pos, rz=rz + random.uniform(-1.5, 1.5)); bake_xform(o)
            out.append(o)
    return out

def gable_fill(W, D, roof_h, ridge, z0):
    me = bpy.data.meshes.new('GableFill'); bm = bmesh.new()
    for s in (-1, 1):
        if ridge == 'x':
            vs = [bm.verts.new(v) for v in ((s * W / 2 * 0.995, -D / 2, z0), (s * W / 2 * 0.995, D / 2, z0), (s * W / 2 * 0.995, 0, z0 + roof_h * 0.92))]
        else:
            vs = [bm.verts.new(v) for v in ((-W / 2, s * D / 2 * 0.995, z0), (W / 2, s * D / 2 * 0.995, z0), (0, s * D / 2 * 0.995, z0 + roof_h * 0.92))]
        bm.faces.new(vs)
    bm.to_mesh(me); bm.free(); me.materials.append(M_BOARDS)
    o = bpy.data.objects.new('GableFill', me); C_BLD.objects.link(o); return o

BUILDINGS = []
def building(name, asset, H0, cx, front_y, W, D, Hh, ridge='x', roof_h=2.6, sag=0.25, lean=(0.0, 0.0), twist=2.0, seed=0, rz_extra=0.0):
    body = pf(asset, name + '_Body', C_BLD)
    body.data.transform(Matrix.Diagonal((W / 8.0, D / 8.0, Hh / H0, 1)))
    weather(body, subdiv=2, disp=0.06, disp_size=0.9, seed=seed)
    deform(body, 'TWIST', angle=math.radians(twist), axis='Z')
    for v in body.data.vertices: v.co.x += lean[0] * v.co.z; v.co.y += lean[1] * v.co.z
    assign_by_colour(body, [(is_blueglass, M_DEADGLASS), (is_dark, M_IRONF)], M_PLASTER)
    parts = roof_pieces(W, D, roof_h, ridge)
    rtop = max(v.co.z for v in body.data.vertices)
    for o in parts:
        for v in o.data.vertices: v.co.z += rtop - 0.05
    gf = gable_fill(W, D, roof_h, ridge, rtop - 0.05)
    roof = G.join(parts + [gf], name + '_Roof')
    for o in parts: pass
    L = W if ridge == 'x' else D
    for v in roof.data.vertices:                                           # sag the ridge + follow the building's lean
        u = (v.co.x if ridge == 'x' else v.co.y) / (L / 2 + 0.5)
        v.co.z -= sag * max(0.0, 1 - u * u) * smoothstep(rtop, rtop + roof_h, v.co.z) + 0.04 * sag * u
        v.co.x += lean[0] * v.co.z; v.co.y += lean[1] * v.co.z
    mats = roof.data.materials
    for i, m in enumerate(mats):
        if m is None or m.name != 'GH_BoardWall': mats[i] = M_SLATE
    if not any(m and m.name == 'GH_SlateRoof' for m in mats): pass
    for o in (body, roof):
        place(o, (cx, front_y - D / 2, 0), rz=180 + rz_extra)
    ground(body, -0.06); roof.location.z = body.location.z
    bt = decimate(body, 2600); rt = decimate(roof, 2600)
    roof['polyfork_id'] = 'tiled-roof-section-6f1121'
    BUILDINGS.append((name, body, roof))
    print('BLD', name, bt, rt)
    return body, roof

def front_pt(body, D, dx, dz, out=0.0):
    """world point on the building's front face (+Y side for rz=180 buildings)."""
    return Vector((body.location.x + dx, body.location.y + D / 2 + out, dz))

# 1 Warehouse No.3 (Modern Cafe 'Cafe Storefront Unit' shell stretched to 13 x 10 x 8 m, gable to the sea)
wh, _ = building('PF_WarehouseNo3', 'cafe-storefront-unit-443728', 6.95, -27.5, -26.0, 13.0, 10.0, 8.0, ridge='y', roof_h=3.6, sag=0.35, lean=(0.012, -0.006), twist=1.5, seed=51)
# 2 Tavern (Modern Cafe 'Corner Restaurant Unit' shell, 9 x 8 x 6.4 m, eaves to the street)
tv, _ = building('PF_Tavern', 'corner-restaurant-unit-d85304', 6.7, -14.0, -26.5, 9.0, 8.0, 6.4, ridge='x', roof_h=2.8, sag=0.3, lean=(-0.015, 0.008), twist=-2.5, seed=52)
# 3 Chandlery (Cafe Storefront Unit, 10 x 8 x 7 m) at the back of the pier-head plaza, on the pier's axis
ch, _ = building('PF_Chandlery', 'cafe-storefront-unit-443728', 6.95, 0.0, -34.0, 10.0, 8.0, 7.0, ridge='x', roof_h=3.0, sag=0.28, lean=(0.006, 0.01), twist=2.0, seed=53)
# 4 Grey Harbour Times (Corner Restaurant Unit, 9 x 8 x 6.7 m, gable to the sea)
tm, _ = building('PF_GreyHarbourTimes', 'corner-restaurant-unit-d85304', 6.7, 13.0, -26.5, 9.0, 8.0, 6.7, ridge='y', roof_h=3.2, sag=0.3, lean=(0.018, 0.0), twist=3.0, seed=54)
# 5 back-row warehouse built into the cliff foot (taller, leaning)
bk, _ = building('PF_BackWarehouse', 'cafe-storefront-unit-443728', 6.95, -24.5, -37.0, 9.0, 7.0, 9.5, ridge='x', roof_h=3.0, sag=0.45, lean=(-0.01, 0.015), twist=-3.0, seed=55)

# ---- front details
def det(asset, name, loc, rz=180, s=None, mats=None, default=M_TIMBER, cap=900, wear=True, seed=0, c=C_BLD, rx=0, ry=0):
    o = pf(asset, name, c)
    if s is not None: o.data.transform(Matrix.Diagonal((*s, 1)) if isinstance(s, tuple) else Matrix.Scale(s, 4))
    if wear: weather(o, subdiv=1, disp=0.015, disp_size=0.25, seed=seed)
    assign_by_colour(o, mats or [], default)
    place(o, loc, rz=rz + random.uniform(-2, 2), rx=rx, ry=ry)
    decimate(o, cap); return o

for k, dx in enumerate((-3.2, 3.0)):
    det('roller-shutter-c58b4f', 'PF_WarehouseShutter_%d' % k, front_pt(wh, 10.0, dx, 0.0, 0.32), mats=[(is_dark, M_IRONF)], default=M_IRON, seed=k)
fe = det('fire-escape-section-0b473a', 'PF_WarehouseFireEscape', Vector((-21.0 - 2.96 * 0 + 0.05, -31.0, 3.6)), rz=90, mats=[], default=M_IRON, seed=3)
fe.location.x = -21.0 + 0.0; bpy.context.view_layer.update()
mnx = min((fe.matrix_world @ v.co).x for v in fe.data.vertices); fe.location.x += -20.95 - mnx - 0.0   # bolt it to the alley wall
det('door-set-single-04e5f0', 'PF_TavernDoor', front_pt(tv, 8.0, -1.5, 0.0, 0.12), mats=[(is_blueglass, M_DEADGLASS)], default=M_TIMBER, seed=4)
for k, dx in enumerate((-3.0, -1.0, 1.0, 3.0)):
    det('porch-awning-run-4c0d13', 'PF_TavernPorch_%d' % k, front_pt(tv, 8.0, dx, 0.0, 0.5), mats=[(is_bright, M_SLATE)], default=M_TIMBER, seed=5 + k, cap=600)
for k, dx in enumerate((-3.0, 0.0, 3.0)):
    det('glazed-shopfront-screen-ecd5d3', 'PF_ChandleryWindow_%d' % k, front_pt(ch, 8.0, dx, 0.0, 0.34), mats=[(lambda c, p: max(c) < 0.06, M_DEADGLASS)], default=M_TIMBER, seed=8 + k, s=(1.0, 1.0, 0.9))
for k, dx in enumerate((-2.6, 2.6)):
    det('shop-awning-f47171', 'PF_ChandleryAwning_%d' % k, front_pt(ch, 8.0, dx, 3.0, 0.5), mats=[], default=M_BOARDS if False else M_SLATE, seed=12 + k, s=(1.25, 1.1, 1.0))
det('door-set-single-04e5f0', 'PF_TimesDoor', front_pt(tm, 8.0, 2.4, 0.0, 0.12), mats=[(is_blueglass, M_DEADGLASS)], default=M_TIMBER, seed=14)
for k, dx in enumerate((-3.2, -1.2, 0.8)):
    det('porch-awning-run-4c0d13', 'PF_TimesPorch_%d' % k, front_pt(tm, 8.0, dx, 0.0, 0.5), mats=[(is_bright, M_SLATE)], default=M_TIMBER, seed=15 + k, cap=600)
det('door-set-single-04e5f0', 'PF_BackWarehouseDoor', front_pt(bk, 7.0, 2.0, 0.0, 0.12), mats=[], default=M_TIMBER, seed=18)

# ---- signs (Grey Harbour canon names from the world bible: tavern, Grey Harbour Times, Bureau of Sand)
def sign_text(name, body, size, loc, rot, c=C_SIGN):
    o = G.text_mesh(name, body, size, M_PAINT, c); o.location = loc; o.rotation_euler = rot; return o
def board(name, w, h, loc, rz=0.0):
    o = G.box(name, (w, 0.05, h), loc, M_SIGNB, C_SIGN, rot=(0, 0, math.radians(rz))); return o
board('EXP_SignBoard_WH', 4.2, 0.7, front_pt(wh, 10.0, 0.0, 4.6, 0.36))
sign_text('EXP_SignText_WH', 'WAREHOUSE  No. 3', 0.42, front_pt(wh, 10.0, 0.0, 4.6, 0.39), (math.radians(90), 0, 0))
board('EXP_SignBoard_Times', 5.6, 0.62, front_pt(tm, 8.0, 0.0, 3.55, 0.36))
sign_text('EXP_SignText_Times', 'GREY HARBOUR TIMES', 0.4, front_pt(tm, 8.0, 0.0, 3.55, 0.39), (math.radians(90), 0, 0))
board('EXP_SignBoard_Chand', 5.0, 0.62, front_pt(ch, 8.0, 0.0, 4.25, 0.36))
sign_text('EXP_SignText_Chand', 'SHIP CHANDLER', 0.42, front_pt(ch, 8.0, 0.0, 4.25, 0.39), (math.radians(90), 0, 0))
hs = det('hanging-signboard-c10e01', 'PF_TavernSignPost', Vector((-9.3, -25.4, -0.04)), rz=0, mats=[(is_dark, M_IRONF)], default=M_TIMBER, seed=20)
sign_text('EXP_SignText_Tavern', 'TAVERN', 0.2, Vector((-9.3 + 0.0, -25.4 - 0.16, 1.15)), (math.radians(90), 0, 0))
sign_text('EXP_SignText_Tavern_b', 'TAVERN', 0.2, Vector((-9.3, -25.4 + 0.16, 1.15)), (math.radians(90), 0, math.radians(180)))
shs = det('hanging-shop-sign-18d2b0', 'PF_ChandlerySign', Vector((5.3, -34.0 + 0.85, 0.0)), rz=0, mats=[(is_dark, M_IRONF)], default=M_TIMBER, seed=21)
sign_text('EXP_SignText_Chand_s', 'ROPE\nNETS\nOIL', 0.15, Vector((5.36, -33.15, 2.7)), (math.radians(90), 0, math.radians(90)))

# ------------------------------------------------------------------ NET SHEDS / SMALL BUILDINGS
def hut(name, loc, rz, ry=0.0, s=1.0, seed=0, stilt=1.4):
    o = pf('beach-hut-fc7649', name, C_BLD)
    bm = bmesh.new(); bm.from_mesh(o.data)
    for v in bm.verts:                       # same sag trick as v1's storehouse: the ridge droops, stilts lengthen
        if v.co.z > 3.6: v.co.z -= 0.35 * math.cos(v.co.y / 2.5 * math.pi / 2) ** 2 * (v.co.z - 3.6) / 1.3 + 0.12 * math.cos(v.co.y / 2.5 * math.pi / 2)
        if v.co.z < 1.0: v.co.z -= stilt * (1.0 - v.co.z)
    bm.to_mesh(o.data); bm.free()
    if s != 1.0: o.data.transform(Matrix.Scale(s, 4))
    weather(o, subdiv=1, disp=0.05, disp_size=0.6, seed=seed)
    deform(o, 'TWIST', angle=math.radians(4 if seed % 2 else -5), axis='Z')
    assign_by_colour(o, [(lambda c, p: 0.3 < c[2] < 0.6 and c[1] > c[0] + 0.1, M_HUT), (is_bright, M_DEADGLASS)], M_WOOD)
    place(o, loc, rz=rz, ry=ry); ground(o, G.lowest(o) * 0 + H(loc[0], loc[1]) - 0.35)
    decimate(o, 2200); return o
hut('PF_NetShed_A', (26.0, -25.0, 0), 180 + 6, ry=2.0, seed=61)
hut('PF_NetShed_B', (33.5, -28.5, 0), 180 - 9, ry=-3.0, seed=62, stilt=1.0)
hut('PF_Cottage_Back', (12.0, -39.0, 0), 180 + 3, ry=1.5, s=1.15, seed=63, stilt=0.2)

def small_bld(asset, name, loc, rz, ry=0.0, s=1.0, seed=0, mats=None, default=M_TIMBER):
    o = pf(asset, name, C_BLD)
    if s != 1.0: o.data.transform(Matrix.Scale(s, 4) if not isinstance(s, tuple) else Matrix.Diagonal((*s, 1)))
    weather(o, subdiv=2, disp=0.03, disp_size=0.4, seed=seed)
    deform(o, 'TWIST', angle=math.radians(random.uniform(-5, 5)), axis='Z')
    assign_by_colour(o, mats or [(is_dark, M_IRONF)], default)
    place(o, loc, rz=rz, ry=ry); ground(o, H(loc[0], loc[1]) - 0.03)
    decimate(o, 1400); return o
small_bld('tool-shed-f61f49', 'PF_BaitShed_A', (-37.0, -24.6, 0), 180 + 4, ry=2.5, s=(1.2, 1.2, 1.1), seed=71)
small_bld('tool-shed-f61f49', 'PF_BaitShed_B', (-36.6, -21.4, 0), 90 - 7, ry=-2, s=1.1, seed=72)
small_bld('tool-shed-f61f49', 'PF_LookoutShed', (-2.5, -55.0, 0), 180 + 8, ry=3, s=1.15, seed=73)
small_bld('forest-outhouse-e968d1', 'PF_PrivyShed', (-16.2, -41.2, 0), 180 - 4, ry=-3, seed=74)
small_bld('tool-shed-f61f49', 'PF_CoalShed', (17.0, -38.2, 0), 180 - 12, ry=2, s=1.25, seed=75)
small_bld('newsstand-6dfd65', 'PF_BureauOfSandKiosk', (7.6, -29.2, 0), -90 + 5, ry=1.5, s=1.1, seed=76,
          mats=[(lambda c, p: c[0] > 0.6 and c[2] < 0.2, M_SIGNB), (is_bright, M_PAPER), (is_dark, M_IRONF)], default=M_TIMBER)
board('EXP_SignBoard_Bureau', 0.05, 0.42, Vector((6.85, -29.2, 2.75)), rz=90).scale = (24, 1, 1)
sign_text('EXP_SignText_Bureau', 'BUREAU OF SAND', 0.17, Vector((6.81, -29.2, 2.75)), (math.radians(90), 0, math.radians(-90)))
small_bld('market-stall-94937d', 'PF_FishStall', (-7.4, -29.0, 0), 90 - 4, ry=-1.5, s=1.15, seed=77, mats=[(lambda c, p: c[0] > 0.25 and c[1] < 0.12, M_SACK), (is_dark, M_IRONF)])

# ------------------------------------------------------------------ BOATHOUSE over the water (x -46..-38, y -16..-4)
BX, BY0, BY1 = -42.0, -16.0, -4.0
cp = pf('open-carport-c16151', 'PF_BoathouseFrame', C_BOAT)
cp.data.transform(Matrix.Diagonal((12.0 / 8.0, 8.0 / 4.0, 1.12, 1)))
weather(cp, subdiv=1, disp=0.04, disp_size=0.5, seed=81)
assign_by_colour(cp, [(lambda c, p: c[2] > c[0], M_SLATE)], M_TIMBER)
place(cp, (BX, (BY0 + BY1) / 2, 0.0), rz=90, ry=1.5); ground(cp, 0.0); decimate(cp, 1600)
for side, xx in ((-1, -45.0), (1, -39.0)):                       # walkways (Nature kit 'Dock Platform Section') on piles
    for k in range(6):
        d = pf('dock-platform-section-b36e7c', 'PF_BoathouseWalk_%d_%d' % (side, k), C_BOAT, share=True)
        place(d, (xx, BY0 + 1.0 + 2.0 * k, 0.0), rz=90 + random.uniform(-2, 2), rx=random.uniform(-1.5, 1.5))
        bpy.context.view_layer.update(); top = max((d.matrix_world @ v.co).z for v in d.data.vertices)
        d.location.z += 0.02 - top
dm = bpy.data.meshes['PFSHARED_dock-platform-section-b36e7c']; dm.materials.clear(); dm.materials.append(M_TIMBER)
for k in range(7):
    for xx in (-45.7, -38.3):
        p_ = pf('mooring-post-2b83a4', 'PF_BoathousePile_%d_%d' % (k, xx), C_BOAT, share=True)
        place(p_, (xx, BY0 + 0.2 + 1.95 * k, -2.6), s=(0.55, 0.55, 2.4), rz=random.uniform(0, 360), ry=random.uniform(-3, 3))
mp = bpy.data.meshes['PFSHARED_mooring-post-2b83a4']; mp.materials.clear(); mp.materials.append(M_WOOD)
# plank walls (hand-cut boards, some missing / crooked) on the two long sides and the landward end
planks = []
def plank_wall(x0, y0, x1, y1, z0, z1, gap=None, miss=0.07):
    L = math.hypot(x1 - x0, y1 - y0); n = int(L / 0.27)
    ang = math.atan2(y1 - y0, x1 - x0)
    for i in range(n):
        t = (i + 0.5) / n; px, py = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t
        if gap and gap[0] < t * L < gap[1]: continue
        if random.random() < miss: continue
        top = z1 + random.uniform(-0.25, 0.1)
        b = G.box('EXP_BoathousePlank', (0.25, 0.04, top - z0), (px, py, (top + z0) / 2), M_BOARDS, C_BOAT,
                  rot=(random.uniform(-0.02, 0.02), random.uniform(-0.03, 0.03), ang))
        planks.append(b)
plank_wall(-46.0, BY0, -46.0, BY1, -0.9, 4.15)
plank_wall(-38.0, BY0, -38.0, BY1, -0.9, 4.15)
plank_wall(-46.0, BY0 + 0.05, -38.0, BY0 + 0.05, -0.2, 4.15, gap=(3.0, 5.0))
pw = G.join(planks, 'EXP_BoathouseWalls')
for p in pw.data.polygons: p.use_smooth = False
rp = roof_pieces(8.0, 12.0, 2.6, 'y')
for o in rp:
    for v in o.data.vertices: v.co.z += 4.2
gf = gable_fill(8.0, 12.0, 2.6, 'y', 4.2)
bh_roof = G.join(rp + [gf], 'PF_BoathouseRoof')
for v in bh_roof.data.vertices: v.co.z -= 0.35 * max(0, 1 - (v.co.y / 6.5) ** 2) * smoothstep(4.2, 6.8, v.co.z)
for i, m in enumerate(bh_roof.data.materials):
    if m is None or m.name != 'GH_BoardWall': bh_roof.data.materials[i] = M_SLATE
G.link(bh_roof, C_BOAT); bh_roof.location = (BX, (BY0 + BY1) / 2, 0); bh_roof.rotation_euler = (0, math.radians(1.5), 0)
bh_roof['polyfork_id'] = 'tiled-roof-section-6f1121'; decimate(bh_roof, 2400)
board('EXP_SignBoard_Boathouse', 3.2, 0.5, Vector((BX, BY1 + 0.08, 5.0)))
sign_text('EXP_SignText_Boathouse', 'BOATHOUSE', 0.36, Vector((BX, BY1 + 0.11, 5.0)), (math.radians(90), 0, math.radians(180)))
gp = det('gangplank-572d4e', 'PF_BoathouseSlipway', Vector((BX, BY0 + 2.2, -0.9)), rz=0, rx=-14, mats=[], default=M_TIMBER, seed=82, c=C_BOAT)
for k, yy in enumerate((BY1 + 0.2,)):
    for xx in (-45.0, -39.0):
        r_ = det('pier-rope-railing-616f5d', 'PF_BoathouseRail_%d' % xx, Vector((xx, yy, 0.0)), rz=90, mats=[(is_rope, M_ROPE)], default=M_WOOD, seed=83, c=C_BOAT, s=(0.4, 1.0, 1.0))

# ------------------------------------------------------------------ BOATS (the free 24 cm toy sailboat again, reshaped)
def boat_from_toy(name, keep_sail, scale, c):
    o = pf('sailboat-3ee283', name, c)
    bm = bmesh.new(); bm.from_mesh(o.data); ca = bm.loops.layers.color['Color']
    if not keep_sail:                                    # rowboat: cut away mast + sail, keep the hull
        kill = [f for f in bm.faces if max(v.co.z for v in f.verts) > 0.075]
        bmesh.ops.delete(bm, geom=kill, context='FACES')
    for v in bm.verts:
        if v.co.z < 0.02: v.co.z -= 0.025
        v.co.y *= 1.35
    bm.to_mesh(o.data); bm.free()
    o.data.transform(Matrix.Scale(scale, 4))
    weather(o, subdiv=2, disp=0.06, disp_size=0.8, seed=hash(name) % 50)
    assign_by_colour(o, [(lambda c, p: c[0] > 0.8 and c[2] > 0.8, M_SAIL), (lambda c, p: c[0] > 0.45 and c[1] < 0.1, M_BOAT)], M_WOOD)
    decimate(o, 1500); return o
rb1 = boat_from_toy('PF_Rowboat_Boathouse', False, 15, C_BOAT); place(rb1, (BX, -9.0, -1.7), rz=92, ry=3); ground(rb1, -2.15)
rb2 = boat_from_toy('PF_Rowboat_Beached', False, 15, C_PROP); place(rb2, (28.5, -19.0, 0), rz=60, ry=-14, rx=6); ground(rb2, H(28.5, -19.0) - 0.25)
rb3 = boat_from_toy('PF_Rowboat_Steps', False, 14, C_PROP); place(rb3, (-9.6, -12.6, -1.7), rz=84, ry=-4); ground(rb3, -2.12)
sl = boat_from_toy('PF_Sloop_Quay', True, 25, C_PROP); place(sl, (-27.0, -11.0, -1.7), rz=-88, ry=6); ground(sl, -2.3)

# ------------------------------------------------------------------ CLIFF STAIRS (Little Tokyo 'External Staircase' x3, zig-zag) + landings
def stair(name, cx, cy, z0, rz):
    o = pf('external-staircase-89f471', name, C_CLIFF)
    o.data.transform(Matrix.Diagonal((1.4, 1.0, 1.0, 1)))
    weather(o, subdiv=1, disp=0.02, disp_size=0.3, seed=int(z0) + 90)
    assign_by_colour(o, [], M_IRON)
    place(o, (cx, cy, z0), rz=rz, ry=random.uniform(-1.5, 1.5)); decimate(o, 1200); return o
stair('PF_CliffStair_1', -10.0, -43.2, H(-12, -43.2) + 0.02, -90)
stair('PF_CliffStair_2', -10.0, -44.5, 4.0, 90)
stair('PF_CliffStair_3', -10.0, -45.8, 8.0, -90)
def landing(name, cx, cy, z, sx, sy, legs=True):
    d = pf('dock-platform-section-b36e7c', name, C_CLIFF)
    d.data.transform(Matrix.Diagonal((sx / 2.0, sy / 1.6, 1.0, 1)))
    weather(d, subdiv=1, disp=0.02, disp_size=0.3, seed=int(z))
    assign_by_colour(d, [], M_TIMBER)
    place(d, (cx, cy, 0), rz=random.uniform(-1, 1)); bpy.context.view_layer.update()
    top = max((d.matrix_world @ v.co).z for v in d.data.vertices); d.location.z += z - top
    decimate(d, 700)
    if legs:
        for lx in (cx - sx / 2 + 0.1, cx + sx / 2 - 0.1):
            for ly in (cy - sy / 2 + 0.1, cy + sy / 2 - 0.1):
                gz = H(lx, ly); b = G.box(name + '_Leg', (0.14, 0.14, z - gz + 0.3), (lx, ly, (z + gz) / 2 - 0.15), M_BOARDS, C_CLIFF)
    return d
landing('PF_StairLanding_1', -7.1, -43.85, 4.0, 1.8, 2.6)
landing('PF_StairLanding_2', -12.9, -45.15, 8.0, 1.8, 2.6)
landing('PF_StairLanding_Top', -7.1, -48.2, 12.0, 1.8, 6.0)
for k, (x, y, z, rz) in enumerate(((-6.2, -43.85, 4.0, 90), (-13.8, -45.15, 8.0, 90), (-6.2, -48.2, 12.0, 90))):
    det('area-railing-a771da', 'PF_StairRail_%d' % k, Vector((x, y, z)), rz=rz, mats=[], default=M_IRON, seed=95 + k, c=C_CLIFF, s=(0.62, 1.0, 1.1))

# ------------------------------------------------------------------ ROCKS: sea stacks at the cove mouth, spires at the cliff foot, boulders
def rock(asset, name, loc, s, rz, cap, sub=2, disp=0.5, dsize=1.5, zoff=0.0):
    o = pf(asset, name, C_CLIFF)
    o.data.transform(Matrix.Diagonal((*s, 1)))
    weather(o, subdiv=sub, disp=disp, disp_size=dsize, seed=int(loc[0] * 3 + loc[1]))
    for p in o.data.polygons: p.use_smooth = True
    assign_by_colour(o, [(lambda c, p: c[1] > c[0] + 0.12, M_GREYGREEN)], M_ROCK)
    place(o, loc, rz=rz, rx=random.uniform(-4, 4), ry=random.uniform(-4, 4)); ground(o, loc[2] + zoff)
    decimate(o, cap); return o
rock('sea-stack-369791', 'PF_CoveStack_W1', (-60.0, -9.0, -3.2), (3.2, 3.0, 2.9), 20, 3200, disp=0.8, dsize=2.0)
rock('sea-stack-369791', 'PF_CoveStack_W2', (-53.0, -3.5, -3.2), (2.0, 2.2, 1.9), 75, 2400, disp=0.6, dsize=1.6)
rock('sea-stack-369791', 'PF_CoveStack_E1', (53.0, -8.0, -3.2), (3.0, 3.3, 3.1), -30, 3200, disp=0.8, dsize=2.0)
rock('sea-stack-369791', 'PF_CoveStack_E2', (46.5, -1.0, -3.2), (1.8, 1.9, 1.6), 140, 2200, disp=0.5, dsize=1.4)
for k, x in enumerate((-31.0, -36.5, 7.5, 24.0, 31.0, 38.0)):
    rock('rock-spire-13819c', 'PF_CliffSpire_%d' % k, (x, ycliff(x) + 0.4, H(x, ycliff(x) + 0.4) - 0.3), (2.2, 2.0, random.uniform(2.6, 3.6)), random.uniform(0, 360), 1500, disp=0.35, dsize=1.0)
for k, (x, y, s) in enumerate(((23.5, -15.5, 1.3), (31.5, -13.0, 1.6), (39.0, -17.0, 1.2), (20.6, -13.0, 1.0), (-26.0, -15.0, 1.4), (10.5, -14.9, 1.1), (-56.0, -15.5, 1.8), (43.0, -27.0, 1.5))):
    z = H(x, y) if H(x, y) > -2.5 else -2.4
    rock('large-coastal-boulder-a2cab1', 'PF_Boulder_%d' % k, (x, y, z - 0.3 * s), (s, s * random.uniform(0.8, 1.2), s * 0.8), random.uniform(0, 360), 900, disp=0.25, dsize=0.8)
for k, (x, y) in enumerate(((10.0, -56.0), (-15.0, -56.5), (22.0, -55.0))):
    rock('large-boulder-a29b99', 'PF_TopBoulder_%d' % k, (x, y, H(x, y) - 0.4), (1.5, 1.4, 1.2), random.uniform(0, 360), 900, disp=0.25, dsize=0.8)

# ------------------------------------------------------------------ PROPS (all Polyfork; restyled + knocked about)
def prop(asset, name, x, y, rz=0.0, rx=0.0, ry=0.0, s=None, rules=None, default=M_CRATE, cap=700, sub=1, disp=0.02, z=None, c=C_PROP, smooth=False):
    o = pf(asset, name, c)
    if s is not None: o.data.transform(Matrix.Scale(s, 4) if not isinstance(s, tuple) else Matrix.Diagonal((*s, 1)))
    if sub or disp: weather(o, subdiv=sub, disp=disp, disp_size=0.2, seed=int(x * 7 + y * 3))
    if smooth:
        for p in o.data.polygons: p.use_smooth = True
    assign_by_colour(o, rules or [], default)
    place(o, (x, y, 0), rz=rz, rx=rx, ry=ry); ground(o, (H(x, y) + 0.005) if z is None else z)
    decimate(o, cap); return o
R_BARREL = [(lambda c, p: max(c) < 0.09, M_IRON)]
pave_z = -0.035
# bollards along the quay, behind the wall
for k, x in enumerate((-34.5, -27.0, -20.0, -12.8, -3.6, 3.6, 9.5, 16.0, -44.5, -52.0, -60.0)):
    prop('mooring-post-2b83a4', 'PF_Bollard_%d' % k, x, -18.0 + random.uniform(-0.15, 0.15), rz=random.uniform(0, 360), ry=random.uniform(-4, 4),
         s=(0.85, 0.85, 0.9), rules=[(is_rope, M_ROPE)], default=M_WOOD, cap=500, z=pave_z if x > -36 else None)
# warehouse front: crates, sacks, barrels
for k, (x, y, rz, a) in enumerate(((-31.2, -24.8, 8, 'cargo-crate-9afc44'), (-31.0, -24.75, -6, 'cargo-crate-9afc44'), (-29.9, -24.6, 15, 'timber-crate-ba0739'),
                                   (-24.2, -24.5, -20, 'freight-crate-and-sack-f49cbb'), (-22.4, -24.7, 0, 'barrel-8d63c4'), (-23.1, -23.9, 0, 'barrel-aadc94'),
                                   (-25.4, -23.6, 40, 'cargo-sack-3cd3ab'), (-33.0, -23.3, 70, 'barrel-8d63c4'))):
    o = prop(a, 'PF_WHFront_%d_%s' % (k, a.split('-')[0]), x, y, rz=rz, rules=R_BARREL, default=M_SACK if 'sack' in a else M_CRATE, z=pave_z)
    if k == 1: o.location.z += 0.8; o.rotation_euler.z += 0.3          # stacked askew
# tavern front
for k, (x, y, a) in enumerate(((-17.8, -25.6, 'barrel-8d63c4'), (-17.1, -25.2, 'barrel-8d63c4'), (-10.4, -26.0, 'barrel-aadc94'))):
    prop(a, 'PF_TavernBarrel_%d' % k, x, y, rz=random.uniform(0, 90), rules=R_BARREL, z=pave_z)
prop('wooden-bench-661da4', 'PF_TavernBench', -13.2, -25.6, rz=180 + 3, rules=[(is_dark, M_IRON)], default=M_TIMBER, z=pave_z)
prop('firewood-stack-810f49', 'PF_TavernFirewood', -9.1, -31.0, rz=90 + 4, default=M_WOOD, s=1.1)
# chandlery stock spilling onto the plaza edge
for k, (x, y, a, rz) in enumerate(((-4.3, -33.2, 'barrel-aadc94', 0), (-3.4, -33.4, 'barrel-8d63c4', 30), (3.8, -33.1, 'cargo-crate-9afc44', 12),
                                   (3.9, -33.15, 'cargo-crate-9afc44', -10), (2.8, -32.9, 'cargo-sack-3cd3ab', 0))):
    o = prop(a, 'PF_ChandStock_%d' % k, x, y, rz=rz, rules=R_BARREL, default=M_SACK if 'sack' in a else M_CRATE, z=pave_z)
    if k == 3: o.location.z += 0.78
bu = prop('dive-marker-buoy-21beb7', 'PF_ChandBuoy_Leaning', 1.9, -33.25, ry=14, s=0.55, rules=[(lambda c, p: c[0] > 0.6, M_BUOY)], default=M_IRON, z=pave_z, smooth=True)
prop('admiralty-anchor-bd6882', 'PF_PlazaAnchor', -5.6, -26.8, rz=35, ry=8, s=1.1, rules=[], default=M_IRON, z=pave_z, cap=900)
prop('public-notice-board-d21c89', 'PF_PlazaNoticeBoard', 5.8, -33.0, rz=180 - 8, rules=[(lambda c, p: c[0] > 0.6, M_PAPER)], default=M_TIMBER, z=pave_z)
prop('wooden-bench-02e2c8', 'PF_SeaWallBench', -6.2, -18.6, rz=180 + 2, default=M_TIMBER, z=pave_z)
prop('drying-net-rack-93ec3b', 'PF_QuayNetRack_W', -30.5, -19.6, rz=4, rules=[(lambda c, p: c[0] > 0.45, M_NET)], default=M_WOOD, sub=2, disp=0.04, z=pave_z)
prop('drying-net-rack-93ec3b', 'PF_QuayNetRack_W2', -41.5, -20.2, rz=-80, rules=[(lambda c, p: c[0] > 0.45, M_NET)], default=M_WOOD, sub=2, disp=0.04)
for k, (x, y, rz) in enumerate(((3.9, -19.3, 10), (4.6, -19.6, -25))):
    prop('cargo-crate-9afc44', 'PF_PierHeadCrate_%d' % k, x, y, rz=rz, z=pave_z)
prop('sidewalk-cellar-hatch-c717a8', 'PF_AlleyCellarHatch', -19.8, -29.5, rz=90, default=M_IRON, sub=0, disp=0)
prop('wheelbarrow-0f8406', 'PF_AlleyWheelbarrow', -19.6, -33.4, rz=200, rules=[(is_dark, M_IRON)], default=M_WOOD)
prop('water-trough-df3ced', 'PF_RainTrough', -21.6, -26.6, rz=0, default=M_WOOD, rules=[(is_blueglass, M_DEADGLASS)])
prop('stone-water-trough-aeabaa', 'PF_StoneTrough', 16.4, -25.4, rz=180, default=M_STONE, z=pave_z)
prop('timber-crate-ba0739', 'PF_BoathouseCrate', -39.0, -17.2, rz=12)
prop('cargo-sack-3cd3ab', 'PF_BoathouseSack', -38.4, -17.0, rz=-30, default=M_SACK)
# shingle-beach nook (east): nets, driftwood, bench, dead tree, bottle, grass
for k, (x, y, rz) in enumerate(((22.0, -22.5, 15), (37.0, -24.0, -10))):
    prop('drying-net-rack-93ec3b', 'PF_BeachNetRack_%d' % k, x, y, rz=rz, ry=random.uniform(-4, 4), rules=[(lambda c, p: c[0] > 0.45, M_NET)], default=M_WOOD, sub=2, disp=0.05)
cn = prop('camouflage-net-canopy-ce6249', 'PF_HungNet_Beach', 29.6, -31.0, rz=8, s=(1.0, 1.0, 0.9), rules=[(lambda c, p: max(c) > 0.25, M_WOOD)], default=M_NET, sub=1, disp=0.06, cap=1200)
cn2 = prop('camouflage-net-canopy-ce6249', 'PF_HungNet_Quay', -39.6, -23.0, rz=-5, s=(0.8, 0.8, 0.95), rules=[(lambda c, p: max(c) > 0.25, M_WOOD)], default=M_NET, sub=1, disp=0.06, cap=1200)
for k, (x, y, rz, a) in enumerate(((21.0, -17.6, 30, 'driftwood-log-90340b'), (35.0, -18.6, -50, 'driftwood-log-90340b'), (40.5, -21.0, 80, 'driftwood-log-90340b'), (24.5, -29.0, 5, 'fallen-log-1685fb'))):
    prop(a, 'PF_Beach_%d_%s' % (k, a.split('-')[0]), x, y, rz=rz, rx=random.uniform(-6, 6), default=M_WOOD, s=1.2 if k == 3 else 1.0)
for k, (x, y) in enumerate(((24.0, -32.5), (30.0, -33.0))):
    sb = pf('sand-terrain-blob-f6255a', 'PF_ShingleBank_%d' % k, C_GROUND)
    sb.data.transform(Matrix.Diagonal((0.9, 0.7, 1.4, 1))); weather(sb, subdiv=1, disp=0.12, disp_size=0.8, seed=k)
    assign_by_colour(sb, [], G.pf_mat('GH_Shingle', sat=0.06, val=0.42, tint=(0.9, 0.92, 0.95), rough=0.75, grime=0.5, grime_scale=4.0, wet=0.3, bump=0.6))
    place(sb, (x, y, 0), rz=random.uniform(0, 360), rx=-5.5); ground(sb, H(x, y) - 0.12); decimate(sb, 500)
prop('wooden-bench-02e2c8', 'PF_BeachBench', 36.5, -30.6, rz=180 - 10, default=M_TIMBER)
prop('dead-tree-6795fa', 'PF_BeachDeadTree', 41.5, -31.5, rz=40, ry=-5, default=M_WOOD, s=1.3, sub=1, disp=0.04, cap=900)
prop('dead-tree-6795fa', 'PF_CliffDeadTree', 6.0, -53.5, rz=-70, ry=6, default=M_WOOD, s=1.5, sub=1, disp=0.05, cap=900)
prop('bottle-ca0f79', 'PF_MessageBottle_Beach', 25.4, -18.7, rz=-20, rx=90, rules=[(lambda c, p: c[0] > 0.7, M_PAPER)], default=M_BOTTLE, sub=1, disp=0)
prop('log-plank-bridge-a5f74f', 'PF_BeachStepBridge', BEACH_X + 2.1, -33.0, rz=0, ry=-3, default=M_TIMBER)
for k in range(5):                                    # boardwalk planks from the step bridge to the net sheds
    x = 22.2 + 2.0 * k; y = -31.6 + 0.9 * k
    prop('boardwalk-plank-tile-678e52', 'PF_BeachBoardwalk_%d' % k, x, y, rz=random.uniform(-6, 6), rx=-5.5, default=M_TIMBER, sub=0, disp=0, z=H(x, y) + 0.02)
prop('boardwalk-railing-run-4851f1', 'PF_BeachRail', 24.2, -32.6, rz=180 + 8, default=M_WOOD, z=H(24.2, -32.6) - 0.0 + 0.0, sub=0, disp=0)
for k, (x, y, a) in enumerate(((19.3, -34.6, 'beach-grass-tuft-0e699f'), (21.6, -33.9, 'beach-grass-tuft-0e699f'), (27.0, -33.9, 'beach-grass-tuft-0e699f'),
                               (33.0, -33.2, 'cattail-reed-6abbb3'), (34.0, -32.8, 'cattail-reed-6abbb3'), (39.0, -29.0, 'beach-grass-tuft-0e699f'),
                               (-40.0, -26.3, 'beach-grass-tuft-0e699f'), (-44.5, -25.2, 'cattail-reed-6abbb3'), (-35.0, -35.0, 'beach-grass-tuft-0e699f'),
                               (2.0, -51.5, 'beach-grass-tuft-0e699f'), (-12.0, -52.0, 'beach-grass-tuft-0e699f'), (12.0, -52.5, 'beach-grass-tuft-0e699f'))):
    prop(a, 'PF_Grass_%d' % k, x, y, rz=random.uniform(0, 360), s=random.uniform(1.0, 1.6), default=M_GREYGREEN, sub=0, disp=0, cap=500)
for k, (x, y, rz) in enumerate(((-33.6, -26.2, 0), (-20.3, -35.5, 90), (-9.7, -30.5, 90), (5.2, -34.3, 0), (BEACH_X - 0.3, -27.5, 90), (-45.0, -16.8, 0), (-6.6, -13.2, 0))):
    prop('moss-patch-3ecaf4', 'PF_Moss_%d' % k, x, y, rz=rz + random.uniform(-20, 20), s=1.5, default=M_GREYGREEN, sub=0, disp=0,
         z=(-0.32 * 6 - 0.03) if k == 6 else None)
# floating buoys (Coral Reef dive marker, as v2)
for k, (x, y) in enumerate(((24.0, -7.0), (-31.0, -6.0), (-50.0, -12.0))):
    b = pf('dive-marker-buoy-21beb7', 'PF_HarbourBuoy_%d' % k, C_PROP); weather(b, subdiv=1, disp=0.01, disp_size=0.1, seed=k)
    for p in b.data.polygons: p.use_smooth = True
    assign_by_colour(b, [(lambda c, p: c[0] > 0.6, M_BUOY)], M_IRON)
    place(b, (x, y, -1.7 - 2.9 * 1.3 * 0.83), s=1.3, rx=random.uniform(-6, 6), ry=random.uniform(-6, 6)); decimate(b, 700)
# cliff-top lookout: low stone wall, flagpole with a tattered dark flag, bench facing the sea
for k in range(5):
    x = -3.0 + 4.1 * k; y = ycliff(x) - 4.6
    prop('stone-fence-panel-56d138', 'PF_CliffWall_%d' % k, x, y, rz=180 + random.uniform(-6, 6), ry=random.uniform(-3, 3), default=M_STONE, sub=1, disp=0.04)
prop('wooden-bench-02e2c8', 'PF_LookoutBench', 0.8, -52.6, rz=180 + 5, default=M_TIMBER)
prop('jolly-roger-pole-803c5a', 'PF_LookoutFlagpole', 4.2, -52.2, rz=200, rules=[(lambda c, p: max(c) < 0.06, M_FLAG)], default=M_WOOD, sub=1, disp=0.02)

# ------------------------------------------------------------------ LAMPS: all UNLIT (glass -> dead dark glass, no emission, no lights)
def lamp(asset, name, x, y, rz, s=1.0, z=None, glass=lambda c, p: max(c) > 0.42 and p.z > 1.0):
    o = pf(asset, name, C_LAMP)
    if s != 1.0: o.data.transform(Matrix.Scale(s, 4))
    weather(o, subdiv=1, disp=0.012, disp_size=0.2, seed=int(x * 5 + y))
    deform(o, 'BEND', angle=math.radians(random.uniform(-6, 6)), axis='X')
    assign_by_colour(o, [(glass, M_DEADGLASS), (is_dark, M_IRON)], M_WOOD)
    place(o, (x, y, 0), rz=rz, ry=random.uniform(-3, 3)); ground(o, (H(x, y) + 0.005) if z is None else z)
    decimate(o, 900); return o
for k, x in enumerate((-30.0, -21.6, -6.4, 9.0, 17.0)):
    lamp('lamp-post-c9e409', 'PF_StreetLamp_%d' % k, x, -25.3, 180, s=1.4, z=pave_z)
for k, x in enumerate((-2.7, 2.7)):
    lamp('dock-lantern-post-5e58a4', 'PF_PierHeadLamp_Dead_%d' % k, x, -18.1, -90 if x > 0 else 90, z=pave_z, glass=lambda c, p: c[0] > 0.6 and c[2] < 0.15)
for k, (x, y, rz) in enumerate(((-12.8, -42.3, 0), (21.2, -31.9, 180), (-37.6, -17.3, 180))):
    lamp('lantern-post-f47665', 'PF_LanternPost_Dead_%d' % k, x, y, rz)
for k, (x, y) in enumerate(((-5.4, -51.3), (8.8, -51.0))):
    lamp('blackout-lamp-post-3af3ca', 'PF_CliffLamp_Dead_%d' % k, x, y, 180, glass=lambda c, p: min(c) > 0.5)

# ------------------------------------------------------------------ TELEPHONE LINE: Polyfork timber poles from the cliff top down to the pier head
poles = []
for k, (x, y, rz) in enumerate(((-9.0, -53.0, 90), (-3.0, -40.6, 90), (-4.4, -18.9, 90))):
    o = pf('timber-utility-pole-a93693', 'PF_TelephonePole_%d' % k, C_PROP)
    weather(o, subdiv=1, disp=0.03, disp_size=0.3, seed=k)
    deform(o, 'BEND', angle=math.radians(random.uniform(-4, 4)), axis='Y')
    assign_by_colour(o, [(is_dark, M_IRONF), (is_bright, M_DEADGLASS)], M_WOOD)
    place(o, (x, y, 0), rz=rz, ry=random.uniform(-3, 3)); ground(o, H(x, y) - 0.4 if k != 2 else pave_z - 0.4)
    decimate(o, 900); poles.append(o)
bpy.context.view_layer.update()
def pole_top(o):
    vs = [o.matrix_world @ v.co for v in o.data.vertices]; zt = max(v.z for v in vs)
    top = [v for v in vs if v.z > zt - 0.6]; return sum(top, Vector()) / len(top)
for k in range(len(poles) - 1):
    a, b = pole_top(poles[k]), pole_top(poles[k + 1])
    for off in (-0.45, 0.45):
        G.wire('EXP_PhoneWire_%d' % k, a + Vector((off, 0, -0.3)), b + Vector((off, 0, -0.3)), 0.9, M_IRONF, C_PROP)

# ------------------------------------------------------------------ hide new stuff from volume scatter like v2 did, tidy names
for o in EXP.all_objects:
    if o.type == 'MESH':
        o.data.name = o.name if o.data.users == 1 else o.data.name
for m in list(bpy.data.meshes):
    if m.name.startswith('PFMASTER_') and m.users == 0: bpy.data.meshes.remove(m)

# ------------------------------------------------------------------ PREVIEW CAMERAS (not exported)
def cam(name, loc, aim, lens):
    cd = bpy.data.cameras.new(name); cd.lens = lens; cd.clip_end = 400; cd.sensor_width = 36
    o = bpy.data.objects.new(name, cd); C_CAM.objects.link(o); o.location = loc
    d = (Vector(aim) - Vector(loc)); o.rotation_euler = d.to_track_quat('-Z', 'Y').to_euler(); return o
cam('PreviewCam_Wide', (32.0, 26.0, 20.0), (-6.0, -24.0, 2.0), 22)
cam('PreviewCam_Street', (5.5, -19.2, 1.65), (-13.0, -36.0, 4.2), 24)
cam('PreviewCam_Water', (38.0, -2.0, 1.9), (2.0, -27.0, 4.0), 26)

# ------------------------------------------------------------------ report + save
rig = bpy.data.objects.get('Human.rig')
if rig: print('WATCHER at f1', tuple(round(c, 2) for c in rig.matrix_world.translation))
tot = 0; per = {}
for o in EXP.all_objects:
    t = G.tris(o); tot += t; k = o.users_collection[0].name; per[k] = per.get(k, 0) + t
print('EXP TRIS total', tot, per)
json.dump({k: v for k, v in sorted(G.SOURCES.items())}, open(os.path.join(G.HERE, '..', 'work', 'sources_used_v3.json'), 'w'), indent=1)
lights_warm = [l.name for l in bpy.data.lights if l.color[0] > l.color[2] + 0.2 and any(o.data == l for o in bpy.data.objects)]
print('WARM LIGHTS', lights_warm)
try: bpy.ops.file.pack_all()
except Exception as ex: print('pack failed', ex)
sc.render.filepath = '//work/frames_v3/f_'
bpy.ops.wm.save_as_mainfile(filepath=OUT, compress=True)
print('SAVED', OUT)
