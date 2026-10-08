"""
Grey Harbour v4, step 1: open harbour-world-v3.blend (READ-ONLY, never saved over), set up the v4 collections and add
simple low-poly COLLISION geometry for the walkable world, then SAVE AS harbour-world-v4.blend.

Godot import convention (Godot 4 scene importer node-name suffixes, works for glTF):
  <name>-colonly      -> StaticBody3D + ConcavePolygonShape3D (trimesh), the mesh itself is dropped   (ground / beach)
  <name>-convcolonly  -> StaticBody3D + ConvexPolygonShape3D, mesh dropped                             (boxes / ramps)
The exporter prefixes 'GH_', so a node arrives as e.g. 'GH_COL_SeaWall_W-convcolonly'.
The PIER DECK is NOT here on purpose: godot-pier/scripts/main.gd already builds its deck, rail and end boxes.

Run: blender -b ../world-expansion/harbour-world-v3.blend -t 2 -P scripts/v4_step1_colliders.py -- <abs path harbour-world-v4.blend>
"""
import bpy, bmesh, sys, os, math, json
from mathutils import Vector, Matrix
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gh_lib as G

OUT = os.path.abspath(sys.argv[sys.argv.index('--') + 1])
assert 'world-expansion-v4' in OUT and OUT.endswith('.blend'), 'refusing to write outside world-expansion-v4'
sc = bpy.context.scene; sc.frame_set(1)
OBJ = bpy.data.objects

# ------------------------------------------------------------------ v4 collections
V4 = G.coll('V4')                                  # everything new in v4 that belongs to the WORLD (exported)
C_COL = G.coll('V4_Colliders', V4)
C_COL.hide_render = True                           # never rendered; exported to the GLB
G.coll('V4_Fronts', V4); G.coll('V4_Paving', V4); G.coll('V4_BeachBooth', V4)
G.coll('V4_Townsfolk')                             # NOT under V4: the extras are separate GLBs, not part of the world GLB
G.coll('V4_Waypoints')                             # empties + path curves (never exported in the world GLB)
RET = G.coll('V4_Retired'); RET.hide_render = True  # v3 parts replaced in v4 (moved here, never exported)

M_COL = bpy.data.materials.get('GH_V4_Collider') or G.flat_mat('GH_V4_Collider', (0.9, 0.2, 0.9), bump=0)
M_COL.diffuse_color = (1.0, 0.2, 1.0, 0.35)

def wbb(o):
    ws = [o.matrix_world @ Vector(c) for c in o.bound_box]
    return Vector([min(w[i] for w in ws) for i in range(3)]), Vector([max(w[i] for w in ws) for i in range(3)])

def mesh_obj(name, verts, faces, suffix='-convcolonly'):
    me = bpy.data.meshes.new('COL_' + name); me.from_pydata([tuple(v) for v in verts], [], faces); me.update()
    me.materials.append(M_COL)
    o = bpy.data.objects.new('COL_' + name + suffix, me); C_COL.objects.link(o)
    o.display_type = 'WIRE'; o.hide_render = True
    o['collider'] = suffix.strip('-'); o['source'] = 'v4 collider (hand-built, Blender)'
    return o

BOXF = [(0, 1, 2, 3), (4, 7, 6, 5), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)]
def box(name, mn, mx, shrink_xy=0.0):
    mn = Vector(mn); mx = Vector(mx)
    c = (mn + mx) / 2; h = (mx - mn) / 2
    h.x = max(0.03, h.x * (1 - shrink_xy)); h.y = max(0.03, h.y * (1 - shrink_xy))
    mn, mx = c - h, c + h
    v = [(mn.x, mn.y, mn.z), (mx.x, mn.y, mn.z), (mx.x, mx.y, mn.z), (mn.x, mx.y, mn.z),
         (mn.x, mn.y, mx.z), (mx.x, mn.y, mx.z), (mx.x, mx.y, mx.z), (mn.x, mx.y, mx.z)]
    return mesh_obj(name, v, BOXF)

