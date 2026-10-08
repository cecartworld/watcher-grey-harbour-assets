"""INT_ARCADE - the Grey Harbour Arcade (quay building, ex-'TAVERN': V4F_Tavern_Front / PF_Tavern_Body, x -18.5..-9.3, z 26.4..34.7).
World-aligned: identity = the room sits inside its shell (the game adds its POCKET offset). Authored in GODOT coordinates via g().
Bright ink look from the start (INT_TAVERN v3 recipe: densify, amb_gain 4.2, light_gain 15, pool_r 0.85, luminance tone, saturation 0.6).
Layout: checker aisle (2.2 m) from the measured quay door (centre x -15.215) to Salvoltar's arched alcove on the back (landward) wall,
velvet-rope queue down the aisle; west: 2 skee-ball lanes, CLAWS R US crane, shell slot; east: Groten exchange booth by the door,
2 pinball tables + bagatelle (island), 3 mutoscopes + 3 magic-lantern cabinets + grip tester on the east wall, prize counter at the back;
string bulbs (4 runs) + GREY HARBOUR ARCADE bulb marquee over the door.
Salvoltar's cabinet is built here in its own local space (front = local +Z) under the empty INT_ARCADE_Salvoltar_Cabinet, baked in place,
and exported on its own as glb/INT_ARCADE_Salvoltar_Cabinet.glb; the room GLB carries INT_ARCADE_Salvoltar_CabinetMount where it goes.
The figure (glb/Salvoltar_Figure_PLACEHOLDER.glb, build_salvoltar_figure.py) is imported onto the FigureMount for the previews only.
Outputs: blend/INT_ARCADE.blend, glb/INT_ARCADE.glb, glb/INT_ARCADE_Salvoltar_Cabinet.glb, scripts/int_arcade_build.json."""
import bpy, bmesh, math, json, os, random, sys
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(HERE); sys.path.insert(0, HERE)
bpy.ops.wm.read_factory_settings(use_empty=True)
import arcade_kit as K
from arcade_kit import MB, g
K.ATL.update(json.load(open(os.path.join(HERE, 'int_arcade_atlas.json')))['rects'])
random.seed(31)
sc = bpy.context.scene
# ---------------- measured exterior (harbour-world-v6.blend ray probes, 2 Oct 2026; only exported nodes) ----------------
DOOR_X = (-15.74, -14.69); DX = -15.215; DOOR_H = 2.12; DTR = (1.77, 2.08)   # leaf, opening top under the lintel (2.15), transom
GWIN = (-11.04, -10.06); GS, GH = 0.95, 2.30                                  # glazed window (east of the door)
B1 = (-13.17, -12.20); B1S, B1H = 0.95, 2.30                                  # boarded window (east)
B2 = (-17.59, -16.52); B2S, B2H = 0.90, 2.35                                  # boarded window (west)
X0, X1, ZF, Z0, Z1 = -18.2, -9.5, 26.9, 27.1, 34.5                            # room: inner x, outer/inner face of the front wall, back wall
CH = 4.0; BEAM = 3.7
AX0, AX1 = DX - 1.1, DX + 1.1                                                 # checker aisle
AL0, AL1 = DX - 1.2, DX + 1.2; ALD = 0.35; ALR = 34.68                       # alcove frame x, pilaster depth, niche back
CAB_Z = 34.0                                                                  # cabinet centre (front faces -Z)
C = dict(oak=(0.23, 0.18, 0.19), oakd=(0.115, 0.09, 0.10), oakl=(0.30, 0.24, 0.24), beam=(0.085, 0.068, 0.076), floor=(0.205, 0.165, 0.175),
         plaster=(0.34, 0.31, 0.30), plasterd=(0.26, 0.235, 0.23), black=(0.035, 0.033, 0.036), cream=(0.55, 0.52, 0.46), red=(0.25, 0.06, 0.06),
         redp=(0.30, 0.09, 0.08), brass=(0.44, 0.37, 0.22), gilt=(0.50, 0.40, 0.18), iron=(0.165, 0.17, 0.185), ironl=(0.27, 0.275, 0.29),
         chrome=(0.45, 0.46, 0.48), purple=(0.16, 0.06, 0.22), purpled=(0.09, 0.035, 0.13), felt=(0.08, 0.16, 0.10), maple=(0.42, 0.33, 0.25),
         teal=(0.06, 0.17, 0.17), stone=(0.33, 0.33, 0.34), bottle=(0.20, 0.32, 0.28), ball=(0.30, 0.16, 0.10), paper=(0.62, 0.60, 0.55), void=(0.01, 0.01, 0.012))
LOOK = dict(window=(0.56, 0.61, 0.70), window_k=0.9, bulb=(1.0, 0.72, 0.45), purple=(0.62, 0.30, 0.95), ambient=(0.25, 0.245, 0.27), gain=3.6,
            amb_gain=4.2, light_gain=15.0, pool_r=0.85, bake_saturation=0.6, densify=0.45)
LOOK.update(json.loads(os.environ.get('LOOK_OVERRIDE', '{}')))
ATLAS = os.path.join(ROOT, 'glb', 'INT_ARCADE_atlas.png')
M_VC = K.mat_vc('INT_ARCADE_VC'); M_SIGN = K.mat_vc('INT_ARCADE_Signs', ATLAS)
M_SCREEN = K.mat_glow('INT_ARCADE_Screen_Glow', (1, 1, 1), 1.0, ATLAS)
M_BULB = K.mat_glow('INT_ARCADE_Bulb_Glow', (1.0, 0.74, 0.46), 3.0)
M_PURP = K.mat_glow('INT_ARCADE_Alcove_Glow', (0.42, 0.16, 0.62), 1.4)
M_GLASS = K.mat_glass('INT_ARCADE_Glass')
M_WIN = K.mat_glow('INT_ARCADE_WindowCard', (0.50, 0.53, 0.58), 1.0)
M_ORB = K.mat_glow('INT_ARCADE_Salvoltar_Orb_Glow', (0.62, 0.22, 0.92), 3.0)
M_COL = bpy.data.materials.new('INT_ARCADE_Collider')
OBJ = {}; BAKE = []; CAB_OBJS = []
def jit(c, a=0.025): return tuple(max(0.0, v + random.uniform(-a, a)) for v in c)
def oct_bulb(m, p, r=0.03):          # 8-tri bulb
    x, y, z = p; v = [(x + r, y, z), (x - r, y, z), (x, y + r * 1.3, z), (x, y - r * 1.3, z), (x, y, z + r), (x, y, z - r)]
    for a, b in ((0, 4), (4, 1), (1, 5), (5, 0)):
        m.quadg([v[a], v[b], v[2]], (1, 1, 1)); m.quadg([v[b], v[a], v[3]], (1, 1, 1))
LIGHTS = []                           # (pos godot, colour, k, 'down'?)
def light(p, c, k, down=False): LIGHTS.append((g(*p), Vector(c), k) + (('down',) if down else ()))
# =============================== SHELL ===============================
S = MB()
nb = 44; bw = (X1 - X0) / nb
for i in range(nb):
    c = jit(C['floor'], 0.03); x0 = X0 + i * bw; zc = random.uniform(29.0, 32.5)
    for za, zb in ((ZF, zc), (zc, Z1)): S.quadg(((x0 + 0.004, 0, zb), (x0 + bw - 0.004, 0, zb), (x0 + bw - 0.004, 0, za), (x0 + 0.004, 0, za)), c)
S.quadg(((X0, -0.001, Z1), (X1, -0.001, Z1), (X1, -0.001, ZF), (X0, -0.001, ZF)), C['oakd'])
SQ = 0.44; NZ = int((CAB_Z - 0.6 - Z0) / SQ)
for i in range(5):                                                               # Ep90 black / cream checker aisle
    for j in range(NZ):
        xa = AX0 + i * SQ; za = Z0 + j * SQ; c = C['black'] if (i + j) % 2 else C['cream']
        S.quadg(((xa, 0.002, za + SQ), (xa + SQ, 0.002, za + SQ), (xa + SQ, 0.002, za), (xa, 0.002, za)), jit(c, 0.01))
ZA_END = Z0 + NZ * SQ
for k in range(2): S.boxg(AX0 - 0.03 + k * (AX1 - AX0 + 0.0), AX0 + k * (AX1 - AX0) + 0.03, 0, 0.006, Z0, ZA_END, C['brass'])   # brass edge strips
S.quadg(((AX0, 0.002, Z1), (AX1, 0.002, Z1), (AX1, 0.002, ZA_END), (AX0, 0.002, ZA_END)), C['purpled'])  # purple runner up to the alcove
S.quadg(((X0, CH, Z0), (X1, CH, Z0), (X1, CH, Z1), (X0, CH, Z1)), C['oakd'])
for zb in (28.1, 29.6, 31.1, 32.6, 33.95): S.boxg(X0, X1, BEAM, CH, zb - 0.1, zb + 0.1, C['beam'])
# walls: plaster above timber panelling (Ep85 wood panels)
S.boxg(X0 - 0.3, X1 + 0.3, 0, CH + 0.05, Z1, Z1 + 0.25, C['plaster']) if False else None
for xa, xb in ((X0 - 0.3, AL0), (AL1, X1 + 0.3)): S.boxg(xa, xb, 0, CH + 0.05, Z1, Z1 + 0.25, C['plaster'])
S.boxg(AL0, AL1, 0, CH + 0.05, ALR, ALR + 0.1, C['purpled']); S.boxg(AL0, AL1, 3.3, CH + 0.05, Z1, ALR, C['plaster'])
S.boxg(X0 - 0.3, X0, 0, CH + 0.05, ZF, Z1 + 0.25, C['plaster']); S.boxg(X1, X1 + 0.3, 0, CH + 0.05, ZF, Z1 + 0.25, C['plaster'])
cols = [X0, B2[0], B2[1], DOOR_X[0], DOOR_X[1], B1[0], B1[1], GWIN[0], GWIN[1], X1]
solid = {0: [(0, CH)], 1: [(0, B2S), (B2H, CH)], 2: [(0, CH)], 3: [(DOOR_H, CH)], 4: [(0, CH)], 5: [(0, B1S), (B1H, CH)], 6: [(0, CH)], 7: [(0, GS), (GH, CH)], 8: [(0, CH)]}
for i in range(9):
    for ya, yb in solid[i]: S.boxg(cols[i], cols[i + 1], ya, yb, ZF, Z0, C['plaster'])
