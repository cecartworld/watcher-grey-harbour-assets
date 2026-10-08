"""
Grey Harbour v4, step 3: a NEW old telephone booth half-sunk in the shingle beach, with a dead tree growing through it
(limbs through the roof and out of the broken panes, roots spilling from the base). The v2 vine-covered booth on the pier
is NOT touched: its mesh is COPIED (CEC's own model), then the copy is weathered, tilted, sunk and broken.
Kitbash: CEC's v2 booth (copy) + Polyfork Dead Tree (dead-tree-6795fa) + Log Stump (log-stump-1d65a5, root flare)
+ Sand Terrain Blob (sand-terrain-blob-f6255a, shingle heaped round the base) + procedural limbs/roots (curves -> mesh).
No light is added (unlit, cold). Run: blender -b harbour-world-v4.blend -t 2 -P scripts/v4_step3_beach_booth.py
"""
import bpy, bmesh, sys, os, math, random, json
from mathutils import Vector, Matrix, Euler, noise
from mathutils.bvhtree import BVHTree
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gh_lib as G
random.seed(4041)
OBJ = bpy.data.objects; MAT = bpy.data.materials
C = bpy.data.collections['V4_BeachBooth']; C_COL = bpy.data.collections['V4_Colliders']
for o in list(C.objects): bpy.data.objects.remove(o, do_unlink=True)          # idempotent re-run
for o in list(C_COL.objects):
    if 'BeachBooth' in o.name: bpy.data.objects.remove(o, do_unlink=True)
SITE = Vector((39.7, -25.3, 0.0))       # shingle between the east net rack, the boulders and the beach dead tree (outside the reserved waterline spot)

land = OBJ['EXP_Land']; dg = bpy.context.evaluated_depsgraph_get()
lme = land.evaluated_get(dg).to_mesh(); lme.transform(land.matrix_world)
LB = BVHTree.FromPolygons([v.co.copy() for v in lme.vertices], [tuple(p.vertices) for p in lme.polygons]); land.evaluated_get(dg).to_mesh_clear()
def gz(x, y):
    h = LB.ray_cast(Vector((x, y, 30)), Vector((0, 0, -1)), 60)
    return h[0].z if h[0] else 0.0
SITE.z = gz(SITE.x, SITE.y); print('SITE ground z', round(SITE.z, 3))

# ------------------------------------------------------------------ materials (cold, weathered, never emissive)
M_WOOD = G.flat_mat('GH_V4_BoothWoodDrowned', (0.2, 0.215, 0.23), rough=0.9, bump=0.6)
M_PAINT = G.flat_mat('GH_V4_BoothPaintFaded', (0.34, 0.36, 0.38), rough=0.85, bump=0.3)
M_SIGN = G.flat_mat('GH_V4_BoothSignboard', (0.17, 0.18, 0.19), rough=0.85, bump=0.3)
M_GLASS = MAT['GH_DeadGlass']; M_IRON = MAT['GH_IronStraps']
M_BARK = G.pf_mat('GH_V4_DeadBark', sat=0.08, val=0.42, tint=(0.88, 0.92, 0.97), rough=0.9, grime=0.6, base_dark=0.6, zspan=3.0, wet=0.3, bump=0.6)
M_ROOT = G.pf_mat('GH_V4_WetRoot', sat=0.08, val=0.3, tint=(0.86, 0.9, 0.95), rough=0.6, grime=0.5, base_dark=0.4, zspan=1.0, wet=0.4, bump=0.5)
M_SHINGLE = MAT['GH_Shingle']
REMAP = {'GH_BoothWood': M_WOOD, 'GH_BoothGlass': M_GLASS, 'GH_StencilPaint': M_PAINT, 'GH_SignBoard': M_SIGN, 'GH_IronStraps': M_IRON}