def slab(name, a, b, half_w, axis_w, thick=0.25):
    """a sloped slab (ramp) whose TOP surface runs from point a to point b; half_w across, along world axis_w ('x' or 'y')."""
    a = Vector(a); b = Vector(b)
    side = Vector((1, 0, 0)) if axis_w == 'x' else Vector((0, 1, 0))
    d = Vector((0, 0, -thick))
    v = [a - side * half_w, b - side * half_w, b + side * half_w, a + side * half_w]
    v = v + [p + d for p in v]
    return mesh_obj(name, v, [(0, 1, 2, 3), (4, 7, 6, 5), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)])

made = []
# ------------------------------------------------------------------ 1. GROUND: the v3 heightfield, simplified (trimesh)
land = OBJ['EXP_Land']
me = land.data.copy(); me.name = 'COL_Land'
o = bpy.data.objects.new('COL_Land-colonly', me); C_COL.objects.link(o); o.matrix_world = land.matrix_world.copy()
me.materials.clear(); me.materials.append(M_COL)
for a in list(me.color_attributes): me.color_attributes.remove(a)
m = o.modifiers.new('Dis', 'DECIMATE'); m.decimate_type = 'DISSOLVE'; m.angle_limit = math.radians(3.0)
G.apply_mods(o)
m = o.modifiers.new('Tri', 'TRIANGULATE'); G.apply_mods(o)
if G.tris(o) > 3500:
    m = o.modifiers.new('Dec', 'DECIMATE'); m.ratio = 3500 / G.tris(o); G.apply_mods(o)
o.display_type = 'WIRE'; o.hide_render = True; o['collider'] = 'colonly'; o['source'] = 'EXP_Land heightfield, planar-dissolved'
made.append(o)

# ------------------------------------------------------------------ 2. QUAY STREET + PLAZA: flat slabs, top z = 0 (flagstones sit at -0.04..+0.01)
made.append(box('QuayStreet', (-36.5, -25.6, -0.6), (18.45, -16.0, 0.0)))
made.append(box('Plaza', (-6.2, -34.0, -0.6), (6.2, -25.5, 0.0)))
made.append(box('PierJoint', (-2.2, -17.7, -0.6), (2.2, -15.9, 0.0)))   # the pier-to-quay joint flags

# ------------------------------------------------------------------ 3. SEA WALL: one box per run (+ the beach retaining wall)
runs = {}
for ob in OBJ:
    n = ob.name
    if n.startswith('PF_SeaWall_') and not n.startswith('PF_SeaWallBench'):
        key = n.split('_')[2]; runs.setdefault(key, []).append(ob)
    elif n.startswith('PF_BeachRetainingWall_'):
        runs.setdefault('BeachRetaining', []).append(ob)
for key, obs in sorted(runs.items()):
    mn = Vector((1e9,) * 3); mx = Vector((-1e9,) * 3)
    for ob in obs:
        a, b = wbb(ob); mn = Vector(map(min, mn, a)); mx = Vector(map(max, mx, b))
    mx.z = min(mx.z, 0.85)
    made.append(box('SeaWall_%s' % key.replace('-', 'm'), mn, mx))

# water steps: one ramp from the quay edge (y -16, z 0) down to the bottom tread (y -12.69, z -1.92)
made.append(slab('WaterSteps', (-6.6, -16.0, 0.0), (-6.6, -12.69, -1.92), 1.7, 'x'))

# ------------------------------------------------------------------ 4. BUILDINGS as boxes (shells, sheds, kiosk, stall)
BLD = ['PF_WarehouseNo3_Body', 'PF_Tavern_Body', 'PF_Chandlery_Body', 'PF_GreyHarbourTimes_Body', 'PF_BackWarehouse_Body',
       'PF_BaitShed_A', 'PF_BaitShed_B', 'PF_NetShed_A', 'PF_NetShed_B', 'PF_Cottage_Back', 'PF_CoalShed', 'PF_PrivyShed',
       'PF_LookoutShed', 'PF_BureauOfSandKiosk', 'PF_FishStall']
for n in BLD:
    ob = OBJ.get(n)
    if not ob: print('MISSING', n); continue
    a, b = wbb(ob)
    made.append(box(n.replace('PF_', '').replace('_Body', ''), a, b, shrink_xy=0.01))

# boathouse: walkways (top z ~0) and the plank walls as a thin box each side
for ob in OBJ:
    if ob.name.startswith('PF_BoathouseWalk'):
        a, b = wbb(ob); a.z = b.z - 0.4
        made.append(box(ob.name.replace('PF_', '').replace('.', '_').replace('-', 'm'), a, b))

