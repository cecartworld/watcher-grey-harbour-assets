"""INT_TAVERN - Grey Harbour Tavern interior (plaza building, ex-Chandlery). World-aligned: identity = sits inside its shell.
Everything is authored in GODOT coordinates through g() (Godot (x, y, z) -> Blender (x, -z, y)).
Look: flat materials + vertex colour; lighting (5 lanterns, hearth, windows, ambient + AO, ray-cast shadows) baked into COLOR_0.
Outputs: blend/INT_TAVERN.blend, glb/INT_TAVERN.glb, glb/INT_TAVERN.json (+ previews rendered by render_int_tavern.py)."""
import bpy, bmesh, math, json, os, random
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(HERE)
ATL = json.load(open(os.path.join(HERE, 'int_tavern_atlas.json')))['rects']
random.seed(11)
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
def g(x, y, z): return Vector((x, -z, y))
# ---------------- measured exterior (harbour-world-v6.blend, V4F_Chandlery_Front ray probe) ----------------
DOOR_X = (-0.64, 0.51); DOOR_H = 2.35; TOPL = (2.42, 2.85)
WIN = [(-4.12, -1.82), (1.68, 3.99)]; SILL, HEAD = 0.96, 2.88
X0, X1, Z0, Z1, CEIL = -4.9, 4.9, 34.5, 41.9, 3.3
ZF = 34.1                                   # outer face of the front wall (exterior front face z ~34.0..34.2)
DX = (DOOR_X[0] + DOOR_X[1]) / 2            # door centre -0.065
# ---------------- palette ----------------
# v6 graphic-novel ink look (2 Oct 2026, AESTHETIC_REFERENCE.md): muted palette, dark mauve-brown timber (#2f292d / #221d20 family),
# cool plaster, brick and cloth pulled toward grey; warm colour only from the lanterns, the hearth and the windows (in the light bake).
# The v1 warm palette is kept as C_V1 for reference.
C_V1 = dict(oak=(0.30, 0.18, 0.10), oakd=(0.17, 0.10, 0.06), oakl=(0.42, 0.28, 0.16), plaster=(0.62, 0.52, 0.38), beam=(0.14, 0.09, 0.06),
         floor=(0.26, 0.17, 0.10), brick=(0.40, 0.17, 0.11))
C = dict(oak=(0.20, 0.155, 0.165), oakd=(0.115, 0.09, 0.10), oakl=(0.285, 0.23, 0.235), plaster=(0.37, 0.355, 0.35), beam=(0.085, 0.068, 0.076),
         floor=(0.165, 0.128, 0.138), brick=(0.27, 0.17, 0.16), soot=(0.03, 0.028, 0.03), stone=(0.36, 0.36, 0.37), iron=(0.07, 0.07, 0.08),
         brass=(0.44, 0.37, 0.22), red=(0.25, 0.115, 0.11), green=(0.11, 0.17, 0.13), glassg=(0.12, 0.20, 0.15), glassb=(0.22, 0.15, 0.10),
         glassa=(0.34, 0.27, 0.15), glassc=(0.44, 0.46, 0.46), mirror=(0.24, 0.26, 0.29), cream=(0.62, 0.60, 0.55), rope=(0.36, 0.32, 0.27),
         cush=(0.25, 0.11, 0.10), black=(0.03, 0.03, 0.035), ivory=(0.70, 0.69, 0.65), pewter=(0.40, 0.41, 0.43), float_g=(0.17, 0.30, 0.26),
         float_b=(0.18, 0.25, 0.36), net=(0.25, 0.23, 0.20), void=(0.01, 0.01, 0.012), cloth=(0.24, 0.10, 0.095))
LOOK = dict(lantern=(1.0, 0.70, 0.42), hearth=(1.0, 0.48, 0.20), hearth2=(1.0, 0.56, 0.30), window=(0.52, 0.58, 0.68), ambient=(0.25, 0.245, 0.27), gain=3.6, lantern_k=1.6,
            bake_saturation=0.8,
            amb_gain=1.0, light_gain=1.0, pool_r=1.5, tone_lum=False, densify=0.0)
# v3 brightness pass (2 Oct): readable room at Watcher bake_gain 1.0 - brighter ambient, strong tight lamp pools, hue-kept tone,
# long edges split so the pools show on floors / walls / tables (v2 values: all gains 1.0, pool_r 1.5, per-channel tone, sat 0.8)
LOOK.update(amb_gain=4.2, light_gain=15.0, pool_r=0.85, tone_lum=True, bake_saturation=0.6, densify=0.45)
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
    def signq(s, key, pts, c=(1, 1, 1), mat=0):
        u0, v0, u1, v1 = ATL[key]; return s.quadg(pts, c, [(u0, 1 - v1), (u1, 1 - v1), (u1, 1 - v0), (u0, 1 - v0)], mat)
    def sign(s, key, centre, w, h, normal, c=(1, 1, 1), mat=0):
        """atlas quad: centre (godot), size w x h, facing godot normal (horizontal or up)"""
        u0, v0, u1, v1 = ATL[key]; n = Vector(normal).normalized(); up = Vector((0, 1, 0)) if abs(n.y) < 0.9 else Vector((0, 0, -1))
        rt = up.cross(n).normalized() * -1; rt = n.cross(up).normalized() * -1 if False else Vector((n.z, 0, -n.x)).normalized() if abs(n.y) < 0.9 else Vector((1, 0, 0))
        # rt = the sign's +u direction seen from the front: for normal +Z (toward viewer at +Z looking -Z) u runs +X... viewer at +Z sees +X on their LEFT,
        # so u must run -X: right = (n.z, 0, -n.x) * -1? -> keep explicit:
        rt = Vector((-n.z, 0, n.x)) if abs(n.y) < 0.9 else Vector((1, 0, 0))
        rt = -rt if abs(n.y) < 0.9 else rt
        rt = Vector((n.z, 0, -n.x)) if abs(n.y) < 0.9 else rt
        ctr = Vector(centre); P = lambda a, b: tuple(ctr + rt * (a * w / 2) + up * (b * h / 2))
        pts = [P(-1, -1), P(1, -1), P(1, 1), P(-1, 1)]
        uvs = [(u0, 1 - v1), (u1, 1 - v1), (u1, 1 - v0), (u0, 1 - v0)]
        return s.quadg(pts, c, uvs, mat)
    def sphereg(s, ctr, rad, c, u=12, v=8, keep=None, mat=0):
        r = bmesh.ops.create_uvsphere(s.bm, u_segments=u, v_segments=v, radius=1.0); vs = r['verts']
        fs = {f for vv in vs for f in vv.link_faces}
        bmesh.ops.scale(s.bm, vec=(rad[0], rad[2], rad[1]), verts=vs); bmesh.ops.translate(s.bm, vec=g(*ctr), verts=vs)
        return s.paint(list(fs), c, mat)
    def tubeg(s, pts, radii, n, c, mat=0):
        P = [g(*p) for p in pts]; rings = []
        for i, p in enumerate(P):
            t = (P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]).normalized()
            q = t.to_track_quat('Z', 'Y' if abs(t.z) < 0.99 else 'X').to_matrix()
            rings.append([s.bm.verts.new(p + q @ Vector((radii[i] * math.cos(2 * math.pi * k / n), radii[i] * math.sin(2 * math.pi * k / n), 0))) for k in range(n)])
        fs = []
        for A, B in zip(rings[:-1], rings[1:]): fs += [s.bm.faces.new((A[k], A[(k + 1) % n], B[(k + 1) % n], B[k])) for k in range(n)]
        fs += [s.bm.faces.new(rings[0][::-1]), s.bm.faces.new(rings[-1])]
        return s.paint(fs, c, mat)
    def tomesh(s, name, mats, origin_g=None, parent=None):
        bmesh.ops.recalc_face_normals(s.bm, faces=[f for f in s.bm.faces if len(f.verts) > 2 and False])
        me = bpy.data.meshes.new(name); s.bm.to_mesh(me); s.bm.free()
        for m in mats: me.materials.append(m)
        o = bpy.data.objects.new(name, me); sc.collection.objects.link(o)
        for p in me.polygons: p.use_smooth = False
        if origin_g is not None:
            off = g(*origin_g); me.transform(Matrix.Translation(-off)); o.location = off
        if parent: o.parent = parent
        return o
# ---------------- materials ----------------
def mat_vc(name, tex=None):
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; b = nt.nodes['Principled BSDF']
    vc = nt.nodes.new('ShaderNodeVertexColor'); vc.layer_name = 'Col'
    if tex:
        t = nt.nodes.new('ShaderNodeTexImage'); t.image = bpy.data.images.load(tex); mul = nt.nodes.new('ShaderNodeMix'); mul.data_type = 'RGBA'; mul.blend_type = 'MULTIPLY'
        mul.inputs['Factor'].default_value = 1.0; nt.links.new(t.outputs['Color'], mul.inputs['A']); nt.links.new(vc.outputs['Color'], mul.inputs['B'])
        nt.links.new(mul.outputs['Result'], b.inputs['Base Color'])
    else:
        nt.links.new(vc.outputs['Color'], b.inputs['Base Color'])
    b.inputs['Roughness'].default_value = 0.9; b.inputs['Specular IOR Level'].default_value = 0.25; return m   # matte (v6: specular x0.5)
def mat_glow(name, col, strength, base=None):
    m = bpy.data.materials.new(name); m.use_nodes = True; b = m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = (*(base or col), 1); b.inputs['Emission Color'].default_value = (*col, 1); b.inputs['Emission Strength'].default_value = strength
    return m
M_VC = mat_vc('INT_TAVERN_VC'); M_SIGN = mat_vc('INT_TAVERN_Signs', os.path.join(ROOT, 'glb', 'INT_TAVERN_signs_atlas.png'))
M_LGLOW = mat_glow('INT_TAVERN_Lantern_Glow', (1.0, 0.45, 0.12), 1.3, base=(0.55, 0.22, 0.05))   # v4: warm amber; v3 was (1.0, 0.66, 0.34) x 2.5 on a (1.0, 0.66, 0.34) albedo = near-white once tonemapped in game
M_FIRE = mat_glow('INT_TAVERN_Hearth_Glow', (1.0, 0.40, 0.10), 6.0)
M_WIN = mat_glow('INT_TAVERN_WindowCard', (0.44, 0.46, 0.52), 1.0)
M_COL = bpy.data.materials.new('INT_TAVERN_Collider')
OBJ = {}; BAKE = []                      # objects whose vertex colours get the light bake
# =============================== SHELL ===============================
S = MB()
# floor planks (boards run front-back), joints shown by alternating tone
nb = 54; bw = (X1 - X0) / nb
for i in range(nb):
    t = random.uniform(-0.04, 0.04); c = tuple(max(0, v + t) for v in C['floor'])
    x0 = X0 + i * bw; zcut = random.uniform(36.0, 40.5)
    for za, zb in ((Z0 - 0.4, zcut), (zcut, Z1)):
        S.quadg(((x0 + 0.004, 0, zb), (x0 + bw - 0.004, 0, zb), (x0 + bw - 0.004, 0, za), (x0 + 0.004, 0, za)), c)