def panel_x(a, b, at, inward):
    za, zb = sorted((at, at + inward * 0.03)); n = max(1, int((b - a) / 0.55))
    for k in range(n):
        xa_ = a + (b - a) * k / n; xb_ = a + (b - a) * (k + 1) / n
        S.boxg(xa_ + 0.004, xb_ - 0.004, 0, 1.2, za, zb, jit(C['oak'], 0.015))
        z2a, z2b = sorted((at + inward * 0.03, at + inward * 0.045)); S.boxg(xa_ + 0.07, xb_ - 0.07, 0.18, 1.02, z2a, z2b, jit(C['oakd'], 0.01))
    za, zb = sorted((at, at + inward * 0.06)); S.boxg(a, b, 1.2, 1.27, za, zb, C['oakl']); S.boxg(a, b, 0, 0.12, za, zb, C['oakd'])
def panel_z(a, b, at, inward):
    xa, xb = sorted((at, at + inward * 0.03)); n = max(1, int((b - a) / 0.55))
    for k in range(n):
        za_ = a + (b - a) * k / n; zb_ = a + (b - a) * (k + 1) / n
        S.boxg(xa, xb, 0, 1.2, za_ + 0.004, zb_ - 0.004, jit(C['oak'], 0.015))
        x2a, x2b = sorted((at + inward * 0.03, at + inward * 0.045)); S.boxg(x2a, x2b, 0.18, 1.02, za_ + 0.07, zb_ - 0.07, jit(C['oakd'], 0.01))
    xa, xb = sorted((at, at + inward * 0.06)); S.boxg(xa, xb, 1.2, 1.27, a, b, C['oakl']); S.boxg(xa, xb, 0, 0.12, a, b, C['oakd'])
for a, b in ((X0, B2[0] - 0.1), (B2[1] + 0.1, DOOR_X[0] - 0.14), (DOOR_X[1] + 0.14, B1[0] - 0.1), (B1[1] + 0.1, GWIN[0] - 0.1), (GWIN[1] + 0.1, X1)): panel_x(a, b, Z0, 1)
for a, b in ((X0, AL0), (AL1, X1)): panel_x(a, b, Z1, -1)
panel_z(Z0, Z1, X0, 1); panel_z(Z0, Z1, X1, -1)
# alcove: two pilasters + semicircular arch, gilt edging; plaque on the crest; purple velvet drapes in the niche
for xa, xb in ((AL0, AL0 + 0.3), (AL1 - 0.3, AL1)):
    S.boxg(xa, xb, 0, 2.2, Z1 - ALD, Z1, C['oakl']); S.boxg(xa - 0.02, xb + 0.02, 2.2, 2.3, Z1 - ALD - 0.02, Z1, C['gilt']); S.boxg(xa - 0.03, xb + 0.03, 0, 0.15, Z1 - ALD - 0.03, Z1, C['oakd'])
ARC_C = (DX, 2.25, Z1 - ALD / 2); RI, RO = 0.9, 1.2; NA = 12
for k in range(NA):
    a0 = math.pi * k / NA; a1 = math.pi * (k + 1) / NA
    P = lambda a, r, z: (DX + r * math.cos(a), 2.25 + r * math.sin(a), z)
    for zz, nrm in ((Z1 - ALD, -1),):
        S.quadg([P(a0, RI, zz), P(a0, RO, zz), P(a1, RO, zz), P(a1, RI, zz)][::-1], C['oakl'])
        S.quadg([P(a0, RI, zz), P(a1, RI, zz), P(a1, RI, Z1), P(a0, RI, Z1)][::-1], C['oak'])          # arch soffit
        S.quadg([P(a0, RO + 0.04, zz - 0.02), P(a0, RO - 0.03, zz - 0.02), P(a1, RO - 0.03, zz - 0.02), P(a1, RO + 0.04, zz - 0.02)], C['gilt'])
S.boxg(AL0, AL1, 3.45, 3.5, Z1 - ALD, Z1, C['oakl'])                              # spandrel filler above the arch
for xa, xb in ((AL0 + 0.3, DX - RI * 0.98), (DX + RI * 0.98, AL1 - 0.3)): pass
for k in range(9):                                                                  # drapes in the niche (folds)
    xa = DX - 0.9 + k * 0.2; S.boxg(xa, xa + 0.18, 0.0, 3.1, ALR - 0.06 - 0.03 * (k % 2), ALR, jit(C['purple'], 0.015))
# front door (inside face, shut, mirrors the exterior Z-braced leaf), transom, jambs, threshold
DA, DB = DOOR_X
S.boxg(DA - 0.12, DA, 0, DOOR_H + 0.1, Z0 - 0.02, Z0 + 0.03, C['oak']); S.boxg(DB, DB + 0.12, 0, DOOR_H + 0.1, Z0 - 0.02, Z0 + 0.03, C['oak'])
S.boxg(DA - 0.12, DB + 0.12, DOOR_H, DOOR_H + 0.12, Z0 - 0.02, Z0 + 0.03, C['oak'])
for k in range(5):
    xa_ = DA + (DB - DA) * k / 5 + 0.004; xb_ = DA + (DB - DA) * (k + 1) / 5 - 0.004; S.boxg(xa_, xb_, 0.01, DTR[0] - 0.03, ZF + 0.02, ZF + 0.06, jit(C['oak'], 0.03))
S.boxg(DA, DB, DTR[0] - 0.04, DTR[0], ZF + 0.02, ZF + 0.07, C['oakd']); S.boxg(DA, DB, DTR[1], DOOR_H, ZF + 0.02, ZF + 0.07, C['oakd'])
for xk in (DA, DA + (DB - DA) / 3 - 0.02, DA + 2 * (DB - DA) / 3 - 0.02, DB - 0.04): S.boxg(xk, xk + 0.04, DTR[0], DTR[1], ZF + 0.03, ZF + 0.07, C['oakd'])
for yl in (0.25, 1.4): S.boxg(DA + 0.04, DB - 0.04, yl, yl + 0.12, ZF + 0.06, ZF + 0.09, C['oakd'])
S.beamg((DA + 0.12, 0.33, ZF + 0.075), (DB - 0.12, 1.4, ZF + 0.075), 0.1, C['oakd'], 0.03)
S.cylg((DB - 0.12, 1.0, ZF + 0.09), (DB - 0.12, 1.0, ZF + 0.13), 0.028, 0.028, 8, C['iron'])
S.boxg(DA, DB, 0, 0.02, ZF, Z0 + 0.05, C['stone'])
# glazed window: frame, bars, sill; boarded windows: boards with gaps
S.boxg(GWIN[0] - 0.08, GWIN[0], GS - 0.06, GH + 0.06, Z0 - 0.02, Z0 + 0.03, C['oak']); S.boxg(GWIN[1], GWIN[1] + 0.08, GS - 0.06, GH + 0.06, Z0 - 0.02, Z0 + 0.03, C['oak'])
S.boxg(GWIN[0] - 0.08, GWIN[1] + 0.08, GH, GH + 0.08, Z0 - 0.02, Z0 + 0.03, C['oak']); S.boxg(GWIN[0] - 0.12, GWIN[1] + 0.12, GS - 0.06, GS, ZF + 0.05, Z0 + 0.14, C['oakl'])
for xk in (GWIN[0] + 0.33, GWIN[0] + 0.66): S.boxg(xk - 0.02, xk + 0.02, GS, GH, ZF + 0.08, ZF + 0.12, C['oakd'])
for yk in (1.29, 1.625, 1.96): S.boxg(GWIN[0], GWIN[1], yk - 0.02, yk + 0.02, ZF + 0.08, ZF + 0.12, C['oakd'])
for (wa, wb, ws, wh) in ((B1[0], B1[1], B1S, B1H), (B2[0], B2[1], B2S, B2H)):
    for k in range(5):
        ya = ws + k * (wh - ws) / 5 + 0.012; yb = ws + (k + 1) * (wh - ws) / 5 - 0.012
        S.boxg(wa - 0.06, wb + 0.06, ya, yb, Z0 - 0.01, Z0 + 0.02, jit(C['oakd'], 0.02))
    S.beamg((wa, ws + 0.1, Z0 + 0.035), (wb, wh - 0.1, Z0 + 0.035), 0.1, C['oak'], 0.025)
