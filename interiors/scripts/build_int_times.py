"""INT_TIMES - the Grey Harbour Times newspaper office (quay front). World-aligned: identity = sits inside its shell
(GH_PF_GreyHarbourTimes_Body / V4F_GreyHarbourTimes_Front). Authored in GODOT coordinates through g() (Godot (x, y, z) -> Blender (x, -z, y)).
v6 ink look from the start: muted palette (dark mauve timber, cool grey walls, black iron, paper), lighting baked into COLOR_0
(press window + door glazing cold daylight, two green-shade desk lamps, the press pendant, AO, ray-cast shadows); the ink, hatching and
grain come from the post shader (Blender: ink_v6_comp.py for previews; Godot: godot-pier shaders/ink_v6.gdshader).
Outputs: blend/INT_TIMES.blend, glb/INT_TIMES.glb, scripts/int_times_build.json."""
import bpy, bmesh, math, json, os, random
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(HERE)
ATL = json.load(open(os.path.join(HERE, 'int_times_atlas.json')))['rects']
random.seed(23)
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
def g(x, y, z): return Vector((x, -z, y))
# ---------------- measured exterior (harbour-world-v6.blend, V4F_GreyHarbourTimes_Front ray probe, 2 Oct 2026) ----------------
DOOR_X = (14.66, 15.70); DOOR_H = 2.15; DGL = (1.71, 2.14)        # leaf x, leaf top, glazed top panel (3 panes, bars at 15.02 / 15.32)
DX = (DOOR_X[0] + DOOR_X[1]) / 2                                     # 15.18 (brief / hidden v5 PF_TimesDoor: 15.40)
PWIN = (10.92, 13.00); PSILL, PHEAD = 0.86, 2.34                    # press window glass; frame 10.86..13.06, 0.79..2.40
BWIN = (9.12, 9.96); BSILL, BHEAD = 0.95, 2.31                      # boarded front window
WWIN = (30.40, 31.48); WSILL, WHEAD = 0.93, 2.27                    # boarded west window (z)
X0, X1, Z0, Z1 = 8.95, 17.35, 26.85, 34.45                          # interior bounds (brief)
ZF = 26.5                                                           # outer face of the interior front wall (exterior face 26.42..26.53)
ZP = 30.2; PT = 0.06                                                # partition centre z, half thickness
CO, CH = 3.0, 5.6                                                   # office ceiling (beams at 2.8), hall ceiling
# ---------------- palette (v6 ink look) ----------------
C = dict(oak=(0.23, 0.18, 0.19), oakd=(0.115, 0.09, 0.10), oakl=(0.285, 0.23, 0.235), beam=(0.085, 0.068, 0.076), floor=(0.205, 0.165, 0.175),
         wall=(0.33, 0.34, 0.335), walld=(0.25, 0.26, 0.255), iron=(0.165, 0.17, 0.185), ironl=(0.27, 0.275, 0.29), steel=(0.34, 0.35, 0.37),
         brass=(0.44, 0.37, 0.22), paper=(0.66, 0.64, 0.60), paperd=(0.50, 0.49, 0.46), green=(0.11, 0.21, 0.15), greenl=(0.20, 0.33, 0.25),
         ink=(0.03, 0.03, 0.035), leather=(0.20, 0.11, 0.10), string=(0.40, 0.35, 0.27), glassd=(0.20, 0.22, 0.24), void=(0.01, 0.01, 0.012),
         stone=(0.33, 0.33, 0.34), black=(0.03, 0.03, 0.035), cream=(0.62, 0.60, 0.55), sack=(0.36, 0.33, 0.29), kraft=(0.30, 0.235, 0.18), kraftd=(0.25, 0.195, 0.15), twine=(0.42, 0.38, 0.31))
LOOK = dict(window=(0.56, 0.61, 0.70), window_k=0.95, lamp=(1.0, 0.72, 0.45), lamp_k=0.75, pendant=(1.0, 0.84, 0.64), pendant_k=2.0,
            ambient=(0.27, 0.27, 0.295), gain=3.6, bake_saturation=0.8,
            amb_gain=1.0, light_gain=1.0, pool_r=1.5, tone_lum=False, densify=0.0)   # v3 brightness pass sets these below
