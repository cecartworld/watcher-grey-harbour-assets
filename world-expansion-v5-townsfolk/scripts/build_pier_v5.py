"""Grey Harbour v5 - pier root fix + modular pier kit + spare pier/berth markers + beach-boardwalk ramps.
Run on the READ-ONLY v4 blend; saves a NEW file (v4 is never written):
  blender -b ../world-expansion-v4/harbour-world-v4.blend -t 2 -P scripts/build_pier_v5.py -- <V5>/harbour-world-v5.blend <V5>/piers_berths.json
v2 objects (PierDeck, PierPosts, ...) are not touched: every new piece is a new object in the V5 collections."""
import bpy, sys, os, json, math, random
from mathutils import Vector, Matrix
sys.path.insert(0, os.path.dirname(__file__))
from gh5_lib import MB, coll, mean_colour, tri_count, new_obj

a = sys.argv[sys.argv.index('--') + 1:]
OUT_BLEND, OUT_JSON = a[0], a[1]
sc = bpy.context.scene; dg = bpy.context.evaluated_depsgraph_get()
M = bpy.data.materials
mWood, mPost, mStone, mMoss, mLand, mIron = M['PierWood'], M['PierPost'], M['GH_QuayStone'], M['GH_MossGrass'], M['GH_LandRock'], M['GH_IronStraps']
cStone = mean_colour('GH_QuayStone'); cMoss = mean_colour('GH_MossGrass')
cSeabed = mean_colour('GH_LandRock', pred=lambda c: c.z < -1.0)
cBeach = mean_colour('GH_LandRock', pred=lambda c: 19 < c.x < 33 and -35 < c.y < -25)
cTint = mean_colour('PierWood', attr='plank_tint')
print('COLOURS stone', cStone, 'moss', cMoss, 'seabed', cSeabed, 'beach', cBeach, 'tint', cTint)

# record v2 state so we can prove it is unchanged
V2 = ('PierDeck', 'PierPosts')
def snap(n):
    o = bpy.data.objects[n]
    return dict(loc=list(o.location), rot=list(o.rotation_euler), scale=list(o.scale), verts=len(o.data.vertices), tris=tri_count(o),
                vsum=[round(sum(v.co[i] for v in o.data.vertices), 4) for i in range(3)])
v2_before = {n: snap(n) for n in V2}

V5 = coll('V5'); LIB = coll('V5_PierKit_Library', V5); PIER = coll('V5_Pier', V5); FIX = coll('V5_BeachFixes', V5)
COLS = coll('V5_Colliders', V5); SLOTS = coll('V5_Slots', V5); RET = coll('V5_Retired', V5)

# ---------------------------------------------------------------- the kit (pier runs along local +Y, deck top z = 0)
W = 2.78; HW = W / 2; PX = 1.415; PS = 0.25            # v2 dimensions: deck 2.78 wide, 0.25 posts at x +-1.415, 3 m bents
def kit(name, mb, mats, colours, attr='Color', jit=0.06, kind='', desc=''):
    me = mb.to_mesh(name, mats, colours, attr=attr, jitter=jit)
    o = new_obj(name, me, LIB); o['kit_piece'] = kind; o['kit_desc'] = desc; o['tris'] = tri_count(o)
    return o

# deck section 3 m (14 transverse planks + 3 stringers)
mb = MB(); rnd = random.Random(3)
for i in range(14):
    y0 = i * 3 / 14 + 0.006; y1 = (i + 1) * 3 / 14 - 0.006; e = rnd.uniform(-0.03, 0.03)
    t = tuple(c * rnd.uniform(0.85, 1.12) for c in cTint)
    mb.box((-HW + e, y0, -0.05), (HW + e, y1, rnd.uniform(-0.002, 0.002)), 0, t)
for x in (-1.15, 0.0, 1.15): mb.box((x - 0.07, 0, -0.27), (x + 0.07, 3.0, -0.05), 0, cTint)
K_DECK = kit('KIT_DeckSection_3m', mb, [mWood], [cTint], attr='plank_tint', jit=0.0, kind='deck_section',
             desc='3.0 m x 2.78 m deck, top z 0, origin at landward edge centre; chain along +Y every 3 m')