S.quadg(((X0, -0.001, Z1), (X1, -0.001, Z1), (X1, -0.001, Z0 - 0.4), (X0, -0.001, Z0 - 0.4)), C['oakd'])     # joint colour under the boards
# ceiling (boarded) with the stair hole x 3.95..4.9, z 40.1..41.9
for (xa, xb, za, zb) in ((X0, 3.95, Z0, Z1), (3.95, X1, Z0, 40.1)):
    S.quadg(((xa, CEIL, za), (xb, CEIL, za), (xb, CEIL, zb), (xa, CEIL, zb)), C['oak'])
S.boxg(3.95, X1, CEIL, 4.6, 40.1, Z1 + 0.1, C['void'])                   # dark stairwell above the hole
# walls: back, west, east (boxes, inner faces at the room bounds) - plaster
S.boxg(X0 - 0.3, X1 + 0.3, 0, CEIL + 0.05, Z1, Z1 + 0.3, C['plaster'])
S.boxg(X0 - 0.3, X0, 0, CEIL + 0.05, Z0 - 0.4, Z1, C['plaster'])
S.boxg(X1, X1 + 0.3, 0, CEIL + 0.05, Z0 - 0.4, Z1, C['plaster'])
# front wall with the door, top light and the two shop windows (openings = the measured exterior)
cols = [X0, WIN[0][0], WIN[0][1], DOOR_X[0], DOOR_X[1], WIN[1][0], WIN[1][1], X1]
solid = {0: [(0, CEIL)], 1: [(0, SILL), (HEAD, CEIL)], 2: [(0, CEIL)], 3: [(DOOR_H, TOPL[0]), (TOPL[1], CEIL)], 4: [(0, CEIL)], 5: [(0, SILL), (HEAD, CEIL)], 6: [(0, CEIL)]}
for i in range(7):
    for ya, yb in solid[i]:
        S.boxg(cols[i], cols[i + 1], ya, yb + (0.05 if yb == CEIL else 0), ZF, Z0, C['plaster'])
# wainscot (panelled dado) on all solid wall runs, dado rail at 1.1
def wainscot_run(a, b, axis, at, inward):
    """a..b along axis ('x' wall at z=at, or 'z' wall at x=at); inward = +1/-1 room direction"""
    L = b - a; n = max(1, int(L / 0.7)); w = L / n
    for k in range(n):
        p0, p1 = a + k * w + 0.05, a + (k + 1) * w - 0.05
        if axis == 'x':
            S.boxg(a + k * w, a + (k + 1) * w, 0, 1.05, at, at + inward * 0.02, C['oakd']) if inward > 0 else S.boxg(a + k * w, a + (k + 1) * w, 0, 1.05, at + inward * 0.02, at, C['oakd'])
            za, zb = sorted((at + inward * 0.02, at + inward * 0.035)); S.boxg(p0, p1, 0.18, 0.92, za, zb, C['oak'])
        else:
            xa, xb = sorted((at, at + inward * 0.02)); S.boxg(xa, xb, 0, 1.05, a + k * w, a + (k + 1) * w, C['oakd'])
            xa, xb = sorted((at + inward * 0.02, at + inward * 0.035)); S.boxg(xa, xb, 0.18, 0.92, p0, p1, C['oak'])
    if axis == 'x':
        za, zb = sorted((at, at + inward * 0.05)); S.boxg(a, b, 1.05, 1.11, za, zb, C['oakl'])
    else:
        xa, xb = sorted((at, at + inward * 0.05)); S.boxg(xa, xb, 1.05, 1.11, a, b, C['oakl'])
for a, b in ((X0, WIN[0][0]), (WIN[0][1], DOOR_X[0] - 0.12), (DOOR_X[1] + 0.12, 0.72), (WIN[1][1], X1)): wainscot_run(a, b, 'x', Z0, 1)
for a, b in ((X0, -4.45 - 0.1), (-3.55 + 0.1, X1)): wainscot_run(a, b, 'x', Z1, -1)
for a, b in ((Z0, 37.15), (38.75, Z1)): wainscot_run(a, b, 'z', X0, 1)
for a, b in ((Z0, 36.1), ): wainscot_run(a, b, 'z', X1, -1)
# beams (cross beams along x, bottom at 3.0) + wall plates + wall posts
for zb in (35.6, 37.0, 38.5, 40.0, 41.4):
    S.boxg(X0, X1 if zb < 40.05 else 3.95, 3.0, CEIL, zb - 0.11, zb + 0.11, C['beam'])
    for xp in (X0 + 0.11, X1 - 0.11):
        if zb > 38.0 and xp > 0: continue                      # east wall behind the stairs: no post
        S.boxg(xp - 0.11, xp + 0.11, 0, 3.0, zb - 0.1, zb + 0.1, C['beam'])
S.boxg(X0, X0 + 0.16, 2.84, 3.0, Z0, Z1, C['beam']); S.boxg(X1 - 0.16, X1, 2.84, 3.0, Z0, 38.2, C['beam'])
S.boxg(3.95, 4.05, 3.0, CEIL, 40.1, Z1, C['beam'])                     # stair trimmer
# shop windows: frame, 5 x 2 glazing bars, sill board, window seat + cushion, brass rail, cafe curtains + side drapes
for (wa, wb) in WIN:
    S.boxg(wa - 0.09, wa, SILL - 0.04, HEAD + 0.06, Z0, Z0 + 0.04, C['oak']); S.boxg(wb, wb + 0.09, SILL - 0.04, HEAD + 0.06, Z0, Z0 + 0.04, C['oak'])
    S.boxg(wa - 0.09, wb + 0.09, HEAD, HEAD + 0.1, Z0, Z0 + 0.04, C['oak'])
    S.boxg(wa - 0.12, wb + 0.12, SILL - 0.05, SILL, ZF + 0.05, Z0 + 0.14, C['oakl'])        # sill board
    for k in range(1, 5): xk = wa + (wb - wa) * k / 5; S.boxg(xk - 0.02, xk + 0.02, SILL, HEAD, 34.24, 34.3, C['oakd'])
    S.boxg(wa, wb, (SILL + HEAD) / 2 - 0.025, (SILL + HEAD) / 2 + 0.025, 34.24, 34.3, C['oakd'])
    S.boxg(wa, wb, SILL, SILL + 0.05, 34.22, 34.32, C['oakd']); S.boxg(wa, wb, HEAD - 0.05, HEAD, 34.22, 34.32, C['oakd'])
    S.boxg(wa + 0.07, wb - 0.07, 0, 0.45, Z0, Z0 + 0.46, C['oak'])                     # window seat
    S.boxg(wa + 0.07, wb - 0.07, 0.45, 0.52, Z0 + 0.02, Z0 + 0.45, C['cush'])
    S.boxg(wa + 0.09, wb - 0.09, 0.06, 0.4, Z0 + 0.46, Z0 + 0.47, C['oakd'])
    S.cylg((wa - 0.15, 1.93, Z0 + 0.08), (wb + 0.15, 1.93, Z0 + 0.08), 0.014, 0.014, 6, C['brass'])
    S.cylg((wa - 0.15, 2.97, Z0 + 0.1), (wb + 0.15, 2.97, Z0 + 0.1), 0.018, 0.018, 6, C['brass'])
    # cafe curtain: pleated strip from the rail (1.92) to just above the sill
    n = 18
    for k in range(n):
        xa_, xb_ = wa + (wb - wa) * k / n, wa + (wb - wa) * (k + 1) / n; za_ = Z0 + 0.06 + (0.03 if k % 2 else 0); zb_ = Z0 + 0.06 + (0 if k % 2 else 0.03)
        S.quadg(((xa_, 1.0, za_), (xb_, 1.0, zb_), (xb_, 1.92, zb_), (xa_, 1.92, za_)), C['cloth'])
    for (da, db) in ((wa - 0.14, wa + 0.22), (wb - 0.22, wb + 0.14)):              # side drapes, top rail to the sill
        m = 6
        for k in range(m):
            xa_, xb_ = da + (db - da) * k / m, da + (db - da) * (k + 1) / m; za_ = Z0 + 0.1 + (0.05 if k % 2 else 0); zb_ = Z0 + 0.1 + (0 if k % 2 else 0.05)
            S.quadg(((xa_, SILL + 0.02, za_), (xb_, SILL + 0.02, zb_), (xb_, 2.96, zb_), (xa_, 2.96, za_)), C['red'])
# front door (inside face, shut): frame, 5 boards, ledges + brace, ring handle + latch, top light bars, threshold
DA, DB = DOOR_X
S.boxg(DA - 0.12, DA, 0, TOPL[1] + 0.1, Z0, Z0 + 0.04, C['oak']); S.boxg(DB, DB + 0.12, 0, TOPL[1] + 0.1, Z0, Z0 + 0.04, C['oak'])
S.boxg(DA - 0.12, DB + 0.12, TOPL[1], TOPL[1] + 0.12, Z0, Z0 + 0.04, C['oak']); S.boxg(DA, DB, DOOR_H, TOPL[0], 34.3, Z0 + 0.03, C['oak'])
for k in range(5):
    xa_ = DA + (DB - DA) * k / 5 + 0.004; xb_ = DA + (DB - DA) * (k + 1) / 5 - 0.004
    S.boxg(xa_, xb_, 0.01, DOOR_H - 0.01, 34.3, 34.34, tuple(v + random.uniform(-0.03, 0.03) for v in C['oak']))