# ------------------------------------------------------------------ 1. the booth: a copy of v2's, weathered, broken, tilted, sunk
src = OBJ['TelephoneBooth']
me = src.data.copy(); me.name = 'V4_BeachBooth_Box'
me.transform(src.matrix_world)
vs = [v.co for v in me.vertices]
cx = sum(v.x for v in vs) / len(vs); cy = sum(v.y for v in vs) / len(vs); z0 = min(v.z for v in vs); z1 = max(v.z for v in vs)
me.transform(Matrix.Translation((-cx, -cy, -z0)))
BH = z1 - z0
booth = bpy.data.objects.new('V4_BeachBooth_Box', me); C.objects.link(booth)
booth['source'] = 'copy of the v2 TelephoneBooth mesh (CEC, harbour-set-v2.blend), weathered/broken in v4'
for i, m in enumerate(me.materials):
    if m and m.name in REMAP: me.materials[i] = REMAP[m.name]
gi = [i for i, m in enumerate(me.materials) if m == M_GLASS]
bm = bmesh.new(); bm.from_mesh(me)
glass = [f for f in bm.faces if f.material_index in gi]
broke = [f for f in glass if random.random() < 0.7]                    # most panes knocked out
bmesh.ops.delete(bm, geom=broke, context='FACES')
bm.to_mesh(me); bm.free()
G.weather(booth, subdiv=0, disp=0.025, disp_size=0.35, seed=77)
G.deform(booth, 'TWIST', angle=math.radians(-4), axis='Z')
me = booth.data                                                        # (weather/deform replaced the mesh datablock)
for v in me.vertices:                                                  # warped boards: lean sags at the top
    v.co.x += 0.05 * (v.co.z / BH) ** 2
TILT = Euler((math.radians(9), math.radians(-6), math.radians(28)))
SINK = 0.85                                                            # sunk ~0.85 m into the shingle (of ~2.8 m)
booth.matrix_world = Matrix.Translation(SITE + Vector((0, 0, -SINK))) @ TILT.to_matrix().to_4x4()
G.bake_xform(booth); me = booth.data
bpy.context.view_layer.update()
up = TILT.to_matrix() @ Vector((0, 0, 1))
floor_c = SITE + Vector((0, 0, -SINK)) + up * 0.15
roof_c = SITE + Vector((0, 0, -SINK)) + up * BH
# roof hole where the trunk breaks out (jagged: random radius per face)
bm = bmesh.new(); bm.from_mesh(me)
hole = [f for f in bm.faces if (f.calc_center_median() - roof_c).length < 0.33 + 0.12 * random.random() and f.calc_center_median().z > roof_c.z - 0.35]
bmesh.ops.delete(bm, geom=hole, context='FACES'); bm.to_mesh(me); bm.free()
print('BOOTH tris', G.tris(booth), 'glass faces knocked out', len(broke), 'roof faces holed', len(hole))

# ------------------------------------------------------------------ 2. Polyfork dead tree, rooted on the booth floor, crown out of the roof
tree = G.pf('dead-tree-6795fa', 'V4_BeachBooth_Tree', C)
G.weather(tree, subdiv=1, disp=0.05, disp_size=0.4, seed=78)
G.assign_by_colour(tree, [], M_BARK)
tree.matrix_world = Matrix.Translation(floor_c) @ (Euler((math.radians(4), math.radians(-9), math.radians(140))).to_matrix().to_4x4()) @ Matrix.Scale(1.15, 4)
G.bake_xform(tree); G.decimate(tree, 1600)
print('TREE tris', G.tris(tree))

# ------------------------------------------------------------------ 3. procedural limbs (out of the broken panes) and roots
def bark_col(p, poly):
    g = 0.5 + 0.5 * G.fbm(p.x * 2.0, p.y * 2.0, p.z * 2.0, 2)
    return (0.42 + 0.12 * g, 0.43 + 0.12 * g, 0.44 + 0.12 * g)