def bent_frame(mb, with_posts, post_bottom=-4.0):
    if with_posts:
        for s in (-1, 1): mb.box((s*PX - PS/2, -PS/2, post_bottom), (s*PX + PS/2, PS/2, 1.03), 1, None)
    mb.box((-1.58, -0.11, -0.49), (1.58, 0.11, -0.27), 0, cTint)                       # headstock under the stringers
    mb.beam((-1.29, 0.155, -0.62), (1.29, 0.155, -1.50), 0.05, 0.17, 0, cTint, up=(0, 1, 0))   # X-bracing, one board per face
    mb.beam((1.29, -0.155, -0.62), (-1.29, -0.155, -1.50), 0.05, 0.17, 0, cTint, up=(0, 1, 0))
    for s in (-1, 1): mb.box((s*PX - 0.148, -0.148, -1.86), (s*PX + 0.148, 0.148, -1.56), 2, None, open_top=True, open_bottom=True)  # weed band at the waterline
mb = MB(); bent_frame(mb, True)
K_BENT = kit('KIT_PostBent', mb, [mWood, mPost, mMoss], [cTint, None, cMoss], attr='plank_tint', jit=0.0, kind='post_bent',
             desc='2 posts 0.25 sq at x +-1.415 (top +1.03 = rail post, bottom -4.0: cut/sink into the seabed), headstock, X-brace, weed band at the -1.7 waterline; origin deck-top centre')
mb = MB(); bent_frame(mb, False)
K_RETRO = kit('KIT_PostBent_Retrofit', mb, [mWood, mPost, mMoss], [cTint, None, cMoss], attr='plank_tint', jit=0.0, kind='post_bent_retrofit',
              desc='KIT_PostBent without the posts, fitted round the existing v2 posts')

# end cap
mb = MB()
mb.box((-1.45, 0.0, -0.30), (1.45, 0.12, 0.06), 0, cTint)                 # fascia
mb.box((-1.30, -0.20, 0.0), (1.30, -0.02, 0.12), 0, cTint)                # kerb log
mb.box((-PX, -0.06, 0.95), (PX, 0.06, 1.05), 0, cTint); mb.box((-PX, -0.05, 0.50), (PX, 0.05, 0.58), 0, cTint)
for s in (-1, 1):
    mb.cyl((s*0.9, -0.5), 0.11, 0.0, 0.45, 8, 1); mb.cyl((s*0.9, -0.5), 0.14, 0.45, 0.52, 8, 1)
K_END = kit('KIT_EndCap', mb, [mWood, mIron], [cTint, None], attr='plank_tint', jit=0.0, kind='end_cap',
            desc='seaward end: fascia, kerb log, end rail between the last bent posts, 2 iron bollards; origin deck-top centre of the end line')

# wall joint (abutment filling the sea-wall opening, coping flush with the quay, ledger the deck bears on, parapet cheeks)
def wall_joint(mb, half=2.15, depth=1.55):
    rnd = random.Random(7)
    zs = [-2.2, -1.72, -1.24, -0.76, -0.30]
    for i in range(4):
        f = 0.03 + rnd.uniform(-0.015, 0.015)
        mb.box((-half, -depth, zs[i]), (half, f, zs[i+1]), 0, tuple(c * rnd.uniform(0.9, 1.08) for c in cStone))
    mb.box((-half, -0.36, -0.30), (half, 0.0, 0.012), 0, tuple(c * 1.05 for c in cStone))     # coping stones
    for x in (-1.08, 0.0, 1.08): mb.box((x - 0.005, -0.37, 0.0), (x + 0.005, 0.001, 0.0125), 0, tuple(c * 0.6 for c in cStone))
    mb.box((-1.55, 0.03, -0.49), (1.55, 0.23, -0.27), 1, cTint)                               # ledger
    for x in (-1.1, 0.0, 1.1): mb.box((x - 0.03, 0.23, -0.52), (x + 0.03, 0.245, -0.24), 2, None)
    for s in (-1, 1):                                                                          # parapet cheeks
        x0, x1 = sorted((s * 1.45, s * half))
        mb.box((x0, -0.38, 0.0), (x1, 0.03, 0.80), 0, cStone)
        mb.box((x0 - 0.02 * (s < 0), -0.42, 0.80), (x1 + 0.02 * (s > 0), 0.06, 0.88), 0, tuple(c * 1.06 for c in cStone))