for yl in (0.25, 1.15, 2.05): S.boxg(DA + 0.04, DB - 0.04, yl, yl + 0.12, 34.34, 34.37, C['oakd'])
S.beamg((DA + 0.12, 0.33, 34.355), (DB - 0.12, 1.12, 34.355), 0.1, C['oakd'], 0.03); S.beamg((DA + 0.12, 1.23, 34.355), (DB - 0.12, 2.02, 34.355), 0.1, C['oakd'], 0.03)
S.cylg((DB - 0.14, 1.05, 34.37), (DB - 0.14, 1.05, 34.40), 0.03, 0.03, 8, C['iron'])
S.cylg((DB - 0.14, 0.97, 34.405), (DB - 0.14, 0.97, 34.415), 0.06, 0.06, 10, C['iron'], caps=False)
S.boxg(DB - 0.3, DB - 0.08, 1.12, 1.15, 34.37, 34.39, C['iron'])
for k in range(1, 4): xk = DA + (DB - DA) * k / 4; S.boxg(xk - 0.015, xk + 0.015, TOPL[0], TOPL[1], 34.24, 34.28, C['oakd'])
S.boxg(DA, DB, 0, 0.02, 34.1, Z0 + 0.06, C['stone'])
# kitchen-door frame (back wall, x -4.45..-3.55) and the dark passage behind it
S.boxg(-4.57, -4.45, 0, 2.22, Z1 - 0.04, Z1, C['oak']); S.boxg(-3.55, -3.43, 0, 2.22, Z1 - 0.04, Z1, C['oak']); S.boxg(-4.57, -3.43, 2.1, 2.22, Z1 - 0.04, Z1, C['oak'])
OBJ['Shell'] = S.tomesh('INT_TAVERN_Shell', [M_VC]); BAKE.append(OBJ['Shell'])
# punch the kitchen-door opening: replace the back wall section by a void box (simple: dark box inside the wall behind the leaf)
K = MB(); K.boxg(-4.45, -3.55, 0, 2.1, Z1 + 0.02, Z1 + 0.32, C['void']); OBJ['KitchenVoid'] = None
# =============================== BAR + BACK BAR ===============================
B = MB()
BX0, BX1, BZ0, BZ1 = -2.5, 3.1, 39.6, 40.2
B.boxg(BX0, BX1, 0.12, 1.02, BZ0 + 0.08, BZ1, C['oak']); B.boxg(BX0 + 0.04, BX1 - 0.04, 0, 0.12, BZ0 + 0.12, BZ1, C['oakd'])
B.boxg(BX0 - 0.05, BX1 + 0.05, 1.02, 1.1, BZ0 - 0.08, BZ1 + 0.06, C['oakl'])
np_ = 8
for k in range(np_):
    xa_ = BX0 + (BX1 - BX0) * k / np_ + 0.07; xb_ = BX0 + (BX1 - BX0) * (k + 1) / np_ - 0.07
    B.boxg(xa_, xb_, 0.22, 0.92, BZ0 + 0.05, BZ0 + 0.08, C['oakd']); B.boxg(xa_ + 0.05, xb_ - 0.05, 0.28, 0.86, BZ0 + 0.04, BZ0 + 0.05, C['oak'])
B.cylg((BX0, 0.2, BZ0 - 0.18), (BX1, 0.2, BZ0 - 0.18), 0.025, 0.025, 8, C['brass'])
for xk in (BX0 + 0.3, 0.3, 1.9, BX1 - 0.3): B.beamg((xk, 0.2, BZ0 - 0.18), (xk, 0.2, BZ0 + 0.06), 0.03, C['brass'])
for k in range(3):                                                         # beer engines on the bar top
    xk = -0.1 + k * 0.32
    B.boxg(xk - 0.05, xk + 0.05, 1.1, 1.2, 39.86, 39.96, C['oakd']); B.cylg((xk, 1.2, 39.9), (xk, 1.46, 39.84), 0.016, 0.024, 6, C['oakd']); B.cylg((xk, 1.2, 39.9), (xk, 1.24, 39.89), 0.02, 0.02, 6, C['brass']); B.cylg((xk, 1.13, 39.8), (xk, 1.18, 39.72), 0.01, 0.01, 6, C['brass'])
for (xk, zk) in ((-1.6, 39.75), (-1.45, 39.8), (1.2, 39.78), (2.4, 39.72)):   # tankards
    B.cylg((xk, 1.1, zk), (xk, 1.24, zk), 0.045, 0.042, 8, C['pewter']); B.boxg(xk + 0.04, xk + 0.07, 1.13, 1.21, zk - 0.01, zk + 0.01, C['pewter'])
# 6 bar stools: v4 each its own node (INT_TAVERN_Stool_01..06), built in FURNITURE once _own() exists
BARSTOOLS = [(-2.0 + i * 0.92, 39.12) for i in range(6)]
# back bar
KZ0, KZ1 = 41.4, Z1
B.boxg(BX0, BX1, 0, 1.0, KZ0, KZ1, C['oakd']); B.boxg(BX0 - 0.03, BX1 + 0.03, 1.0, 1.05, KZ0 - 0.05, KZ1, C['oakl'])
for k in range(6):
    xa_ = BX0 + (BX1 - BX0) * k / 6 + 0.06; xb_ = BX0 + (BX1 - BX0) * (k + 1) / 6 - 0.06
    B.boxg(xa_, xb_, 0.12, 0.88, KZ0 - 0.02, KZ0, C['oak'])
B.boxg(BX0, BX1, 1.05, 2.45, KZ1 - 0.04, KZ1, C['oak'])
B.boxg(-1.2, 1.8, 1.3, 2.2, KZ1 - 0.05, KZ1 - 0.04, C['mirror'])                 # mirror
for (ma, mb, ya, yb) in ((-1.28, -1.2, 1.22, 2.28), (1.8, 1.88, 1.22, 2.28), (-1.28, 1.88, 1.22, 1.3), (-1.28, 1.88, 2.2, 2.28)):
    B.boxg(ma, mb, ya, yb, KZ1 - 0.08, KZ1 - 0.04, C['brass'] if False else C['oakl'])
for xs in (BX0, -1.35, 1.95, BX1 - 0.06): B.boxg(xs, xs + 0.06, 1.05, 2.45, KZ1 - 0.3, KZ1, C['oakd'])
for ys in (1.62, 2.06):
    for (sa, sb) in ((BX0, -1.35), (1.95, BX1)): B.boxg(sa, sb, ys, ys + 0.03, KZ1 - 0.28, KZ1 - 0.04, C['oakl'])
B.boxg(BX0 - 0.08, BX1 + 0.08, 2.45, 2.6, KZ1 - 0.36, KZ1, C['oakd'])        # cornice
gl = [C['glassg'], C['glassb'], C['glassa'], C['glassc']]
for ys in (1.65, 2.09):
    for (sa, sb) in ((BX0 + 0.08, -1.42), (2.03, BX1 - 0.1)):
        n = 8 if sa < 0 else 9
        for k in range(n):
            xk = sa + (sb - sa) * (k + 0.5) / n; hh = random.choice((0.2, 0.24, 0.28)); cc = random.choice(gl); zk = KZ1 - 0.16
            B.cylg((xk, ys, zk), (xk, ys + hh, zk), 0.038, 0.038, 6, cc); B.cylg((xk, ys + hh, zk), (xk, ys + hh + 0.09, zk), 0.016, 0.014, 5, cc)
for k in range(5):                                                             # bottles on the back counter, right end
    xk = 2.2 + k * 0.17; cc = random.choice(gl); B.cylg((xk, 1.05, 41.6), (xk, 1.3, 41.6), 0.04, 0.04, 6, cc); B.cylg((xk, 1.3, 41.6), (xk, 1.4, 41.6), 0.016, 0.014, 5, cc)
# 3 casks on a stillage on the back counter (axis along z, taps toward the room)
B.boxg(BX0 + 0.05, -1.1, 1.05, 1.12, KZ0 - 0.02, KZ0 + 0.06, C['oakd']); B.boxg(BX0 + 0.05, -1.1, 1.05, 1.12, KZ1 - 0.1, KZ1 - 0.02, C['oakd'])
for xk in (-2.25, -1.8, -1.35):
    yc = 1.12 + 0.2; za_, zb_ = KZ0 - 0.06, KZ1 - 0.04; zm = (za_ + zb_) / 2
    B.cylg((xk, yc, za_), (xk, yc, zm), 0.17, 0.2, 12, C['oak'], caps=False); B.cylg((xk, yc, zm), (xk, yc, zb_), 0.2, 0.17, 12, C['oak'], caps=False)
    B.cylg((xk, yc, za_ - 0.005), (xk, yc, za_), 0.16, 0.16, 12, C['oakd']); B.cylg((xk, yc, zb_), (xk, yc, zb_ + 0.005), 0.16, 0.16, 12, C['oakd'])
    for zh in (za_ + 0.06, zb_ - 0.06): B.cylg((xk, yc, zh - 0.015), (xk, yc, zh + 0.015), 0.188, 0.188, 12, C['iron'], caps=False)
    B.cylg((xk, yc - 0.08, za_), (xk, yc - 0.08, za_ - 0.08), 0.015, 0.015, 6, C['brass'])
OBJ['Bar'] = B.tomesh('INT_TAVERN_Bar', [M_VC]); BAKE.append(OBJ['Bar'])
# =============================== FURNITURE ===============================
Fm = MB()
CHAIRS = []; SEATS = {}
def _own(kind, x, z, build, meta):
    """v4: each chair / stool is its own node (INT_TAVERN_Chair_NN / _Stool_NN), origin = seat centre on the floor, baked like the room"""
    global Fm
    keep = Fm; Fm = MB(); build()
    o = Fm.tomesh('INT_TAVERN_%s_%02d' % (kind, sum(1 for c in CHAIRS if c['kind'] == kind) + 1), [M_VC], origin_g=(x, 0, z)); BAKE.append(o); OBJ[o.name] = o
    meta.update(name=o.name, kind=kind, godot=[round(x, 3), 0.0, round(z, 3)]); CHAIRS.append(meta); Fm = keep; return meta
def chair(x, z, face_deg):
    a = math.radians(face_deg); M = Matrix.Translation(g(x, 0, z)) @ Matrix.Rotation(a, 4, 'Z') @ Matrix.Translation(-g(x, 0, z))
    Fm.boxg(x - 0.21, x + 0.21, 0.43, 0.47, z - 0.21, z + 0.21, C['oakl'], M)
    for sx in (-1, 1):
        for sz in (-1, 1):
            top = 0.92 if sz > 0 else 0.43
            Fm.boxg(x + sx * 0.18 - 0.02, x + sx * 0.18 + 0.02, 0, top, z + sz * 0.18 - 0.02, z + sz * 0.18 + 0.02, C['oakd'], M)
    Fm.boxg(x - 0.2, x + 0.2, 0.8, 0.9, z + 0.16, z + 0.2, C['oak'], M); Fm.boxg(x - 0.2, x + 0.2, 0.6, 0.66, z + 0.165, z + 0.195, C['oak'], M)
    Fm.boxg(x - 0.17, x + 0.17, 0.12, 0.15, z - 0.17, z - 0.15, C['oakd'], M)
