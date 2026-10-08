"""v6.1 world edits on harbour-world-v6.blend (saved in place; v6 copy in work/src_v6/harbour-world-v6.blend):
 (1) stair-top lip: the north (Godot -Z) face is already covered by the v4 COL_StairTopRamp (2.4 cm residual step); the
     west face had an exposed 0.04-0.18 m riser (and the S apron's west end a 0.17 m side face) -> COL_V61_StairTopApron_W.
 (6) orphan collider COL_TelephonePole_2-convcolonly deleted; its v3 pole mesh PF_TelephonePole_2 retired (V6_Retired) as
     godot-pier already treats it (godot-pier builds its own period telephone line). Booths untouched.
 (7) BERTH_Main_E2 / BERTH_SlotE1_W empties moved clear of godot-pier's Market pier (from work/berths_v61_blender.json).
 (A) quay 'TAVERN' building becomes the GREY HARBOUR ARCADE: hanging sign text, a lit marquee board above the canopy with
     a bulb border, a bulb row on the canopy fascia, and a SALVOLTAR FORTUNES board beside the door. Bulbs = small
     *_Glow emissive spheres (GH_LanternGlow, the exporter's glow material); no lights.
blender -b harbour-world-v6.blend -t 2 -P scripts/build_world_v61.py"""
import bpy, bmesh, sys, os, math, json
from mathutils import Vector, Matrix
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gh5_lib import MB, coll, tri_count, new_obj
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LOG = {}
V6 = coll('V6'); COLS = coll('V6_Colliders', V6); RET = coll('V6_Retired', V6); ARC = coll('V61_Arcade', V6)
D = bpy.data.objects
def retire(o):
    for c in list(o.users_collection): c.objects.unlink(o)
    RET.objects.link(o); o.hide_render = True
# ---------------------------------------------------------------- (6)
c = D.get('COL_TelephonePole_2-convcolonly')
if c: bpy.data.objects.remove(c, do_unlink=True); LOG['deleted'] = ['COL_TelephonePole_2-convcolonly']
if D.get('PF_TelephonePole_2') and 'V6_Retired' not in [x.name for x in D['PF_TelephonePole_2'].users_collection]:
    retire(D['PF_TelephonePole_2']); LOG['retired'] = ['PF_TelephonePole_2']
# ---------------------------------------------------------------- (7)
B = json.load(open(os.path.join(ROOT, 'work/berths_v61_blender.json')))
for n, b in B.items():
    e = D[n]; old = tuple(round(v, 2) for v in e.location)
    e.location = Vector(b['centre_blender']); e['length_m'] = b['length_m']; e['beam_m'] = b['beam_m']
    e['godot'] = str([b['centre_blender'][0], -1.7, -b['centre_blender'][1]]); e['v61'] = 'moved clear of the Market pier (godot-pier market_pier.gd)'
    LOG.setdefault('berths', {})[n] = dict(old_blender=old, new_blender=b['centre_blender'])
# ---------------------------------------------------------------- (1)
cm = bpy.data.materials['GH_V4_Collider']
def hull_obj(name, pts):
    if D.get(name): bpy.data.objects.remove(D[name], do_unlink=True)
    bm = bmesh.new(); vs = [bm.verts.new(p) for p in pts]; bmesh.ops.convex_hull(bm, input=vs)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free(); me.materials.append(cm)
    o = new_obj(name, me, COLS); o.hide_render = True; o.display_type = 'WIRE'; o['collider'] = 'v6.1 stair-top apron (west)'; return o
X0, YS, YN, ZT = -7.96, -52.21, -50.91, 13.163; OUT, DROP = 0.9, 0.5
top = [(X0, YN, ZT), (X0, YS, ZT), (X0, YS - 0.9, ZT - DROP), (X0 - OUT, YN, ZT - DROP), (X0 - OUT, YS, ZT - DROP), (X0 - OUT, YS - 0.9, ZT - 2 * DROP)]
pts = [Vector(p) for p in top] + [Vector((p[0], p[1], 12.16)) for p in top]
aw = hull_obj('COL_V61_StairTopApron_W-convcolonly', pts)
LOG['apron_W'] = dict(tris=tri_count(aw), x=[X0 - OUT, X0], y=[YS - 0.9, YN])
# ---------------------------------------------------------------- (A) arcade front
def flat_mat(name, rgb, emit=False):
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name); m.use_nodes = True
    bs = m.node_tree.nodes['Principled BSDF']; bs.inputs['Base Color'].default_value = (*rgb, 1); bs.inputs['Roughness'].default_value = 0.8
    m['bake_flat'] = list(rgb); m.diffuse_color = (*rgb, 1); return m