mb = MB(); wall_joint(mb)
K_JOINT = kit('KIT_WallJoint', mb, [mStone, mWood, mIron], [cStone, cTint, None], jit=0.0, kind='wall_joint',
              desc='fills a 4.3 m sea-wall opening: 4 stone courses z -2.2..-0.3 (1.55 m deep into the wall), coping top +0.012 flush with the quay, timber ledger under the deck end, parapet cheeks 0.88 high; origin = deck-end line at deck-top level')
# the ledger is wood -> plank_tint is needed for PierWood, stone needs Color: give this mesh both attributes
me = K_JOINT.data; pt = me.color_attributes.new('plank_tint', 'BYTE_COLOR', 'CORNER')
for p in me.polygons:
    for li in p.loop_indices: pt.data[li].color = (*cTint, 1)

# steps (timber flight for a deck that sits lower or higher than the quay / a boat landing)
mb = MB()
for i in range(1, 6):
    mb.box((-0.6, 0.3 * (i - 1) - 0.02, -0.2 * i - 0.05), (0.6, 0.3 * i, -0.2 * i), 0, cTint)
for s in (-1, 1): mb.beam((s * 0.63, -0.05, 0.05), (s * 0.63, 1.55, -1.1), 0.06, 0.25, 0, cTint, up=(0, 0, 1))
K_STEPS = kit('KIT_Steps', mb, [mWood], [cTint], attr='plank_tint', jit=0.0, kind='steps',
              desc='1.2 m wide flight, 5 risers of 0.2 m, going 0.3 m, descending along +Y from z 0 (origin top nosing); use N flights or scale Z for other drops')
for o in LIB.objects:
    o.asset_mark(); o.asset_data.description = o['kit_desc']; o.asset_data.tags.new('grey-harbour-pier-kit')

# ---------------------------------------------------------------- the rebuilt root of the v2 main pier
def inst(master, name, loc, c=PIER):
    o = new_obj(name, master.data, c, loc); o['kit_piece'] = master['kit_piece']; o['kit_master'] = master.name; return o
JX = (-2.16 + 2.126) / 2                                   # centre of the sea-wall opening between PF_SeaWall_-4_0 and PF_SeaWall_2_0
inst(K_JOINT, 'V5_PierMain_WallJoint', (JX, -16.0, 0.0))
for i, y in enumerate(range(-15, 46, 3)): inst(K_RETRO, f'V5_PierMain_Bent_{i:02d}', (0.0, float(y), 0.0))

# seabed: a silt bank at the wall foot round the pier root (breaks the -1.7 waterline, posts stand in it) + a strip under the pier
def smooth(e0, e1, x):
    t = max(0.0, min(1.0, (x - e0) / (e1 - e0))); return t * t * (3 - 2 * t)
def bed_z(x, y):
    d = y + 15.97; ax = abs(x - JX)
    bank = (1 - smooth(0.0, 6.5, d)) * (1 - smooth(3.6, 4.8, ax))
    base = -2.45 - 0.75 * smooth(2.2, 3.2, ax) * smooth(-9.0, -7.0, y)             # off the pier line the bed drops away (berths stay deep)
    n = 0.025 * math.sin(x * 2.1 + y * 0.7) * math.cos(y * 1.3)
    return base + 1.17 * bank + n
def grid(xs, ys):
    import bmesh
    bm = bmesh.new(); vv = {}
    for j, y in enumerate(ys):
        for i, x in enumerate(xs): vv[i, j] = bm.verts.new((x, y, bed_z(x, y)))
    for j in range(len(ys) - 1):
        for i in range(len(xs) - 1): bm.faces.new((vv[i, j], vv[i+1, j], vv[i+1, j+1], vv[i, j+1]))
    return bm