# ------------------------------------------------------------------ 5. CLIFF STAIRS as ramps, landings as boxes
def stair_ramp(ob, k):
    mw = ob.matrix_world; vs = [mw @ v.co for v in ob.data.vertices]
    a, b = wbb(ob)
    ax = 0 if (b.x - a.x) >= (b.y - a.y) else 1
    zlo, zhi = a.z, b.z
    lo = [v for v in vs if v.z < zlo + 0.12 * (zhi - zlo)]; hi = [v for v in vs if v.z > zhi - 0.12 * (zhi - zlo)]
    plo = sum((v[ax] for v in lo), 0.0) / len(lo); phi = sum((v[ax] for v in hi), 0.0) / len(hi)
    end_lo = a[ax] if plo < phi else b[ax]; end_hi = b[ax] if plo < phi else a[ax]
    s = 1.0 if end_hi > end_lo else -1.0
    # stretch 1.2 m past the LOW end only (flush with the floor / landing there) so the slope is ~38 deg (< Godot's 45 deg
    # floor_max_angle); the high end stops exactly at the landing edge, 3 cm proud, so there is no lip to snag on
    p0 = end_lo - s * 1.2; p1 = end_hi
    c = (a + b) / 2; half = ((b.y - a.y) if ax == 0 else (b.x - a.x)) / 2 * 0.95
    A = Vector(c); B = Vector(c); A[ax] = p0; B[ax] = p1; A.z = zlo + 0.0; B.z = zhi + 0.03
    o = slab('CliffStair_%d' % k, A, B, half, 'y' if ax == 0 else 'x')
    print('RAMP', ob.name, 'axis', 'xy'[ax], round(p0, 2), round(zlo, 2), '->', round(p1, 2), round(zhi, 2),
          'slope deg', round(math.degrees(math.atan2(zhi - zlo, abs(p1 - p0))), 1))
    return o
for k, ob in enumerate(sorted([o for o in OBJ if o.name.startswith('PF_CliffStair')], key=lambda o: wbb(o)[0].z)):
    made.append(stair_ramp(ob, k))
for ob in OBJ:
    if ob.name.startswith('PF_StairLanding') and '_Leg' not in ob.name:
        a, b = wbb(ob); a.z = b.z - 0.35
        made.append(box(ob.name.replace('PF_', ''), a, b))
# step bridge from the quay down onto the shingle (a gentle ramp)
sb = OBJ.get('PF_BeachStepBridge')
if sb:
    a, b = wbb(sb)
    made.append(slab('BeachStepBridge', (18.3, (a.y + b.y) / 2, 0.0), (b.x + 0.4, (a.y + b.y) / 2, -0.22), (b.y - a.y) / 2 * 0.9, 'y'))
for ob in OBJ:
    if ob.name.startswith('PF_BeachBoardwalk'):
        a, b = wbb(ob); a.z = b.z - 0.3
        made.append(box(ob.name.replace('PF_', ''), a, b))

# top of the cliff stairs: v3's top landing (z 12) stops ~1 m BELOW the cliff-top ground at its south end (a lip nobody can
# climb). v4 adds three timber treads (visual, V4_Fixes) and a ramp collider from the landing up onto the cliff top.
from mathutils.bvhtree import BVHTree
_land = OBJ['EXP_Land']; _dg = bpy.context.evaluated_depsgraph_get()
_lt = BVHTree.FromObject(_land, _dg); _lmi = _land.matrix_world.inverted()
def land_z(x, y):
    o = _lmi @ Vector((x, y, 60.0)); d = (_lmi.to_3x3() @ Vector((0, 0, -1))).normalized()
    hit = _lt.ray_cast(o, d, 200.0)
    return (_land.matrix_world @ hit[0]).z if hit[0] is not None else None