CHAIR_R = 0.45 + 0.15 + 0.21          # v4 (CEC): seat front edge 15 cm off the table edge (table r 0.45, seat half-depth 0.21)
def chairs_round(tk, cx, cz, rot, n=4, r=CHAIR_R):
    for k in range(n):
        an = math.radians(rot + k * 360 / n); x, z = cx + r * math.cos(an), cz + r * math.sin(an)
        # v4 fix: the back (chair local +Z = Blender -Y) must point AWAY from the table. Blender Z-rotation a takes (0,-1) to (sin a, -cos a);
        # outward in Blender is (cos an, -sin an), so a = 90 deg - an. (v1-v3 used -an - 90: every back faced the table.)
        _own('Chair', x, z, lambda: chair(x, z, 90.0 - math.degrees(an)),
             dict(table=tk, angle_deg=round((rot + k * 360 / n) % 360, 1), faces_godot=[round(-math.cos(an), 3), 0.0, round(-math.sin(an), 3)], back_yaw_blender_deg=round(90.0 - math.degrees(an), 1)))
def round_table(cx, cz):
    Fm.cylg((cx, 0.71, cz), (cx, 0.75, cz), 0.45, 0.45, 16, C['oakl']); Fm.cylg((cx, 0.66, cz), (cx, 0.71, cz), 0.4, 0.4, 12, C['oakd'], caps=False)
    Fm.cylg((cx, 0.05, cz), (cx, 0.66, cz), 0.06, 0.05, 8, C['oakd'])
    Fm.boxg(cx - 0.3, cx + 0.3, 0, 0.06, cz - 0.04, cz + 0.04, C['oakd']); Fm.boxg(cx - 0.04, cx + 0.04, 0, 0.06, cz - 0.3, cz + 0.3, C['oakd'])
def barrel(cx, cz, h=0.98, r=0.3):
    Fm.cylg((cx, 0, cz), (cx, h / 2, cz), r * 0.86, r, 12, C['oak'], caps=False); Fm.cylg((cx, h / 2, cz), (cx, h - 0.03, cz), r, r * 0.86, 12, C['oak'], caps=False)
    for yh in (0.1, h / 2 - 0.12, h / 2 + 0.12, h - 0.12): Fm.cylg((cx, yh, cz), (cx, yh + 0.03, cz), r * (0.9 if yh < 0.2 or yh > h - 0.2 else 1.0) + 0.006, r * (0.9 if yh < 0.2 or yh > h - 0.2 else 1.0) + 0.006, 12, C['iron'], caps=False)
    Fm.cylg((cx, h - 0.03, cz), (cx, h, cz), 0.36, 0.36, 14, C['oakl'])
def stool(x, z):
    Fm.cylg((x, 0.62, z), (x, 0.66, z), 0.17, 0.17, 10, C['oakl'])
    for a in range(3):
        an = a * 2.094; Fm.beamg((x + 0.1 * math.cos(an), 0.62, z + 0.1 * math.sin(an)), (x + 0.16 * math.cos(an), 0, z + 0.16 * math.sin(an)), 0.03, C['oakd'])
def tankard(x, z, y=0.75):
    Fm.cylg((x, y, z), (x, y + 0.13, z), 0.045, 0.042, 8, C['pewter']); Fm.boxg(x + 0.04, x + 0.07, y + 0.03, y + 0.1, z - 0.01, z + 0.01, C['pewter'])
def barstool(xk, zk):
    Fm.cylg((xk, 0.72, zk), (xk, 0.77, zk), 0.19, 0.19, 12, C['oakl'])
    for a in range(3):
        an = a * 2.094 + 0.3; Fm.beamg((xk + 0.12 * math.cos(an), 0.72, zk + 0.12 * math.sin(an)), (xk + 0.2 * math.cos(an), 0.0, zk + 0.2 * math.sin(an)), 0.035, C['oakd'])
    Fm.cylg((xk, 0.26, zk), (xk, 0.29, zk), 0.17, 0.17, 10, C['oakd'], caps=False)
for (xk, zk) in BARSTOOLS: _own('Stool', xk, zk, lambda xk=xk, zk=zk: barstool(xk, zk), dict(table='bar', faces_godot=[0.0, 0.0, 1.0], note='round bar stool (no facing); faces the bar'))
def pianostool(x, z):
    Fm.cylg((x, 0.46, z), (x, 0.5, z), 0.18, 0.18, 10, C['oakd']); Fm.cylg((x, 0, z), (x, 0.46, z), 0.05, 0.05, 6, C['oakd'])
TABLES = dict(T1=(-1.55, 37.7), T2=(1.5, 37.45), T3=(-3.25, 36.1)); BARRELS = dict(B1=(-1.45, 36.1), B2=(1.35, 35.95))
for k, (cx, cz) in TABLES.items():
    round_table(cx, cz); chairs_round(k, cx, cz, {'T1': 20, 'T2': 65, 'T3': 0}[k])
    tankard(cx + 0.15, cz - 0.1); tankard(cx - 0.18, cz + 0.12)
for k, (cx, cz) in BARRELS.items():
    barrel(cx, cz); tankard(cx + 0.08, cz + 0.05, 0.98); tankard(cx - 0.12, cz - 0.06, 0.98)
    for sx_ in (-1, 1): _own('Stool', cx + sx_ * 0.5, cz, lambda sx_=sx_: stool(cx + sx_ * 0.5, cz), dict(table=k, faces_godot=[-sx_, 0.0, 0.0]))
# high-backed settle facing the hearth (seat faces +X)
Fm.boxg(3.3, 3.72, 0, 0.44, 36.15, 37.85, C['oak']); Fm.boxg(3.28, 3.74, 0.44, 0.48, 36.13, 37.87, C['oakl'])
Fm.boxg(3.2, 3.3, 0, 1.55, 36.1, 37.9, C['oakd']); Fm.boxg(3.18, 3.32, 1.55, 1.62, 36.08, 37.92, C['oakl'])
for zs in (36.1, 37.82): Fm.boxg(3.2, 3.74, 0.44, 0.72, zs, zs + 0.08, C['oakd'])
for k in range(4): zk = 36.25 + k * 0.42; Fm.boxg(3.31, 3.32, 0.6, 1.45, zk, zk + 0.32, C['oak'])
Fm.boxg(3.38, 3.68, 0.48, 0.53, 36.3, 37.0, C['cush'])
# upright piano on the west wall + stool
PZ0, PZ1 = 37.2, 38.7
Fm.boxg(X0 + 0.02, -4.32, 0.06, 1.3, PZ0, PZ1, C['oakd']); Fm.boxg(X0 + 0.02, -4.28, 1.3, 1.34, PZ0 - 0.02, PZ1 + 0.02, C['oak'])
Fm.boxg(-4.32, -4.08, 0.66, 0.72, PZ0 + 0.05, PZ1 - 0.05, C['oakd']); Fm.boxg(-4.30, -4.12, 0.72, 0.74, PZ0 + 0.1, PZ1 - 0.1, C['ivory'])
for k in range(36):
    if k % 7 in (2, 6): continue
    zk = PZ0 + 0.12 + k * (PZ1 - PZ0 - 0.24) / 36; Fm.boxg(-4.30, -4.2, 0.74, 0.765, zk, zk + 0.018, C['black'])
Fm.boxg(-4.32, -4.3, 0.76, 1.22, PZ0 + 0.1, PZ1 - 0.1, C['oak']); Fm.boxg(-4.31, -4.29, 0.82, 1.16, PZ0 + 0.18, PZ1 - 0.18, C['oakd'])
for zk in (PZ0 + 0.08, PZ1 - 0.08): Fm.boxg(-4.12, -4.06, 0, 0.66, zk - 0.03, zk + 0.03, C['oakd'])
for zk in (PZ0 + 0.2, PZ1 - 0.2): Fm.cylg((-4.25, 1.34, zk), (-4.25, 1.5, zk), 0.025, 0.02, 6, C['ivory'])
_own('Stool', -3.92, 37.95, lambda: pianostool(-3.92, 37.95), dict(table='piano', faces_godot=[1.0, 0.0, 0.0], note='piano stool, faces the keys (+X)'))
# games table (shove-ha'penny) on the west wall by the front
Fm.boxg(X0 + 0.02, -4.45, 0.72, 0.76, 34.65, 35.55, C['oakl'])
for (xa_, za_) in ((X0 + 0.05, 34.68), (-4.5, 34.68), (X0 + 0.05, 35.48), (-4.5, 35.48)): Fm.boxg(xa_, xa_ + 0.04, 0, 0.72, za_, za_ + 0.04, C['oakd'])
OBJ['Furniture'] = Fm.tomesh('INT_TAVERN_Furniture', [M_VC]); BAKE.append(OBJ['Furniture'])
# =============================== HEARTH ===============================
Hm = MB()
HZ0, HZ1, OZ0, OZ1 = 36.1, 37.9, 36.55, 37.45
Hm.boxg(4.35, X1, 0, 0.9, HZ0, OZ0, C['brick']); Hm.boxg(4.35, X1, 0, 0.9, OZ1, HZ1, C['brick'])
Hm.boxg(4.35, X1, 0.9, CEIL, HZ0, HZ1, C['brick']); Hm.boxg(4.72, X1, 0, 0.9, OZ0, OZ1, C['soot'])
Hm.boxg(4.36, 4.72, 0.84, 0.9, OZ0, OZ1, C['iron'])                         # lintel bar
Hm.boxg(3.95, 4.36, 0, 0.04, 36.3, 37.7, C['stone']); Hm.boxg(4.35, 4.72, 0, 0.02, OZ0, OZ1, C['soot'])
Hm.boxg(4.18, 4.37, 1.24, 1.32, HZ0 - 0.1, HZ1 + 0.1, C['oakd'])             # mantel
for zb in (HZ0 - 0.06, HZ1 - 0.02): Hm.boxg(4.24, 4.36, 0.9, 1.24, zb, zb + 0.08, C['oakd'])
for k in range(12):                                                            # brick courses (darker mortar lines on the breast face)
    y = 0.95 + k * 0.19
    if y > 3.25: break
    Hm.boxg(4.345, 4.35, y, y + 0.012, HZ0, HZ1, (0.18, 0.115, 0.11))
Hm.boxg(4.4, 4.68, 0.04, 0.16, OZ0 + 0.1, OZ1 - 0.1, C['iron'])               # grate
for k in range(5): zk = OZ0 + 0.15 + k * 0.15; Hm.boxg(4.42, 4.66, 0.16, 0.32, zk, zk + 0.015, C['iron'])
Hm.cylg((4.45, 0.2, OZ0 + 0.15), (4.6, 0.24, OZ1 - 0.15), 0.06, 0.06, 6, C['oakd']); Hm.cylg((4.6, 0.22, OZ0 + 0.2), (4.48, 0.27, OZ1 - 0.2), 0.055, 0.055, 6, C['oakd'])
Hm.cylg((4.0, 0.0, 36.32), (4.0, 0.08, 36.32), 0.012, 0.012, 4, C['brass'], caps=False)
Hm.beamg((4.0, 0.08, 36.32), (4.0, 0.08, 37.68), 0.025, C['brass']); Hm.beamg((4.0, 0.08, 36.32), (4.33, 0.08, 36.32), 0.025, C['brass']); Hm.beamg((4.0, 0.08, 37.68), (4.33, 0.08, 37.68), 0.025, C['brass'])
for (zk, hh) in ((36.2, 0.55), (37.8, 0.5)): Hm.cylg((4.1, 0.04, zk), (4.1, 0.04 + hh, zk), 0.012, 0.012, 5, C['iron'])   # poker + tongs
OBJ['Hearth'] = Hm.tomesh('INT_TAVERN_Hearth', [M_VC]); BAKE.append(OBJ['Hearth'])
HG = MB()
for (zc, hh, rr) in ((36.85, 0.42, 0.11), (37.05, 0.5, 0.13), (37.22, 0.36, 0.1), (36.95, 0.3, 0.09)):
    HG.cylg((4.53, 0.2, zc), (4.53, 0.2 + hh, zc), rr, 0.01, 6, (1, 1, 1), caps=False)