import bmesh
xs = [JX + -6.0 + 0.4 * i for i in range(31)]; ys = [-16.3 + 0.45 * j for j in range(21)]          # bank to y -7.3
bm = grid(xs, ys); bm2 = grid([-3.2 + 0.4 * i for i in range(17)], [-7.3 + 2.0 * j for j in range(28)])  # strip to y 46.7
me = bpy.data.meshes.new('V5_PierSeabed'); bm.to_mesh(me); bm.free()
me2 = bpy.data.meshes.new('tmp'); bm2.to_mesh(me2); bm2.free()
o1 = new_obj('V5_PierSeabed_Bank', me, PIER); o2 = new_obj('V5_PierSeabed_Strip', me2, PIER)
for o in (o1, o2):
    o.data.materials.append(mLand); ca = o.data.color_attributes.new('Color', 'BYTE_COLOR', 'CORNER'); r = random.Random(5)
    for p in o.data.polygons:
        z = (o.matrix_world @ p.center).z; k = r.uniform(0.94, 1.06) * (1.0 + 0.25 * max(0, z + 1.7))   # drier/lighter above the waterline
        for li in p.loop_indices: ca.data[li].color = (*(min(1, c * k) for c in cSeabed), 1)
# post embedment check: every v2 post bottom (-2.6) must be below the bed
post_xy = [(s * PX, float(y)) for y in range(-15, 46, 3) for s in (-1, 1)]
embed = [round(bed_z(x, y) - (-2.6), 3) for x, y in post_xy]
print('POST EMBED min/max (m)', min(embed), max(embed))

# ---------------------------------------------------------------- colliders (Godot: COL_<x>-convcolonly -> GH_COL_<x>-convcolonly)
cmat = M.get('GH_V4_Collider')
def col_box(name, mn, mx):
    mb = MB(); mb.box(mn, mx); me = mb.to_mesh('COL_' + name, [cmat] if cmat else [])
    o = new_obj('COL_' + name + '-convcolonly', me, COLS); o.hide_render = True; o.hide_set(True); o['collider'] = 'convcolonly'; return o
def col_hull(name, pts):
    import bmesh
    bm = bmesh.new(); [bm.verts.new(p) for p in pts]; bmesh.ops.convex_hull(bm, input=bm.verts)
    me = bpy.data.meshes.new('COL_' + name); bm.to_mesh(me); bm.free()
    if cmat: me.materials.append(cmat)
    o = new_obj('COL_' + name + '-convcolonly', me, COLS); o.hide_render = True; o.hide_set(True); o['collider'] = 'convcolonly'; return o
retired = []
def retire(n):
    o = bpy.data.objects[n]
    for c in list(o.users_collection): c.objects.unlink(o)
    RET.objects.link(o); o.hide_render = True; retired.append(n)
retire('COL_PierJoint-convcolonly')
col_box('V5_PierMain_WallJoint', (-2.16, -17.7, -0.6), (2.126, -15.97, 0.0))
col_box('V5_PierMain_Deck', (-HW, -16.0, -0.3), (HW, 46.0, 0.0))
col_box('V5_PierMain_Cheek_W', (JX - 2.15, -16.42, 0.0), (JX - 1.45, -15.94, 0.88))
col_box('V5_PierMain_Cheek_E', (JX + 1.45, -16.42, 0.0), (JX + 2.15, -15.94, 0.88))

# beach boardwalk: v4 boxes stand ~0.3 m proud of the shingle (NPCs snag on the edges) -> ramped hulls + matching shingle berms
def vis_ray(x, y, skip=()):
    o = Vector((x, y, 20.0))
    for _ in range(40):
        hit, loc, nrm, idx, ob, mx = sc.ray_cast(dg, o, Vector((0, 0, -1)))
        if not hit: return None
        if ob.hide_get() or ob.hide_render or ob.name.startswith(('COL_', 'GroundMist', 'PF_BeachBoardwalk', 'PF_BeachStepBridge')) or ob.name in skip:
            o = loc - Vector((0, 0, 0.001)); continue
        return loc.z
    return None