M_RED = flat_mat('GH_V61_ArcadeRed', (0.30, 0.055, 0.05)); M_CREAM = bpy.data.materials['GH_StencilPaint']
M_GOLD = flat_mat('GH_V61_GoldLeaf', (0.62, 0.43, 0.14)); M_NIGHT = flat_mat('GH_V61_FortunePurple', (0.10, 0.04, 0.16))
M_BALL = flat_mat('GH_V61_CrystalPaint', (0.42, 0.18, 0.62)); M_TIMBER = flat_mat('GH_V61_MarqueeFrame', (0.11, 0.075, 0.05))
M_GLOW = bpy.data.materials['GH_LanternGlow']
FONT = None
for fp in ('/usr/share/fonts/truetype/sand-box/google/Crimson Text/CrimsonText-Bold.ttf',):
    if os.path.exists(fp): FONT = bpy.data.fonts.load(fp)
def text_mesh(lines, size, line_gap, mat, max_w, centre, normal):
    """flat filled text, centred at `centre`, reading from the side `normal` faces (normal = +-Y)"""
    bm_all = bmesh.new(); n = len(lines)
    for k, s in enumerate(lines):
        cu = bpy.data.curves.new('tmp_txt', 'FONT'); cu.body = s; cu.align_x = 'CENTER'; cu.size = size; cu.fill_mode = 'FRONT'; cu.resolution_u = 2
        if FONT: cu.font = FONT
        ob = bpy.data.objects.new('tmp_txt', cu); bpy.context.scene.collection.objects.link(ob)
        dg = bpy.context.evaluated_depsgraph_get(); me = bpy.data.meshes.new_from_object(ob.evaluated_get(dg))
        xs = [v.co.x for v in me.vertices]; ys = [v.co.y for v in me.vertices]
        w = max(xs) - min(xs); sc = min(1.0, max_w / w); cx = (max(xs) + min(xs)) / 2
        y_line = ((n - 1) / 2 - k) * line_gap; cy = (max(ys) + min(ys)) / 2 if n == 1 else 0.0
        bm = bmesh.new(); bm.from_mesh(me)
        for v in bm.verts: v.co = Vector(((v.co.x - cx) * sc, (v.co.y - (cy if n == 1 else size * 0.33)) * sc + y_line, 0))
        tmp = bpy.data.meshes.new('tmp2'); bm.to_mesh(tmp); bm.free(); bm_all.from_mesh(tmp)
        bpy.data.meshes.remove(tmp); bpy.data.objects.remove(ob); bpy.data.curves.remove(cu); bpy.data.meshes.remove(me)
    nrm = Vector(normal).normalized(); up = Vector((0, 0, 1)); xa = up.cross(nrm)
    m = Matrix((xa, up, nrm)).transposed().to_4x4(); m.translation = Vector(centre)
    bmesh.ops.transform(bm_all, matrix=m, verts=bm_all.verts)
    me = bpy.data.meshes.new('txt'); bm_all.to_mesh(me); bm_all.free(); me.materials.append(mat); return me
def wall_y(x, z, y_from=-23.0):
    """street-side face of the arcade front (Blender y), ignoring colliders / hidden / canopy / the new arcade parts"""
    dg = bpy.context.evaluated_depsgraph_get(); sc = bpy.context.scene; o = Vector((x, y_from, z))
    for _ in range(10):
        h, loc, nn, i, ob, m = sc.ray_cast(dg, o, Vector((0, -1, 0)))
        if not h: return None
        if ob.name.startswith(('COL', 'V6_TavernCanopy', 'V61_', 'PF_TavernSignPost', 'EXP_SignText')) or ob.hide_render or ob.name in ('Water',):
            o = loc + Vector((0, -0.005, 0)); continue
        return loc.y
    return None