def limb(name, pts, r0, r1, mat, res=1):
    cu = bpy.data.curves.new(name, 'CURVE'); cu.dimensions = '3D'; cu.bevel_depth = 1.0; cu.bevel_resolution = res; cu.use_fill_caps = True
    sp = cu.splines.new('POLY'); sp.points.add(len(pts) - 1)
    for i, p in enumerate(pts):
        t = i / (len(pts) - 1); sp.points[i].co = (*p, 1); sp.points[i].radius = r0 * (1 - t) + r1 * t
    o = bpy.data.objects.new(name, cu); C.objects.link(o)
    dg = bpy.context.evaluated_depsgraph_get(); m2 = bpy.data.meshes.new_from_object(o.evaluated_get(dg))
    bpy.data.objects.remove(o); bpy.data.curves.remove(cu)
    o = bpy.data.objects.new(name, m2); C.objects.link(o); m2.materials.append(mat)
    G.add_vcol(o, bark_col); o['source'] = 'hand-built in Blender (procedural limb/root)'
    return o
def grow(start, d, length, n, bend, rise, wob=0.25):
    pts = [Vector(start)]; d = Vector(d).normalized(); step = length / n
    for i in range(n):
        d = (d + Vector((random.uniform(-wob, wob), random.uniform(-wob, wob), rise + random.uniform(-0.1, 0.1))) + bend).normalized()
        pts.append(pts[-1] + d * step)
    return pts
limbs = []
R = TILT.to_matrix()
for k, (side, z) in enumerate(((Vector((1, 0, 0)), 1.35), (Vector((-1, 0, 0)), 1.7), (Vector((0, 1, 0)), 1.15), (Vector((0, -1, 0)), 1.9))):
    out = R @ side
    st = SITE + Vector((0, 0, -SINK)) + up * z
    pts = [st - out * 0.2] + grow(st + out * 0.25, out + Vector((0, 0, 0.15)), random.uniform(1.6, 2.6), 9, Vector((0, 0, 0.0)), 0.22)
    limbs.append(limb('V4_BeachBooth_Limb_%d' % k, pts, 0.075, 0.012, M_BARK))
    for j in range(2):                                                 # side twigs
        b = pts[random.randint(4, 7)]
        tw = grow(b, out + Vector((random.uniform(-1, 1), random.uniform(-1, 1), 0.6)), random.uniform(0.5, 1.0), 5, Vector((0, 0, 0)), 0.3, 0.4)
        limbs.append(limb('V4_BeachBooth_Twig_%d_%d' % (k, j), tw, 0.025, 0.006, M_BARK, res=0))
for k in range(9):                                                     # roots spilling out over the shingle, then diving in
    a = 2 * math.pi * k / 9 + random.uniform(-0.25, 0.25)
    d = Vector((math.cos(a), math.sin(a), 0))
    p = SITE + Vector((0, 0, -0.1 + random.uniform(-0.1, 0.15))) - d * 0.1
    pts = [p]
    L = random.uniform(1.2, 2.6); n = 10
    for i in range(1, n + 1):
        t = i / n; q = p + d * L * t + Vector((random.uniform(-0.12, 0.12), random.uniform(-0.12, 0.12), 0))
        q.z = gz(q.x, q.y) + 0.06 * math.sin(t * math.pi) * (1 - t) + (0.04 if t < 0.8 else -0.25 * (t - 0.8) / 0.2)
        pts.append(q)
    limbs.append(limb('V4_BeachBooth_Root_%d' % k, pts, 0.09, 0.012, M_ROOT))
# root flare clamped round the door (Polyfork log stump, half buried)
st = G.pf('log-stump-1d65a5', 'V4_BeachBooth_RootFlare', C)
G.weather(st, subdiv=1, disp=0.03, disp_size=0.3, seed=79); G.assign_by_colour(st, [], M_ROOT)
door = SITE + (R @ Vector((0.0, 0.85, 0)))
door.z = gz(door.x, door.y) - 0.28
st.matrix_world = Matrix.Translation(door) @ Euler((math.radians(-14), 0, math.radians(30))).to_matrix().to_4x4() @ Matrix.Diagonal((1.9, 1.5, 1.4, 1))
G.bake_xform(st); G.decimate(st, 900)
# shingle heaped round the sunk base (Polyfork sand blob, from v3's polyfork folder)
for k, (dx, dy, s) in enumerate(((0.3, -0.2, (0.42, 0.42, 0.42)), (-0.6, 0.5, (0.3, 0.32, 0.36)))):
    sb = G.pf('sand-terrain-blob-f6255a', 'V4_BeachBooth_ShingleHeap_%d' % k, C)
    G.assign_by_colour(sb, [], M_SHINGLE)
    p = SITE + Vector((dx, dy, 0)); p.z = gz(p.x, p.y) - 0.16
    sb.matrix_world = Matrix.Translation(p) @ Euler((0, 0, random.uniform(0, 6.28))).to_matrix().to_4x4() @ Matrix.Diagonal((*s, 1))
    G.bake_xform(sb); G.decimate(sb, 500)