ramps = []
for i in range(5):
    src = bpy.data.objects[f'COL_BeachBoardwalk_{i}-convcolonly']
    ws = [src.matrix_world @ v.co for v in src.data.vertices]; ztop = max(w.z for w in ws)
    top = [w for w in ws if abs(w.z - ztop) < 1e-3]; c = sum(top, Vector()) / len(top)
    LAND = bpy.data.objects['EXP_Land']; inv = LAND.matrix_world.inverted()
    def land_z(x, y):
        hit, loc, nrm, idx = LAND.ray_cast(inv @ Vector((x, y, 50.0)), (inv.to_3x3() @ Vector((0, 0, -1))).normalized())
        return (LAND.matrix_world @ loc).z if hit else None
    t0 = top[0]; nb = sorted(top[1:], key=lambda t: (t - t0).length)[:2]
    ax1 = (nb[0] - t0); ax1.z = 0; ax1.normalize(); ax2 = (nb[1] - t0); ax2.z = 0; ax2.normalize()
    bot = []
    for t in top:
        d = Vector((t.x - c.x, t.y - c.y, 0))
        out = Vector((t.x, t.y, 0)) + ax1 * (1.0 if d.dot(ax1) > 0 else -1.0) + ax2 * (1.0 if d.dot(ax2) > 0 else -1.0)
        lz = land_z(out.x, out.y); lz = ztop - 0.3 if lz is None else lz
        bot.append(Vector((out.x, out.y, min(lz, ztop) - 0.03)))
    ramps.append(dict(n=i, top=round(ztop, 3), land=[round(b.z + 0.03, 3) for b in bot], ledge_before=round(ztop - min(b.z + 0.03 for b in bot), 3)))
    retire(src.name)
    col_hull(f'V5_BeachBoardwalkRamp_{i}', [Vector(t) for t in top] + bot)
    # visual: shingle berm banked against the boardwalk sides (same hull, 1.5 cm lower -> the walk surface you see is the one you collide with)
    import bmesh
    bm = bmesh.new(); [bm.verts.new(Vector((p.x, p.y, p.z - 0.015))) for p in [Vector(t) for t in top] + bot]
    bmesh.ops.convex_hull(bm, input=bm.verts); me = bpy.data.meshes.new(f'V5_BoardwalkBerm_{i}'); bm.to_mesh(me); bm.free()
    me.materials.append(mLand); ca = me.color_attributes.new('Color', 'BYTE_COLOR', 'CORNER')
    for p in me.polygons:
        for li in p.loop_indices: ca.data[li].color = (*cBeach, 1)
    new_obj(f'V5_BoardwalkBerm_{i}', me, FIX)
print('RAMPS', ramps)

# ---------------------------------------------------------------- spare pier slots, berths, lanes (Blender XY; heading = unit vector)
def g(p, z=0.0): return [round(p[0], 3), round(z, 3), round(-p[1], 3)]
def gdir(d): return [round(d[0], 4), 0.0, round(-d[1], 4)]
def yaw(d): return round(math.degrees(math.atan2(-d[0], d[1])), 2)     # Godot yaw: forward (-Z) rotated to the heading
def rect(cx, cy, L, B, d):
    d = Vector((d[0], d[1])).normalized(); s = Vector((d.y, -d.x))
    return [Vector((cx, cy)) + d * (L/2) * a + s * (B/2) * b for a, b in ((-1,-1),(1,-1),(1,1),(-1,1))]