# v3 brightness pass (2 Oct): readable at Watcher bake_gain 1.0 (same recipe as INT_TAVERN v3; v1 values: gains 1.0, pool_r 1.5, per-channel tone, sat 0.8)
LOOK.update(amb_gain=4.0, light_gain=15.0, pool_r=0.85, tone_lum=True, bake_saturation=0.6, densify=0.45)
import json as _json, os as _os
LOOK.update(_json.loads(_os.environ.get('LOOK_OVERRIDE', '{}')))   # test hook: brightness sweeps
class MB:
    def __init__(s, uv=False):
        s.bm = bmesh.new(); s.col = s.bm.loops.layers.color.new('Col'); s.uv = s.bm.loops.layers.uv.new('UVMap') if uv else None
    def paint(s, faces, c, mat=0):
        for f in faces:
            f.material_index = mat
            for l in f.loops: l[s.col] = (*c, 1.0)
        return faces
    def boxg(s, x0, x1, y0, y1, z0, z1, c, M=None, mat=0):
        r = bmesh.ops.create_cube(s.bm, size=1.0); vs = r['verts']
        bmesh.ops.scale(s.bm, vec=(x1 - x0, z1 - z0, y1 - y0), verts=vs)
        bmesh.ops.translate(s.bm, vec=g((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), verts=vs)
        if M: bmesh.ops.transform(s.bm, matrix=M, verts=vs)
        return s.paint({f for v in vs for f in v.link_faces}, c, mat)
    def beamg(s, a, b, w, c, h=None, mat=0):
        a, b = g(*a), g(*b); d = b - a; L = d.length
        r = bmesh.ops.create_cube(s.bm, size=1.0); vs = r['verts']
        bmesh.ops.scale(s.bm, vec=(w, h or w, L), verts=vs)
        q = d.to_track_quat('Z', 'Y' if abs(d.normalized().z) < 0.99 else 'X')
        bmesh.ops.transform(s.bm, matrix=Matrix.Translation((a + b) / 2) @ q.to_matrix().to_4x4(), verts=vs)
        return s.paint({f for v in vs for f in v.link_faces}, c, mat)
    def cylg(s, a, b, r0, r1, n, c, caps=True, mat=0, rot=0.0):
        a, b = g(*a), g(*b); d = b - a; q = d.to_track_quat('Z', 'Y' if abs(d.normalized().z) < 0.99 else 'X').to_matrix()
        ring = lambda p, r: [s.bm.verts.new(p + q @ Vector((r * math.cos(rot + 2 * math.pi * i / n), r * math.sin(rot + 2 * math.pi * i / n), 0))) for i in range(n)]
        A, B = ring(a, r0), ring(b, r1); fs = [s.bm.faces.new((A[i], A[(i + 1) % n], B[(i + 1) % n], B[i])) for i in range(n)]
        if caps: fs += [s.bm.faces.new(A[::-1]), s.bm.faces.new(B)]
        return s.paint(fs, c, mat)
    def quadg(s, pts, c, uvs=None, mat=0):
        f = s.bm.faces.new([s.bm.verts.new(g(*p)) for p in pts])
        if uvs and s.uv:
            for l, uv in zip(f.loops, uvs): l[s.uv].uv = uv
        return s.paint([f], c, mat)
    def sign(s, key, centre, w, h, normal, c=(1, 1, 1), mat=0):
        """atlas quad, centre (godot), w x h, facing the godot normal; right = (n.z, 0, -n.x) for wall signs"""
        u0, v0, u1, v1 = ATL[key]; n = Vector(normal).normalized()
        if abs(n.y) < 0.9: up = Vector((0, 1, 0)); rt = Vector((n.z, 0, -n.x)).normalized()
        else: up = Vector((0, 0, -1)); rt = Vector((1, 0, 0))
        ctr = Vector(centre); P = lambda a, b: tuple(ctr + rt * (a * w / 2) + up * (b * h / 2))
        return s.quadg([P(-1, -1), P(1, -1), P(1, 1), P(-1, 1)], c, [(u0, 1 - v1), (u1, 1 - v1), (u1, 1 - v0), (u0, 1 - v0)], mat)
    def signq(s, key, pts, c=(1, 1, 1), mat=0):
        """atlas quad on 4 explicit corners: bottom-left, bottom-right, top-right, top-left (as seen by the reader)"""
        u0, v0, u1, v1 = ATL[key]; return s.quadg(pts, c, [(u0, 1 - v1), (u1, 1 - v1), (u1, 1 - v0), (u0, 1 - v0)], mat)
    def tomesh(s, name, mats, origin_g=None, parent=None):
        me = bpy.data.meshes.new(name); s.bm.to_mesh(me); s.bm.free()
        for m in mats: me.materials.append(m)
        o = bpy.data.objects.new(name, me); sc.collection.objects.link(o)
        for p in me.polygons: p.use_smooth = False
        if origin_g is not None:
            off = g(*origin_g); me.transform(Matrix.Translation(-off)); o.location = off
        if parent: o.parent = parent
        return o
def mat_vc(name, tex=None):
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; b = nt.nodes['Principled BSDF']
    vc = nt.nodes.new('ShaderNodeVertexColor'); vc.layer_name = 'Col'
    if tex:
        t = nt.nodes.new('ShaderNodeTexImage'); t.image = bpy.data.images.load(tex); mul = nt.nodes.new('ShaderNodeMix'); mul.data_type = 'RGBA'; mul.blend_type = 'MULTIPLY'
        mul.inputs['Factor'].default_value = 1.0; nt.links.new(t.outputs['Color'], mul.inputs['A']); nt.links.new(vc.outputs['Color'], mul.inputs['B'])
        nt.links.new(mul.outputs['Result'], b.inputs['Base Color'])
    else:
        nt.links.new(vc.outputs['Color'], b.inputs['Base Color'])
    b.inputs['Roughness'].default_value = 0.9; b.inputs['Specular IOR Level'].default_value = 0.25
    if tex: m.use_backface_culling = True                                       # signs single-sided (glTF doubleSided false): no mirrored backs
    return m
def mat_glow(name, col, strength):
    m = bpy.data.materials.new(name); m.use_nodes = True; b = m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = (*col, 1); b.inputs['Emission Color'].default_value = (*col, 1); b.inputs['Emission Strength'].default_value = strength
    return m
M_VC = mat_vc('INT_TIMES_VC'); M_SIGN = mat_vc('INT_TIMES_Signs', os.path.join(ROOT, 'glb', 'INT_TIMES_atlas.png'))
M_LAMP = mat_glow('INT_TIMES_Lamp_Glow', (1.0, 0.74, 0.46), 2.5)
M_WIN = mat_glow('INT_TIMES_WindowCard', (0.50, 0.53, 0.58), 1.0)
M_COL = bpy.data.materials.new('INT_TIMES_Collider')
OBJ = {}; BAKE = []
def jit(c, a=0.025): return tuple(max(0.0, v + random.uniform(-a, a)) for v in c)
# =============================== SHELL ===============================
S = MB()
nb = 46; bw = (X1 - X0) / nb                                                       # floor boards run front-back
for i in range(nb):
    t_ = random.uniform(-0.12, 0.12); c = tuple(v * (1.0 + t_) for v in C['floor']); x0 = X0 + i * bw; zc = random.uniform(29.0, 32.5)   # v3: luminance-only plank variation (per-channel jitter read as purple / olive / yellow stripes in game)
    for za, zb in ((ZF, zc), (zc, Z1)):               # v3: each board run is cut into <= 0.4 m segments so the per-corner bake has samples along it
        ns_ = max(1, int(math.ceil((zb - za) / 0.4)))  # (one 3-4 m quad per board took its light from 4 corners only -> coloured stripes board to board)
        for q in range(ns_):
            z0_, z1_ = za + (zb - za) * q / ns_, za + (zb - za) * (q + 1) / ns_
            S.quadg(((x0 + 0.004, 0, z1_), (x0 + bw - 0.004, 0, z1_), (x0 + bw - 0.004, 0, z0_), (x0 + 0.004, 0, z0_)), c)
# v3: the dark under-floor quad 1 mm below the planks is gone (it could z-fight with the planks at a distance)
for k in range(7):                                                                 # ink stains round the press
    cx, cz = random.uniform(11.8, 14.6), random.uniform(31.3, 33.3); r = random.uniform(0.08, 0.22)
    S.cylg((cx, 0.0015, cz), (cx, 0.002, cz), r, r, 8, (0.06, 0.055, 0.06), caps=True)
# office ceiling = loft floor (3.0), hall + loft ceiling (5.6)
S.boxg(X0, X1, CO, CO + 0.12, Z0, ZP - PT, C['oak'])
S.quadg(((X0, CH, Z0), (X1, CH, Z0), (X1, CH, Z1), (X0, CH, Z1)), C['oakd'])
for k in range(6):                                                                 # office beams across x (span front-back), bottom 2.8
    xb = X0 + 0.7 + k * 1.4; S.boxg(xb - 0.09, xb + 0.09, 2.8, CO, Z0, ZP - PT, C['beam'])
# walls: back (z Z1), west, east; plaster above a boarded dado
S.boxg(X0 - 0.3, X1 + 0.3, 0, CH + 0.05, Z1, Z1 + 0.3, C['wall'])
S.boxg(X1, X1 + 0.3, 0, CH + 0.05, ZF, Z1, C['wall'])
for (za, zb, ya, yb) in ((ZF, WWIN[0], 0, CH + 0.05), (WWIN[1], Z1, 0, CH + 0.05), (WWIN[0], WWIN[1], 0, WSILL), (WWIN[0], WWIN[1], WHEAD, CH + 0.05)):
    S.boxg(X0 - 0.3, X0, ya, yb, za, zb, C['wall'])
# front wall with the measured door, press window, boarded window; loft wall above
cols = [X0, BWIN[0], BWIN[1], PWIN[0], PWIN[1], DOOR_X[0], DOOR_X[1], X1]
solid = {0: [(0, CO)], 1: [(0, BSILL), (BHEAD, CO)], 2: [(0, CO)], 3: [(0, PSILL), (PHEAD, CO)], 4: [(0, CO)], 5: [(DOOR_H, CO)], 6: [(0, CO)]}
for i in range(7):
    for ya, yb in solid[i]: S.boxg(cols[i], cols[i + 1], ya, yb, ZF, Z0, C['wall'])
S.boxg(X0, X1, CO, CH + 0.05, ZF, Z0, C['walld'])
# dado boards (1.1 m) on the solid wall runs; dado rail
def dado_x(a, b, at, inward):
    za, zb = sorted((at, at + inward * 0.025)); n = max(1, int((b - a) / 0.16))
    for k in range(n): S.boxg(a + (b - a) * k / n + 0.003, a + (b - a) * (k + 1) / n - 0.003, 0, 1.1, za, zb, jit(C['oak'], 0.02))
    za, zb = sorted((at, at + inward * 0.05)); S.boxg(a, b, 1.1, 1.16, za, zb, C['oakl'])
def dado_z(a, b, at, inward):
    xa, xb = sorted((at, at + inward * 0.025)); n = max(1, int((b - a) / 0.16))
    for k in range(n): S.boxg(xa, xb, 0, 1.1, a + (b - a) * k / n + 0.003, a + (b - a) * (k + 1) / n - 0.003, jit(C['oak'], 0.02))
    xa, xb = sorted((at, at + inward * 0.05)); S.boxg(xa, xb, 1.1, 1.16, a, b, C['oakl'])
for a, b in ((X0, BWIN[0] - 0.08), (BWIN[1] + 0.08, PWIN[0] - 0.1), (PWIN[1] + 0.1, DOOR_X[0] - 0.14), (DOOR_X[1] + 0.14, X1)): dado_x(a, b, Z0, 1)
dado_x(X0, X1, Z1, -1)
for a, b in ((Z0, WWIN[0] - 0.08), (WWIN[1] + 0.08, Z1)): dado_z(a, b, X0, 1)
dado_z(Z0, Z1, X1, -1)
# skirting under the loft-front / partition top and hall wall posts
for zb in (31.2, 32.4, 33.6):
    for xp in (X0 + 0.1, X1 - 0.1): S.boxg(xp - 0.1, xp + 0.1, 0, 4.6, zb - 0.1, zb + 0.1, C['beam'])
# press window: frame, 5 x 2 glazing bars, deep sill; boarded windows (inside boards with gaps)
S.boxg(PWIN[0] - 0.1, PWIN[0], PSILL - 0.07, PHEAD + 0.06, Z0 - 0.02, Z0 + 0.03, C['oak']); S.boxg(PWIN[1], PWIN[1] + 0.1, PSILL - 0.07, PHEAD + 0.06, Z0 - 0.02, Z0 + 0.03, C['oak'])
S.boxg(PWIN[0] - 0.1, PWIN[1] + 0.1, PHEAD, PHEAD + 0.1, Z0 - 0.02, Z0 + 0.03, C['oak'])
S.boxg(PWIN[0] - 0.14, PWIN[1] + 0.14, PSILL - 0.06, PSILL, ZF + 0.05, Z0 + 0.16, C['oakl'])
for k in range(1, 5): xk = PWIN[0] + (PWIN[1] - PWIN[0]) * k / 5; S.boxg(xk - 0.02, xk + 0.02, PSILL, PHEAD, 26.56, 26.62, C['oakd'])
ym = (PSILL + PHEAD) / 2; S.boxg(PWIN[0], PWIN[1], ym - 0.025, ym + 0.025, 26.56, 26.62, C['oakd'])
S.boxg(PWIN[0], PWIN[1], PSILL, PSILL + 0.05, 26.54, 26.64, C['oakd']); S.boxg(PWIN[0], PWIN[1], PHEAD - 0.05, PHEAD, 26.54, 26.64, C['oakd'])
for k in range(5):                                                                 # front boarded window: 5 boards, 2 cm gaps
    ya = BSILL + k * (BHEAD - BSILL) / 5 + 0.01; yb = BSILL + (k + 1) * (BHEAD - BSILL) / 5 - 0.01
    S.boxg(BWIN[0] - 0.06, BWIN[1] + 0.06, ya, yb, Z0 - 0.01, Z0 + 0.02, jit(C['oakd'], 0.02))
S.beamg((BWIN[0], BSILL + 0.1, Z0 + 0.035), (BWIN[1], BHEAD - 0.1, Z0 + 0.035), 0.1, C['oak'], 0.025)
for k in range(4):                                                                 # west boarded window: 4 boards
    ya = WSILL + k * (WHEAD - WSILL) / 4 + 0.012; yb = WSILL + (k + 1) * (WHEAD - WSILL) / 4 - 0.012
    S.boxg(X0 - 0.01, X0 + 0.02, ya, yb, WWIN[0] - 0.06, WWIN[1] + 0.06, jit(C['oakd'], 0.02))
# front door (inside face, shut): jambs, head, 5 boards, ledges + brace, glazed top panel (3 panes), latch + bolt, threshold
DA, DB = DOOR_X
S.boxg(DA - 0.12, DA, 0, DOOR_H + 0.1, Z0 - 0.02, Z0 + 0.03, C['oak']); S.boxg(DB, DB + 0.12, 0, DOOR_H + 0.1, Z0 - 0.02, Z0 + 0.03, C['oak'])
S.boxg(DA - 0.12, DB + 0.12, DOOR_H, DOOR_H + 0.12, Z0 - 0.02, Z0 + 0.03, C['oak'])
for k in range(5):
    xa_ = DA + (DB - DA) * k / 5 + 0.004; xb_ = DA + (DB - DA) * (k + 1) / 5 - 0.004
    S.boxg(xa_, xb_, 0.01, DGL[0], 26.6, 26.64, jit(C['oak'], 0.03))
S.boxg(DA, DB, DGL[0], DGL[0] + 0.07, 26.6, 26.65, C['oakd']); S.boxg(DA, DB, DGL[1] - 0.04, DGL[1], 26.6, 26.65, C['oakd'])
for xk in (DA, 15.02, 15.32, DB - 0.06): S.boxg(xk, xk + 0.06, DGL[0], DGL[1], 26.6, 26.65, C['oakd'])
for yl in (0.25, 1.05): S.boxg(DA + 0.04, DB - 0.04, yl, yl + 0.12, 26.64, 26.67, C['oakd'])
S.beamg((DA + 0.12, 0.33, 26.655), (DB - 0.12, 1.02, 26.655), 0.1, C['oakd'], 0.03)
S.cylg((DA + 0.12, 1.0, 26.67), (DA + 0.12, 1.0, 26.71), 0.028, 0.028, 8, C['iron'])        # latch on the hinge-far side (straps outside hinge at x 15.68)
S.boxg(DA + 0.06, DA + 0.3, 1.1, 1.13, 26.67, 26.69, C['iron']); S.boxg(DA + 0.2, DA + 0.26, 1.6, 1.9, 26.67, 26.69, C['iron'])
S.boxg(DA, DB, 0, 0.02, ZF, Z0 + 0.05, C['stone'])
OBJ['Shell'] = S.tomesh('INT_TIMES_Shell', [M_VC]); BAKE.append(OBJ['Shell'])
# =============================== PARTITION + COUNTER + LOFT FRONT ===============================
P = MB()
OPEN = (12.0, 13.4); FLAP = (15.0, 16.4)
ZPa, ZPb = ZP - PT, ZP + PT
def screen(a, b):
    """timber dado to 1.0, half-glazed screen 1.0..2.2 (frames + bars, no glass), rail 2.2..2.4, boards 2.4..3.0"""
    P.boxg(a, b, 0, 1.0, ZPa, ZPb, C['oakl'])   # v3: lighter dado (was oak; baked 0.03-0.07)
    n = max(1, int((b - a) / 0.5))
    for k in range(n):                                                             # raised panels on both faces
        xa_, xb_ = a + (b - a) * k / n + 0.06, a + (b - a) * (k + 1) / n - 0.06
        P.boxg(xa_, xb_, 0.15, 0.85, ZPa - 0.012, ZPa, C['oak']); P.boxg(xa_, xb_, 0.15, 0.85, ZPb, ZPb + 0.012, C['oak'])
    P.boxg(a, b, 1.0, 1.06, ZPa - 0.03, ZPb + 0.03, C['oakl'])
    for k in range(n + 1):
        xk = a + (b - a) * k / n; P.boxg(xk - 0.035, xk + 0.035, 1.06, 2.2, ZPa + 0.01, ZPb - 0.01, C['oak'])
        if k < n:
            xm = xk + (b - a) / n / 2; P.boxg(xm - 0.012, xm + 0.012, 1.06, 2.2, ZP - 0.012, ZP + 0.012, C['oakd'])
    P.boxg(a, b, 1.62, 1.645, ZP - 0.012, ZP + 0.012, C['oakd'])
    P.boxg(a, b, 2.2, 2.4, ZPa, ZPb, C['oak']); P.boxg(a, b, 2.4, CO, ZPa, ZPb, C['oakd'])
screen(X0, OPEN[0]); screen(OPEN[1], FLAP[0]); screen(FLAP[1], X1)
P.boxg(OPEN[0] - 0.06, OPEN[0], 0, 2.25, ZPa - 0.02, ZPb + 0.02, C['oakl']); P.boxg(OPEN[1], OPEN[1] + 0.06, 0, 2.25, ZPa - 0.02, ZPb + 0.02, C['oakl'])
P.boxg(OPEN[0], OPEN[1], 2.2, CO, ZPa, ZPb, C['oakd']); P.boxg(OPEN[0] - 0.06, OPEN[1] + 0.06, 2.2, 2.28, ZPa - 0.02, ZPb + 0.02, C['oakl'])
# counter at the flap: office-side counter (z 29.62..30.14), fixed ends + the flap leaf (own node), hatch open above, header
CZa = 29.62
P.boxg(FLAP[0], FLAP[1], 0, 0.98, CZa + 0.04, ZPa, C['oakl'])
for k in range(3):
    xa_ = FLAP[0] + (FLAP[1] - FLAP[0]) * k / 3 + 0.06; xb_ = FLAP[0] + (FLAP[1] - FLAP[0]) * (k + 1) / 3 - 0.06
    P.boxg(xa_, xb_, 0.15, 0.85, CZa + 0.028, CZa + 0.04, C['oak'])
P.boxg(FLAP[0] - 0.04, FLAP[0] + 0.36, 0.98, 1.05, CZa - 0.04, ZPb + 0.06, C['oakl']); P.boxg(FLAP[1] - 0.36, FLAP[1] + 0.04, 0.98, 1.05, CZa - 0.04, ZPb + 0.06, C['oakl'])
P.boxg(FLAP[0], FLAP[1], 2.2, CO, ZPa, ZPb, C['oakd']); P.boxg(FLAP[0] - 0.05, FLAP[0], 1.05, 2.25, ZPa, ZPb, C['oakl']); P.boxg(FLAP[1], FLAP[1] + 0.05, 1.05, 2.25, ZPa, ZPb, C['oakl'])
P.boxg(FLAP[0] - 0.06, FLAP[1] + 0.06, 2.2, 2.28, ZPa - 0.03, ZPb, C['oakl'])
P.cylg((15.3, 1.05, 29.85), (15.3, 1.07, 29.85), 0.06, 0.06, 10, C['brass']); P.cylg((15.3, 1.07, 29.85), (15.3, 1.12, 29.85), 0.012, 0.03, 6, C['brass'])  # counter bell
# loft front above the partition (seen from the hall): floor-edge beam, rail with balusters, dark loft behind, crates + bales
P.boxg(X0, X1, CO - 0.2, CO + 0.12, ZPa - 0.02, ZPb + 0.06, C['beam'])
P.boxg(X0, X1, CO + 1.0, CO + 1.06, ZPb, ZPb + 0.07, C['oakl']); P.boxg(X0, X1, CO + 0.12, CO + 0.18, ZPb, ZPb + 0.06, C['oakd'])
for k in range(42):
    xk = X0 + 0.1 + k * (X1 - X0 - 0.2) / 41
    if 9.0 < xk < 9.95: continue                                                  # gap where the stair arrives
    P.boxg(xk - 0.02, xk + 0.02, CO + 0.18, CO + 1.0, ZPb + 0.01, ZPb + 0.05, C['oakd'])
for xk in (X0 + 0.05, 9.95, 13.15, X1 - 0.05): P.boxg(xk - 0.05, xk + 0.05, CO + 0.12, CO + 1.12, ZPb, ZPb + 0.1, C['oak'])
for (xa_, za_, w, h, c) in ((10.6, 28.4, 1.0, 0.7, C['oak']), (11.7, 27.9, 0.7, 0.6, C['oakd']), (14.0, 28.8, 1.2, 0.5, C['sack']), (15.6, 27.6, 0.9, 1.0, C['oak']), (12.6, 29.2, 0.6, 0.45, C['paperd'])):
    P.boxg(xa_, xa_ + w, CO + 0.12, CO + 0.12 + h, za_, za_ + 0.8, c)
OBJ['Partition'] = P.tomesh('INT_TIMES_Partition', [M_VC]); BAKE.append(OBJ['Partition'])
Fl = MB()                                                                         # counter flap leaf, hinge along the partition side (x 15.36..16.04)
Fl.boxg(FLAP[0] + 0.36, FLAP[1] - 0.36, 0.98, 1.05, CZa - 0.04, ZPb + 0.06, C['oakl'])
Fl.boxg(FLAP[0] + 0.4, FLAP[0] + 0.5, 1.0, 1.05, ZPa - 0.08, ZPa - 0.02, C['brass']); Fl.boxg(FLAP[1] - 0.5, FLAP[1] - 0.4, 1.0, 1.05, ZPa - 0.08, ZPa - 0.02, C['brass'])
OBJ['CounterFlap'] = Fl.tomesh('INT_TIMES_CounterFlap', [M_VC], origin_g=((FLAP[0] + FLAP[1]) / 2, 1.05, ZPb + 0.06)); BAKE.append(OBJ['CounterFlap'])
# =============================== TRUSSES (hall) ===============================
T_ = MB()
XM = (X0 + X1) / 2
for zt in (31.2, 32.4, 33.6):
    T_.boxg(X0, X1, 4.6, 4.82, zt - 0.09, zt + 0.09, C['beam'])                  # tie beam
    T_.boxg(XM - 0.09, XM + 0.09, 4.82, CH, zt - 0.08, zt + 0.08, C['beam'])     # king post
    for sx in (-1, 1):
        T_.beamg((XM + sx * 4.1, 4.75, zt), (XM, CH - 0.05, zt), 0.16, C['beam'], 0.14)     # principal rafters
        T_.beamg((XM + sx * 0.08, 4.9, zt), (XM + sx * 1.9, 5.1, zt), 0.1, C['oakd'], 0.08) # struts
    for sx in (-1, 1): T_.beamg((XM + sx * 4.1, 4.2, zt), (XM + sx * 3.4, 4.6, zt), 0.12, C['beam'])  # wall braces
T_.boxg(XM - 0.08, XM + 0.08, CH - 0.25, CH, ZP, Z1, C['beam'])                  # ridge
for sx in (-1, 1): T_.boxg(XM + sx * 2.1 - 0.07, XM + sx * 2.1 + 0.07, 5.12, 5.26, ZP, Z1, C['oakd'])  # purlins
OBJ['Trusses'] = T_.tomesh('INT_TIMES_Trusses', [M_VC]); BAKE.append(OBJ['Trusses'])
# =============================== PRESS (flatbed cylinder press, 3.2 x 1.6 x 1.8; lever, cylinder, bed as nodes) ===============================
Pr = MB()
PX0, PX1, PZ0, PZ1 = 11.6, 14.8, 31.72, 33.12; PZM = (PZ0 + PZ1) / 2      # 1.4 deep (brief 1.6): keeps 0.7 m aisles in front and behind
for zz in (PZ0, PZ1 - 0.12):                                                      # two cast side frames
    Pr.boxg(PX0, PX1, 0, 0.12, zz, zz + 0.12, C['iron'])
    Pr.boxg(PX0 + 0.05, PX1 - 0.05, 0.12, 0.85, zz + 0.01, zz + 0.11, C['iron'])
    for xa_ in (PX0 + 0.3, PX0 + 1.1, PX0 + 2.1, PX1 - 0.5):                       # lightening holes look: dark recesses
        Pr.boxg(xa_, xa_ + 0.35, 0.3, 0.68, zz - 0.002 if zz == PZ0 else zz + 0.112, zz + 0.002 if zz == PZ0 else zz + 0.114, C['black'])
    Pr.boxg(12.6, 13.8, 0.85, 1.75, zz + 0.01, zz + 0.11, C['iron'])                 # cylinder housing cheeks
    Pr.cylg((13.2, 1.3, zz - 0.02), (13.2, 1.3, zz + 0.14), 0.12, 0.12, 12, C['ironl'])  # bearing bosses
for xa_ in (PX0 + 0.1, PX1 - 0.2): Pr.boxg(xa_, xa_ + 0.1, 0.12, 0.8, PZ0 + 0.12, PZ1 - 0.12, C['iron'])  # end cross members
Pr.boxg(PX0, PX1, 0.8, 0.85, PZ0 + 0.12, PZ1 - 0.12, C['ironl'])                   # bed rails
Pr.boxg(12.55, 13.85, 1.72, 1.8, PZ0, PZ1, C['iron'])                              # top bridge
Pr.boxg(12.65, 13.75, 1.45, 1.75, PZ0 + 0.14, PZ0 + 0.3, C['ironl'])                # ink duct
for k in range(4): Pr.cylg((12.75 + k * 0.3, 1.6, PZ0 + 0.14), (12.75 + k * 0.3, 1.6, PZ1 - 0.14), 0.04, 0.04, 8, C['steel'], caps=False)  # ink rollers
# feed board (west, sloping) + delivery fly-board (east) with sheets
Mf = Matrix.Translation(g(PX0 + 0.2, 1.25, PZM)) @ Matrix.Rotation(math.radians(-14), 4, 'Y') @ Matrix.Translation(-g(PX0 + 0.2, 1.25, PZM))
Pr.boxg(PX0 - 0.4, PX0 + 0.6, 1.22, 1.26, PZ0 + 0.15, PZ1 - 0.15, C['oak'], Mf)
Pr.boxg(PX0 - 0.35, PX0 + 0.55, 1.26, 1.32, PZ0 + 0.22, PZ1 - 0.22, C['paper'], Mf)
Pr.beamg((PX0 - 0.3, 0.0, PZ0 + 0.2), (PX0 - 0.3, 1.17, PZ0 + 0.2), 0.05, C['iron']); Pr.beamg((PX0 - 0.3, 0.0, PZ1 - 0.2), (PX0 - 0.3, 1.17, PZ1 - 0.2), 0.05, C['iron'])
Pr.boxg(PX1 - 0.1, PX1 + 0.5, 0.95, 0.99, PZ0 + 0.2, PZ1 - 0.2, C['oak']); Pr.boxg(PX1 - 0.05, PX1 + 0.45, 0.99, 1.06, PZ0 + 0.26, PZ1 - 0.26, C['paper'])
for zz in (PZ0 + 0.22, PZ1 - 0.22): Pr.beamg((PX1 + 0.4, 0.0, zz), (PX1 + 0.4, 0.95, zz), 0.05, C['iron'])
# flywheel + crank on the near (south) side
Pr.cylg((13.9, 0.95, PZ0 - 0.06), (13.9, 0.95, PZ0 - 0.0), 0.62, 0.62, 24, C['iron'], caps=False)
Pr.cylg((13.9, 0.95, PZ0 - 0.07), (13.9, 0.95, PZ0 - 0.06), 0.55, 0.55, 24, C['iron'], caps=False)
for k in range(6):
    a = k * math.pi / 3; Pr.beamg((13.9, 0.95, PZ0 - 0.03), (13.9 + 0.56 * math.cos(a), 0.95 + 0.56 * math.sin(a), PZ0 - 0.03), 0.05, C['iron'])
Pr.cylg((13.9, 0.95, PZ0 - 0.12), (13.9, 0.95, PZ0 + 0.02), 0.08, 0.08, 10, C['ironl'])
Pr.boxg(PX0 + 0.4, PX0 + 0.75, 0.86, 0.9, PZ0 + 0.3, PZ0 + 0.6, C['brass'])            # maker's plate
OBJ['Press'] = Pr.tomesh('INT_TIMES_Press', [M_VC]); BAKE.append(OBJ['Press'])
Cy = MB()                                                                          # impression cylinder (axis along Godot Z), own node
Cy.cylg((13.2, 1.3, PZ0 + 0.13), (13.2, 1.3, PZ1 - 0.13), 0.3, 0.3, 20, C['steel'])
Cy.boxg(12.9, 13.5, 1.585, 1.6, PZ0 + 0.2, PZ1 - 0.2, C['black'])
for zz in (PZ0 + 0.13, PZ1 - 0.13): Cy.cylg((13.2, 1.3, zz - 0.015), (13.2, 1.3, zz + 0.015), 0.32, 0.32, 20, C['ironl'], caps=False)
OBJ['Press_Cylinder'] = Cy.tomesh('INT_TIMES_Press_Cylinder', [M_VC], origin_g=(13.2, 1.3, PZM)); BAKE.append(OBJ['Press_Cylinder'])
Bd = MB()                                                                          # type bed (slides along X under the cylinder), own node
Bd.boxg(11.9, 13.5, 0.85, 0.95, PZ0 + 0.16, PZ1 - 0.16, C['ironl'])
Bd.boxg(12.0, 13.4, 0.95, 0.98, PZ0 + 0.24, PZ1 - 0.24, C['ink'])
for k in range(6): Bd.boxg(12.0, 13.4, 0.98, 0.985, PZ0 + 0.28 + k * 0.17, PZ0 + 0.3 + k * 0.17, C['steel'])
OBJ['Press_Bed'] = Bd.tomesh('INT_TIMES_Press_Bed', [M_VC], origin_g=(12.7, 0.85, PZM)); BAKE.append(OBJ['Press_Bed'])
Lv = MB()                                                                          # pull lever: pivot at its foot on the east frame, swings about Godot Z
LP = (PX1 + 0.08, 0.55, PZ0 + 0.45)
Lv.cylg(LP, (LP[0] + 0.02, 0.55, LP[2] - 0.06), 0.06, 0.06, 10, C['ironl'])
Lv.beamg((LP[0], LP[1], LP[2] - 0.06), (LP[0] + 0.32, 1.55, LP[2] - 0.06), 0.045, C['iron'])
Lv.cylg((LP[0] + 0.32, 1.55, LP[2] - 0.06), (LP[0] + 0.37, 1.72, LP[2] - 0.06), 0.035, 0.03, 8, C['oak'])
OBJ['Press_Lever'] = Lv.tomesh('INT_TIMES_Press_Lever', [M_VC], origin_g=LP); BAKE.append(OBJ['Press_Lever'])
# =============================== FURNITURE + PROPS ===============================
Fm = MB()
CHAIRS = []
def chair(x, z, yaw_deg, swivel=False):
    """v3: every chair is its own node INT_TIMES_Chair_NN (origin = seat centre on the floor). The back is on the chair's local +Z;
    yaw_deg turns that back (Blender Z rotation), so the seat faces the opposite way: 0 = faces -Z, 90 = faces -X, -90 = faces +X."""
    global Fm
    keep = Fm; Fm = MB()
    _chair(x, z, yaw_deg, swivel)
    o = Fm.tomesh('INT_TIMES_Chair_%02d' % (len(CHAIRS) + 1), [M_VC], origin_g=(x, 0, z)); BAKE.append(o); CHAIRS.append(dict(name=o.name, godot=[x, 0, z], back_yaw_deg=yaw_deg, swivel=swivel)); OBJ[o.name] = o
    Fm = keep
def _chair(x, z, yaw_deg, swivel=False):
    M = Matrix.Translation(g(x, 0, z)) @ Matrix.Rotation(math.radians(yaw_deg), 4, 'Z') @ Matrix.Translation(-g(x, 0, z))
    if swivel:
        Fm.cylg((x, 0.44, z), (x, 0.49, z), 0.21, 0.21, 12, C['oakl']); Fm.cylg((x, 0.1, z), (x, 0.44, z), 0.03, 0.03, 6, C['iron'])
        for a in range(4):
            an = a * math.pi / 2; Fm.beamg((x, 0.1, z), (x + 0.26 * math.cos(an), 0.03, z + 0.26 * math.sin(an)), 0.035, C['iron'])
        Fm.boxg(x - 0.19, x + 0.19, 0.62, 0.86, z + 0.17, z + 0.21, C['oak'], M)
        a_ = math.radians(yaw_deg); px_, pz_ = x + 0.19 * math.sin(a_), z + 0.19 * math.cos(a_)   # v3: the back post turns with the back (was left at +Z)
        Fm.beamg((px_, 0.49, pz_), (px_, 0.62, pz_), 0.03, C['iron'])
        return
    Fm.boxg(x - 0.2, x + 0.2, 0.43, 0.47, z - 0.2, z + 0.2, C['oakl'], M)
    for sx in (-1, 1):
        for sz in (-1, 1): Fm.boxg(x + sx * 0.17 - 0.02, x + sx * 0.17 + 0.02, 0, 0.9 if sz > 0 else 0.43, z + sz * 0.17 - 0.02, z + sz * 0.17 + 0.02, C['oakd'], M)
    Fm.boxg(x - 0.19, x + 0.19, 0.72, 0.88, z + 0.16, z + 0.19, C['oak'], M)
def desk(x0, x1, z0, z1, top=0.76, drawers='R'):
    Fm.boxg(x0, x1, top - 0.04, top, z0, z1, C['oakl'])
    for xa_ in ((x0, x0 + 0.42) if drawers in 'LB' else (x0, x0 + 0.05)), ((x1 - 0.42, x1) if drawers in 'RB' else (x1 - 0.05, x1)):
        Fm.boxg(xa_[0], xa_[1], 0, top - 0.04, z0 + 0.02, z1 - 0.02, C['oak'])
    for xa_ in ([(x1 - 0.4, x1 - 0.02)] if drawers in 'RB' else []) + ([(x0 + 0.02, x0 + 0.4)] if drawers in 'LB' else []):
        for k in range(3):
            y0 = 0.06 + k * 0.22; Fm.boxg(xa_[0], xa_[1], y0, y0 + 0.19, z0, z0 + 0.02, C['oakd']); Fm.boxg((xa_[0] + xa_[1]) / 2 - 0.04, (xa_[0] + xa_[1]) / 2 + 0.04, y0 + 0.08, y0 + 0.1, z0 - 0.015, z0, C['brass'])
    Fm.boxg(x0 + 0.05, x1 - 0.05, 0.3, top - 0.04, z1 - 0.04, z1 - 0.02, C['oakd'])
def lamp(x, y, z, glow, name):
    """green-shade desk lamp; the bulb is a _Glow child (own node, toggled at dark)"""
    Fm.cylg((x, y, z), (x, y + 0.025, z), 0.08, 0.08, 10, C['brass']); Fm.cylg((x, y + 0.025, z), (x, y + 0.36, z), 0.012, 0.012, 6, C['brass'])
    Fm.beamg((x, y + 0.36, z), (x, y + 0.36, z - 0.12), 0.015, C['brass'])
    Fm.cylg((x - 0.2, y + 0.36, z - 0.14), (x + 0.2, y + 0.36, z - 0.14), 0.07, 0.07, 10, C['green'], caps=True, rot=0.0)
    glow.cylg((x - 0.16, y + 0.335, z - 0.14), (x + 0.16, y + 0.335, z - 0.14), 0.035, 0.035, 6, (1, 1, 1))
# --- front office ---
# typewriter desk (1.2 x 0.7): typist faces -Z (toward the press window light)
TX0, TX1, TZ0, TZ1 = 12.4, 13.6, 27.6, 28.3
desk(TX0, TX1, TZ0, TZ1, 0.76, 'R'); chair(13.0, TZ1 + 0.15 + 0.21, 0, swivel=True)   # v3: was yaw 180 = back to the desk; now faces the desk (-Z), seat edge 15 cm off the desk
# upright typewriter (1900s): body, keys, carriage, platen, paper
TWX, TWZ = 12.95, 27.98
Fm.boxg(TWX - 0.2, TWX + 0.2, 0.76, 0.86, TWZ - 0.17, TWZ + 0.12, C['black'])
Mk = Matrix.Translation(g(TWX, 0.86, TWZ + 0.12)) @ Matrix.Rotation(math.radians(-20), 4, 'X') @ Matrix.Translation(-g(TWX, 0.86, TWZ + 0.12))
for r_ in range(4):
    for k in range(9):
        Fm.cylg((TWX - 0.16 + k * 0.04, 0.86 + 0.012, TWZ + 0.1 - r_ * 0.045), (TWX - 0.16 + k * 0.04, 0.875 + 0.012, TWZ + 0.1 - r_ * 0.045), 0.012, 0.012, 6, C['cream'])
Fm.boxg(TWX - 0.17, TWX + 0.17, 0.86, 1.0, TWZ - 0.17, TWZ - 0.06, C['black'])
Fm.cylg((TWX - 0.26, 1.03, TWZ - 0.13), (TWX + 0.26, 1.03, TWZ - 0.13), 0.035, 0.035, 10, C['ink'])
Fm.boxg(TWX + 0.26, TWX + 0.3, 1.02, 1.04, TWZ - 0.14, TWZ - 0.04, C['steel'])
Fm.cylg((TWX + 0.08, 0.9, TWZ - 0.1), (TWX + 0.08, 0.9, TWZ - 0.1), 0.0, 0.0, 3, C['black'], caps=False) if False else None
Fm.boxg(13.35, 13.55, 0.76, 0.86, 27.7, 27.95, C['paperd'])                          # copy basket
Fm.cylg((12.55, 0.76, 28.15), (12.55, 0.77, 28.15), 0.04, 0.04, 8, C['iron']); Fm.cylg((12.55, 0.77, 28.15), (12.55, 0.95, 28.15), 0.003, 0.002, 4, C['steel'])  # copy spike
for k in range(5): Fm.boxg(12.5, 12.6, 0.8 + k * 0.012, 0.81 + k * 0.012, 28.1, 28.2, C['paper'])
GL = MB()
lamp(13.35, 0.76, 28.2, GL, 'TypistLamp')
# reading stand (slope desk 1.6 x 0.6, 1.2 high) against the partition, west; today's issue open on it
RX0, RX1, RZ0, RZ1 = 9.3, 10.9, 29.45, 30.05
for xa_ in (RX0, RX1 - 0.06): Fm.boxg(xa_, xa_ + 0.06, 0, 1.15, RZ1 - 0.08, RZ1, C['oakd']); Fm.boxg(xa_, xa_ + 0.06, 0, 0.95, RZ0, RZ0 + 0.06, C['oakd'])
Fm.boxg(RX0, RX1, 0.2, 0.25, RZ0, RZ1, C['oak'])
Ms = Matrix.Translation(g((RX0 + RX1) / 2, 1.05, (RZ0 + RZ1) / 2)) @ Matrix.Rotation(math.radians(-20), 4, 'X') @ Matrix.Translation(-g((RX0 + RX1) / 2, 1.05, (RZ0 + RZ1) / 2))
Fm.boxg(RX0 - 0.02, RX1 + 0.02, 1.01, 1.05, RZ0 - 0.02, RZ1, C['oakl'], Ms)
Fm.boxg(RX0 - 0.02, RX1 + 0.02, 1.0, 1.08, RZ0 - 0.05, RZ0 - 0.02, C['oakd'], Ms)
for k in range(8): Fm.boxg(RX0 + 0.1 + k * 0.18, RX0 + 0.16 + k * 0.18, 0.25, 0.36, RZ0 + 0.1, RZ1 - 0.1, C['paperd'])   # stacked back issues on the shelf
# back-issue rack (rods with hanging folded papers) on the west wall
for zr in (27.3, 28.9): Fm.boxg(X0, X0 + 0.32, 0, 1.3, zr - 0.03, zr + 0.03, C['oakd'])
for yr in (0.55, 1.2): Fm.cylg((X0 + 0.25, yr, 27.3), (X0 + 0.25, yr, 28.9), 0.012, 0.012, 6, C['brass'])
# ticker on a glass-dome pedestal + bench under the press window
Fm.cylg((10.35, 0, 28.0), (10.35, 0.04, 28.0), 0.18, 0.18, 10, C['oakd']); Fm.cylg((10.35, 0.04, 28.0), (10.35, 0.95, 28.0), 0.045, 0.06, 8, C['oak'])
Fm.cylg((10.35, 0.95, 28.0), (10.35, 1.0, 28.0), 0.14, 0.14, 12, C['oakl']); Fm.boxg(10.27, 10.43, 1.0, 1.1, 27.94, 28.06, C['brass'])
Fm.cylg((10.35, 1.0, 28.0), (10.35, 1.22, 28.0), 0.12, 0.12, 12, C['glassd'], caps=False); Fm.cylg((10.35, 1.22, 28.0), (10.35, 1.28, 28.0), 0.12, 0.02, 12, C['glassd'], caps=False)
Fm.boxg(11.2, 12.7, 0, 0.45, Z0, Z0 + 0.38, C['oak']); Fm.boxg(11.18, 12.72, 0.45, 0.49, Z0, Z0 + 0.4, C['oakl'])
# newspaper bundles by the door (6, tied), 0.5 x 0.4 x 0.3
BUN = [(16.25, 0.0, 27.15), (16.8, 0.0, 27.15), (16.25, 0.0, 27.65), (16.8, 0.0, 27.65), (16.5, 0.3, 27.4), (17.0, 0.3, 27.45)]
for (bx, by, bz) in BUN:
    Fm.boxg(bx - 0.25, bx + 0.25, by, by + 0.29, bz - 0.2, bz + 0.2, jit(C['paper'], 0.03))
    Fm.boxg(bx - 0.255, bx + 0.255, by + 0.29, by + 0.296, bz - 0.01, bz + 0.01, C['string']); Fm.boxg(bx - 0.01, bx + 0.01, by + 0.29, by + 0.296, bz - 0.205, bz + 0.205, C['string'])
# wall telephone box (east wall, front office) + wall clock (front wall above the door side)
Fm.boxg(X1 - 0.14, X1, 1.2, 1.62, 28.85, 29.15, C['oak']); Fm.cylg((X1 - 0.14, 1.5, 28.95), (X1 - 0.2, 1.5, 28.95), 0.03, 0.04, 8, C['black'])
Fm.cylg((X1 - 0.16, 1.45, 29.2), (X1 - 0.16, 1.35, 29.2), 0.02, 0.025, 6, C['black']); Fm.boxg(X1 - 0.16, X1 - 0.14, 1.28, 1.3, 29.0, 29.1, C['oakd'])
for zb in (28.88, 29.02): Fm.cylg((X1 - 0.14, 1.56, zb), (X1 - 0.17, 1.56, zb), 0.025, 0.025, 8, C['brass'])
Fm.cylg((13.8, 2.45, Z0), (13.8, 2.45, Z0 + 0.06), 0.17, 0.17, 16, C['oakd'])
# --- press hall ---
# Linotype (1.6 x 1.2 x 2.1) on the west wall
LX0, LX1, LZ0, LZ1 = 8.97, 10.17, 31.65, 33.25
Fm.boxg(LX0 + 0.1, LX1 - 0.2, 0, 0.8, LZ0 + 0.2, LZ1 - 0.2, C['iron'])
Fm.boxg(LX0 + 0.05, LX0 + 0.55, 0.8, 2.1, LZ0 + 0.3, LZ1 - 0.3, C['iron'])          # magazine / upright
Mm = Matrix.Translation(g(LX0 + 0.5, 1.6, (LZ0 + LZ1) / 2)) @ Matrix.Rotation(math.radians(30), 4, 'Y') @ Matrix.Translation(-g(LX0 + 0.5, 1.6, (LZ0 + LZ1) / 2))
Fm.boxg(LX0 + 0.45, LX0 + 0.62, 1.1, 2.0, LZ0 + 0.25, LZ1 - 0.25, C['ironl'], Mm)
Fm.boxg(LX0 + 0.55, LX1 - 0.05, 0.8, 0.92, LZ0 + 0.3, LZ1 - 0.3, C['ironl'])
Mkb = Matrix.Translation(g(LX1 - 0.25, 0.95, (LZ0 + LZ1) / 2)) @ Matrix.Rotation(math.radians(-25), 4, 'Y') @ Matrix.Translation(-g(LX1 - 0.25, 0.95, (LZ0 + LZ1) / 2))
Fm.boxg(LX1 - 0.45, LX1 - 0.05, 0.92, 0.98, LZ0 + 0.35, LZ1 - 0.35, C['black'], Mkb)
for k in range(6):
    for r_ in range(3): Fm.boxg(LX1 - 0.4 + r_ * 0.11, LX1 - 0.33 + r_ * 0.11, 0.98, 1.0, LZ0 + 0.4 + k * 0.13, LZ0 + 0.47 + k * 0.13, C['cream'], Mkb)
Fm.cylg((LX0 + 0.75, 1.15, LZ0 + 0.3), (LX0 + 0.75, 1.15, LZ1 - 0.3), 0.1, 0.1, 10, C['steel'], caps=False)   # metal pot
Fm.boxg(LX0 + 0.3, LX0 + 0.5, 0.8, 1.35, LZ1 - 0.35, LZ1 - 0.2, C['ironl'])
# v3: the stray 'operator stool' inside the linotype footprint is gone (the chair below is the operator's seat)
chair(LX1 + 0.35, (LZ0 + LZ1) / 2, 90)
# type cases (compositor's frame 2.0 x 0.6 x 1.4) on the back wall, sloped upper cases
CX0, CX1, CZ0, CZ1 = 9.1, 11.1, 33.85, 34.45
Fm.boxg(CX0, CX1, 0, 0.95, CZ0 + 0.05, CZ1, C['oak'])
for k in range(8): Fm.boxg(CX0 + 0.05, CX1 - 0.05, 0.08 + k * 0.105, 0.17 + k * 0.105, CZ0 + 0.03, CZ0 + 0.05, C['oakd'])
Mc = Matrix.Translation(g((CX0 + CX1) / 2, 0.95, CZ0)) @ Matrix.Rotation(math.radians(-25), 4, 'X') @ Matrix.Translation(-g((CX0 + CX1) / 2, 0.95, CZ0))
Fm.boxg(CX0, CX1, 0.95, 1.0, CZ0 - 0.05, CZ1 - 0.1, C['oakl'], Mc)
Fm.boxg(CX0 + 0.1, CX1 - 0.1, 1.0, 1.42, CZ1 - 0.08, CZ1, C['oak'])
Fm.boxg(CX0 + 0.2, CX0 + 0.4, 1.0, 1.04, CZ0 + 0.05, CZ0 + 0.1, C['steel'])         # composing stick
# morgue / back-issue cabinets (2.4 x 0.5 x 2.0) on the back wall
MX0, MX1, MZ0 = 11.5, 13.9, 33.95
Fm.boxg(MX0, MX1, 0, 2.0, MZ0, Z1, C['oak']); Fm.boxg(MX0 - 0.03, MX1 + 0.03, 2.0, 2.06, MZ0 - 0.03, Z1, C['oakl'])
# paper stock: rolls + reams (east back corner), ink cans, galley trays
for k, (rx, ry, rz) in enumerate(((16.2, 0.3, 34.1), (16.85, 0.3, 34.1), (16.52, 0.86, 34.1), (17.0, 0.3, 33.45))):
    za_, zb_ = (rz - 0.42 if k < 3 else rz - 0.4), rz + 0.3      # v3: rolls wrapped in brown kraft with string bands and paler newsprint ends (were a bare 0.66 white: 'big white shape')
    Fm.cylg((rx, ry, za_), (rx, ry, zb_), 0.29, 0.29, 14, C['kraft'], caps=False)
    for zc_ in (za_, zb_): Fm.cylg((rx, ry, zc_ - 0.002), (rx, ry, zc_ + 0.002), 0.285, 0.285, 14, C['kraftd']); Fm.cylg((rx, ry, zc_ - 0.004), (rx, ry, zc_ + 0.004), 0.2, 0.2, 12, C['sack'])   # wrapped ends, newsprint showing in the middle
    for zb2 in (za_ + 0.12, (za_ + zb_) / 2, zb_ - 0.12): Fm.cylg((rx, ry, zb2 - 0.012), (rx, ry, zb2 + 0.012), 0.293, 0.293, 14, C['twine'], caps=False)
    Fm.cylg((rx, ry, zb_), (rx, ry, zb_ + 0.01), 0.06, 0.06, 8, C['oakd'])
for k in range(4): Fm.boxg(15.75, 16.35, k * 0.12, k * 0.12 + 0.11, 33.0, 33.45, C['kraft'] if k % 2 else C['kraftd']); Fm.boxg(15.74, 16.36, k * 0.12 + 0.04, k * 0.12 + 0.07, 33.0, 33.45, C['paperd'])   # reams in kraft wrap, newsprint edge strip
for k, (ix, iz) in enumerate(((15.6, 33.7), (15.75, 33.75), (15.68, 33.95))): Fm.cylg((ix, 0, iz), (ix, 0.2, iz), 0.08, 0.08, 10, C['black']); Fm.cylg((ix, 0.2, iz), (ix, 0.205, iz), 0.07, 0.07, 10, C['ironl'])
Fm.boxg(14.9, 15.5, 0.0, 0.75, 33.95, 34.4, C['oakd']); Fm.boxg(14.85, 15.55, 0.75, 0.79, 33.9, 34.45, C['oakl'])   # galley bench
for k in range(3): Fm.boxg(14.95, 15.45, 0.79 + k * 0.03, 0.81 + k * 0.03, 34.0 + k * 0.02, 34.3 + k * 0.02, C['steel'])
# drying rack: lines across the east hall with hanging sheets (overhead, bottom 1.95)
for zr in (31.75, 32.25, 32.75):
    Fm.cylg((14.95, 2.45, zr), (X1 - 0.05, 2.45, zr), 0.006, 0.006, 4, C['string'], caps=False)
for zr in (31.75, 32.25, 32.75): Fm.beamg((14.95, 2.45, zr), (14.95, 4.6, zr), 0.008, C['string'])
Fm.boxg(14.91, 14.99, 2.45, 2.5, 31.6, 32.9, C['oakd'])
# editor's roll-top desk (1.5 x 0.8 x 1.2) on the east wall, editor faces +X
EX0, EX1, EZ0, EZ1 = 16.55, X1, 30.55, 32.05
Fm.boxg(EX0, EX1, 0, 0.72, EZ0, EZ0 + 0.42, C['oak']); Fm.boxg(EX0, EX1, 0, 0.72, EZ1 - 0.42, EZ1, C['oak'])
for zz in (EZ0, EZ1 - 0.42):
    for k in range(4): Fm.boxg(EX0 - 0.015, EX0, 0.05 + k * 0.165, 0.2 + k * 0.165, zz + 0.03, zz + 0.39, C['oakd'])
Fm.boxg(EX0 - 0.03, EX1, 0.72, 0.76, EZ0 - 0.02, EZ1 + 0.02, C['oakl'])
Fm.boxg(EX1 - 0.32, EX1, 0.76, 1.2, EZ0, EZ1, C['oak'])                               # pigeon-hole back
for k in range(5):
    for r_ in range(2): Fm.boxg(EX1 - 0.33, EX1 - 0.31, 0.8 + r_ * 0.2, 0.96 + r_ * 0.2, EZ0 + 0.06 + k * 0.28, EZ0 + 0.3 + k * 0.28, C['oakd'])
for zz in (EZ0, EZ1 - 0.04):                                                           # S-curve side cheeks + tambour (rolled up, on top)
    Fm.boxg(EX1 - 0.62, EX1, 0.76, 0.86, zz, zz + 0.04, C['oak']); Fm.boxg(EX1 - 0.48, EX1, 0.86, 1.02, zz, zz + 0.04, C['oak']); Fm.boxg(EX1 - 0.36, EX1, 1.02, 1.2, zz, zz + 0.04, C['oak'])
Fm.cylg((EX1 - 0.3, 1.24, EZ0), (EX1 - 0.3, 1.24, EZ1), 0.06, 0.06, 10, C['oakd'])
for k in range(4): Fm.boxg(EX0 + 0.08 + k * 0.03, EX0 + 0.4, 0.76 + k * 0.006, 0.766 + k * 0.006, EZ0 + 0.5, EZ0 + 0.85, C['paper'])  # proofs
GLE = MB()                                                                          # v3: each desk lamp has its own Glow node
lamp(EX0 + 0.35, 0.76, EZ1 - 0.15, GLE, 'EditorLamp')
chair(EX0 - 0.15 - 0.21, (EZ0 + EZ1) / 2, -90, swivel=True)   # faces the roll-top desk (+X), seat edge 15 cm off it
# loft stair (decor, against the partition's hall side, rising west to the loft at 3.0), STAFF chain at its foot
St = MB()
SW = 0.7; NST = 14; SX1, SX0 = 11.9, 9.0; RUN = (SX1 - SX0) / NST; RISE = CO / (NST + 1)
for k in range(NST):
    xa_ = SX1 - (k + 1) * RUN; St.boxg(xa_, xa_ + RUN, 0, (k + 1) * RISE, ZPb, ZPb + SW, C['oak']); St.boxg(xa_ - 0.02, xa_ + RUN, (k + 1) * RISE - 0.03, (k + 1) * RISE, ZPb, ZPb + SW, C['oakl'])
for k in range(NST):
    xa_ = SX1 - (k + 1) * RUN; St.boxg(xa_, xa_ + RUN, 0.2, (k + 1) * RISE + 0.08, ZPb + SW, ZPb + SW + 0.05, C['oakd'])
    St.boxg(xa_ + RUN / 2 - 0.02, xa_ + RUN / 2 + 0.02, (k + 1) * RISE + 0.08, (k + 1) * RISE + 0.9, ZPb + SW + 0.01, ZPb + SW + 0.04, C['oakl'])
St.beamg((SX1, 1.0, ZPb + SW + 0.025), (SX0, CO + 0.95, ZPb + SW + 0.025), 0.06, C['oakd'], 0.05)
St.boxg(SX1 - 0.06, SX1 + 0.06, 0, 1.1, ZPb + SW - 0.03, ZPb + SW + 0.09, C['oakd']); St.cylg((SX1, 1.1, ZPb + SW + 0.03), (SX1, 1.2, ZPb + SW + 0.03), 0.05, 0.03, 8, C['oakd'])
for k in range(8):
    t0, t1 = k / 8, (k + 1) / 8; sag = lambda t: 0.85 - 0.1 * math.sin(math.pi * t)
    St.cylg((SX1 + 0.06, sag(t0), ZPb + SW + 0.03 - SW * t0 + 0.0), (SX1 + 0.06, sag(t1), ZPb + SW + 0.03 - SW * t1), 0.01, 0.01, 4, C['iron'], caps=False)
OBJ['Stairs'] = St.tomesh('INT_TIMES_Stairs', [M_VC]); BAKE.append(OBJ['Stairs'])
# pendant lamp over the press (shade + _Glow child), own node at its hook on the middle truss
Pd = MB(); Pg = MB(); PDX, PDZ, PDY = 13.2, 32.3, 2.85
Pd.cylg((PDX, PDY + 0.3, PDZ), (PDX, 4.6, PDZ), 0.006, 0.006, 4, C['iron'], caps=False)
Pd.cylg((PDX, PDY, PDZ), (PDX, PDY + 0.22, PDZ), 0.36, 0.06, 14, C['green'], caps=False); Pd.cylg((PDX, PDY + 0.22, PDZ), (PDX, PDY + 0.3, PDZ), 0.06, 0.04, 8, C['brass'])
Pg.cylg((PDX, PDY + 0.06, PDZ), (PDX, PDY + 0.17, PDZ), 0.06, 0.05, 8, (1, 1, 1))
OBJ['PressPendant'] = Pd.tomesh('INT_TIMES_PressPendant', [M_VC], origin_g=(PDX, 4.6, PDZ)); BAKE.append(OBJ['PressPendant'])
og = Pg.tomesh('INT_TIMES_PressPendant_Glow', [M_LAMP], origin_g=(PDX, 4.6, PDZ)); og.parent = OBJ['PressPendant']; og.location = (0, 0, 0); OBJ['PressPendant_Glow'] = og
OBJ['Furniture'] = Fm.tomesh('INT_TIMES_Furniture', [M_VC]); BAKE.append(OBJ['Furniture'])
OBJ['TypistLamp_Glow'] = GL.tomesh('INT_TIMES_TypistLamp_Glow', [M_LAMP], origin_g=(13.35, 0.76, 28.2))
OBJ['EditorLamp_Glow'] = GLE.tomesh('INT_TIMES_EditorLamp_Glow', [M_LAMP], origin_g=(EX0 + 0.35, 0.76, EZ1 - 0.15))
# candlestick telephone on the roll-top (own node: it rings / shakes)
Ph = MB(); PHX, PHZ = EX0 + 0.25, EZ0 + 0.25
Ph.cylg((PHX, 0.76, PHZ), (PHX, 0.79, PHZ), 0.06, 0.055, 10, C['black']); Ph.cylg((PHX, 0.79, PHZ), (PHX, 1.03, PHZ), 0.014, 0.014, 6, C['black'])
Ph.cylg((PHX, 1.03, PHZ), (PHX - 0.05, 1.07, PHZ), 0.025, 0.035, 8, C['black']); Ph.beamg((PHX + 0.01, 0.98, PHZ), (PHX + 0.06, 0.98, PHZ), 0.012, C['steel'])
Ph.cylg((PHX + 0.06, 0.93, PHZ), (PHX + 0.06, 1.02, PHZ), 0.018, 0.022, 6, C['black'])
OBJ['CandlestickPhone'] = Ph.tomesh('INT_TIMES_CandlestickPhone', [M_VC], origin_g=(PHX, 0.76, PHZ)); BAKE.append(OBJ['CandlestickPhone'])
# =============================== SIGNS / PRINT (atlas) ===============================
Sg = MB(uv=True)
# framed front pages: 4 on the west wall (office), 3 on the east wall (office); frames are in Decor
FP = [((X0 + 0.035, 1.9, 27.45 + k * 0.72), (1, 0, 0)) for k in range(4)] + [((X1 - 0.035, 1.9, 27.45 + k * 0.72), (-1, 0, 0)) for k in (0, 1)] + [((X1 - 0.035, 1.9, 29.65), (-1, 0, 0))]
for i, (c, n) in enumerate(FP): Sg.sign('front_%d' % i, c, 0.5, 0.67, n)
# today's issue on the slope desk (sloped 20 deg toward the reader at -Z)
u = lambda y, z: (y, z)
ca, sa = math.cos(math.radians(20)), math.sin(math.radians(20)); yc, zc = 1.05 + 0.031, (RZ0 + RZ1) / 2
hd = 0.27
Sg.signq('today', [(RX1 - 0.12, yc - hd * sa + 0.004, zc - hd * ca), (RX0 + 0.12, yc - hd * sa + 0.004, zc - hd * ca), (RX0 + 0.12, yc + hd * sa + 0.004, zc + hd * ca), (RX1 - 0.12, yc + hd * sa + 0.004, zc + hd * ca)])   # reader at -Z looking +Z: right = -X
# masthead board over the office side of the partition (centred over the counter + mid run), ENQUIRIES card at the hatch
Sg.sign('masthead', (14.6, 2.6, ZPa - 0.012), 2.6, 0.38, (0, 0, -1))
Sg.sign('enquiries', ((FLAP[0] + FLAP[1]) / 2, 2.07, ZPa - 0.035), 0.6, 0.18, (0, 0, -1)); Sg.sign('enquiries', ((FLAP[0] + FLAP[1]) / 2, 2.07, ZPa - 0.025), 0.6, 0.18, (0, 0, 1))   # hangs in the open hatch: both faces
Sg.sign('psycorp', (10.41, 1.62, Z0 + 0.012), 0.36, 0.47, (0, 0, 1))
Sg.sign('staff', (SX1 + 0.075, 0.84, ZPb + 0.38), 0.28, 0.1, (1, 0, 0))
Sg.sign('editor', (EX1 - 0.33, 1.1, (EZ0 + EZ1) / 2), 0.25, 0.09, (-1, 0, 0))
Sg.sign('linotype', (LX0 + 0.56, 1.9, (LZ0 + LZ1) / 2), 0.4, 0.08, (1, 0, 0))
Sg.sign('backissues', ((MX0 + MX1) / 2, 1.9, MZ0 - 0.005), 0.8, 0.16, (0, 0, -1))
Sg.sign('drawers', ((MX0 + MX1) / 2, 0.95, MZ0 - 0.004), 2.3, 1.75, (0, 0, -1))
Sg.sign('clock', (13.8, 2.45, Z0 + 0.065), 0.32, 0.32, (0, 0, 1))
Sg.signq('typecase', [(CX1 - 0.05, 0.975, CZ0 + 0.0), (CX0 + 0.05, 0.975, CZ0 + 0.0), (CX0 + 0.05, 0.975 + 0.5 * 0.42, CZ0 + 0.5 * 0.906), (CX1 - 0.05, 0.975 + 0.5 * 0.42, CZ0 + 0.5 * 0.906)])
Sg.signq('typesheet', [(TWX - 0.1, 1.03, TWZ - 0.1), (TWX + 0.1, 1.03, TWZ - 0.1), (TWX + 0.1, 1.2, TWZ - 0.16), (TWX - 0.1, 1.2, TWZ - 0.16)])
Sg.signq('ticker', [(10.39, 1.111, 28.11), (10.39, 1.111, 27.89), (10.36, 1.111, 27.89), (10.36, 1.111, 28.11)])   # read from +X (IA_Ticker)
for (bx, by, bz) in BUN: Sg.signq('bundle', [(bx + 0.24, by + 0.297, bz - 0.19), (bx - 0.24, by + 0.297, bz - 0.19), (bx - 0.24, by + 0.297, bz + 0.19), (bx + 0.24, by + 0.297, bz + 0.19)])   # read from the door side
# back-issue rack papers (hung over the rods, facing +X) - two rows
for yr in (0.55, 1.2): Sg.signq('rackpaper', [(X0 + 0.26, yr - 0.42, 28.85), (X0 + 0.26, yr - 0.42, 27.35), (X0 + 0.26, yr - 0.0, 27.35), (X0 + 0.26, yr - 0.0, 28.85)][::1])
# drying sheets on the lines (both faces), fly-board + feed board sheets
for zr in (31.75, 32.25, 32.75):
    for k in range(5):
        xa_ = 15.1 + k * 0.44; key = 'sheet' if (k + int(zr * 4)) % 2 else 'sheet2'
        Sg.signq(key, [(xa_ + 0.34, 1.97, zr - 0.003), (xa_, 1.97, zr - 0.003), (xa_, 2.44, zr - 0.003), (xa_ + 0.34, 2.44, zr - 0.003)])   # faces -Z
        Sg.signq(key, [(xa_, 1.97, zr + 0.003), (xa_ + 0.34, 1.97, zr + 0.003), (xa_ + 0.34, 2.44, zr + 0.003), (xa_, 2.44, zr + 0.003)])   # faces +Z
Sg.signq('sheet', [(PX1 + 0.44, 1.065, PZ1 - 0.27), (PX1 + 0.44, 1.065, PZ0 + 0.27), (PX1 - 0.04, 1.065, PZ0 + 0.27), (PX1 - 0.04, 1.065, PZ1 - 0.27)])   # read from +X (printer's devil)
OBJ['Signs'] = Sg.tomesh('INT_TIMES_Signs', [M_SIGN]); BAKE.append(OBJ['Signs'])
# frames for the front pages, ticker tape basket, clock rim -> Decor
Dm = MB()
for (c, n) in FP:
    x, y, z = c; xa_, xb_ = sorted((x - n[0] * 0.034, x - n[0] * 0.004))          # frame behind the page, larger than it
    Dm.boxg(xa_, xb_, y - 0.375, y + 0.375, z - 0.295, z + 0.295, C['black'])
Dm.boxg(10.2, 10.5, 0.0, 0.25, 28.3, 28.5, C['oakd'])
Dm.cylg((13.8, 2.45, Z0 + 0.06), (13.8, 2.45, Z0 + 0.075), 0.19, 0.19, 16, C['oak'], caps=False)
OBJ['Decor'] = Dm.tomesh('INT_TIMES_Decor', [M_VC]); BAKE.append(OBJ['Decor'])
# =============================== WINDOW CARDS ===============================
Wc = MB()
Wc.quadg(((PWIN[1], PSILL, ZF - 0.02), (PWIN[0], PSILL, ZF - 0.02), (PWIN[0], PHEAD, ZF - 0.02), (PWIN[1], PHEAD, ZF - 0.02)), (1, 1, 1))
Wc.quadg(((DB, DGL[0], ZF + 0.08), (DA, DGL[0], ZF + 0.08), (DA, DGL[1], ZF + 0.08), (DB, DGL[1], ZF + 0.08)), (1, 1, 1))
Wc.quadg(((BWIN[1], BSILL, ZF - 0.02), (BWIN[0], BSILL, ZF - 0.02), (BWIN[0], BHEAD, ZF - 0.02), (BWIN[1], BHEAD, ZF - 0.02)), (1, 1, 1))
Wc.quadg(((X0 - 0.3, WSILL, WWIN[0]), (X0 - 0.3, WSILL, WWIN[1]), (X0 - 0.3, WHEAD, WWIN[1]), (X0 - 0.3, WHEAD, WWIN[0])), (1, 1, 1))
OBJ['WindowCards'] = Wc.tomesh('INT_TIMES_WindowCards', [M_WIN])
bpy.context.view_layer.update()
# v3 brightness pass: split long edges of the baked meshes (floor planks, walls, ceilings, table and bar tops) so the per-corner
# bake can hold light pools under the lamps instead of one colour per long plank
def densify(o, maxlen):
    if maxlen <= 0: return 0
    bm = bmesh.new(); bm.from_mesh(o.data); mw = o.matrix_world; n0 = len(bm.faces)
    for _ in range(4):
        def wide(f):                                 # only broad faces (floors, walls, tops); thin beams / rails stay as they are
            el = [((mw @ e_.verts[0].co) - (mw @ e_.verts[1].co)).length for e_ in f.edges]
            return max(el) > 0 and (f.calc_area() * (mw.median_scale ** 2)) / max(el) > 0.22
        long_ = [e for e in bm.edges if ((mw @ e.verts[0].co) - (mw @ e.verts[1].co)).length > maxlen and any(wide(f) for f in e.link_faces)]
        if not long_: break
        bmesh.ops.subdivide_edges(bm, edges=long_, cuts=1, use_grid_fill=True)
    bm.to_mesh(o.data); o.data.update(); n1 = len(bm.faces); bm.free(); return n1 - n0
_dn = sum(densify(o, LOOK['densify']) for o in BAKE if o.type == 'MESH')
print('DENSIFY added faces', _dn)
bpy.context.view_layer.update()
# =============================== LIGHT BAKE into COLOR_0 ===============================
W_ = Vector(LOOK['window']); lights = []
for t in (0.15, 0.5, 0.85):
    for yy in (1.2, 2.0): lights.append((Vector(g(PWIN[0] + (PWIN[1] - PWIN[0]) * t, yy, 26.95)), W_, LOOK['window_k'] * 0.62))
lights.append((Vector(g(DX, 1.95, 26.95)), W_, 0.18))
for zz in (30.6, 31.3): lights.append((Vector(g(X0 + 0.12, 1.6, zz)), W_, 0.12))
lights.append((Vector(g(9.55, 1.6, Z0 + 0.12)), W_, 0.1))
lights.append((Vector(g(13.35, 0.98, 28.06)), Vector(LOOK['lamp']), LOOK['lamp_k'], 'down'))
lights.append((Vector(g(EX0 + 0.35, 0.98, EZ1 - 0.29)), Vector(LOOK['lamp']), LOOK['lamp_k'], 'down'))
lights.append((Vector(g(PDX, PDY + 0.05, PDZ)), Vector(LOOK['pendant']), LOOK['pendant_k'], 'down'))
for (bx_, bz_) in ((9.9, 29.4), (11.3, 29.35), (13.0, 29.3), (15.7, 29.0), (16.9, 29.4)): lights.append((Vector(g(bx_, 0.45, bz_)), Vector((1.0, 0.86, 0.68)), 0.22))   # v3: low floor-bounce fill on the office side (lifts the counter + partition dado)
HF = 0.22 if LOOK['light_gain'] > 1.0 else 1.0       # v3: the high fills are daylight, not lamp pools - keep them soft under light_gain
lights.append((Vector(g(13.15, 4.3, 32.4)), Vector((0.62, 0.64, 0.70)), 0.5 * HF)); lights.append((Vector(g(15.8, 3.6, 32.9)), Vector((0.62, 0.64, 0.70)), 0.3 * HF))     # high fill under the trusses (grey daylight through the roof boards)
AMB = Vector(LOOK['ambient'])
allv, allp = [], []
for o in BAKE:
    mw = o.matrix_world; base = len(allv)
    allv += [mw @ v.co for v in o.data.vertices]; allp += [[base + i for i in p.vertices] for p in o.data.polygons]
T = BVHTree.FromPolygons(allv, allp, epsilon=0.0)
dirs = [Vector((math.cos(a) * math.sin(b), math.sin(a) * math.sin(b), math.cos(b))) for a in (0.3, 2.4, 4.5) for b in (0.5, 1.15)]
nb_ = 0
for o in BAKE:
    me = o.data; mw = o.matrix_world; nm = mw.to_3x3().inverted().transposed(); ca = me.color_attributes['Col']
    for p in me.polygons:
        n = (nm @ p.normal).normalized(); t1 = n.orthogonal().normalized(); t2 = n.cross(t1)
        for li in p.loop_indices:
            vi = me.loops[li].vertex_index; Pp = mw @ me.vertices[vi].co
            Pp = Pp + (mw @ p.center - Pp) * 0.04 + n * 0.01
            occ = sum(1 for d in dirs if T.ray_cast(Pp, t1 * d.x + t2 * d.y + n * d.z, 0.45)[0] is not None)
            L = AMB * ((1.0 - 0.55 * occ / len(dirs)) * LOOK['amb_gain'])
            if LOOK['light_gain'] > 1.0:                 # v3: the roof space of the hall falls off into shadow above the lamps
                hy = max(0.0, min(1.0, (Pp.z - 2.6) / 2.6)); L = L * (1.0 - 0.55 * hy * hy * (3 - 2 * hy))
            for L_ in lights:
                lp, lc, k_ = L_[:3]
                dv = lp - Pp; dist = dv.length; ld = dv / dist; nd = n.dot(ld)
                if nd <= 0: continue
                if len(L_) > 3:                      # v3: shaded lamps (green shades) light a cone below them, not the walls above
                    cz = max(0.0, min(1.0, (ld.z - 0.3) / 0.45)); k_ = k_ * (0.06 + 0.94 * cz * cz * (3 - 2 * cz))
                if T.ray_cast(Pp, ld, dist - 0.12)[0] is not None: continue
                L = L + lc * (k_ * LOOK['light_gain'] * nd / (1.0 + (dist / LOOK['pool_r']) ** 2))
            alb = Vector(ca.data[li].color[:3])
            lit = Vector([1.0 - math.exp(-alb[k] * L[k] * LOOK['gain']) for k in range(3)])
            if LOOK['tone_lum']:                     # v3: tone the luminance only, so warm pools keep their hue instead of bleaching
                raw = Vector([alb[k] * L[k] * LOOK['gain'] for k in range(3)]); rl = max(1e-6, 0.2126 * raw.x + 0.7152 * raw.y + 0.0722 * raw.z)
                lit = raw * ((1.0 - math.exp(-rl)) / rl); mx = max(lit); lit = lit / mx if mx > 1.0 else lit
            ll = 0.2126 * lit.x + 0.7152 * lit.y + 0.0722 * lit.z; lit = Vector([ll + (lit[k] - ll) * LOOK['bake_saturation'] for k in range(3)])
            ca.data[li].color = (lit.x, lit.y, lit.z, 1.0); nb_ += 1
print('BAKE corners', nb_)
# =============================== COLLIDERS ===============================
colc = bpy.data.collections.new('INT_TIMES_Colliders'); sc.collection.children.link(colc)
COLS = []
def col_box(name, x0, x1, y0, y1, z0, z1):
    m = MB(); m.boxg(x0, x1, y0, y1, z0, z1, (1, 1, 1)); o = m.tomesh('COL_INT_TIMES_%s-convcolonly' % name, [M_COL])
    sc.collection.objects.unlink(o); colc.objects.link(o); COLS.append(o.name); return o
def col_cyl(name, cx, cz, r, h, n=8):
    m = MB(); m.cylg((cx, 0, cz), (cx, h, cz), r, r, n, (1, 1, 1)); o = m.tomesh('COL_INT_TIMES_%s-convcolonly' % name, [M_COL])
    sc.collection.objects.unlink(o); colc.objects.link(o); COLS.append(o.name); return o
col_box('Floor', X0 - 0.3, X1 + 0.3, -0.3, 0.0, ZF - 0.2, Z1 + 0.3)
col_box('WallFront', X0 - 0.3, X1 + 0.3, 0, CH, ZF, Z0)                          # door shut: DoorOut trigger is the exit
col_box('WallBack', X0 - 0.3, X1 + 0.3, 0, CH, Z1, Z1 + 0.3)
col_box('WallW', X0 - 0.3, X0, 0, CH, ZF - 0.2, Z1 + 0.3)
col_box('WallE', X1, X1 + 0.3, 0, CH, ZF - 0.2, Z1 + 0.3)
col_box('CeilingOffice', X0, X1, CO, CO + 0.3, Z0, ZPb)
col_box('CeilingHall', X0 - 0.3, X1 + 0.3, CH, CH + 0.3, ZF, Z1 + 0.3)
col_box('Partition_W', X0, OPEN[0], 0, CO, ZPa, ZPb)
col_box('Partition_Mid', OPEN[1], FLAP[0], 0, CO, ZPa, ZPb)
col_box('Counter', FLAP[0], FLAP[1], 0, CO, CZa - 0.04, ZPb + 0.06)              # flap shut: staff side only (open it in Godot = disable)
col_box('Partition_E', FLAP[1], X1, 0, CO, ZPa, ZPb)
col_box('OpeningHeader', OPEN[0], OPEN[1], 2.2, CO, ZPa, ZPb)
col_box('Press', PX0, PX1, 0, 1.8, PZ0, PZ1); col_box('Press_Flywheel', 13.25, 14.55, 0, 1.6, PZ0 - 0.13, PZ0)
col_box('Press_FeedBoard', PX0 - 0.45, PX0, 0, 1.45, PZ0 + 0.14, PZ1 - 0.14); col_box('Press_FlyBoard', PX1, PX1 + 0.5, 0, 1.1, PZ0 + 0.19, PZ1 - 0.19)
col_box('Linotype', LX0, LX1, 0, 2.1, LZ0 + 0.2, LZ1 - 0.2)
col_box('TypeCases', CX0, CX1, 0, 1.42, CZ0 - 0.05, Z1)
col_box('Cabinets', MX0 - 0.03, MX1 + 0.03, 0, 2.06, MZ0 - 0.03, Z1)
col_box('PaperStock', 15.75, X1, 0, 1.2, 33.0, Z1)
col_box('GalleyBench', 14.85, 15.55, 0, 0.9, 33.6, Z1)
col_box('RollTop', EX0 - 0.03, X1, 0, 1.3, EZ0 - 0.02, EZ1 + 0.02)
col_box('Stairs', SX0 - 0.05, SX1 + 0.12, 0, CO + 1.0, ZPb, ZPb + SW + 0.05)
col_box('ReadingStand', RX0 - 0.03, RX1 + 0.03, 0, 1.2, RZ0 - 0.06, ZPa)
col_box('BackIssueRack', X0, X0 + 0.35, 0, 1.3, 27.25, 28.95)
col_box('TypewriterDesk', TX0, TX1, 0, 1.05, TZ0, TZ1)
col_box('Bundles', 15.98, X1, 0, 0.6, 26.93, 27.88)
col_box('Bench', 11.18, 12.72, 0, 0.49, Z0, Z0 + 0.4)
col_cyl('Ticker', 10.35, 28.0, 0.19, 1.28)
# =============================== EMPTIES ===============================
emc = bpy.data.collections.new('INT_TIMES_Empties'); sc.collection.children.link(emc)
EMP = {}
def empty(name, x, y, z, face=None, kind='ARROWS', scale=None):
    o = bpy.data.objects.new(name, None); emc.objects.link(o); o.empty_display_type = kind; o.empty_display_size = 0.4
    o.location = g(x, y, z); yaw = 0.0
    if face is not None:
        dx, dz = face; yaw = math.atan2(-dx, -dz); o.rotation_euler = (0, 0, yaw)
    if scale: o.scale = scale
    EMP[name] = dict(godot=[round(x, 3), round(y, 3), round(z, 3)], yaw_deg_godot=round(math.degrees(yaw), 1), forward_godot=(round(-math.sin(yaw), 3), 0.0, round(-math.cos(yaw), 3)))
    return o
empty('INT_TIMES_DoorIn', DX, 0.12, 26.4, (0, 1)); empty('INT_TIMES_DoorOut', DX, 0.0, Z0, (0, -1))
empty('INT_TIMES_SpawnIn', DX, 0.0, 28.05, (0, 1)); empty('INT_TIMES_SpawnOut', DX, 0.0, 25.2, (0, -1))
empty('INT_TIMES_Bounds', (X0 + X1) / 2, CH / 2, (Z0 + Z1) / 2, None, 'CUBE', ((X1 - X0) / 2, (Z1 - Z0) / 2, CH / 2)); EMP['INT_TIMES_Bounds']['half_extents_godot'] = [round((X1 - X0) / 2, 3), CH / 2, round((Z1 - Z0) / 2, 3)]
empty('INT_TIMES_NPC_Editor', 16.05, 0, (EZ0 + EZ1) / 2, (1, 0))
empty('INT_TIMES_NPC_Hawker', 16.3, 0, 28.2, (-0.3, -1))
empty('INT_TIMES_NPC_PrintersDevil', PX1 + 0.62, 0, LP[2] + 0.55, (-1, -0.3))
empty('INT_TIMES_NPC_CrabClerk', 15.7, 0, 29.2, (0, 1))
empty('INT_TIMES_NPC_Typist', 13.0, 0, 28.62, (0, -1))
empty('INT_TIMES_IA_TodaysIssue', 10.1, 0, 29.0, (0, 1)); empty('INT_TIMES_IA_BackIssueRack', 9.75, 0, 28.1, (-1, 0))
empty('INT_TIMES_IA_FrontPages', 9.9, 0, 28.55, (-1, 0)); empty('INT_TIMES_IA_FrontPagesEast', 16.35, 0, 29.0, (1, 0))
empty('INT_TIMES_IA_Typewriter', 13.0, 0, 28.75, (0, -1)); empty('INT_TIMES_IA_Ticker', 10.9, 0, 28.0, (-1, 0))
empty('INT_TIMES_IA_Counter', 15.7, 0, 29.15, (0, 1)); empty('INT_TIMES_IA_WallPhone', 16.75, 0, 29.0, (1, 0))
empty('INT_TIMES_IA_Press', 15.7, 0, LP[2], (-1, 0)); empty('INT_TIMES_IA_CandlestickPhone', 15.75, 0, 30.75, (1, 0.3))
empty('INT_TIMES_IA_BackIssueCabinets', (MX0 + MX1) / 2, 0, 33.45, (0, 1)); empty('INT_TIMES_IA_TypeCases', 10.4, 0, 33.45, (0, 1))
empty('INT_TIMES_IA_Linotype', 10.75, 0, 32.45, (-1, 0))
empty('INT_TIMES_Cam_Entrance', DX - 0.2, 1.6, 27.3, (-0.3, 1)); empty('INT_TIMES_Cam_Hall', 16.9, 2.2, 30.7, (-5.9, 2.5))   # v3: east end of the front aisle, looking diagonally across the press to the linotype + stair (was 12.7, 1.7, 30.7 facing the press head-on)
empty('INT_TIMES_Light_Window', 11.96, 1.6, 27.2); empty('INT_TIMES_Light_TypistLamp', 13.35, 1.0, 28.06)
empty('INT_TIMES_Light_EditorLamp', EX0 + 0.35, 1.0, EZ1 - 0.29); empty('INT_TIMES_Light_Pendant', PDX, PDY, PDZ)
# =============================== save, export, report ===============================
os.makedirs(os.path.join(ROOT, 'blend'), exist_ok=True)
if _os.environ.get('TEST_BLEND'):                 # brightness sweep: save a scratch blend only, no export
    bpy.ops.wm.save_as_mainfile(filepath=_os.environ['TEST_BLEND']); import sys as _sys; _sys.exit(0)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(ROOT, 'blend', 'INT_TIMES.blend'))