OBJ['Shell'] = S.tomesh('INT_ARCADE_Shell', [M_VC]); BAKE.append(OBJ['Shell'])
# =============================== SKEE-BALL x2 (west) ===============================
LZ0, LZ1 = 28.2, 31.6
SKEE = [('A', -18.15, -17.35), ('B', -17.3, -16.5)]
SIGN = MB(uv=True); SCR = MB(uv=True); BUL = MB(); GLS = MB(); PUR = MB(); PFS = MB(uv=True)   # PFS: v2 playfields (own node, lamp-lit VC)
for nm, a, b in SKEE:
    m = MB(); cx = (a + b) / 2
    m.boxg(a, a + 0.06, 0, 0.82, LZ0, LZ1 - 0.9, C['oak']); m.boxg(b - 0.06, b, 0, 0.82, LZ0, LZ1 - 0.9, C['oak'])
    m.boxg(a + 0.06, b - 0.06, 0, 0.55, LZ0, LZ1 - 0.9, C['oakd'])                         # lower body
    m.boxg(a, b, 0.55, 0.82, LZ0, LZ0 + 0.28, C['oakl'])                                    # ball return trough front
    m.boxg(a + 0.08, b - 0.08, 0.74, 0.8, LZ0 + 0.04, LZ0 + 0.26, C['oakd'])
    for k in range(4): m.sphereg((a + 0.18 + k * 0.15, 0.83, LZ0 + 0.15), (0.05, 0.05, 0.05), C['ball'], 8, 5)
    n = 8
    for k in range(n):                                                                       # maple lane boards, slight rise
        za = LZ0 + 0.28 + k * (LZ1 - 1.3 - LZ0 - 0.28) / n; zb = LZ0 + 0.28 + (k + 1) * (LZ1 - 1.3 - LZ0 - 0.28) / n
        m.quadg([(a + 0.06, 0.74 + 0.04 * k / n, za), (b - 0.06, 0.74 + 0.04 * k / n, za), (b - 0.06, 0.74 + 0.04 * (k + 1) / n, zb), (a + 0.06, 0.74 + 0.04 * (k + 1) / n, zb)][::-1], jit(C['maple'], 0.02))
    m.quadg([(a + 0.06, 0.78, LZ1 - 1.3), (b - 0.06, 0.78, LZ1 - 1.3), (b - 0.06, 0.9, LZ1 - 1.0), (a + 0.06, 0.9, LZ1 - 1.0)][::-1], C['maple'])   # the jump
    for xx in (a + 0.03, b - 0.03): m.beamg((xx, 1.05, LZ0 + 0.3), (xx, 1.05, LZ1 - 0.9), 0.025, C['brass'])            # side rails
    for xx in (a + 0.03, b - 0.03):
        for zz in (LZ0 + 0.3, (LZ0 + LZ1) / 2 - 0.4): m.beamg((xx, 0.82, zz), (xx, 1.05, zz), 0.02, C['brass'])
    # target hood: sides, sloped ring board with 5 holes, back panel, canopy
    m.boxg(a, a + 0.06, 0, 2.0, LZ1 - 0.9, LZ1, C['oak']); m.boxg(b - 0.06, b, 0, 2.0, LZ1 - 0.9, LZ1, C['oak'])
    m.boxg(a + 0.06, b - 0.06, 0, 0.82, LZ1 - 0.9, LZ1, C['oakd']); m.boxg(a, b, 1.95, 2.06, LZ1 - 0.95, LZ1, C['oakl'])
    p0 = Vector((0, 0.82, LZ1 - 0.9)); p1 = Vector((0, 1.3, LZ1 - 0.1)); tng = (p1 - p0).normalized(); nrm = Vector((0, tng.z, -tng.y))
    m.quadg([(a + 0.06, p0.y, p0.z), (b - 0.06, p0.y, p0.z), (b - 0.06, p1.y, p1.z), (a + 0.06, p1.y, p1.z)][::-1], C['maple'])
    for (u, rr, col) in ((0.25, 0.2, C['oakd']), (0.45, 0.13, C['oakd']), (0.62, 0.08, C['oakd'])):
        q = p0 + (p1 - p0) * u; q.x = cx; m.cylg(tuple(q), tuple(q + nrm * 0.05), rr, rr, 16, C['oakl'], caps=False)
    for (u, du, rr) in ((0.1, 0.0, 0.05), (0.33, 0.0, 0.05), (0.52, 0.0, 0.05), (0.7, 0.0, 0.045), (0.86, 0.22, 0.04), (0.86, -0.22, 0.04)):
        q = p0 + (p1 - p0) * u; q.x = cx + du; q = q + nrm * 0.003; m.cylg(tuple(q), tuple(q + nrm * 0.002), rr, rr, 10, C['void'])
    m.boxg(a + 0.06, b - 0.06, 1.3, 1.95, LZ1 - 0.1, LZ1, C['redp'])
    OBJ['SkeeBall_' + nm] = m.tomesh('INT_ARCADE_SkeeBall_' + nm, [M_VC]); BAKE.append(OBJ['SkeeBall_' + nm])
    SIGN.sign('skee_hood', (cx, 1.48, LZ1 - 0.103), 0.66, 0.29, (0, 0, -1)); SCR.sign('score' if nm == 'A' else 'score_b', (cx, 1.78, LZ1 - 0.103), 0.5, 0.14, (0, 0, -1))
    for xx in (a + 0.1, b - 0.1):
        oct_bulb(BUL, (xx, 2.1, LZ1 - 0.9), 0.045); light((xx, 2.0, LZ1 - 1.0), LOOK['bulb'], 0.12)
    light((cx, 1.75, LZ1 - 0.25), (1.0, 0.62, 0.35), 0.08)