IGN = ('Water', 'GroundMist')
obst = []
for o in bpy.data.objects:
    if o.type != 'MESH' or o.hide_get() or o.hide_render or o.name in IGN or o.name.startswith(('COL_', 'V5_', 'KIT_')): continue
    if any(c.name.startswith(('V4_Townsfolk', 'TF_', 'V5_PierKit')) for c in o.users_collection): continue
    bb = [o.matrix_world @ Vector(c) for c in o.bound_box]
    mn = [min(v[i] for v in bb) for i in range(3)]; mx = [max(v[i] for v in bb) for i in range(3)]
    if mx[1] < -15.9 or mn[2] > 1.5 or mx[2] < -6: continue
    if o.name.startswith(('EXP_Land', 'PF_SeaWall', 'EXP_QuayFlag')): continue        # the wall line itself is the root of every slot
    obst.append((o.name, mn, mx))
def poly_hits(poly, margin=0.0):
    xs = [p.x for p in poly]; ys = [p.y for p in poly]
    hits = []
    for n, mn, mx in obst:
        if max(xs) + margin < mn[0] or min(xs) - margin > mx[0] or max(ys) + margin < mn[1] or min(ys) - margin > mx[1]: continue
        # SAT on the rotated rect vs the AABB (axes: x, y, the rect edges)
        corners = [Vector((mn[0], mn[1])), Vector((mx[0], mn[1])), Vector((mx[0], mx[1])), Vector((mn[0], mx[1]))]
        sep = False
        for i in range(len(poly)):
            e = poly[(i+1) % len(poly)] - poly[i]; ax = Vector((-e.y, e.x)).normalized()
            pa = [ax.dot(p) for p in poly]; pb = [ax.dot(p) for p in corners]
            if max(pa) + margin < min(pb) or max(pb) + margin < min(pa): sep = True; break
        if not sep: hits.append(n)
    return hits
NORTH = (0.0, 1.0)
slots_in = [('PIER_SLOT_W1', -18.0, 24.0), ('PIER_SLOT_E1', 15.5, 20.0), ('PIER_SLOT_W2', -33.5, 9.0)]
slots = []; slot_polys = {}
for n, x, L in slots_in:
    poly = rect(x, -15.97 + L / 2, L, W + 0.6, NORTH); h = poly_hits(poly)
    slots.append(dict(name=n, root_blender=[x, -15.97, 0.0], end_blender=[x, -15.97 + L, 0.0], length_m=L, width_m=W, deck_top=0.0,
                      root_godot=g((x, -15.97)), end_godot=g((x, -15.97 + L)), forward_godot=gdir(NORTH), yaw_deg_godot=yaw(NORTH),
                      wall_opening_needed=[round(x - 2.15, 2), round(x + 2.15, 2)], conflicts=h,
                      build=f'KIT_WallJoint at root, {int(L // 3)} x KIT_DeckSection_3m + KIT_PostBent every 3 m, KIT_EndCap'))
    slot_polys[n] = poly
BERTHS = [  # name, centre, length, beam, heading, side, status, note
    ('BERTH_Main_E1', (3.3, 8.95), 7.2, 3.2, NORTH, 'pier_main_east_face', 'occupied', 'PF_Sloop_A lies here'),
    ('BERTH_Main_W1', (-3.5, 15.6), 9.0, 3.5, NORTH, 'pier_main_west_face', 'occupied', 'PF_Sloop_B lies here'),
    ('BERTH_Main_E2', (4.0, -3.0), 10.0, 4.0, NORTH, 'pier_main_east_face', 'spare', 'south of the mooring buoy PF_Buoy'),
    ('BERTH_Main_W2', (-4.0, 3.0), 10.0, 4.0, NORTH, 'pier_main_west_face', 'spare', 'south of PF_Sloop_B'),
    ('BERTH_Main_E3', (4.0, 18.6), 9.0, 4.0, NORTH, 'pier_main_east_face', 'spare', 'between PF_Sloop_A and the galleon bowsprit'),
    ('BERTH_Main_Head', (-3.0, 48.1), 8.0, 3.4, (1.0, 0.0), 'pier_main_head', 'spare', 'across the pier head, small boat only (headland 1 m west, galleon 1.5 m east)'),
    ('BERTH_SlotW1_E', (-13.5, -1.0), 14.0, 4.0, NORTH, 'PIER_SLOT_W1_east_face', 'future', 'needs PIER_SLOT_W1 built'),
    ('BERTH_SlotW1_W', (-22.5, -1.0), 14.0, 4.0, NORTH, 'PIER_SLOT_W1_west_face', 'future', 'needs PIER_SLOT_W1 built'),
    ('BERTH_SlotE1_W', (11.5, -3.0), 12.0, 4.0, NORTH, 'PIER_SLOT_E1_west_face', 'future', 'needs PIER_SLOT_E1 built'),
    ('BERTH_SlotE1_E', (19.5, -2.0), 12.0, 4.0, NORTH, 'PIER_SLOT_E1_east_face', 'future', 'needs PIER_SLOT_E1 built'),
    ('BERTH_Anchorage_N', (-32.0, 30.0), 22.0, 7.0, NORTH, 'swing_anchorage', 'spare', 'ship at anchor in the outer harbour (no pier), boats ferry in'),
]
berths = []; berth_polys = {}
for n, c, L, B, d, side, st, note in BERTHS:
    poly = rect(c[0], c[1], L, B, d); h = poly_hits(poly)
    berths.append(dict(name=n, centre_blender=[c[0], c[1], -1.7], centre_godot=g(c, -1.7), length_m=L, beam_m=B, heading_godot=gdir(d), yaw_deg_godot=yaw(d),
                       moor_to=side, status=st, note=note, water_level=-1.7, seabed_min_depth_below_water=None,
                       corners_godot=[g(p, -1.7) for p in poly], conflicts=h))
    berth_polys[n] = poly