def wall_face(x0, x1, z0, z1):
    ys = [wall_y(x0 + (x1 - x0) * i / 8, z0 + (z1 - z0) * j / 4) for i in range(9) for j in range(5)]
    ys = [y for y in ys if y is not None]; return max(ys), min(ys)
# remove an earlier v6.1 run's arcade parts
for o in list(ARC.objects): bpy.data.objects.remove(o, do_unlink=True)
# (A1) hanging sign: TAVERN -> GREY / HARBOUR / ARCADE (both faces; same objects, same material)
for nm, ysurf, nrm in (('EXP_SignText_Tavern', -25.56, (0, -1, 0)), ('EXP_SignText_Tavern_b', -25.24, (0, 1, 0))):
    o = D[nm]; me = text_mesh(['GREY', 'HARBOUR', 'ARCADE'], 0.215, 0.2, M_CREAM, 0.88, (-9.375, ysurf + 0.002 * nrm[1], 1.04), nrm)
    old = o.data; o.data = me; o.matrix_world = Matrix.Identity(4); me.name = nm
    if old.users == 0: bpy.data.meshes.remove(old)
    o['v61'] = "quay building renamed GREY HARBOUR ARCADE (was 'TAVERN')"
LOG['hanging_sign'] = 'GREY / HARBOUR / ARCADE (Crimson Text Bold)' if FONT else 'GREY / HARBOUR / ARCADE (Bfont)'
# (A2) marquee board above the canopy
MX0, MX1, MZ0, MZ1 = -17.05, -10.35, 3.07, 3.63
wy, wy_min = wall_face(MX0, MX1, MZ0, MZ1); YB = wy + 0.012; YF_ = YB + 0.07
mb = MB()
mb.box((MX0, YB, MZ0), (MX1, YF_, MZ1), 0)                                   # red board
for (a, b) in (((MX0 - 0.05, YB, MZ1), (MX1 + 0.05, YF_ + 0.03, MZ1 + 0.06)), ((MX0 - 0.05, YB, MZ0 - 0.05), (MX1 + 0.05, YF_ + 0.03, MZ0)),
               ((MX0 - 0.05, YB, MZ0), (MX0, YF_ + 0.03, MZ1)), ((MX1, YB, MZ0), (MX1 + 0.05, YF_ + 0.03, MZ1))):
    mb.box(a, b, 1)                                                          # moulded frame
for xb in (MX0 + 0.4, (MX0 + MX1) / 2, MX1 - 0.4):                          # iron fixing straps to the wall
    mb.box((xb - 0.03, wy_min - 0.01, MZ0 - 0.12), (xb + 0.03, YB, MZ0 - 0.05), 2)
board = new_obj('V61_ArcadeMarquee', mb.to_mesh('V61_ArcadeMarquee', [M_RED, M_TIMBER, bpy.data.materials['GH_IronStraps']]), ARC)
txt = new_obj('V61_ArcadeMarquee_Text', text_mesh(['GREY  HARBOUR  ARCADE'], 0.47, 0, M_CREAM, MX1 - MX0 - 0.9, ((MX0 + MX1) / 2, YF_ + 0.004, (MZ0 + MZ1) / 2 - 0.01), (0, 1, 0)), ARC)
# bulbs: one merged *_Glow mesh
bulbs = []
def ring(x0, x1, z0, z1, step):
    nx = max(2, round((x1 - x0) / step)); nz = max(1, round((z1 - z0) / step))
    for i in range(nx): bulbs.append((x0 + (x1 - x0) * i / nx, z0)); bulbs.append((x1 - (x1 - x0) * i / nx, z1))
    for j in range(nz): bulbs.append((x1, z0 + (z1 - z0) * j / nz)); bulbs.append((x0, z1 - (z1 - z0) * j / nz))