HG.boxg(4.42, 4.66, 0.16, 0.2, OZ0 + 0.14, OZ1 - 0.14, (1, 1, 1))
OBJ['Hearth_Glow'] = HG.tomesh('INT_TAVERN_Hearth_Glow', [M_FIRE])
# =============================== STAIRS (decor, roped off) ===============================
St = MB()
SZ0, NST = 38.3, 15; RUN = (Z1 - SZ0) / NST; RISE = CEIL / NST
for k in range(NST):
    St.boxg(3.97, X1, 0, (k + 1) * RISE, SZ0 + k * RUN, SZ0 + (k + 1) * RUN, C['oak'])
    St.boxg(3.97, X1, (k + 1) * RISE - 0.03, (k + 1) * RISE, SZ0 + k * RUN - 0.03, SZ0 + k * RUN + 0.02, C['oakl'])
pts = [(3.95, 0, SZ0)] + [(3.95, (k + 1) * RISE, SZ0 + (k + 1) * RUN) for k in range(NST)] + [(3.95, 0, Z1)]
St.boxg(3.92, 3.97, 0, 0.2, SZ0, Z1, C['oakd'])
for k in range(NST):                                                          # closed string, stepped panel
    St.boxg(3.92, 3.97, 0.2, (k + 1) * RISE + 0.08, SZ0 + k * RUN, SZ0 + (k + 1) * RUN, C['oakd'])
    zb = SZ0 + (k + 0.5) * RUN; yb = (k + 1) * RISE
    if yb + 0.9 < CEIL + 0.6: St.boxg(3.925, 3.965, yb + 0.08, yb + 0.9, zb - 0.02, zb + 0.02, C['oakl'])
St.beamg((3.945, 1.0, SZ0), (3.945, CEIL + 0.9, Z1 + 0.1), 0.06, C['oakd'], 0.05)
St.boxg(3.88, 4.02, 0, 1.15, SZ0 - 0.07, SZ0 + 0.07, C['oakd']); St.cylg((3.95, 1.15, SZ0), (3.95, 1.24, SZ0), 0.06, 0.03, 8, C['oakd'])
St.boxg(X1 - 0.05, X1, 0.7, 1.0, SZ0 - 0.04, SZ0 + 0.04, C['oakd'])
for k in range(8):                                                            # rope across the bottom (sagging)
    t0, t1 = k / 8, (k + 1) / 8; sag = lambda t: 0.85 - 0.12 * math.sin(math.pi * t)
    St.cylg((3.95 + (X1 - 3.95) * t0, sag(t0), SZ0 - 0.06), (3.95 + (X1 - 3.95) * t1, sag(t1), SZ0 - 0.06), 0.014, 0.014, 5, C['red'], caps=False)
OBJ['Stairs'] = St.tomesh('INT_TAVERN_Stairs', [M_VC]); BAKE.append(OBJ['Stairs'])
# =============================== DECOR ===============================
Dm = MB()
# harpoon rack just inside the door (front wall, x 0.75..1.6)
Dm.boxg(0.75, 1.6, 0.3, 1.9, Z0, Z0 + 0.03, C['oakd'])
for yb in (0.55, 1.5): Dm.boxg(0.75, 1.6, yb, yb + 0.07, Z0 + 0.03, Z0 + 0.12, C['oak'])
Dm.boxg(0.75, 1.6, 0, 0.12, Z0, Z0 + 0.22, C['oakd'])
for k in range(3):
    xk = 0.92 + k * 0.26
    Dm.cylg((xk, 0.12, Z0 + 0.09), (xk, 1.72, Z0 + 0.09), 0.018, 0.018, 6, C['oakl'])
    Dm.cylg((xk, 1.72, Z0 + 0.09), (xk, 1.98, Z0 + 0.09), 0.03, 0.004, 4, C['iron'])
    Dm.beamg((xk, 1.82, Z0 + 0.09), (xk + 0.06, 1.74, Z0 + 0.09), 0.012, C['iron'])
# sign frames / backings (faces are in Signs)
def frame_z(xa, xb, ya, yb, zf, d, c=C['oakd'], t=0.04):
    za_, zb_ = sorted((zf, zf + d)); Dm.boxg(xa - t, xb + t, ya - t, yb + t, za_, zb_, c)
def frame_x(za, zb, ya, yb, xf, d, c=C['oakd'], t=0.04):
    xa_, xb_ = sorted((xf, xf + d)); Dm.boxg(xa_, xb_, ya - t, yb + t, za - t, zb + t, c)
frame_z(0.775, 1.575, 2.0, 2.6, Z0, 0.02)                                     # NO HARPOONS
frame_x(37.35, 38.55, 1.55, 2.35, X0, 0.03)                                  # menu chalkboard (west wall, over the piano)
Dm.boxg(X0 + 0.03, X0 + 0.09, 1.5, 1.53, 37.4, 38.5, C['oakd'])              # chalk ledge
frame_x(39.3, 40.3, 1.2, 2.0, X0, 0.03)                                      # notice board
frame_x(36.55, 37.45, 1.6, 2.2, 4.35, -0.04, C['brass'], 0.05)               # framed ship over the mantel
Dm.cylg((-4.5, 1.73, Z0), (-4.5, 1.73, Z0 + 0.04), 0.26, 0.26, 16, C['black'])  # dartboard backing (front wall)
Dm.boxg(-4.68, -4.48, 0.76, 0.78, 34.8, 35.4, C['oakd'])                       # shove-ha'penny board (face in Signs)
for k in range(5): Dm.cylg((-4.62 + k * 0.025, 0.78, 35.42), (-4.62 + k * 0.025, 0.785, 35.42), 0.012, 0.012, 6, C['brass'])
# sandwich board (A-frame) near the door, MEAT Clown's
SBX, SBZ, SBR = -1.1, 35.1, math.radians(-15)
Ms = Matrix.Translation(g(SBX, 0, SBZ)) @ Matrix.Rotation(SBR, 4, 'Z') @ Matrix.Translation(-g(SBX, 0, SBZ))
for sgn in (-1, 1):
    tilt = Matrix.Translation(g(SBX, 1.0, SBZ)) @ Matrix.Rotation(sgn * math.radians(12), 4, 'X') @ Matrix.Translation(-g(SBX, 1.0, SBZ))
    Dm.boxg(SBX - 0.33, SBX + 0.33, 0, 1.0, SBZ - 0.015, SBZ + 0.015, C['oakd'], Ms @ tilt)
Dm.boxg(SBX - 0.33, SBX + 0.33, 0.96, 1.02, SBZ - 0.05, SBZ + 0.05, C['oakd'], Ms)
# ship's wheel is its own node; glass floats in nets hanging from the front beam (east)
for k, (xk, yk, cc) in enumerate(((4.15, 2.55, C['float_g']), (4.42, 2.4, C['float_b']), (4.62, 2.62, C['float_g']))):
    r = bmesh.ops.create_icosphere(Dm.bm, subdivisions=1, radius=0.11); vs = r['verts']
    bmesh.ops.translate(Dm.bm, vec=g(xk, yk, 35.6), verts=vs); Dm.paint({f for v in vs for f in v.link_faces}, cc)
    Dm.cylg((xk, yk + 0.1, 35.6), (xk, 3.0, 35.6), 0.006, 0.006, 4, C['rope'], caps=False)
    for a in range(4): an = a * math.pi / 2; Dm.beamg((xk, yk + 0.11, 35.6), (xk + 0.115 * math.cos(an), yk - 0.02, 35.6 + 0.115 * math.sin(an)), 0.008, C['rope'])
# fishing net draped on the east wall between the front wall and the wheel (diagonal rope grid)
for k in range(7):
    t = k / 6; Dm.beamg((X1 - 0.03, 2.9, 34.6 + 0.6 * t), (X1 - 0.05, 2.9 - 1.2 * t, 34.6), 0.012, C['net'])
    Dm.beamg((X1 - 0.03, 2.9, 34.6 + 0.6 * t), (X1 - 0.05, 2.9 - 1.2 * (1 - t) * 0.5, 34.6 + 0.6), 0.012, C['net'])
# banner rod (cloth face in Signs) under the beam at z 38.5, in front of the bar
Dm.cylg((-1.3, 2.985, 38.36), (1.9, 2.985, 38.36), 0.012, 0.012, 6, C['brass'])
OBJ['Decor'] = Dm.tomesh('INT_TAVERN_Decor', [M_VC]); BAKE.append(OBJ['Decor'])
# =============================== SIGNS (atlas) ===============================
Sg = MB(uv=True)
Sg.sign('harpoons', (1.175, 2.3, Z0 + 0.025), 0.8, 0.6, (0, 0, 1))
Sg.sign('chalkboard', (X0 + 0.035, 1.95, 37.95), 1.2, 0.8, (1, 0, 0))
Sg.sign('notice', (X0 + 0.035, 1.6, 39.8), 1.0, 0.8, (1, 0, 0))
Sg.sign('ship', (4.305, 1.9, 37.0), 0.9, 0.6, (-1, 0, 0))
Sg.sign('barsign', (0.3, 2.64, KZ1 - 0.37), 2.4, 0.35, (0, 0, -1))
Sg.sign('dartboard', (-4.5, 1.73, Z0 + 0.045), 0.45, 0.45, (0, 0, 1))
Sg.sign('private', ((3.95 + X1) / 2, 0.62, SZ0 - 0.08), 0.4, 0.15, (0, 0, -1))
u0, v0, u1, v1 = ATL['shove']                                                 # shove board face, lying flat (long side along z)
Sg.quadg(((-4.66, 0.781, 35.38), (-4.5, 0.781, 35.38), (-4.5, 0.781, 34.82), (-4.66, 0.781, 34.82)), (1, 1, 1), [(u0, 1 - v1), (u1, 1 - v1), (u1, 1 - v0), (u0, 1 - v0)])
# v4 (CEC): the DEFAULT tavern hangs an ordinary cloth sign (ALES - PORTER - GROG) on the rod: own node INT_TAVERN_Sign_Default.
# The MEAT Clown Convention banner is EVENT-only (EVENT_MeatClown group, below). Slightly sagging cloth 3.0 x 0.7, facing the room (-Z)
SD = MB(uv=True); Sg_keep = Sg; Sg = SD
u0, v0, u1, v1 = ATL['sign_default']; n = 8; BNZ = 38.36
for k in range(n):
    xa_, xb_ = -1.2 + 3.0 * k / n, -1.2 + 3.0 * (k + 1) / n; wa_ = 0.03 * math.sin(math.pi * k / n); wb_ = 0.03 * math.sin(math.pi * (k + 1) / n)
    ua, ub = u1 - (u1 - u0) * k / n, u1 - (u1 - u0) * (k + 1) / n          # u runs toward -X: the viewer faces +Z
    Sg.quadg(((xb_, 2.3 - wb_, BNZ), (xa_, 2.3 - wa_, BNZ), (xa_, 2.98, BNZ), (xb_, 2.98, BNZ)), (1, 1, 1),
             [(ub, 1 - v1), (ua, 1 - v1), (ua, 1 - v0), (ub, 1 - v0)])