bpy.ops.export_scene.gltf(filepath=os.path.join(ROOT, 'glb', 'INT_TIMES.glb'), export_format='GLB', export_yup=True, export_apply=True,
                          export_vertex_color='MATERIAL', export_lights=False, export_cameras=False, export_animations=False, export_extras=False)
vis = {o.name: sum(len(p.vertices) - 2 for p in o.data.polygons) for o in sc.objects if o.type == 'MESH' and not o.name.startswith('COL_')}
dc = sum(len(o.data.materials) for o in sc.objects if o.type == 'MESH' and not o.name.startswith('COL_'))
json.dump(dict(vis_tris=vis, total=sum(vis.values()), draw_calls=dc, colliders=COLS, empties=EMP,
               chairs=CHAIRS, measured=dict(door_leaf_x=DOOR_X, door_centre_x=DX, door_h=DOOR_H, door_glazing_y=DGL, press_window=dict(x=PWIN, sill=PSILL, head=PHEAD),
                             boarded_front=dict(x=BWIN, sill=BSILL, head=BHEAD), boarded_west=dict(z=WWIN, sill=WSILL, head=WHEAD))),
          open(os.path.join(HERE, 'int_times_build.json'), 'w'), indent=1)
print('TRIS', sum(vis.values()), 'DRAWCALLS', dc, 'COLS', len(COLS), 'EMPTIES', len(EMP))