# =============================== CRANE (CLAWS R US) + SHELL SLOT (west, back) ===============================
CRX0, CRX1, CRZ0, CRZ1 = -18.15, -17.25, 32.2, 33.2
m = MB()
m.boxg(CRX0, CRX1, 0, 0.9, CRZ0, CRZ1, C['redp']); m.boxg(CRX0 - 0.02, CRX1 + 0.02, 0.88, 0.94, CRZ0 - 0.02, CRZ1 + 0.02, C['brass'])
m.boxg(CRX1, CRX1 + 0.01, 0.12, 0.85, CRZ0 + 0.08, CRZ1 - 0.08, C['oakd'])
m.boxg(CRX1 - 0.02, CRX1 + 0.01, 0.15, 0.42, CRZ1 - 0.4, CRZ1 - 0.1, C['void'])                                 # prize chute
m.boxg(CRX1, CRX1 + 0.18, 0.86, 0.94, CRZ0 + 0.2, CRZ0 + 0.6, C['oakl'])                                        # control ledge
m.cylg((CRX1 + 0.09, 0.94, CRZ0 + 0.32), (CRX1 + 0.09, 1.06, CRZ0 + 0.32), 0.008, 0.008, 6, C['chrome']); m.sphereg((CRX1 + 0.09, 1.07, CRZ0 + 0.32), (0.02, 0.02, 0.02), C['red'], 8, 5)
m.boxg(CRX1, CRX1 + 0.06, 0.6, 0.78, CRZ0 + 0.45, CRZ0 + 0.6, C['brass'])                                      # coin box
for xx, zz in ((CRX0, CRZ0), (CRX1, CRZ0), (CRX0, CRZ1), (CRX1, CRZ1)): m.boxg(xx - 0.03, xx + 0.03, 0.94, 1.78, zz - 0.03, zz + 0.03, C['brass'])
m.boxg(CRX0 - 0.03, CRX1 + 0.03, 1.78, 2.02, CRZ0 - 0.03, CRZ1 + 0.03, C['purpled']); m.boxg(CRX0 - 0.04, CRX1 + 0.04, 2.02, 2.06, CRZ0 - 0.04, CRZ1 + 0.04, C['brass'])
m.boxg(CRX0 + 0.02, CRX1 - 0.02, 0.94, 0.96, CRZ0 + 0.02, CRZ1 - 0.02, C['oakd'])
for k in range(10):                                                                                             # ships-in-bottles pile
    bx = random.uniform(CRX0 + 0.15, CRX1 - 0.15); bz = random.uniform(CRZ0 + 0.15, CRZ1 - 0.25); by = 0.99 + 0.05 * (k // 4); ang = random.uniform(0, math.pi)
    d = Vector((math.cos(ang), 0, math.sin(ang))) * 0.11
    m.cylg((bx - d.x, by, bz - d.z), (bx + d.x, by, bz + d.z), 0.04, 0.04, 8, jit(C['bottle'], 0.03))
    m.cylg((bx + d.x, by, bz + d.z), (bx + d.x * 1.45, by, bz + d.z * 1.45), 0.015, 0.012, 6, C['oakl'])
m.beamg((CRX0 + 0.05, 1.72, (CRZ0 + CRZ1) / 2), (CRX1 - 0.05, 1.72, (CRZ0 + CRZ1) / 2), 0.035, C['brass'])  # gantry
OBJ['Crane'] = m.tomesh('INT_ARCADE_Crane', [M_VC]); BAKE.append(OBJ['Crane'])
m = MB(); CLX, CLY, CLZ = (CRX0 + CRX1) / 2, 1.70, (CRZ0 + CRZ1) / 2
m.boxg(CLX - 0.04, CLX + 0.04, CLY - 0.05, CLY + 0.02, CLZ - 0.04, CLZ + 0.04, C['brass']); m.cylg((CLX, CLY - 0.05, CLZ), (CLX, CLY - 0.3, CLZ), 0.006, 0.006, 4, C['chrome'])
m.cylg((CLX, CLY - 0.3, CLZ), (CLX, CLY - 0.36, CLZ), 0.03, 0.035, 8, C['brass'])
for k in range(3):
    a = k * 2 * math.pi / 3; px, pz = math.cos(a) * 0.035, math.sin(a) * 0.035
    m.beamg((CLX + px, CLY - 0.36, CLZ + pz), (CLX + px * 2.3, CLY - 0.45, CLZ + pz * 2.3), 0.012, C['brass']); m.beamg((CLX + px * 2.3, CLY - 0.45, CLZ + pz * 2.3), (CLX + px * 1.6, CLY - 0.52, CLZ + pz * 1.6), 0.01, C['brass'])
OBJ['Crane_Claw'] = m.tomesh('INT_ARCADE_Crane_Claw', [M_VC], origin_g=(CLX, CLY, CLZ)); BAKE.append(OBJ['Crane_Claw'])
GLS.quadg([(CRX1 + 0.005, 0.96, CRZ0), (CRX1 + 0.005, 0.96, CRZ1), (CRX1 + 0.005, 1.78, CRZ1), (CRX1 + 0.005, 1.78, CRZ0)], (1, 1, 1))
GLS.quadg([(CRX0, 0.96, CRZ0 - 0.005), (CRX1, 0.96, CRZ0 - 0.005), (CRX1, 1.78, CRZ0 - 0.005), (CRX0, 1.78, CRZ0 - 0.005)], (1, 1, 1))
GLS.quadg([(CRX1, 0.96, CRZ1 + 0.005), (CRX0, 0.96, CRZ1 + 0.005), (CRX0, 1.78, CRZ1 + 0.005), (CRX1, 1.78, CRZ1 + 0.005)], (1, 1, 1))
SCR.sign('claws', (CRX1 + 0.035, 1.9, (CRZ0 + CRZ1) / 2), 0.9, 0.22, (1, 0, 0)); SCR.sign('claw_neon_strip', (CRX1 + 0.04, 0.905, (CRZ0 + CRZ1) / 2), 0.96, 0.05, (1, 0, 0))
SIGN.sign('groten_plate', (CRX1 + 0.062, 0.7, CRZ0 + 0.3), 0.14, 0.06, (1, 0, 0))
light((CRX1 + 0.25, 1.9, (CRZ0 + CRZ1) / 2), (1.0, 0.6, 0.85), 0.22); light(((CRX0 + CRX1) / 2, 1.6, (CRZ0 + CRZ1) / 2), (1.0, 0.85, 0.65), 0.06)
SLX0, SLX1, SLZ0, SLZ1 = -18.15, -17.7, 33.5, 33.95
m = MB()
m.boxg(SLX0, SLX1, 0, 0.75, SLZ0, SLZ1, C['oakd']); m.boxg(SLX0, SLX1, 0.75, 1.35, SLZ0, SLZ1, C['red']); m.cylg((SLX0, 1.35, (SLZ0 + SLZ1) / 2), (SLX1, 1.35, (SLZ0 + SLZ1) / 2), 0.225, 0.225, 12, C['red'])
m.boxg(SLX1, SLX1 + 0.1, 0.62, 0.7, SLZ0 + 0.05, SLZ1 - 0.05, C['chrome']); m.beamg((SLX0 + 0.2, 1.05, SLZ1), (SLX0 + 0.2, 1.4, SLZ1 + 0.06), 0.025, C['chrome'])
m.sphereg((SLX0 + 0.2, 1.42, SLZ1 + 0.065), (0.04, 0.04, 0.04), C['red'], 8, 5)
OBJ['ShellSlot'] = m.tomesh('INT_ARCADE_ShellSlot', [M_VC]); BAKE.append(OBJ['ShellSlot'])
SCR.sign('shell_reels', (SLX1 + 0.004, 1.1, (SLZ0 + SLZ1) / 2), 0.38, 0.17, (1, 0, 0)); light((SLX1 + 0.2, 1.1, (SLZ0 + SLZ1) / 2), (1.0, 0.45, 0.35), 0.06)
# =============================== GROTEN EXCHANGE BOOTH (east of the door, window faces the aisle) ===============================
BX0, BX1, BZ0, BZ1 = -14.0, -13.2, 27.12, 28.72
m = MB()
m.boxg(BX0, BX0 + 0.05, 0, 1.05, BZ0, BZ1, C['oak']); m.boxg(BX0, BX0 + 0.05, 1.9, 2.3, BZ0, BZ1, C['oak'])
for zz in (BZ0, (BZ0 + BZ1) / 2 - 0.03, BZ1 - 0.06): m.boxg(BX0 - 0.01, BX0 + 0.06, 1.05, 1.9, zz, zz + 0.06, C['oakl'])
for k in range(3):                                                                                              # carved panels
    za = BZ0 + 0.08 + k * 0.5; m.boxg(BX0 - 0.015, BX0, 0.2, 0.9, za, za + 0.42, C['oakl'])
m.boxg(BX0 - 0.16, BX0 + 0.05, 1.05, 1.1, BZ0, BZ1, C['oakl'])                                                   # counter ledge
m.boxg(BX0 - 0.02, BX0 + 0.0, 1.1, 1.24, (BZ0 + BZ1) / 2 - 0.22, (BZ0 + BZ1) / 2 + 0.22, C['void'])               # cashier slot
for k in range(6): m.cylg((BX0 - 0.012, 1.25 + k * 0.11, BZ0 + 0.05), (BX0 - 0.012, 1.25 + k * 0.11, BZ1 - 0.05), 0.006, 0.006, 4, C['brass'], caps=False)  # grille bars
m.boxg(BX0, BX1, 0, 2.3, BZ1 - 0.05, BZ1, C['oak']); m.boxg(BX1 - 0.05, BX1, 0, 2.3, BZ0, BZ1, C['oak'])
m.boxg(BX0 - 0.06, BX1 + 0.02, 2.3, 2.42, BZ0, BZ1 + 0.06, C['oakl']); m.boxg(BX0 - 0.03, BX1, 2.42, 2.45, BZ0, BZ1 + 0.03, C['gilt'])
m.boxg(BX0 + 0.05, BX1 - 0.05, 0.8, 0.85, BZ0 + 0.05, BZ1 - 0.1, C['oakd'])                                    # cashier's desk inside
for k in range(3): m.cylg((BX0 - 0.1, 1.1, (BZ0 + BZ1) / 2 - 0.15 + k * 0.15), (BX0 - 0.1, 1.13, (BZ0 + BZ1) / 2 - 0.15 + k * 0.15), 0.045, 0.045, 10, C['brass'])  # coin trays
OBJ['Booth'] = m.tomesh('INT_ARCADE_GrotenBooth', [M_VC]); BAKE.append(OBJ['Booth'])
GLS.quadg([(BX0 + 0.02, 1.24, BZ1 - 0.05), (BX0 + 0.02, 1.24, BZ0), (BX0 + 0.02, 1.9, BZ0), (BX0 + 0.02, 1.9, BZ1 - 0.05)], (1, 1, 1))
SIGN.sign('exchange', (BX0 - 0.065, 2.36, (BZ0 + BZ1) / 2), 1.5, 0.13 * 2, (-1, 0, 0)); SIGN.sign('groten_plate', (BX0 - 0.162, 1.075, (BZ0 + BZ1) / 2 + 0.38), 0.14, 0.05, (-1, 0, 0))
light((BX0 + 0.4, 1.9, (BZ0 + BZ1) / 2), (1.0, 0.8, 0.55), 0.12)
# =============================== PINBALL x2 + BAGATELLE (island) ===============================
TABLES = [('Pinball_A', -13.75, -13.15, 29.75, 31.05, 'pin', 'backglass_0'), ('Pinball_B', -12.95, -12.35, 29.75, 31.05, 'pin', 'backglass_1'),
          ('Bagatelle', -12.0, -11.4, 29.65, 31.05, 'bag', None)]   # island kept >= 0.85 m behind the booth so the east side is walkable
for nm, a, b, za, zb, kind, bg in TABLES:
    m = MB()
    for xx in (a + 0.04, b - 0.04):
        for zz in (za + 0.06, zb - 0.06): m.beamg((xx, 0, zz), (xx, 0.64, zz), 0.035, C['chrome'] if kind == 'pin' else C['oakd'])
    y0f, y1f = (0.84, 0.94) if kind == 'pin' else (0.8, 0.86)
    body_c = C['redp'] if kind == 'pin' else C['oak']
    m.quadg([(a, 0.64, za), (b, 0.64, za), (b, 0.64, zb), (a, 0.64, zb)], C['oakd'])
    for (xx, sgn) in ((a, -1), (b, 1)): m.quadg([(xx, 0.64, za), (xx, y0f, za), (xx, y1f, zb), (xx, 0.64, zb)][::(1 if sgn > 0 else -1)], body_c)
    m.quadg([(a, 0.64, za), (b, 0.64, za), (b, y0f, za), (a, y0f, za)][::-1], body_c); m.quadg([(a, 0.64, zb), (b, 0.64, zb), (b, y1f, zb), (a, y1f, zb)], body_c)
    for xx in (a, b - 0.03): m.beamg((xx + 0.015, y0f, za), (xx + 0.015, y1f, zb), 0.03, C['chrome'] if kind == 'pin' else C['oakl'])
    m.cylg((b - 0.08, 0.76, za), (b - 0.08, 0.76, za - 0.07), 0.008, 0.008, 6, C['chrome']); m.sphereg((b - 0.08, 0.76, za - 0.075), (0.018, 0.018, 0.018), C['red'], 8, 5)   # plunger
    pf = [(a + 0.03, y0f - 0.02, za + 0.03), (b - 0.03, y0f - 0.02, za + 0.03), (b - 0.03, y1f - 0.02, zb - 0.03), (a + 0.03, y1f - 0.02, zb - 0.03)]
    PFS.signq('playfield_' + kind, [pf[1], pf[0], pf[3], pf[2]])           # v2: own node INT_ARCADE_Playfields; winding now faces UP (v1 faced down -> back-face culled, you saw the dark cabinet floor), reads upright from the player end (-Z)
    GLS.quadg([(p[0], p[1] + 0.015, p[2]) for p in pf], (1, 1, 1))
    if bg:
        m.boxg(a, b, y1f, 1.62, zb - 0.14, zb, body_c); m.boxg(a - 0.01, b + 0.01, 1.62, 1.66, zb - 0.15, zb + 0.01, C['chrome'])
        SCR.sign(bg, ((a + b) / 2, 1.3, zb - 0.143), 0.52, 0.52, (0, 0, -1)); light(((a + b) / 2, 1.3, zb - 0.35), (1.0, 0.6, 0.8), 0.13)
        SIGN.sign('pinball_card', ((a + b) / 2, 0.74, za - 0.003), 0.3, 0.2, (0, 0, -1))
    else:
        m.boxg(a + 0.02, b - 0.02, y1f, 1.2, zb - 0.04, zb, C['oakl'])
        SIGN.sign('bag_card', ((a + b) / 2, 1.04, zb - 0.042), 0.5, 0.23, (0, 0, -1))
    OBJ[nm] = m.tomesh('INT_ARCADE_' + nm, [M_VC]); BAKE.append(OBJ[nm])
# =============================== EAST WALL: 3 MUTOSCOPES, 3 MAGIC LANTERNS, GRIP TESTER ===============================
MUTO_Z = (28.75, 29.45, 30.15); LANT_Z = (31.0, 31.75, 32.5); GRIP_Z = 33.4
m = MB()
for i, zc in enumerate(MUTO_Z):
    xa, xb = -10.1, -9.55
    m.boxg(xa - 0.04, xb + 0.0, 0, 0.1, zc - 0.25, zc + 0.25, C['iron']); m.cylg(((xa + xb) / 2, 0.1, zc), ((xa + xb) / 2, 0.85, zc), 0.12, 0.09, 10, C['iron'])
    m.boxg(xa, xb, 0.85, 1.45, zc - 0.24, zc + 0.24, C['iron']); m.cylg((xa, 1.45, zc), (xb, 1.45, zc), 0.24, 0.24, 12, C['iron'])
    m.boxg(xa - 0.015, xa, 0.9, 1.4, zc - 0.2, zc + 0.2, C['ironl'])
    m.boxg(xa - 0.16, xa, 1.3, 1.46, zc - 0.1, zc + 0.1, C['iron']); m.boxg(xa - 0.165, xa - 0.155, 1.33, 1.43, zc - 0.07, zc + 0.07, C['void'])   # hooded viewer
    m.sphereg(((xa + xb) / 2, 1.72, zc), (0.05, 0.06, 0.05), C['brass'], 8, 5)
    m.cylg(((xa + xb) / 2 - 0.05, 1.2, zc + 0.24), ((xa + xb) / 2 - 0.05, 1.2, zc + 0.27), 0.05, 0.05, 10, C['brass'])
    SIGN.sign('muto_%d' % i, (xa - 0.017, 1.05, zc), 0.4, 0.175, (-1, 0, 0)); SIGN.sign('groten_plate', (xa - 0.017, 1.25, zc), 0.12, 0.05, (-1, 0, 0))
    light((xa - 0.3, 1.5, zc), (1.0, 0.85, 0.6), 0.04)
for i, zc in enumerate(LANT_Z):
    xa, xb = -10.2, -9.5
    m.boxg(xa, xb, 0, 1.55, zc - 0.33, zc + 0.33, C['oak']); m.boxg(xa - 0.02, xb, 0, 0.12, zc - 0.35, zc + 0.35, C['oakd'])
    m.boxg(xa - 0.02, xa, 1.05, 1.55, zc - 0.26, zc + 0.26, C['oakd']); m.boxg(xa - 0.03, xb, 1.55, 1.62, zc - 0.36, zc + 0.36, C['oakl'])
    m.boxg(xa - 0.01, xb - 0.1, 1.62, 1.82, zc - 0.22, zc + 0.22, C['oak']); m.cylg((xa + 0.2, 1.82, zc), (xa + 0.2, 1.95, zc), 0.05, 0.04, 8, C['brass'])
    for k in range(2): m.boxg(xa - 0.015, xa, 0.25 + k * 0.4, 0.55 + k * 0.4, zc - 0.25, zc + 0.25, C['oakl'])
    SCR.sign('lantern_%d' % i, (xa - 0.022, 1.3, zc), 0.42, 0.42, (-1, 0, 0)); SIGN.sign('lantern_card', (xa - 0.012, 1.72, zc), 0.36, 0.27, (-1, 0, 0))
    light((xa - 0.3, 1.3, zc), (1.0, 0.82, 0.5), 0.17)
xa, xb = -10.05, -9.55
m.boxg(xa, xb, 0, 0.12, GRIP_Z - 0.25, GRIP_Z + 0.25, C['iron']); m.cylg(((xa + xb) / 2, 0.12, GRIP_Z), ((xa + xb) / 2, 1.1, GRIP_Z), 0.09, 0.07, 10, C['iron'])
m.boxg(xa, xb, 1.1, 1.75, GRIP_Z - 0.22, GRIP_Z + 0.22, C['red']); m.sphereg(((xa + xb) / 2, 1.85, GRIP_Z), (0.06, 0.08, 0.06), C['brass'], 8, 5)
for s_ in (-1, 1): m.beamg((xa - 0.0, 1.0, GRIP_Z + s_ * 0.12), (xa - 0.15, 1.0, GRIP_Z + s_ * 0.12), 0.03, C['chrome'])
m.beamg((xa - 0.15, 1.0, GRIP_Z - 0.12), (xa - 0.15, 1.0, GRIP_Z + 0.12), 0.03, C['chrome'])
SIGN.sign('nerve', (xa - 0.004, 1.42, GRIP_Z), 0.4, 0.22, (-1, 0, 0))
OBJ['EastMachines'] = m.tomesh('INT_ARCADE_EastMachines', [M_VC]); BAKE.append(OBJ['EastMachines'])
for i, zc in enumerate(MUTO_Z):        # mutoscope cranks: own nodes (turn about the Godot Z axis through the hub)
    m = MB(); hx = -9.875; m.beamg((hx, 1.2, zc + 0.27), (hx - 0.1, 1.13, zc + 0.27), 0.02, C['brass']); m.cylg((hx - 0.1, 1.13, zc + 0.27), (hx - 0.1, 1.13, zc + 0.33), 0.014, 0.014, 6, C['oakd'])
    OBJ['Muto_Crank_%d' % i] = m.tomesh('INT_ARCADE_Mutoscope_Crank_%d' % i, [M_VC], origin_g=(hx, 1.2, zc + 0.27)); BAKE.append(OBJ['Muto_Crank_%d' % i])
# =============================== PRIZE COUNTER (back wall, east of the alcove) ===============================
PX0, PX1, PZ0, PZ1 = -13.6, -11.2, 33.85, 34.45
m = MB()
m.boxg(PX0, PX1, 0, 0.88, PZ0, PZ1, C['oak']); m.boxg(PX0 - 0.03, PX1 + 0.03, 0.88, 0.92, PZ0 - 0.03, PZ1, C['oakl'])
for k in range(4): m.boxg(PX0 + 0.06 + k * 0.6, PX0 + 0.54 + k * 0.6, 0.15, 0.75, PZ0 - 0.015, PZ0, C['oakl'])
m.boxg(PX0, PX1, 0.92, 1.25, PZ1 - 0.06, PZ1, C['oakd'])
for k in range(6):
    bx = PX0 + 0.25 + k * 0.38; m.cylg((bx - 0.1, 0.97, PZ0 + 0.25), (bx + 0.1, 0.97, PZ0 + 0.25), 0.045, 0.045, 8, jit(C['bottle'], 0.03))
    m.cylg((bx + 0.1, 0.97, PZ0 + 0.25), (bx + 0.15, 0.97, PZ0 + 0.25), 0.016, 0.013, 6, C['oakl'])
for yy in (1.55, 1.95):
    m.boxg(PX0, PX1, yy - 0.03, yy, Z1 - 0.22, Z1, C['oakl'])
    for k in range(5): m.cylg((PX0 + 0.3 + k * 0.45, yy, Z1 - 0.1), (PX0 + 0.3 + k * 0.45, yy + 0.24, Z1 - 0.1), 0.05, 0.03, 8, jit(C['bottle'], 0.04))
OBJ['PrizeCounter'] = m.tomesh('INT_ARCADE_PrizeCounter', [M_VC]); BAKE.append(OBJ['PrizeCounter'])
GLS.quadg([(PX0, 0.92, PZ0 + 0.02), (PX1, 0.92, PZ0 + 0.02), (PX1, 1.2, PZ0 + 0.02), (PX0, 1.2, PZ0 + 0.02)][::-1], (1, 1, 1))
GLS.quadg([(PX0, 1.2, PZ0 + 0.02), (PX1, 1.2, PZ0 + 0.02), (PX1, 1.2, PZ1 - 0.06), (PX0, 1.2, PZ1 - 0.06)][::-1], (1, 1, 1))
SIGN.sign('prizes', ((PX0 + PX1) / 2, 2.35, Z1 - 0.01), 1.6, 0.34, (0, 0, -1)); SIGN.sign('ticket', (PX0 + 0.3, 0.925, PZ0 + 0.12), 0.07, 0.11, (0, 1, 0))
# =============================== VELVET-ROPE QUEUE ===============================
m = MB(); QZ = (29.55, 30.7, 31.85); QX = (AX0 + 0.1, AX1 - 0.1)   # ropes stop at 31.85 so the west (crane / shell slot) and east back corners stay reachable past the rope ends
for xx in QX:
    for zz in QZ:
        m.cylg((xx, 0, zz), (xx, 0.03, zz), 0.15, 0.15, 12, C['brass']); m.cylg((xx, 0.03, zz), (xx, 0.92, zz), 0.022, 0.022, 8, C['brass'])
        m.sphereg((xx, 0.95, zz), (0.04, 0.04, 0.04), C['brass'], 8, 5)
    for za, zb in zip(QZ[:-1], QZ[1:]):
        pts = [(xx, 0.88 - 0.16 * math.sin(math.pi * t / 6), za + (zb - za) * t / 6) for t in range(7)]
        m.tubeg(pts, [0.018] * 7, 6, C['red'], caps=False)
OBJ['Queue'] = m.tomesh('INT_ARCADE_Queue', [M_VC]); BAKE.append(OBJ['Queue'])
# =============================== MARQUEE (inside over the door), POSTERS, STRING BULBS ===============================
m = MB(); MQ0, MQ1, MY0, MY1 = DX - 1.55, DX + 1.55, 2.5, 3.1
m.boxg(MQ0, MQ1, MY0, MY1, Z0, Z0 + 0.06, C['red']); m.boxg(MQ0 - 0.04, MQ1 + 0.04, MY0 - 0.04, MY1 + 0.04, Z0, Z0 + 0.04, C['gilt'])
OBJ['Marquee'] = m.tomesh('INT_ARCADE_Marquee', [M_VC]); BAKE.append(OBJ['Marquee'])
SIGN.sign('marquee', (DX, (MY0 + MY1) / 2, Z0 + 0.062), 2.9, 0.4, (0, 0, 1))
for k in range(17):
    x = MQ0 + 0.1 + k * (MQ1 - MQ0 - 0.2) / 16
    for yy in (MY0 + 0.05, MY1 - 0.05): oct_bulb(BUL, (x, yy, Z0 + 0.09), 0.025)
for yy in (MY0 + 0.2, MY0 + 0.4):
    for xx in (MQ0 + 0.05, MQ1 - 0.05): oct_bulb(BUL, (xx, yy, Z0 + 0.09), 0.025)
for xx in (DX - 0.9, DX + 0.9): light((xx, 2.8, Z0 + 0.35), LOOK['bulb'], 0.22)
SIGN.sign('poster_says', (X0 + 0.012, 2.05, 28.4), 0.55, 0.79, (1, 0, 0)); SIGN.sign('rules', (X1 - 0.012, 2.15, 27.75), 0.5, 0.72, (-1, 0, 0))
SIGN.sign('poster_jelly', (-11.3, 2.0, Z0 + 0.012), 0.5, 0.72, (0, 0, 1)) if False else None
SIGN.sign('poster_jelly', (X1 - 0.012, 2.15, 33.2), 0.5, 0.72, (-1, 0, 0)); SIGN.sign('alcove_plaque', (DX, 3.62, Z1 - ALD - 0.012), 1.3, 0.36, (0, 0, -1))
m = MB()
for zr in (28.3, 29.95, 31.6, 33.25):                                                        # 4 runs across the room, sagging
    sag = lambda x: 3.55 - 0.3 * math.sin(math.pi * (x - X0) / (X1 - X0))
    pts = [(X0 + (X1 - X0) * t / 12, sag(X0 + (X1 - X0) * t / 12), zr) for t in range(13)]
    m.tubeg(pts, [0.005] * 13, 4, C['black'], caps=False)
    for k in range(19):
        x = X0 + 0.25 + k * (X1 - X0 - 0.5) / 18; oct_bulb(BUL, (x, sag(x) - 0.05, zr), 0.03)
    for t in (0.12, 0.37, 0.63, 0.88):
        x = X0 + (X1 - X0) * t; light((x, sag(x) - 0.1, zr), LOOK['bulb'], 0.2)
OBJ['StringWires'] = m.tomesh('INT_ARCADE_StringWires', [M_VC])
# =============================== SALVOLTAR CABINET (local space: origin floor centre, front = +Z) ===============================
cab_root = bpy.data.objects.new('INT_ARCADE_Salvoltar_Cabinet', None); sc.collection.objects.link(cab_root); cab_root.empty_display_type = 'PLAIN_AXES'
M_CVC = K.mat_vc('INT_ARCADE_Salvoltar_VC'); M_CSIGN = K.mat_vc('INT_ARCADE_Salvoltar_Signs', ATLAS); M_CGL = K.mat_glass('INT_ARCADE_Salvoltar_Glass')
M_CPUR = K.mat_glow('INT_ARCADE_Salvoltar_Backlight_Glow', (0.42, 0.16, 0.62), 1.2)
CK = dict(MOUNT=(0.0, 1.18, 0.0), ORB=(0.0, 1.20, 0.24), ORB_R=0.11)
cb = MB()
cb.boxg(-0.55, 0.55, 0, 0.1, -0.45, 0.45, C['oakd']); cb.boxg(-0.5, 0.5, 0.1, 0.95, -0.4, 0.4, C['oak'])
for xx in (-0.45, 0.45): cb.cylg((xx, 0.1, 0.4), (xx, 0.95, 0.4), 0.05, 0.05, 10, C['oakl']); cb.cylg((xx, 0.9, 0.4), (xx, 0.95, 0.4), 0.065, 0.065, 10, C['brass'])
for (xa, xb) in ((-0.36, -0.06), (0.06, 0.36)): cb.boxg(xa, xb, 0.18, 0.4, 0.4, 0.415, C['oakl']); cb.boxg(xa + 0.03, xb - 0.03, 0.21, 0.37, 0.415, 0.42, C['oakd'])
for xx in (-0.5, 0.5):
    for (za, zb) in ((-0.32, -0.04), (0.04, 0.32)): cb.boxg(xx - 0.012 * (1 if xx < 0 else -1) * 0, xx + (0.012 if xx > 0 else -0.012), 0.2, 0.85, za, zb, C['oakl'])
cb.boxg(-0.54, 0.54, 0.95, 1.0, -0.42, 0.5, C['oakl']); cb.boxg(-0.55, 0.55, 0.93, 0.95, 0.48, 0.52, C['brass'])
cb.cylg((0, 0.6, 0.4), (0, 0.6, 0.425), 0.13, 0.13, 16, C['brass'], caps=False); cb.cylg((0, 0.6, 0.402), (0, 0.6, 0.404), 0.12, 0.12, 16, C['void'])
for k in range(5): cb.boxg(-0.11 + 0.01 * abs(k - 2), 0.11 - 0.01 * abs(k - 2), 0.6 + (k - 2) * 0.04 - 0.008, 0.6 + (k - 2) * 0.04 + 0.008, 0.404, 0.42, C['brass'])  # speaker bars
cb.boxg(-0.42, -0.12, 0.76, 0.88, 0.4, 0.408, C['brass'])                                    # INSERT GROTEN plate backing
cb.boxg(0.17, 0.37, 0.545, 0.57, 0.4, 0.43, C['brass']); cb.boxg(0.19, 0.35, 0.552, 0.563, 0.43, 0.432, C['void'])   # FORTUNE ticket slot
cb.boxg(0.22, 0.46, 1.0, 1.16, 0.2, 0.42, C['brass']); cb.cylg((0.24, 1.2, 0.31), (0.44, 1.2, 0.31), 0.05, 0.05, 10, C['paper'])      # ticket printer + roll
cb.boxg(0.25, 0.43, 1.16, 1.17, 0.36, 0.43, C['void']); cb.cylg((0.46, 1.08, 0.3), (0.5, 1.08, 0.3), 0.03, 0.03, 8, C['brass'])
for xx, zz in ((-0.5, -0.41), (0.5, -0.41), (-0.5, 0.41), (0.5, 0.41)): cb.boxg(xx - 0.035, xx + 0.035, 1.0, 2.36, zz - 0.035, zz + 0.035, C['oakl'])
cb.boxg(-0.5, 0.5, 1.0, 2.36, -0.42, -0.4, C['purpled'])                                     # velvet back panel
cb.boxg(-0.55, 0.55, 2.36, 2.46, -0.45, 0.45, C['oakl']); cb.boxg(-0.56, 0.56, 2.46, 2.5, -0.46, 0.46, C['gilt'])
for k in range(10):                                                                             # carved pediment (arched crest)
    a0 = math.pi * k / 10; a1 = math.pi * (k + 1) / 10; P = lambda a, r: (0.46 * math.cos(a) * r, 2.5 + 0.28 * math.sin(a) * r, 0.43)
    cb.quadg([P(a0, 0.0), P(a0, 1.0), P(a1, 1.0)][::-1], C['oak']); cb.beamg(P(a0, 1.0), P(a1, 1.0), 0.04, C['gilt'], 0.04)
for xx in (-0.5, 0.5): cb.sphereg((xx, 2.56, 0.41), (0.04, 0.05, 0.04), C['gilt'], 8, 5)
cb.cylg((0, 1.0, 0.0), (0, 1.04, 0.0), 0.4, 0.4, 20, C['brass'])                              # jar base ring
cb.boxg(-0.2, 0.2, 1.04, 1.06, -0.18, 0.13, C['purple'])                                      # velvet cushion under the figure
cb.cylg((0, 1.04, 0.24), (0, 1.075, 0.24), 0.05, 0.075, 12, C['brass']); cb.cylg((0, 1.075, 0.24), (0, 1.1, 0.24), 0.075, 0.08, 12, C['brass'], caps=False)   # orb stand cup
cb.cylg((0, 2.23, 0.0), (0, 2.27, 0.0), 0.05, 0.03, 10, C['brass']); cb.sphereg((0, 2.3, 0.0), (0.035, 0.035, 0.035), C['brass'], 8, 5)   # jar finial
cb.cylg((0, 1.04, 0.0), (0, 1.08, 0.0), 0.385, 0.385, 20, C['brass'], caps=False)
OBJ['Cab'] = cb.tomesh('INT_ARCADE_Salvoltar_Cabinet_Body', [M_CVC], parent=cab_root); BAKE.append(OBJ['Cab']); CAB_OBJS.append(OBJ['Cab'])
cs = MB(uv=True)
cs.sign('salv_plaque', (0, 2.6, 0.436), 0.6, 0.165, (0, 0, 1)); cs.sign('insert_groten', (-0.27, 0.82, 0.409), 0.28, 0.08, (0, 0, 1))
cs.sign('fortune', (0.27, 0.45, 0.401), 0.2, 0.086, (0, 0, 1))
cs.signq('ticket', [(0.36, 0.99, 0.445), (0.3, 0.99, 0.445), (0.3, 1.155, 0.43), (0.36, 1.155, 0.43)][::-1])
OBJ['CabSigns'] = cs.tomesh('INT_ARCADE_Salvoltar_Cabinet_Signs', [M_CSIGN], parent=cab_root); BAKE.append(OBJ['CabSigns']); CAB_OBJS.append(OBJ['CabSigns'])
cg = MB()
cg.quadg([(-0.465, 1.0, 0.415), (0.465, 1.0, 0.415), (0.465, 2.36, 0.415), (-0.465, 2.36, 0.415)], (1, 1, 1))
for xx in (-0.505, 0.505): cg.quadg([(xx, 1.0, -0.375), (xx, 1.0, 0.375), (xx, 2.36, 0.375), (xx, 2.36, -0.375)][::(1 if xx > 0 else -1)], (1, 1, 1))
cg.cylg((0, 1.04, 0.0), (0, 1.85, 0.0), 0.38, 0.38, 20, (1, 1, 1), caps=False)                # bell jar wall
cg.sphereg((0, 1.85, 0.0), (0.38, 0.38, 0.38), (1, 1, 1), 20, 10, keep=lambda p: p.y > 0.02)   # bell jar dome
OBJ['CabGlass'] = cg.tomesh('INT_ARCADE_Salvoltar_Cabinet_Glass', [M_CGL], parent=cab_root); CAB_OBJS.append(OBJ['CabGlass'])
cp = MB(); cp.quadg([(-0.45, 1.1, -0.395), (0.45, 1.1, -0.395), (0.45, 2.3, -0.395), (-0.45, 2.3, -0.395)], (1, 1, 1))
OBJ['CabBack'] = cp.tomesh('INT_ARCADE_Salvoltar_Backlight_Glow', [M_CPUR], parent=cab_root); CAB_OBJS.append(OBJ['CabBack'])
co = MB(); co.sphereg(CK['ORB'], (CK['ORB_R'],) * 3, (1, 1, 1), 16, 10)
OBJ['Orb'] = co.tomesh('INT_ARCADE_Salvoltar_Orb_Glow', [M_ORB], origin_g=CK['ORB'], parent=cab_root); CAB_OBJS.append(OBJ['Orb'])
fm = bpy.data.objects.new('INT_ARCADE_Salvoltar_FigureMount', None); sc.collection.objects.link(fm); fm.parent = cab_root; fm.location = g(*CK['MOUNT']); fm.empty_display_size = 0.2; CAB_OBJS.append(fm)
lo = bpy.data.objects.new('INT_ARCADE_Salvoltar_Light_Orb', None); sc.collection.objects.link(lo); lo.parent = cab_root; lo.location = g(*CK['ORB']); lo.empty_display_size = 0.1; CAB_OBJS.append(lo)
CAB_XF = Matrix.Translation(g(DX, 0.0, CAB_Z)) @ Matrix.Rotation(math.pi, 4, 'Z')             # front (+Z local) -> world -Z (toward the door)
cab_root.matrix_world = CAB_XF
bpy.context.view_layer.update()
def cab_w(p): return tuple(round(v, 4) for v in (lambda q: (q.x, q.z, -q.y))(CAB_XF @ g(*p)))
ORB_W = cab_w(CK['ORB']); MOUNT_W = cab_w(CK['MOUNT'])
light(ORB_W, LOOK['purple'], 0.9); light((DX, 1.9, ALR - 0.2), LOOK['purple'], 0.45); light((DX, 0.3, CAB_Z - 1.2), LOOK['purple'], 0.25)   # orb, back glow, floor tint
PUR.quadg([(DX - 0.8, 0.3, ALR - 0.12), (DX + 0.8, 0.3, ALR - 0.12), (DX + 0.8, 3.0, ALR - 0.12), (DX - 0.8, 3.0, ALR - 0.12)][::-1], (1, 1, 1))
OBJ['AlcoveGlow'] = PUR.tomesh('INT_ARCADE_Alcove_Glow', [M_PURP])
# glow / sign / glass nodes of the room
OBJ['Signs'] = SIGN.tomesh('INT_ARCADE_Signs', [M_SIGN]); BAKE.append(OBJ['Signs'])
# v2 (Watcher B6): playfields were baked inside their own side walls + backbox (VC ~0.2) and read near-black under the glass.
# Now one unbaked node with a constant warm 'GI lamp' vertex colour (real tables light the field from under the rails) + a lifted atlas.
OBJ['Playfields'] = PFS.tomesh('INT_ARCADE_Playfields', [M_SIGN])
for c_ in OBJ['Playfields'].data.color_attributes['Col'].data: c_.color = (0.96, 0.9, 0.8, 1.0)
OBJ['Screens'] = SCR.tomesh('INT_ARCADE_Screens_Glow', [M_SCREEN]); OBJ['Bulbs'] = BUL.tomesh('INT_ARCADE_Bulbs_Glow', [M_BULB]); OBJ['Glass'] = GLS.tomesh('INT_ARCADE_Glass', [M_GLASS])
Wc = MB()
Wc.quadg(((GWIN[1], GS, ZF - 0.02), (GWIN[0], GS, ZF - 0.02), (GWIN[0], GH, ZF - 0.02), (GWIN[1], GH, ZF - 0.02)), (1, 1, 1))
Wc.quadg(((DB, DTR[0], ZF - 0.0), (DA, DTR[0], ZF - 0.0), (DA, DTR[1], ZF - 0.0), (DB, DTR[1], ZF - 0.0)), (1, 1, 1))
for (wa, wb, ws, wh) in ((B1[0], B1[1], B1S, B1H), (B2[0], B2[1], B2S, B2H)): Wc.quadg(((wb, ws, ZF - 0.02), (wa, ws, ZF - 0.02), (wa, wh, ZF - 0.02), (wb, wh, ZF - 0.02)), (1, 1, 1))
OBJ['WindowCards'] = Wc.tomesh('INT_ARCADE_WindowCards', [M_WIN])
W_ = LOOK['window']
for t in (0.25, 0.75):
    for yy in (1.3, 1.95): light((GWIN[0] + (GWIN[1] - GWIN[0]) * t, yy, Z0 + 0.12), W_, LOOK['window_k'] * 0.35)
for (wa, wb) in (B1, B2): light(((wa + wb) / 2, 1.6, Z0 + 0.1), W_, 0.06)
light((DX, 1.95, Z0 + 0.12), W_, 0.1)
bpy.context.view_layer.update()
# =============================== DENSIFY + BAKE (v3 bright ink recipe) ===============================
def densify(o, maxlen):
    if maxlen <= 0: return 0
    bm = bmesh.new(); bm.from_mesh(o.data); mw = o.matrix_world; n0 = len(bm.faces)
    for _ in range(4):
        def wide(f):
            el = [((mw @ e_.verts[0].co) - (mw @ e_.verts[1].co)).length for e_ in f.edges]
            return max(el) > 0 and f.calc_area() / max(el) > 0.22
        long_ = [e for e in bm.edges if ((mw @ e.verts[0].co) - (mw @ e.verts[1].co)).length > maxlen and any(wide(f) for f in e.link_faces)]
        if not long_: break
        bmesh.ops.subdivide_edges(bm, edges=long_, cuts=1, use_grid_fill=True)
    bm.to_mesh(o.data); o.data.update(); n1 = len(bm.faces); bm.free(); return n1 - n0
print('DENSIFY added faces', sum(densify(o, LOOK['densify']) for o in BAKE if o.name in ('INT_ARCADE_Shell',)))
bpy.context.view_layer.update()
AMB = Vector(LOOK['ambient']); allv, allp = [], []
for o in BAKE + [OBJ['Glass']] * 0:
    mw = o.matrix_world; base = len(allv)
    allv += [mw @ v.co for v in o.data.vertices]; allp += [[base + i for i in p.vertices] for p in o.data.polygons]
T = BVHTree.FromPolygons(allv, allp, epsilon=0.0)
dirs = [Vector((math.cos(a) * math.sin(b), math.sin(a) * math.sin(b), math.cos(b))) for a in (0.3, 2.4, 4.5) for b in (0.5, 1.15)]
nb_ = 0; nray = 0
for o in BAKE:
    me = o.data; mw = o.matrix_world; nm = mw.to_3x3().inverted().transposed(); ca = me.color_attributes['Col']
    for p in me.polygons:
        n = (nm @ p.normal).normalized(); t1 = n.orthogonal().normalized(); t2 = n.cross(t1)
        for li in p.loop_indices:
            Pp = mw @ me.vertices[me.loops[li].vertex_index].co; Pp = Pp + (mw @ p.center - Pp) * 0.04 + n * 0.01
            occ = sum(1 for d in dirs if T.ray_cast(Pp, t1 * d.x + t2 * d.y + n * d.z, 0.45)[0] is not None)
            L = AMB * ((1.0 - 0.55 * occ / len(dirs)) * LOOK['amb_gain'])
            for L_ in LIGHTS:
                lp, lc, k_ = L_[:3]; dv = lp - Pp; dist = dv.length
                if dist < 1e-4: continue
                ld = dv / dist; nd = n.dot(ld)
                if nd <= 0: continue
                c_ = k_ * LOOK['light_gain'] * nd / (1.0 + (dist / LOOK['pool_r']) ** 2)
                if c_ < 0.004: continue
                nray += 1
                if T.ray_cast(Pp + ld * 0.02, ld, dist - 0.1)[0] is not None: continue
                L = L + lc * c_
            alb = Vector(ca.data[li].color[:3]); lit = K.tone(alb, L, LOOK)
            ca.data[li].color = (lit.x, lit.y, lit.z, 1.0); nb_ += 1
print('BAKE corners', nb_, 'shadow rays', nray, 'lights', len(LIGHTS))
# =============================== COLLIDERS ===============================
colc = bpy.data.collections.new('INT_ARCADE_Colliders'); sc.collection.children.link(colc); COLS = []
def col_box(name, x0, x1, y0, y1, z0, z1):
    m = MB(); m.boxg(x0, x1, y0, y1, z0, z1, (1, 1, 1)); o = m.tomesh('COL_INT_ARCADE_%s-convcolonly' % name, [M_COL])
    sc.collection.objects.unlink(o); colc.objects.link(o); COLS.append(o.name); return o
col_box('Floor', X0 - 0.3, X1 + 0.3, -0.3, 0.0, ZF - 0.2, Z1 + 0.3); col_box('WallFront', X0 - 0.3, X1 + 0.3, 0, CH, ZF, Z0)
col_box('WallBack', X0 - 0.3, X1 + 0.3, 0, CH, Z1, Z1 + 0.3); col_box('WallW', X0 - 0.3, X0, 0, CH, ZF - 0.2, Z1 + 0.3)
col_box('WallE', X1, X1 + 0.3, 0, CH, ZF - 0.2, Z1 + 0.3); col_box('Ceiling', X0 - 0.3, X1 + 0.3, CH, CH + 0.3, ZF, Z1 + 0.3)
col_box('Alcove_PilasterW', AL0, AL0 + 0.3, 0, CH, Z1 - ALD, Z1); col_box('Alcove_PilasterE', AL1 - 0.3, AL1, 0, CH, Z1 - ALD, Z1)
col_box('Salvoltar', DX - 0.56, DX + 0.56, 0, 2.6, CAB_Z - 0.52, Z1)
for nm, a, b in SKEE: col_box('SkeeBall_' + nm, a, b, 0, 2.06, LZ0, LZ1)
col_box('Crane', CRX0 - 0.04, CRX1 + 0.18, 0, 2.06, CRZ0 - 0.04, CRZ1 + 0.04); col_box('ShellSlot', SLX0, SLX1 + 0.1, 0, 1.6, SLZ0, SLZ1 + 0.1)
col_box('Booth_W', BX0 - 0.16, BX0 + 0.05, 0, 2.45, BZ0, BZ1 + 0.06); col_box('Booth_N', BX0, BX1, 0, 2.45, BZ1 - 0.05, BZ1 + 0.06); col_box('Booth_E', BX1 - 0.05, BX1, 0, 2.45, BZ0, BZ1)   # hollow: the cashier stands inside
for nm, a, b, za, zb, kind, bg in TABLES: col_box(nm, a, b, 0, 1.66 if bg else 1.2, za - 0.08, zb)
col_box('Mutoscopes', -10.27, X1, 0, 1.8, MUTO_Z[0] - 0.26, MUTO_Z[-1] + 0.34); col_box('Lanterns', -10.23, X1, 0, 1.95, LANT_Z[0] - 0.36, LANT_Z[-1] + 0.36)
col_box('GripTester', -10.22, X1, 0, 1.95, GRIP_Z - 0.26, GRIP_Z + 0.26); col_box('PrizeCounter', PX0 - 0.03, PX1 + 0.03, 0, 1.25, PZ0 - 0.03, Z1)
for xx in QX: col_box('Queue_%s' % ('W' if xx < DX else 'E'), xx - 0.05, xx + 0.05, 0, 0.95, QZ[0] - 0.05, QZ[-1] + 0.05)
# =============================== EMPTIES ===============================
emc = bpy.data.collections.new('INT_ARCADE_Empties'); sc.collection.children.link(emc); EMP = {}
def empty(name, x, y, z, face=None, kind='ARROWS', scale=None):
    o = bpy.data.objects.new(name, None); emc.objects.link(o); o.empty_display_type = kind; o.empty_display_size = 0.4
    o.location = g(x, y, z); yaw = 0.0
    if face is not None:
        dx, dz = face; yaw = math.atan2(-dx, -dz); o.rotation_euler = (0, 0, yaw)
    if scale: o.scale = scale
    EMP[name] = dict(godot=[round(x, 3), round(y, 3), round(z, 3)], yaw_deg_godot=round(math.degrees(yaw), 1), forward_godot=(round(-math.sin(yaw), 3), 0.0, round(-math.cos(yaw), 3)))
    return o
empty('INT_ARCADE_DoorIn', DX, 0.12, 26.4, (0, 1)); empty('INT_ARCADE_DoorOut', DX, 0.0, Z0, (0, -1))
empty('INT_ARCADE_SpawnIn', DX, 0.0, Z0 + 1.2, (0, 1)); empty('INT_ARCADE_SpawnOut', DX, 0.0, 25.0, (0, -1))
empty('INT_ARCADE_Bounds', (X0 + X1) / 2, CH / 2, (Z0 + Z1) / 2, None, 'CUBE', ((X1 - X0) / 2, (Z1 - Z0) / 2, CH / 2)); EMP['INT_ARCADE_Bounds']['half_extents_godot'] = [round((X1 - X0) / 2, 3), CH / 2, round((Z1 - Z0) / 2, 3)]
empty('INT_ARCADE_Salvoltar_CabinetMount', DX, 0.0, CAB_Z, (0, 1)); EMP['INT_ARCADE_Salvoltar_CabinetMount']['note'] = 'instance INT_ARCADE_Salvoltar_Cabinet.glb here with identity: its front (local +Z) then faces -Z, toward the door'
empty('INT_ARCADE_NPC_Cashier', -13.6, 0, 27.92, (-1, 0)); empty('INT_ARCADE_NPC_Captain', CRX1 + 0.53, 0, CRZ0 - 0.25, (-1, 0.5))
empty('INT_ARCADE_NPC_Kid_A', -17.75, 0, 27.75, (0, 1)); empty('INT_ARCADE_NPC_Kid_B', -17.3, 0, 27.45, (0.3, 1))
for i, zz in enumerate((32.85, 32.25, 31.65, 31.05, 30.45, 29.85)): empty('INT_ARCADE_NPC_Queue_%d' % i, DX + (0.25 if i % 2 else -0.25), 0, zz, (0, 1))
empty('INT_ARCADE_IA_Salvoltar', DX, 0, CAB_Z - 0.95, (0, 1)); empty('INT_ARCADE_IA_GrotenExchange', BX0 - 0.55, 0, (BZ0 + BZ1) / 2, (1, 0))
for nm, a, b in SKEE: empty('INT_ARCADE_IA_SkeeBall_' + nm, (a + b) / 2, 0, LZ0 - 0.45, (0, 1))
empty('INT_ARCADE_IA_Crane', CRX1 + 0.53, 0, (CRZ0 + CRZ1) / 2, (-1, 0)); empty('INT_ARCADE_IA_ShellSlot', SLX1 + 0.45, 0, (SLZ0 + SLZ1) / 2 + 0.1, (-1, 0))
for nm, a, b, za, zb, kind, bg in TABLES: empty('INT_ARCADE_IA_' + nm, (a + b) / 2, 0, za - 0.45, (0, 1))
for i, zc in enumerate(MUTO_Z): empty('INT_ARCADE_IA_Mutoscope_%d' % i, -10.62, 0, zc, (1, 0))
for i, zc in enumerate(LANT_Z): empty('INT_ARCADE_IA_Lantern_%d' % i, -10.65, 0, zc, (1, 0))
empty('INT_ARCADE_IA_GripTester', -10.62, 0, GRIP_Z, (1, 0)); empty('INT_ARCADE_IA_PrizeCounter', (PX0 + PX1) / 2, 0, PZ0 - 0.45, (0, 1))
empty('INT_ARCADE_Cam_Entrance', DX + 0.3, 1.6, Z0 + 0.4, (-0.05, 1)); empty('INT_ARCADE_Cam_Salvoltar', DX + 0.6, 1.55, CAB_Z - 2.1, (-0.25, 1))
empty('INT_ARCADE_Light_Bulbs_W', -16.0, 3.2, 30.8); empty('INT_ARCADE_Light_Bulbs_E', -11.7, 3.2, 30.8)
empty('INT_ARCADE_Light_Orb', *ORB_W); empty('INT_ARCADE_Light_Window', (GWIN[0] + GWIN[1]) / 2, 1.6, Z0 + 0.2); empty('INT_ARCADE_Light_Marquee', DX, 2.8, Z0 + 0.4)
# =============================== figure for the previews (not exported with the room) ===============================
pre = set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath=os.path.join(ROOT, 'glb', 'Salvoltar_Figure_PLACEHOLDER.glb'))
FIG = [o for o in bpy.data.objects if o not in pre]
farm = next(o for o in FIG if o.type == 'ARMATURE'); ftop = farm
while ftop.parent and ftop.parent in FIG: ftop = ftop.parent
ftop.parent = fm; ftop.matrix_parent_inverse = Matrix.Identity(4); ftop.location = (0, 0, 0); ftop.rotation_euler = (0, 0, 0); ftop.rotation_mode = 'XYZ'
if ftop.rotation_quaternion: ftop.rotation_quaternion = (1, 0, 0, 0)
bpy.context.view_layer.update()
print('FIGURE imported', [o.name for o in FIG], 'actions', [a.name for a in bpy.data.actions])
# =============================== save, export, report ===============================
os.makedirs(os.path.join(ROOT, 'blend'), exist_ok=True)
if os.environ.get('TEST_BLEND'):
    bpy.ops.wm.save_as_mainfile(filepath=os.environ['TEST_BLEND']); sys.exit(0)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(ROOT, 'blend', 'INT_ARCADE.blend'))