# banner back (plain cloth: a text-free strip of the banner rect), a hair behind the face
bu = u0 + 0.01 * (u1 - u0); bv0, bv1 = v0 + 0.40 * (v1 - v0), v0 + 0.46 * (v1 - v0)
Sg.quadg(((-1.2, 2.3, BNZ + 0.004), (1.8, 2.3, BNZ + 0.004), (1.8, 2.98, BNZ + 0.004), (-1.2, 2.98, BNZ + 0.004)), (1, 1, 1), [(bu, 1 - bv1), (bu + 0.002, 1 - bv1), (bu + 0.002, 1 - bv0), (bu, 1 - bv0)])
OBJ['Sign_Default'] = SD.tomesh('INT_TAVERN_Sign_Default', [M_SIGN]); BAKE.append(OBJ['Sign_Default']); Sg = Sg_keep
# sandwich board faces (both sides) following the A-frame boards
u0, v0, u1, v1 = ATL['sandwich']
for sgn in (-1, 1):
    tilt = Matrix.Translation(g(SBX, 1.0, SBZ)) @ Matrix.Rotation(sgn * math.radians(12), 4, 'X') @ Matrix.Translation(-g(SBX, 1.0, SBZ))
    M = Ms @ tilt; zz = SBZ + sgn * 0.017
    P = [(SBX - 0.3, 0.38, zz), (SBX + 0.3, 0.38, zz), (SBX + 0.3, 0.88, zz), (SBX - 0.3, 0.88, zz)]
    if sgn < 0: P = [P[1], P[0], P[3], P[2]]
    f = Sg.quadg(P, (1, 1, 1), [(u0, 1 - v1), (u1, 1 - v1), (u1, 1 - v0), (u0, 1 - v0)])
    for v in f[0].verts: v.co = M @ v.co
OBJ['Signs'] = Sg.tomesh('INT_TAVERN_Signs', [M_SIGN]); BAKE.append(OBJ['Signs'])
# =============================== SHIP'S WHEEL (own pivot at the hub, axis = Godot X) ===============================
Wm = MB(); WC = (X1 - 0.16, 1.7, 35.3)
for k in range(24):
    a0, a1 = 2 * math.pi * k / 24, 2 * math.pi * (k + 1) / 24
    Wm.beamg((WC[0], WC[1] + 0.5 * math.cos(a0), WC[2] + 0.5 * math.sin(a0)), (WC[0], WC[1] + 0.5 * math.cos(a1), WC[2] + 0.5 * math.sin(a1)), 0.05, C['oak'], 0.07)
for k in range(8):
    a = 2 * math.pi * k / 8
    Wm.beamg((WC[0], WC[1], WC[2]), (WC[0], WC[1] + 0.6 * math.cos(a), WC[2] + 0.6 * math.sin(a)), 0.035, C['oakl'])
    Wm.cylg((WC[0], WC[1] + 0.6 * math.cos(a), WC[2] + 0.6 * math.sin(a)), (WC[0], WC[1] + 0.68 * math.cos(a), WC[2] + 0.68 * math.sin(a)), 0.03, 0.02, 6, C['oakl'])
Wm.cylg((WC[0] - 0.06, WC[1], WC[2]), (WC[0] + 0.12, WC[1], WC[2]), 0.09, 0.09, 10, C['brass'])
Wm.cylg((WC[0] + 0.1, WC[1], WC[2]), (X1, WC[1], WC[2]), 0.03, 0.03, 6, C['iron'])
OBJ['ShipsWheel'] = Wm.tomesh('INT_TAVERN_ShipsWheel', [M_VC], origin_g=WC); BAKE.append(OBJ['ShipsWheel'])
# =============================== KITCHEN DOOR (own pivot at the hinge) ===============================
Kd = MB(); KX0, KX1 = -4.45, -3.55; KZ = Z1 - 0.06
for k in range(4):
    xa_ = KX0 + (KX1 - KX0) * k / 4 + 0.004; xb_ = KX0 + (KX1 - KX0) * (k + 1) / 4 - 0.004
    Kd.boxg(xa_, xb_, 0.01, 2.09, KZ, KZ + 0.04, tuple(v + random.uniform(-0.03, 0.03) for v in C['oak']))
for yl in (0.25, 1.85): Kd.boxg(KX0 + 0.04, KX1 - 0.04, yl, yl + 0.12, KZ - 0.03, KZ, C['oakd'])
Kd.beamg((KX0 + 0.1, 0.36, KZ - 0.015), (KX1 - 0.1, 1.84, KZ - 0.015), 0.1, C['oakd'], 0.03)
for yh in (0.3, 1.9): Kd.boxg(KX0 - 0.01, KX0 + 0.42, yh - 0.02, yh + 0.02, KZ - 0.035, KZ - 0.03, C['iron'])
Kd.cylg((KX1 - 0.12, 1.0, KZ), (KX1 - 0.12, 1.0, KZ - 0.06), 0.025, 0.025, 8, C['iron'])
Kd.boxg(KX0, KX1, 0, 2.1, Z1 + 0.25, Z1 + 0.3, C['void'])                     # dark passage behind (kept with the door so it is never seen open-backed)
OBJ['KitchenDoor'] = Kd.tomesh('INT_TAVERN_KitchenDoor', [M_VC], origin_g=(KX0, 0, KZ + 0.02)); BAKE.append(OBJ['KitchenDoor'])
# =============================== LANTERNS (5, each a pivot at its ceiling hook, frame + _Glow panes) ===============================
LANT = [(-1.55, 37.7), (1.5, 37.45), (-3.25, 36.1), (-1.9, 39.3), (2.5, 39.3)]
LY = 2.15
for i, (lx, lz) in enumerate(LANT):
    Lm = MB(); Lg = MB()
    Lm.cylg((lx, LY + 0.42, lz), (lx, CEIL, lz), 0.006, 0.006, 4, C['iron'], caps=False)
    Lm.cylg((lx, LY - 0.02, lz), (lx, LY + 0.03, lz), 0.13, 0.13, 8, C['iron'])
    Lm.cylg((lx, LY + 0.33, lz), (lx, LY + 0.42, lz), 0.14, 0.05, 8, C['iron'])
    for a in range(4):
        an = a * math.pi / 2 + math.pi / 4; Lm.boxg(lx + 0.12 * math.cos(an) - 0.012, lx + 0.12 * math.cos(an) + 0.012, LY + 0.03, LY + 0.33, lz + 0.12 * math.sin(an) - 0.012, lz + 0.12 * math.sin(an) + 0.012, C['iron'])
    Lm.cylg((lx, LY + 0.42, lz), (lx, LY + 0.46, lz), 0.03, 0.03, 6, C['iron'], caps=False)
    Lg.cylg((lx, LY + 0.03, lz), (lx, LY + 0.33, lz), 0.11, 0.11, 4, (1.0, 0.55, 0.2), caps=True, rot=0.0)
    o = Lm.tomesh('INT_TAVERN_Lantern_%d' % i, [M_VC], origin_g=(lx, CEIL, lz)); BAKE.append(o)
    og = Lg.tomesh('INT_TAVERN_Lantern_%d_Glow' % i, [M_LGLOW], origin_g=(lx, CEIL, lz)); og.parent = o; og.location = (0, 0, 0)
    OBJ['Lantern_%d' % i] = o; OBJ['Lantern_%d_Glow' % i] = og
# =============================== WINDOW CARDS (unlit, outside colour) ===============================
Wc = MB()
for (wa, wb) in WIN: Wc.quadg(((wb, SILL, 34.06), (wa, SILL, 34.06), (wa, HEAD, 34.06), (wb, HEAD, 34.06)), (1, 1, 1))
Wc.quadg(((DB, TOPL[0], 34.06), (DA, TOPL[0], 34.06), (DA, TOPL[1], 34.06), (DB, TOPL[1], 34.06)), (1, 1, 1))
OBJ['WindowCards'] = Wc.tomesh('INT_TAVERN_WindowCards', [M_WIN])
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

# =============================== EVENT: MEAT Clown Convention (hidden by default; Watcher toggles EVENT_MeatClown) ===============================
# Everything convention-only lives under the EVENT_MeatClown empty. Default-state nodes never carry the words MeatClown / Convention / Banner.
EV = bpy.data.objects.new('EVENT_MeatClown', None); sc.collection.objects.link(EV); EV.empty_display_type = 'CUBE'; EV.empty_display_size = 0.5; EV.location = g(0, 0, 0)
EV_OBJS = []
def ev_mesh(name, builder, mats, origin_g=None):
    o = builder.tomesh(name, mats, origin_g=origin_g); o.parent = EV; EV_OBJS.append(o); return o
# convention banner on the same rod (its own node; the default sign INT_TAVERN_Sign_Default is hidden while the event is on)
EB = MB(uv=True)
u0, v0, u1, v1 = ATL['banner']; n = 8; BNZ2 = 38.36
for k in range(n):
    xa_, xb_ = -1.2 + 3.0 * k / n, -1.2 + 3.0 * (k + 1) / n; wa_ = 0.03 * math.sin(math.pi * k / n); wb_ = 0.03 * math.sin(math.pi * (k + 1) / n)
    ua, ub = u1 - (u1 - u0) * k / n, u1 - (u1 - u0) * (k + 1) / n
    EB.quadg(((xb_, 2.3 - wb_, BNZ2), (xa_, 2.3 - wa_, BNZ2), (xa_, 2.98, BNZ2), (xb_, 2.98, BNZ2)), (1, 1, 1), [(ub, 1 - v1), (ua, 1 - v1), (ua, 1 - v0), (ub, 1 - v0)])