# glass shards in the shingle
for k in range(6):
    p = SITE + Vector((random.uniform(-1.2, 1.2), random.uniform(-1.2, 1.2), 0)); p.z = gz(p.x, p.y) + 0.01
    sh = G.box('V4_BeachBooth_Shard_%d' % k, (random.uniform(0.06, 0.16), random.uniform(0.04, 0.1), 0.006), p, M_GLASS, C,
               rot=(random.uniform(-0.3, 0.3), random.uniform(-0.3, 0.3), random.uniform(0, 6.28)))
    sh['source'] = 'hand-built in Blender'
# dead vines trailing from the roof edge (cold, leafless; the green-leaved vines stay the v2 booth's)
for k in range(5):
    a = random.uniform(0, 6.28); top = roof_c + R @ Vector((0.55 * math.cos(a), 0.55 * math.sin(a), -0.05))
    pts = [top + Vector((random.uniform(-0.05, 0.05), random.uniform(-0.05, 0.05), -i * 0.25)) for i in range(int(random.uniform(4, 9)))]
    limbs.append(limb('V4_BeachBooth_DeadVine_%d' % k, pts, 0.012, 0.006, M_BARK, res=0))

objs = [o for o in C.objects if o.type == 'MESH']
for o in objs:
    if 'polyfork_id' not in o and 'source' not in o: o['source'] = 'hand-built in Blender'
tot = sum(G.tris(o) for o in objs)
print('BEACHBOOTH objects', len(objs), 'tris', tot)

# ------------------------------------------------------------------ colliders: booth box + trunk column
CM = MAT['GH_V4_Collider']
def colbox(name, c, size, rot):
    o = G.box('COL_' + name + '-convcolonly', size, c, CM, C_COL, rot=rot); o.display_type = 'WIRE'; o.hide_render = True
    o['collider'] = 'convcolonly'; o['source'] = 'v4 collider (hand-built, Blender)'; o.data.name = 'COL_' + name
colbox('BeachBooth', SITE + Vector((0, 0, 0.5)), (1.5, 1.3, 2.2), TILT)

# ------------------------------------------------------------------ preview camera (not exported)
cc = bpy.data.collections['EXP_PreviewCams']
for n in ('PreviewCam_BeachBooth',):
    if n in OBJ: bpy.data.objects.remove(OBJ[n], do_unlink=True)
cd = bpy.data.cameras.new('PreviewCam_BeachBooth'); cd.lens = 28; cd.clip_end = 400
cam = bpy.data.objects.new('PreviewCam_BeachBooth', cd); cc.objects.link(cam)
cam.location = SITE + Vector((3.4, 4.6, 0.0)); cam.location.z = gz(cam.location.x, cam.location.y) + 1.55
aim = SITE + Vector((0, 0, 1.6))
cam.rotation_euler = (aim - cam.location).to_track_quat('-Z', 'Y').to_euler()

json.dump(dict(site=list(SITE), sink=SINK, tilt_deg=[round(math.degrees(a), 1) for a in TILT], tris=tot,
               objects={o.name: G.tris(o) for o in objs}), open(os.path.join(os.path.dirname(bpy.data.filepath), 'work', 'booth_step3.json'), 'w'), indent=1)
bpy.ops.wm.save_mainfile(compress=True)
print('SAVED', bpy.data.filepath)