CABSET = set(CAB_OBJS) | {cab_root} | set(FIG)
for o in bpy.context.selected_objects: o.select_set(False)
for o in sc.objects:
    if o not in CABSET: o.select_set(True)
bpy.ops.export_scene.gltf(filepath=os.path.join(ROOT, 'glb', 'INT_ARCADE.glb'), export_format='GLB', use_selection=True, export_yup=True, export_apply=True,
                          export_vertex_color='MATERIAL', export_lights=False, export_cameras=False, export_animations=False, export_extras=False)
for o in bpy.context.selected_objects: o.select_set(False)
cab_root.matrix_world = Matrix.Identity(4); bpy.context.view_layer.update()
for o in [cab_root] + CAB_OBJS: o.select_set(True)
bpy.ops.export_scene.gltf(filepath=os.path.join(ROOT, 'glb', 'INT_ARCADE_Salvoltar_Cabinet.glb'), export_format='GLB', use_selection=True, export_yup=True, export_apply=True,
                          export_vertex_color='MATERIAL', export_lights=False, export_cameras=False, export_animations=False, export_extras=False)
cab_root.matrix_world = CAB_XF; bpy.context.view_layer.update()
def tri(o): return sum(len(p.vertices) - 2 for p in o.data.polygons)
vis = {o.name: tri(o) for o in sc.objects if o.type == 'MESH' and not o.name.startswith('COL_') and o not in CABSET}
cab = {o.name: tri(o) for o in CAB_OBJS if o.type == 'MESH'}
dc = sum(len(o.data.materials) for o in sc.objects if o.type == 'MESH' and not o.name.startswith('COL_') and o not in CABSET)
fig = json.load(open(os.path.join(HERE, 'salvoltar_figure_build.json')))
json.dump(dict(vis_tris=vis, total=sum(vis.values()), draw_calls=dc, cabinet_tris=cab, cabinet_total=sum(cab.values()), cabinet_draw_calls=sum(len(o.data.materials) for o in CAB_OBJS if o.type == 'MESH'),
               figure_tris=fig['tris'], grand_total=sum(vis.values()) + sum(cab.values()) + fig['tris'], colliders=COLS, empties=EMP, lights=len(LIGHTS),
               cabinet=dict(world_xf=dict(position=[DX, 0, CAB_Z], yaw_deg=180), figure_mount_local=list(CK['MOUNT']), figure_mount_world=list(MOUNT_W), orb_local=list(CK['ORB']), orb_world=list(ORB_W), orb_radius=CK['ORB_R']),
               measured=dict(door_leaf_x=DOOR_X, door_centre_x=DX, door_opening_top=DOOR_H, transom_y=DTR, glazed_window=dict(x=GWIN, sill=GS, head=GH),
                             boarded_east=dict(x=B1, sill=B1S, head=B1H), boarded_west=dict(x=B2, sill=B2S, head=B2H)),
               room=dict(x=[X0, X1], z=[Z0, Z1], front_wall_outer_z=ZF, ceiling=CH, beams=BEAM, aisle_x=[round(AX0, 3), round(AX1, 3)], aisle_checker_end_z=round(ZA_END, 3),
                         alcove=dict(x=[round(AL0, 3), round(AL1, 3)], pilaster_front_z=Z1 - ALD, niche_back_z=ALR, arch_inner_r=RI, spring_y=2.25))),
          open(os.path.join(HERE, 'int_arcade_build.json'), 'w'), indent=1)
print('TRIS', sum(vis.values()), 'DRAWCALLS', dc, 'CAB', sum(cab.values()), 'FIG', fig['tris'], 'COLS', len(COLS), 'EMPTIES', len(EMP))