ring(MX0 + 0.07, MX1 - 0.07, MZ0 + 0.07, MZ1 - 0.07, 0.21)
marq_bulbs = [(x, YF_ + 0.026, z) for x, z in bulbs]
# canopy fascia (V6_TavernCanopy: front edge y -25.17, fascia face ~y -25.14, centre z ~2.57)
fas = [(-18.06 + i * (8.12 / 32), -25.105, 2.57) for i in range(33)]
# fortune board beside the door (stone pier between the door and the east window)
FX0, FX1, FZ0, FZ1 = -14.40, -13.20, 0.98, 2.02
fy, fy_min = wall_face(FX0, FX1, FZ0, FZ1); FB = fy + 0.012; FF = FB + 0.045
mf = MB(); mf.box((FX0, FB, FZ0), (FX1, FF, FZ1), 0)
for (a, b) in (((FX0 - 0.04, FB, FZ1), (FX1 + 0.04, FF + 0.025, FZ1 + 0.05)), ((FX0 - 0.04, FB, FZ0 - 0.04), (FX1 + 0.04, FF + 0.025, FZ0)),
               ((FX0 - 0.04, FB, FZ0), (FX0, FF + 0.025, FZ1)), ((FX1, FB, FZ0), (FX1 + 0.04, FF + 0.025, FZ1))):
    mf.box(a, b, 1)
# crystal ball emblem (painted disc + stand) between the two words
cxb, czb = (FX0 + FX1) / 2, 1.50
ringv = [(cxb + 0.14 * math.cos(2 * math.pi * i / 16), FF + 0.003, czb + 0.14 * math.sin(2 * math.pi * i / 16)) for i in range(16)]
mf.prism(ringv, [(x, y + 0.004, z) for x, y, z in ringv], 2)
mf.box((cxb - 0.12, FF, czb - 0.22), (cxb + 0.12, FF + 0.006, czb - 0.15), 1)
fboard = new_obj('V61_SalvoltarBoard', mf.to_mesh('V61_SalvoltarBoard', [M_NIGHT, M_GOLD, M_BALL]), ARC)
ftxt_a = text_mesh(['SALVOLTAR'], 0.26, 0, M_GOLD, FX1 - FX0 - 0.16, (cxb, FF + 0.004, 1.82), (0, 1, 0))
ftxt_b = text_mesh(['FORTUNES'], 0.26, 0, M_GOLD, FX1 - FX0 - 0.16, (cxb, FF + 0.004, 1.13), (0, 1, 0))
bm = bmesh.new(); bm.from_mesh(ftxt_a); bm.from_mesh(ftxt_b); me = bpy.data.meshes.new('V61_SalvoltarBoard_Text'); bm.to_mesh(me); bm.free(); me.materials.append(M_GOLD)
ftxt = new_obj('V61_SalvoltarBoard_Text', me, ARC)
for k in range(7):                                                        # bulb arch over the board
    a = math.pi * k / 6; bulbs.append(None)
    marq_bulbs.append((cxb - 0.62 * math.cos(a), FF + 0.03, FZ1 + 0.10 + 0.16 * math.sin(a)))
bm = bmesh.new()
for p in marq_bulbs + fas:
    bmesh.ops.create_icosphere(bm, subdivisions=1, radius=0.032 if p[2] > 2.3 else 0.026, matrix=Matrix.Translation(Vector(p)))
me = bpy.data.meshes.new('V61_ArcadeBulbs_Glow'); bm.to_mesh(me); bm.free(); me.materials.append(M_GLOW)
glow = new_obj('V61_ArcadeBulbs_Glow', me, ARC)
for o in ARC.objects: o['v61'] = 'Grey Harbour Arcade front (quay building ex-TAVERN)'
LOG['arcade'] = dict(wall_y_marquee=round(wy, 3), wall_y_fortune=round(fy, 3), bulbs=len(marq_bulbs) + len(fas),
                     tris={o.name: tri_count(o) for o in ARC.objects}, marquee=dict(x=[MX0, MX1], z=[MZ0, MZ1], y=[YB, YF_]),
                     fortune=dict(x=[FX0, FX1], z=[FZ0, FZ1], y=[FB, FF]))
bpy.ops.wm.save_mainfile()
json.dump(LOG, open(os.path.join(ROOT, 'work/build_world_v61.json'), 'w'), indent=1)
print('V61LOG', json.dumps(LOG))