bu = u0 + 0.01 * (u1 - u0); bv0, bv1 = v0 + 0.40 * (v1 - v0), v0 + 0.46 * (v1 - v0)
EB.quadg(((-1.2, 2.3, BNZ2 + 0.004), (1.8, 2.3, BNZ2 + 0.004), (1.8, 2.98, BNZ2 + 0.004), (-1.2, 2.98, BNZ2 + 0.004)), (1, 1, 1), [(bu, 1 - bv1), (bu + 0.002, 1 - bv1), (bu + 0.002, 1 - bv0), (bu, 1 - bv0)])
ev_mesh('EVENT_MeatClown_Banner', EB, [M_SIGN])
# bunting along the front beam and the back beam
EBu = MB()
def bunting(z, n=9, y=2.95):
    for k in range(n):
        xa, xb = -4.4 + (8.8 / n) * k, -4.4 + (8.8 / n) * (k + 1); sag = 0.16
        EBu.quadg(((xa, y, z), (xb, y, z), ((xa + xb) / 2, y - sag, z)), (0.62, 0.10, 0.08) if k % 2 else (0.74, 0.62, 0.30))
bunting(35.05); bunting(41.55)
ev_mesh('EVENT_MeatClown_Bunting', EBu, [M_VC])
# sausage garland under the banner rod + a ham on a platter on T2
EP = MB()
gar = [(-1.2 + 0.3 * k, 2.05 - 0.07 * math.sin(k * 0.9), 38.34) for k in range(11)]
EP.tubeg(gar, [0.028] * 11, 6, (0.46, 0.16, 0.11))
for k in range(10): EP.cylg(gar[k], gar[k + 1], 0.032, 0.03, 6, (0.62, 0.50, 0.34) if k % 2 else (0.46, 0.16, 0.11))
HX, HY, HZ_ = 1.75, 1.1, 39.85                                                     # ham on a platter on the bar top, wearing a red nose
EP.cylg((HX, HY, HZ_), (HX, HY + 0.02, HZ_), 0.2, 0.2, 12, (0.62, 0.62, 0.64))
EP.sphereg((HX, HY + 0.1, HZ_), (0.14, 0.09, 0.11), (0.52, 0.22, 0.16), 10, 6)
EP.cylg((HX + 0.12, HY + 0.1, HZ_), (HX + 0.24, HY + 0.13, HZ_), 0.02, 0.016, 6, (0.80, 0.76, 0.66)); EP.cylg((HX + 0.22, HY + 0.125, HZ_), (HX + 0.27, HY + 0.14, HZ_), 0.03, 0.03, 8, (0.86, 0.84, 0.80))
EP.sphereg((HX - 0.1, HY + 0.14, HZ_ - 0.08), (0.03, 0.03, 0.03), (0.66, 0.05, 0.04), 6, 4)
EP.cylg((HX, HY + 0.18, HZ_), (HX, HY + 0.32, HZ_), 0.05, 0.003, 8, (0.62, 0.10, 0.08))   # party hat
ev_mesh('EVENT_MeatClown_MeatProps', EP, [M_VC])
# sign-in table in the back-west corner by the bar's west end (the bar front is all stools; off every walk line; sandwich board + chalkboard stay put)
ET = MB()
STX, STZ, STW, STD = -3.125, 40.6, 0.425, 0.15        # centre x/z, half width, half depth -> x -3.55..-2.70, z 40.40..40.70
ET.boxg(STX - STW, STX + STW, 0.74, 0.78, STZ - STD, STZ + STD, (0.42, 0.08, 0.06))
ET.boxg(STX - STW + 0.01, STX + STW - 0.01, 0.30, 0.74, STZ - STD - 0.005, STZ - STD, (0.38, 0.07, 0.05))          # cloth drop at the front
for (xa, za) in ((STX - STW + 0.04, STZ - STD + 0.03), (STX + STW - 0.08, STZ - STD + 0.03), (STX - STW + 0.04, STZ + STD - 0.07), (STX + STW - 0.08, STZ + STD - 0.07)): ET.boxg(xa, xa + 0.04, 0, 0.74, za, za + 0.04, C['oakd'])
ET.cylg((STX + 0.28, 0.78, STZ), (STX + 0.28, 0.83, STZ), 0.07, 0.09, 10, (0.62, 0.62, 0.64))                       # bowl of red noses
for k in range(5): ET.sphereg((STX + 0.28 + 0.04 * math.cos(k * 1.26), 0.84, STZ + 0.04 * math.sin(k * 1.26)), (0.022, 0.022, 0.022), (0.66, 0.05, 0.04), 6, 4)
ET.cylg((STX - 0.3, 0.78, STZ + 0.05), (STX - 0.3, 0.82, STZ + 0.05), 0.025, 0.02, 8, (0.05, 0.05, 0.06)); ET.beamg((STX - 0.3, 0.8, STZ + 0.05), (STX - 0.22, 0.95, STZ + 0.1), 0.006, (0.80, 0.78, 0.72))   # inkpot + quill
ET.boxg(STX - 0.16, STX + 0.16, 0.78, 0.795, STZ - 0.08, STZ + 0.08, (0.30, 0.19, 0.10))   # open register (cover)
ev_mesh('EVENT_MeatClown_SignInTable', ET, [M_VC])
# sign faces: front card, register pages (atlas)
ES = MB(uv=True)
ES.sign('signin', (STX, 0.55, STZ - STD - 0.008), 0.8, 0.19, (0, 0, -1))
ES.signq('register', [(STX - 0.15, 0.797, STZ + 0.075), (STX + 0.15, 0.797, STZ + 0.075), (STX + 0.15, 0.797, STZ - 0.075), (STX - 0.15, 0.797, STZ - 0.075)])
for k in range(5): ES.signq('tag_%d' % k, [(STX - 0.38 + 0.065 * k, 0.781, STZ - 0.08), (STX - 0.32 + 0.065 * k, 0.781, STZ - 0.08), (STX - 0.32 + 0.065 * k, 0.781, STZ - 0.11), (STX - 0.38 + 0.065 * k, 0.781, STZ - 0.11)])   # name tags waiting
ev_mesh('EVENT_MeatClown_SignInSigns', ES, [M_SIGN])
# =============================== LIGHT BAKE into COLOR_0 ===============================
lights = [(Vector(g(lx, LY + 0.18, lz)), Vector(LOOK['lantern']), LOOK['lantern_k']) for lx, lz in LANT]
lights += [(Vector(g(4.5, 0.45, 37.0)), Vector(LOOK['hearth']), 2.4), (Vector(g(4.2, 1.0, 37.0)), Vector(LOOK['hearth2']), 0.8)]
for (wa, wb) in WIN:
    for t in (0.25, 0.75): lights.append((Vector(g(wa + (wb - wa) * t, 1.9, 34.35)), Vector(LOOK['window']), 0.32))
lights.append((Vector(g(DX, 2.63, 34.35)), Vector(LOOK['window']), 0.12))
AMB = Vector(LOOK['ambient'])
dg = bpy.context.evaluated_depsgraph_get()
allv, allp = [], []
for o in BAKE:                                   # occluders: default-state geometry only (the event props must not leave AO in the default room)
    mw = o.matrix_world; base = len(allv)
    allv += [mw @ v.co for v in o.data.vertices]; allp += [[base + i for i in p.vertices] for p in o.data.polygons]
T = BVHTree.FromPolygons(allv, allp, epsilon=0.0)
dirs = [Vector((math.cos(a) * math.sin(b), math.sin(a) * math.sin(b), math.cos(b))) for a in (0.3, 2.4, 4.5) for b in (0.5, 1.15)]
stats = {}
for o in BAKE + EV_OBJS:
    me = o.data; mw = o.matrix_world; nm = mw.to_3x3().inverted().transposed()
    ca = me.color_attributes['Col']; out = 0
    for p in me.polygons:
        n = (nm @ p.normal).normalized()
        # basis for hemisphere rays around n
        t1 = n.orthogonal().normalized(); t2 = n.cross(t1)
        for li in p.loop_indices:
            vi = me.loops[li].vertex_index; P = mw @ me.vertices[vi].co
            P = P + (mw @ p.center - P) * 0.04 + n * 0.01           # pull a hair inside the face, off the surface
            occ = 0
            for d in dirs:
                w = (t1 * d.x + t2 * d.y + n * d.z)
                if T.ray_cast(P, w, 0.45)[0] is not None: occ += 1
            ao = 1.0 - 0.55 * occ / len(dirs)
            L = AMB * (ao * LOOK['amb_gain'])
            for (lp, lc, li_) in lights:
                dv = lp - P; dist = dv.length; ld = dv / dist; nd = n.dot(ld)
                if nd <= 0: continue
                h = T.ray_cast(P, ld, dist - 0.12)
                if h[0] is not None: continue
                L = L + lc * (li_ * LOOK['light_gain'] * nd / (1.0 + (dist / LOOK['pool_r']) ** 2))
            c = ca.data[li].color; alb = Vector(c[:3])
            lit = Vector([1.0 - math.exp(-alb[k] * L[k] * LOOK['gain']) for k in range(3)])
            if LOOK['tone_lum']:                     # v3: tone the luminance only, so warm pools keep their hue instead of bleaching
                raw = Vector([alb[k] * L[k] * LOOK['gain'] for k in range(3)]); rl = max(1e-6, 0.2126 * raw.x + 0.7152 * raw.y + 0.0722 * raw.z)
                lit = raw * ((1.0 - math.exp(-rl)) / rl); mx = max(lit); lit = lit / mx if mx > 1.0 else lit
            ll = 0.2126 * lit.x + 0.7152 * lit.y + 0.0722 * lit.z; lit = Vector([ll + (lit[k] - ll) * LOOK['bake_saturation'] for k in range(3)])
            ca.data[li].color = (lit.x, lit.y, lit.z, 1.0); out += 1
    stats[o.name] = out
print('BAKE corners', sum(stats.values()))
# =============================== COLLIDERS ===============================
colc = bpy.data.collections.new('INT_TAVERN_Colliders'); sc.collection.children.link(colc)
COLS = []
def col_box(name, x0, x1, y0, y1, z0, z1):
    m = MB(); m.boxg(x0, x1, y0, y1, z0, z1, (1, 1, 1)); o = m.tomesh('COL_INT_TAVERN_%s-convcolonly' % name, [M_COL])
    sc.collection.objects.unlink(o); colc.objects.link(o); COLS.append(o.name); return o