tl = OBJ.get('PF_StairLanding_Top')
if tl:
    a, b = wbb(tl); cx = (a.x + b.x) / 2; y_end = a.y                        # south end of the landing
    zs = [land_z(x, y_end + dy) for x in (a.x + 0.2, cx, b.x - 0.2) for dy in [i * 0.1 - 1.0 for i in range(21)]]
    z_top = max(z for z in zs if z is not None)                            # highest cliff-top ground near the landing's end
    print('STAIRTOP landing z', round(b.z, 2), 'cliff-top ground max z', round(z_top, 2), 'near y', round(y_end, 2))
    if z_top - b.z > 0.25:
        ya, yb = y_end + 2.6, y_end + 0.3                                  # ramp on the landing, then a flat top over the lip
        made.append(slab('StairTopRamp', (cx, ya, b.z + 0.02), (cx, yb, z_top + 0.05), (b.x - a.x) / 2 * 0.95, 'x'))
        made.append(box('StairTopLip', (a.x + 0.05, y_end - 1.0, z_top - 0.6), (b.x - 0.05, yb, z_top + 0.05)))
        FIX = G.coll('V4_Fixes', V4)
        M_TR = bpy.data.materials.get('GH_V4_StairTread') or G.flat_mat('GH_V4_StairTread', (0.16, 0.17, 0.18), rough=0.9, bump=0.5)
        n = 4; rise = (z_top + 0.05 - b.z) / n; dep = (ya - yb) / n
        for k in range(n):
            y1 = ya - k * dep; y2 = (y1 - dep) if k < n - 1 else y_end - 1.0
            zt = b.z + rise * (k + 1)
            me = bpy.data.meshes.new('V4_StairTopTread_%d' % k)
            v = [(a.x + 0.05, y2, b.z - 0.05), (b.x - 0.05, y2, b.z - 0.05), (b.x - 0.05, y1, b.z - 0.05), (a.x + 0.05, y1, b.z - 0.05),
                 (a.x + 0.05, y2, zt), (b.x - 0.05, y2, zt), (b.x - 0.05, y1, zt), (a.x + 0.05, y1, zt)]
            me.from_pydata(v, [], BOXF); me.update(); me.materials.append(M_TR)
            o = bpy.data.objects.new('V4_StairTopTread_%d' % k, me); FIX.objects.link(o)

# ------------------------------------------------------------------ 6. solid PROPS as boxes (skip grass, moss, nets, signs, wires, boats on water)
PROP_KEYS = ('Bollard', 'Crate', 'Barrel', 'Sack', 'Bench', 'Trough', 'NetRack', 'Anchor', 'NoticeBoard', 'ChandStock', 'WHFront',
             'Wheelbarrow', 'Firewood', 'Lamp', 'LanternPost', 'TelephonePole', 'Boulder', 'driftwood', 'fallen', 'Rowboat_Beached',
             'DeadTree', 'TopBoulder', 'CliffSpire', 'CliffWall', 'TavernSignPost', 'ChandBuoy', 'Flagpole')
for ob in sorted(OBJ, key=lambda o: o.name):
    if ob.type != 'MESH' or not any(c.name.startswith('EXP_') for c in ob.users_collection): continue
    if not any(k in ob.name for k in PROP_KEYS) or ob.name in BLD: continue
    a, b = wbb(ob)
    if (b - a).z < 0.3: continue
    shrink = 0.1
    if any(k in ob.name for k in ('Lamp', 'LanternPost', 'TelephonePole', 'Flagpole', 'DeadTree')):
        # thin posts / trunks: a 0.35 m column at the base centre, not the whole crown
        c = (a + b) / 2; zc = min(b.z, a.z + (3.2 if 'Tree' in ob.name else b.z - a.z))
        vs = [ob.matrix_world @ v.co for v in ob.data.vertices]; base = [v for v in vs if v.z < a.z + 0.5] or vs
        c = sum(base, Vector()) / len(base)
        a = Vector((c.x - 0.2, c.y - 0.2, a.z)); b = Vector((c.x + 0.2, c.y + 0.2, zc)); shrink = 0.0
    made.append(box(ob.name.replace('PF_', '').replace('.', '_').replace('-', 'm'), a, b, shrink_xy=shrink))

tot = sum(G.tris(o) for o in made)
print('COLLIDERS', len(made), 'objects', tot, 'tris')
json.dump(dict(colliders=[dict(name=o.name, tris=G.tris(o), kind=o['collider']) for o in made], total_tris=tot),
          open(os.path.join(os.path.dirname(OUT), 'work', 'colliders_step1.json'), 'w'), indent=1)
bpy.ops.file.pack_all()
bpy.ops.wm.save_as_mainfile(filepath=OUT, compress=True)
print('SAVED', OUT)