LANES = [  # name, polyline (Blender XY), width
    ('LANE_Fairway', [(-30.0, 140.0), (-30.0, 34.0)], 14.0),
    ('LANE_West_Inner', [(-30.0, 34.0), (-22.0, 18.0), (-10.0, 8.0), (-7.5, -6.0)], 6.0),
    ('LANE_West_Boathouse', [(-22.0, 18.0), (-34.0, 6.0), (-42.0, 1.0)], 6.0),
    ('LANE_East', [(30.0, 140.0), (28.0, 40.0), (22.0, 14.0), (10.0, 4.0), (7.0, -8.0)], 8.0),
]
lanes = []
for n, pts, w in LANES:
    segs = []
    for p0, p1 in zip(pts, pts[1:]):
        d = Vector((p1[0] - p0[0], p1[1] - p0[1])); L = d.length; m = ((p0[0] + p1[0]) / 2, (p0[1] + p1[1]) / 2)
        segs += poly_hits(rect(m[0], m[1], L, w, (d.x, d.y)))
        for sn, sp in list(slot_polys.items()) + list(berth_polys.items()):
            pass
    lanes.append(dict(name=n, points_godot=[g(p, -1.7) for p in pts], width_m=w, conflicts=sorted(set(segs))))
# new v5 geometry must not intrude into any berth / lane (seabed below keel depth is fine: report the bed depth under each berth)
for b in berths:
    poly = berth_polys[b['name']]
    zs = [bed_z(p.x, p.y) for p in poly] + [bed_z(sum(p.x for p in poly) / 4, sum(p.y for p in poly) / 4)]
    inside_strip = [z for p, z in zip(poly, zs) if abs(p.x) < 6.1 and -16.3 < p.y < 46.7]
    b['seabed_min_depth_below_water'] = round(-1.7 - max(inside_strip), 2) if inside_strip else 'no v5 seabed here'
    cxy = (sum(p.x for p in poly) / 4, sum(p.y for p in poly) / 4)
    b['seabed_depth_at_centre'] = round(-1.7 - bed_z(*cxy), 2) if abs(cxy[0]) < 6.1 and -16.3 < cxy[1] < 46.7 else 'no v5 seabed here'