def col_cyl(name, cx, cz, r, h, n=8):
    m = MB(); m.cylg((cx, 0, cz), (cx, h, cz), r, r, n, (1, 1, 1)); o = m.tomesh('COL_INT_TAVERN_%s-convcolonly' % name, [M_COL])
    sc.collection.objects.unlink(o); colc.objects.link(o); COLS.append(o.name); return o
col_box('Floor', X0 - 0.3, X1 + 0.3, -0.3, 0.0, Z0 - 0.5, Z1 + 0.3)
col_box('WallFront', X0 - 0.3, X1 + 0.3, 0, CEIL, ZF, Z0)                   # the door is shut: the DoorOut trigger is the exit
col_box('WallBack', X0 - 0.3, X1 + 0.3, 0, CEIL, Z1, Z1 + 0.3)
col_box('WallW', X0 - 0.3, X0, 0, CEIL, Z0 - 0.5, Z1 + 0.3)
col_box('WallE', X1, X1 + 0.3, 0, CEIL, Z0 - 0.5, Z1 + 0.3)
col_box('Ceiling', X0 - 0.3, X1 + 0.3, CEIL, CEIL + 0.3, Z0 - 0.5, Z1 + 0.3)
col_box('Bar', BX0 - 0.05, BX1 + 0.05, 0, 1.1, BZ0 - 0.08, BZ1 + 0.06)
col_box('BackBar', BX0 - 0.03, BX1 + 0.03, 0, 2.6, KZ0 - 0.06, Z1)
col_box('Hearth', 3.95, X1, 0, CEIL, HZ0 - 0.1, HZ1 + 0.1)
col_box('Settle', 3.18, 3.74, 0, 1.62, 36.08, 37.92)
col_box('Piano', X0, -4.06, 0, 1.34, PZ0 - 0.02, PZ1 + 0.02)
col_box('Stairs', 3.88, X1, 0, CEIL, SZ0 - 0.1, Z1)
col_box('GamesTable', X0, -4.45, 0, 0.78, 34.65, 35.55)
for i, (wa, wb) in enumerate(WIN): col_box('WindowSeat_%d' % i, wa + 0.07, wb - 0.07, 0, 0.52, Z0, Z0 + 0.47)
for k, (cx, cz) in TABLES.items(): col_cyl('Table_' + k, cx, cz, 0.45, 0.75)
for k, (cx, cz) in BARRELS.items(): col_cyl('Barrel_' + k, cx, cz, 0.34, 1.0)
col_box('HarpoonRack', 0.75, 1.6, 0, 1.98, Z0, Z0 + 0.22)
# =============================== EMPTIES ===============================
emc = bpy.data.collections.new('INT_TAVERN_Empties'); sc.collection.children.link(emc)
EMP = {}
def empty(name, x, y, z, face=None, kind='ARROWS', scale=None):
    o = bpy.data.objects.new(name, None); emc.objects.link(o); o.empty_display_type = kind; o.empty_display_size = 0.4
    o.location = g(x, y, z); yaw = 0.0
    if face is not None:
        dx, dz = face; yaw = math.atan2(-dx, -dz); o.rotation_euler = (0, 0, yaw)
    if scale: o.scale = scale
    fw = (round(-math.sin(yaw), 3), 0.0, round(-math.cos(yaw), 3))
    EMP[name] = dict(godot=[round(x, 3), round(y, 3), round(z, 3)], yaw_deg_godot=round(math.degrees(yaw), 1), forward_godot=fw)
    return o
empty('INT_TAVERN_DoorIn', DX, 0.13, 33.9, (0, 1)); empty('INT_TAVERN_DoorOut', DX, 0.0, 34.5, (0, -1))
empty('INT_TAVERN_SpawnIn', DX, 0.0, 35.7, (0, 1)); empty('INT_TAVERN_SpawnOut', DX, 0.0, 32.7, (0, -1))
b = empty('INT_TAVERN_Bounds', 0.0, 1.65, 38.2, None, 'CUBE', (4.9, 3.7, 1.65)); EMP['INT_TAVERN_Bounds']['half_extents_godot'] = [4.9, 1.65, 3.7]
empty('INT_TAVERN_NPC_Barkeep', 0.3, 0, 40.95, (0, -1))   # v4: Peg stands here
empty('INT_TAVERN_NPC_Storyteller', -1.55 + CHAIR_R * math.cos(math.radians(200)), 0, 37.7 + CHAIR_R * math.sin(math.radians(200)), (math.cos(math.radians(20)), math.sin(math.radians(20))))   # v4: on T1 chair 200, facing the table
empty('INT_TAVERN_NPC_CameraWoman', 1.5 + CHAIR_R * math.cos(math.radians(155)), 0, 37.45 + CHAIR_R * math.sin(math.radians(155)), (-math.cos(math.radians(155)), -math.sin(math.radians(155))))   # v4: T2 chair 155
empty('INT_TAVERN_NPC_Fisherman', 1.35 - 0.5, 0, 35.95, (1, 0)); empty('INT_TAVERN_NPC_RaincoatMan', 1.35 + 0.5, 0, 35.95, (-1, 0))
empty('INT_TAVERN_NPC_Bouncer', -3.15, 0, 41.3, (0, -1))
empty('INT_TAVERN_NPC_MeatClown', -1.55, 0, 35.0, (0.6, -0.8))
empty('INT_TAVERN_NPC_Musician', -3.92, 0, 37.95, (-1, 0))
empty('INT_TAVERN_IA_Bar', 0.3, 0, 39.0, (0, 1)); empty('INT_TAVERN_IA_Hearth', 3.45, 0, 35.62, (0.15, 1)); empty('INT_TAVERN_IA_Hearth_Seat', 3.52, 0.45, 37.0, (1, 0))
empty('INT_TAVERN_IA_NoticeBoard', -4.2, 0, 39.8, (-1, 0)); empty('INT_TAVERN_IA_ShipsWheel', 4.0, 0, 35.3, (1, 0))
empty('INT_TAVERN_IA_ShoveHapenny', -4.0, 0, 35.35, (-1, 0)); empty('INT_TAVERN_IA_Musician', -3.3, 0, 38.35, (-0.8, -0.6))
empty('INT_TAVERN_IA_Menu', -3.55, 0, 38.95, (-0.9, 0.4))
empty('INT_TAVERN_Cam_Entrance', DX + 0.2, 1.6, 35.0, (-0.05, 1)); empty('INT_TAVERN_Cam_Hearth', -2.6, 1.7, 39.2, (0.85, -0.5))
empty('INT_TAVERN_Light_Hearth', 4.2, 0.6, 37.0); empty('INT_TAVERN_Light_Bar', 0.3, 2.3, 39.4); empty('INT_TAVERN_Light_Room', -0.8, 2.4, 37.0)
# --- v4: regulars' seats (patron GLBs instance here with identity; the empty's +Z = model front faces the table) + the moved NPC chairs
PATRON_SEATS = dict(Hook=('T3', 90), OldJory=('T3', 180), Silas=('T2', 65), Ned=('T2', 335), DozyDan=('T1', 20))
SEATS = {}
for nm, (tk, ang) in PATRON_SEATS.items():
    cx, cz = TABLES[tk]; an = math.radians(ang); x, z = cx + CHAIR_R * math.cos(an), cz + CHAIR_R * math.sin(an)
    empty('INT_TAVERN_Seat_%s' % nm, x, 0, z, (math.cos(an), math.sin(an))); SEATS[nm] = dict(empty='INT_TAVERN_Seat_%s' % nm, table=tk, chair_angle_deg=ang, godot=[round(x, 3), 0.0, round(z, 3)])
bx_, bz_ = BARRELS['B1']; empty('INT_TAVERN_Seat_Barnaby', bx_ + 0.5, 0, bz_, (1, 0)); SEATS['Barnaby'] = dict(empty='INT_TAVERN_Seat_Barnaby', table='B1 (stool east)', godot=[bx_ + 0.5, 0.0, bz_])
empty('INT_TAVERN_Seat_Peg', 0.3, 0, 40.95, (0, 1)); SEATS['Peg'] = dict(empty='INT_TAVERN_Seat_Peg', table='behind the bar (standing, faces the room)', godot=[0.3, 0.0, 40.95])   # +Z (model front) faces the room (-Z)
# attendee seat empties (4 seated at the tables, 1 standing at the sign-in table). Watcher hides the regulars and instances these.
ATT = dict(Brisket=('T1', 20), Saveloy=('T2', 335), Chuckles=('T2', 245), Gristle=('T3', 180))   # the regulars' seats; Hook keeps T3-90
for nm, (tk, ang) in ATT.items():
    cx, cz = TABLES[tk]; an = math.radians(ang); x, z = cx + CHAIR_R * math.cos(an), cz + CHAIR_R * math.sin(an)
    e_ = empty('EVENT_MeatClown_Seat_%s' % nm, x, 0, z, (math.cos(an), math.sin(an))); e_.parent = EV   # +Z (model front) faces the table
empty('EVENT_MeatClown_Seat_Mortadella', STX + 0.05, 0, 40.98, (0, 1)).parent = EV   # standing behind the sign-in table, model +Z faces the room (-Z)
cst = col_box('EVENT_MeatClown_SignInTable', STX - STW, STX + STW, 0, 0.8, STZ - STD, STZ + STD); cst.parent = EV
# =============================== save, export, report ===============================
os.makedirs(os.path.join(ROOT, 'blend'), exist_ok=True)
if _os.environ.get('TEST_BLEND'):                 # brightness sweep: save a scratch blend only, no export
    bpy.ops.wm.save_as_mainfile(filepath=_os.environ['TEST_BLEND']); import sys as _sys; _sys.exit(0)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(ROOT, 'blend', 'INT_TAVERN.blend'))
bpy.ops.export_scene.gltf(filepath=os.path.join(ROOT, 'glb', 'INT_TAVERN.glb'), export_format='GLB', export_yup=True, export_apply=True,
                          export_vertex_color='MATERIAL', export_lights=False, export_cameras=False, export_animations=False, export_extras=False)
vis = {o.name: len(o.data.polygons) if all(len(p.vertices) == 3 for p in o.data.polygons) else sum(len(p.vertices) - 2 for p in o.data.polygons)
       for o in sc.objects if o.type == 'MESH' and not o.name.startswith('COL_')}
dc = sum(len(o.data.materials) for o in sc.objects if o.type == 'MESH' and not o.name.startswith('COL_'))
json.dump(dict(vis_tris=vis, chairs=CHAIRS, seats=SEATS, event_group='EVENT_MeatClown', event_nodes=[o.name for o in EV_OBJS], total=sum(vis.values()), draw_calls=dc, colliders=COLS, empties=EMP), open(os.path.join(HERE, 'int_tavern_build.json'), 'w'), indent=1)
print('TRIS', sum(vis.values()), 'DRAWCALLS', dc, 'COLS', len(COLS), 'EMPTIES', len(EMP))