# empties
def empty(name, loc, d, size, props):
    e = bpy.data.objects.new(name, None); e.empty_display_type = 'SINGLE_ARROW'; e.empty_display_size = size
    e.location = loc; e.rotation_euler = (-math.pi / 2, 0, math.atan2(d[1], d[0]) - math.pi / 2)
    # SINGLE_ARROW points along local +Z: rotate so it points along the heading, lying flat
    e.rotation_euler = Matrix.Rotation(math.atan2(d[1], d[0]) - math.pi / 2, 4, 'Z').to_euler() if False else e.rotation_euler
    m = Matrix.Rotation(math.atan2(d[1], d[0]) - math.pi / 2, 4, 'Z') @ Matrix.Rotation(-math.pi / 2, 4, 'X')
    e.matrix_world = Matrix.Translation(Vector(loc)) @ m
    for k, v in props.items(): e[k] = v if not isinstance(v, (list, dict)) else json.dumps(v)
    SLOTS.objects.link(e); return e
for s in slots: empty(s['name'], s['root_blender'], NORTH, 3.0, dict(length_m=s['length_m'], width_m=s['width_m'], godot=s['root_godot'], yaw_deg_godot=s['yaw_deg_godot']))
for b in berths:
    hd = Vector((b['heading_godot'][0], -b['heading_godot'][2]))
    empty(b['name'], b['centre_blender'], hd, 2.0, dict(length_m=b['length_m'], beam_m=b['beam_m'], status=b['status'], godot=b['centre_godot'], yaw_deg_godot=b['yaw_deg_godot']))

v2_after = {n: snap(n) for n in V2}
data = dict(
    version='v5', units='metres', coordinates='Godot (x, y, z) = Blender (x, z, -y); y up; water surface y -1.7; deck/quay top y 0; forward = -Z at yaw 0',
    note='Spare positions for future piers, berths and boat traffic. Nothing is built on PIER_SLOT_* yet; BERTH_* with status spare/future are empty water.',
    kit=dict(pieces=[dict(name=o.name, piece=o['kit_piece'], tris=o['tris'], description=o['kit_desc']) for o in LIB.objects],
             snapping='pier axis = local +Y (Godot -Z), deck top at 0; KIT_WallJoint origin on the wall face; deck sections every 3.0 m; '
                      'a KIT_PostBent at every section joint (posts 0.25 sq at x +-1.415); KIT_EndCap on the last joint; KIT_Steps where deck and quay differ',
             blend_collection='V5_PierKit_Library (asset-marked, excluded from the view layer)', glb='pier_kit_v5.glb'),
    piers=[dict(name='PierMain (v2)', root_godot=g((0, -16.0)), end_godot=g((0, 46.0)), width_m=W, deck_top=0.0, yaw_deg_godot=0.0,
                v5_root_fix=dict(wall_joint_godot=g((JX, -16.0)), retrofit_bents=21, seabed='V5_PierSeabed_Bank + V5_PierSeabed_Strip',
                                 post_embedment_m=[min(embed), max(embed)], quay_vs_deck_height_m=0.004, steps_needed=False))],
    pier_slots=slots, berths=berths, lanes=lanes,
    obstacles_checked=[n for n, _, _ in obst], v2_unchanged=v2_before == v2_after, retired_colliders=retired, ramps=ramps)
json.dump(data, open(OUT_JSON, 'w'), indent=1)
print('SLOTS', [(s['name'], s['conflicts']) for s in slots]); print('BERTHS', [(b['name'], b['conflicts'], b['seabed_min_depth_below_water'], b['seabed_depth_at_centre']) for b in berths])
print('LANES', [(l['name'], l['conflicts']) for l in lanes]); print('V2 UNCHANGED', v2_before == v2_after)
print('NEW TRIS', {o.name: tri_count(o) for o in list(PIER.objects)[:3]}, 'pier total', sum(tri_count(o) for o in PIER.objects), 'fix total', sum(tri_count(o) for o in FIX.objects))
# library out of the view layer (masters sit at the origin)
def lc(name, root=None):
    root = root or bpy.context.view_layer.layer_collection
    if root.collection.name == name: return root
    for ch in root.children:
        r = lc(name, ch)
        if r: return r
lc('V5_PierKit_Library').exclude = True
bpy.ops.wm.save_as_mainfile(filepath=OUT_BLEND, relative_remap=True, compress=True)
print('SAVED', OUT_BLEND)
