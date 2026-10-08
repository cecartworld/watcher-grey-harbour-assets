"""
Grey Harbour v4, step 2: 1840s fronts for the four town-row buildings + continuous street paving.
Opens harbour-world-v4.blend (from step 1), edits it, saves it back (a .blend1 backup is kept by Blender).

FRONTS. Each v3 shell (Warehouse No.3, Tavern, Ship Chandler, Grey Harbour Times) is a reshaped modern cafe/restaurant unit
(recessed glazed ground floor, flat cornice band). v4 builds a new street face in front of it:
  * the shell's real (twisted, leaned) front is sampled with ray casts and fitted with a bilinear surface; the new face
    follows that surface (and the leaning side edges), standing just proud of the old cornice so it hides the modern band;
  * ground floors: rusticated ashlar (hand-built blocks) or a timber shopfront on a Polyfork stone plinth;
  * upper floors: overlapping weatherboards (some missing / sprung) or lime render;
  * small-pane sash windows (6-over-6 / 4-over-4 glazing bars) with heavy stone lintels and sills, plank shutters
    (open, closed, one hanging off a hinge), several windows boarded up with Polyfork deck-tile planks;
  * ledged-and-braced plank doors with iron strap hinges under heavy timber lintels; warehouse cargo doors; a loft
    hoist door with a hoist beam; side walls get the same ground-floor treatment.
  The modern pieces they replace (roller shutters, glazed shopfront screens, the two glazed door sets, the NYC shop awnings)
  are MOVED to the V4_Retired collection (not rendered, not exported). The v3 shells themselves are untouched.
PAVING. The 110 jittered 2 m flagstone tiles + 24 plaza sett tiles made dashed ink lines (tilted tile edges -> normal/depth
  steps for the Sobel ink pass). They are retired and replaced by ONE flat surface per area with stone joints drawn in
  vertex colour only (no normal or depth steps), so the ink pass no longer dashes the street.
Run: blender -b harbour-world-v4.blend -t 2 -P scripts/v4_step2_fronts.py
"""
import bpy, bmesh, sys, os, math, random, json
import numpy as np
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gh_lib as G
random.seed(404)
OBJ = bpy.data.objects; MAT = bpy.data.materials
assert bpy.data.filepath.endswith('harbour-world-v4.blend')
C_FR = bpy.data.collections['V4_Fronts']; C_PAVE = bpy.data.collections['V4_Paving']; RET = bpy.data.collections['V4_Retired']
Z = Vector((0, 0, 1))

# ------------------------------------------------------------------ materials (v2/v3 recipe; hand-built pieces carry a 'Color' attribute)
M_STONE = MAT['GH_QuayStone']; M_TIMBER = MAT['GH_TownTimber']; M_PLASTER = MAT['GH_TownPlaster']; M_GLASS = MAT['GH_DeadGlass']
M_IRON = MAT['GH_IronStraps']; M_PAVE = MAT['GH_Paving']
M_BOARD = G.pf_mat('GH_V4_Weatherboard', sat=0.18, val=0.5, tint=(0.9, 0.93, 0.97), grime=0.65, base_dark=0.55, zspan=4.0, wet=0.3, bump=0.3)
M_PAINTW = G.pf_mat('GH_V4_OldPaint', sat=0.12, val=0.55, tint=(0.88, 0.92, 0.96), grime=0.7, base_dark=0.5, zspan=3.0, bump=0.25)
MATS = [M_STONE, M_TIMBER, M_PLASTER, M_GLASS, M_IRON, M_BOARD, M_PAINTW]
MI = {m.name: i for i, m in enumerate(MATS)}
ST, TI, PL, GL, IR, BO, PW = range(7)

def retire(name):
    o = OBJ.get(name)
    if not o: print('no', name); return
    for c in list(o.users_collection): c.objects.unlink(o)
    RET.objects.link(o); o.hide_render = True

# ------------------------------------------------------------------ facade frame
class Facade:
    """u to the viewer's right, v up, w out of the wall. The wall surface is fitted from ray casts against the shell."""
    def __init__(self, name, body, O, N, W, H, sample_v=(0.4, None)):
        self.name = name; self.O = Vector(O); self.N = Vector(N).normalized(); self.R = (-self.N).cross(Z).normalized()
        self.W = W; self.H = H
        dg = bpy.context.evaluated_depsgraph_get(); ev = body.evaluated_get(dg)
        me = ev.to_mesh(); me.transform(body.matrix_world)
        self.bvh = BVHTree.FromPolygons([v.co.copy() for v in me.vertices], [tuple(p.vertices) for p in me.polygons])
        verts = [v.co.copy() for v in me.vertices]; ev.to_mesh_clear()
        S = []
        for i in range(17):
            for j in range(13):
                # sample the UPPER wall only: the cafe/restaurant ground floors are recessed glazed bands (that is what we hide)
                u = -W / 2 + 0.4 + (W - 0.8) * i / 16; v = min(3.3, H - 1.5) + (H - 0.3 - min(3.3, H - 1.5)) * j / 12
                p = self.O + self.R * u + Z * v + self.N * 5.0
                hit = self.bvh.ray_cast(p, -self.N, 12.0)
                if hit[0] is not None: S.append((u, v, 5.0 - hit[3]))
        S = np.array(S); keep = np.ones(len(S), bool)
        for it in range(6):
            A = np.c_[np.ones(keep.sum()), S[keep, 0], S[keep, 1], S[keep, 0] * S[keep, 1]]
            self.c, *_ = np.linalg.lstsq(A, S[keep, 2], rcond=None)
            res = S[:, 2] - self.fit(S[:, 0], S[:, 1])
            keep = np.abs(res) < (0.35 if it < 2 else 0.1)
        pos = res[res > 0]
        self.prot = float(min(0.5, max(0.0, np.percentile(pos, 97) if len(pos) else 0.0)))   # stand proud of the old flat cornice
        self.skin = self.prot + 0.035
        # leaning side edges: shell vertices close to the fitted wall, per height band -> u extents, linear in v
        lo, hi = [], []
        for band in np.linspace(min(3.3, H - 1.5), H - 0.3, 6):        # upper wall only (the ground floor is the recessed band)
            us = []
            for P in verts:
                d = P - self.O; u = d.dot(self.R); v = d.z
                if abs(v - band) < 0.45 and abs(d.dot(self.N) - float(self.fit(u, v))) < 0.8 and abs(u) < W / 2 + 0.8: us.append(u)
            if us: lo.append((band, min(us))); hi.append((band, max(us)))
        lo = np.array(lo); hi = np.array(hi)
        def edge(a, default):
            if len(a) < 2: return np.array([0.0, default])
            k = np.polyfit(a[:, 0], a[:, 1], 1)
            if abs(k[0]) > 0.035:                       # implausible lean (picked up a recess or a corner): vertical edge at the median
                k = np.array([0.0, float(np.median(a[:, 1]))])
            if abs(k[1] - default) > 0.6: k = np.array([k[0], default])
            return k
        self.el = edge(lo, -W / 2); self.er = edge(hi, W / 2)
        print('FACADE', name, 'fit', np.round(self.c, 3), 'prot', round(self.prot, 3), 'edges', np.round(self.el, 3), np.round(self.er, 3),
              'samples', len(S), 'kept', int(keep.sum()))
        self.V = []; self.F = []; self.FM = []; self.FC = []

    def fit(self, u, v):
        c = self.c; return c[0] + c[1] * u + c[2] * v + c[3] * u * v
    def ustretch(self, u, v):
        a = np.polyval(self.el, v) - 0.04; b = np.polyval(self.er, v) + 0.04
        return a + (u + self.W / 2) / self.W * (b - a)
    def world(self, u, v, w):
        uu = self.ustretch(u, v)
        return self.O + self.R * uu + Z * v + self.N * (float(self.fit(uu, v)) + self.skin + w)

    # --- geometry in (u, v, w)
    def quad(self, pts, m, col):
        i0 = len(self.V); self.V += pts; self.F.append(tuple(range(i0, i0 + len(pts)))); self.FM.append(m); self.FC.append(col)
    def box(self, u0, u1, v0, v1, w0, w1, m, col, rot=0.0, back=False):
        cu, cv = (u0 + u1) / 2, (v0 + v1) / 2; cr, sr = math.cos(rot), math.sin(rot)
        def P(u, v, w):
            du, dv = u - cu, v - cv
            return (cu + du * cr - dv * sr, cv + du * sr + dv * cr, w)
        c = [P(u0, v0, w0), P(u1, v0, w0), P(u1, v1, w0), P(u0, v1, w0), P(u0, v0, w1), P(u1, v0, w1), P(u1, v1, w1), P(u0, v1, w1)]
        faces = [(4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)] + ([(3, 2, 1, 0)] if back else [])
        for f in faces: self.quad([c[k] for k in f], m, col)
    def build(self, objname, coll=C_FR):
        bm = bmesh.new()
        vs = [bm.verts.new(self.world(*p)) for p in self.V]
        cl = bm.loops.layers.color.new('Color')
        for f, m, col in zip(self.F, self.FM, self.FC):
            try: face = bm.faces.new([vs[k] for k in f])
            except ValueError: continue
            face.material_index = m
            for l in face.loops: l[cl] = (*col, 1.0)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        me = bpy.data.meshes.new(objname); bm.to_mesh(me); bm.free()
        for m in MATS: me.materials.append(m)
        o = bpy.data.objects.new(objname, me); coll.objects.link(o)
        o['source'] = 'hand-built in Blender (v4 1840s front)'
        self.V, self.F, self.FM, self.FC = [], [], [], []
        return o

def jit(c, a=0.06):
    k = 1 + random.uniform(-a, a); return tuple(max(0.0, min(1.0, x * k)) for x in c)
C_ST = (0.74, 0.75, 0.76); C_MORT = (0.4, 0.41, 0.42); C_TI = (0.58, 0.55, 0.5); C_BO = (0.8, 0.8, 0.8); C_IRN = (0.25, 0.25, 0.26)
C_GLS = (0.03, 0.035, 0.04); C_PL = (0.78, 0.79, 0.8); C_PW = (0.66, 0.68, 0.7)

# ------------------------------------------------------------------ facade vocabulary
def backing(f, u0, u1, v0, v1, m, col):
    f.quad([(u0, v0, 0.0), (u1, v0, 0.0), (u1, v1, 0.0), (u0, v1, 0.0)], m, col)

def ashlar(f, u0, u1, v0, v1, holes, course=0.36, quoins=True):
    backing(f, u0, u1, v0, v1, ST, C_MORT)
    v = v0; row = 0
    while v < v1 - 0.05:
        h = min(course * random.uniform(0.9, 1.1), v1 - v)
        u = u0 + (0.0 if row % 2 == 0 else -0.35)
        while u < u1:
            L = random.uniform(0.55, 0.95); a, b = max(u, u0), min(u + L, u1)
            uc = (a + b) / 2; vc = v + h / 2
            if b - a > 0.12 and not any(hu0 - 0.02 < uc < hu1 + 0.02 and hv0 - 0.02 < vc < hv1 + 0.02 for hu0, hu1, hv0, hv1 in holes):
                d = random.uniform(0.025, 0.06)
                if quoins and (a <= u0 + 0.01 or b >= u1 - 0.01): d = 0.085
                f.box(a + 0.018, b - 0.018, v + 0.018, v + h - 0.018, 0.0, d, ST, jit(C_ST, 0.1) if random.random() > 0.15 else jit((0.5, 0.52, 0.53)))
            u += L
        v += h; row += 1

def boards(f, u0, u1, v0, v1, holes, bh=0.24, miss=0.05):
    backing(f, u0, u1, v0, v1, BO, (0.22, 0.22, 0.23))
    v = v0
    while v < v1 - 0.03:
        u = u0
        while u < u1:
            L = random.uniform(2.2, 4.5); a, b = u, min(u + L, u1)
            # split around openings
            segs = [(a, b)]
            for hu0, hu1, hv0, hv1 in holes:
                if v + bh > hv0 and v < hv1:
                    ns = []
                    for s0, s1 in segs:
                        if s1 <= hu0 or s0 >= hu1: ns.append((s0, s1))
                        else:
                            if s0 < hu0: ns.append((s0, hu0))
                            if s1 > hu1: ns.append((hu1, s1))
                    segs = ns
            for s0, s1 in segs:
                if s1 - s0 < 0.08 or random.random() < miss: continue
                rot = random.uniform(-0.006, 0.006) + (random.uniform(0.02, 0.05) if random.random() < 0.03 else 0)   # a few sprung boards
                # clapboard: thin at the top, proud at the bottom edge
                f.box(s0, s1, v, v + bh + 0.02, 0.0, 0.055, BO, jit(C_BO, 0.12), rot=rot)
            u += L
        v += bh

def render(f, u0, u1, v0, v1):
    backing(f, u0, u1, v0, v1, PL, C_PL)
    for k in range(int((u1 - u0) * (v1 - v0) / 3)):               # patches of fallen render showing stone
        uc = random.uniform(u0 + 0.4, u1 - 0.4); vc = random.uniform(v0 + 0.3, v1 - 0.3); s = random.uniform(0.25, 0.6)
        f.box(uc - s, uc + s * 0.8, vc - s * 0.4, vc + s * 0.5, 0.0, 0.012, PL, jit((0.5, 0.51, 0.52)))

def window(f, u, v0, ww, wh, panes=(3, 2), shutters='open', boarded=False, lintel=True, sill=True, holes=None):
    """small-pane sash window: frame, dead glass, glazing bars, heavy stone lintel + sill, plank shutters or boards."""
    u0, u1, v1 = u - ww / 2, u + ww / 2, v0 + wh
    if holes is not None: holes.append((u0 - 0.12, u1 + 0.12, v0 - 0.12, v1 + 0.32))
    f.quad([(u0, v0, 0.02), (u1, v0, 0.02), (u1, v1, 0.02), (u0, v1, 0.02)], GL, C_GLS)
    t = 0.075
    for a, b, c, d in ((u0 - t, u1 + t, v1, v1 + t), (u0 - t, u1 + t, v0 - t, v0), (u0 - t, u0, v0, v1), (u1, u1 + t, v0, v1)):
        f.box(a, b, c, d, 0.0, 0.08, PW, jit(C_PW))
    f.box(u0, u1, v0 + wh / 2 - 0.025, v0 + wh / 2 + 0.025, 0.0, 0.06, PW, jit(C_PW))         # meeting rail
    nx, ny = panes
    for i in range(1, nx):
        x = u0 + ww * i / nx; f.box(x - 0.013, x + 0.013, v0, v1, 0.0, 0.05, PW, jit(C_PW))
    for half in (0, 1):
        for j in range(1, ny):
            y = v0 + wh / 2 * half + wh / 2 * j / ny; f.box(u0, u1, y - 0.013, y + 0.013, 0.0, 0.05, PW, jit(C_PW))
    if lintel: f.box(u0 - 0.2, u1 + 0.2, v1 + t, v1 + t + 0.3, 0.0, 0.14, ST, jit((0.56, 0.57, 0.58)))
    if sill: f.box(u0 - 0.12, u1 + 0.12, v0 - t - 0.08, v0 - t, 0.0, 0.17, ST, jit((0.56, 0.57, 0.58)))
    if sill:   # rain streak under the sill
        f.box(u - 0.15, u + 0.1, v0 - 0.9, v0 - 0.16, 0.0, 0.004, ST if lintel else PL, (0.3, 0.31, 0.32))
    if boarded: BOARDED.append((f, u, v0 + wh / 2, ww + 0.2, wh + 0.1))
    if shutters == 'open':
        leaf(f, u0 - t - ww / 2 - 0.02, u0 - t - 0.02, v0, v1, random.uniform(-0.01, 0.01))
        leaf(f, u1 + t + 0.02, u1 + t + ww / 2 + 0.02, v0, v1, random.uniform(-0.01, 0.01))
    elif shutters == 'closed':
        leaf(f, u0, u, v0, v1, 0.0, w0=0.08); leaf(f, u, u1, v0, v1, 0.0, w0=0.08)
    elif shutters == 'hanging':
        leaf(f, u0 - t - ww / 2 - 0.02, u0 - t - 0.02, v0, v1, 0.0)
        leaf(f, u1 + t + 0.06, u1 + t + ww / 2 + 0.06, v0 - 0.22, v1 - 0.22, -0.16, w0=0.05)    # off its top hinge, swung down

def leaf(f, u0, u1, v0, v1, rot, w0=0.01):
    n = 3; c = jit(C_TI, 0.1)
    for k in range(n):
        a = u0 + (u1 - u0) * k / n; b = u0 + (u1 - u0) * (k + 1) / n
        if random.random() < 0.06: continue
        f.box(a + 0.008, b - 0.008, v0 + random.uniform(0, 0.04), v1 - random.uniform(0, 0.06), w0, w0 + 0.035, TI, jit(c, 0.05), rot=rot)
    for y in (v0 + 0.18, v1 - 0.18):
        f.box(u0, u1, y - 0.05, y + 0.05, w0 + 0.035, w0 + 0.06, TI, jit(c, 0.05), rot=rot)

def plank_door(f, u, w_, h_, holes=None, double=False, top_light=False, braced=True):
    u0, u1 = u - w_ / 2, u + w_ / 2
    if holes is not None: holes.append((u0 - 0.22, u1 + 0.22, 0.0, h_ + 0.42))
    f.quad([(u0, 0.0, 0.005), (u1, 0.0, 0.005), (u1, h_, 0.005), (u0, h_, 0.005)], TI, (0.12, 0.12, 0.12))
    nb = max(4, int(w_ / 0.2)); c = jit(C_TI, 0.1)
    hd = h_ - (0.45 if top_light else 0.0)
    for k in range(nb):
        a = u0 + w_ * k / nb; b = u0 + w_ * (k + 1) / nb
        f.box(a + 0.006, b - 0.006, 0.02 + random.uniform(0, 0.03), hd - random.uniform(0, 0.03), -0.02, 0.025, TI, jit(c, 0.08))
    leaves = [(u0, u), (u, u1)] if double else [(u0, u1)]
    for a, b in leaves:
        for y in (0.3, hd / 2, hd - 0.3):
            f.box(a + 0.05, b - 0.05, y - 0.07, y + 0.07, 0.025, 0.055, TI, jit(c, 0.05))
        if braced:   # diagonal brace between the ledges
            L = math.hypot(b - a - 0.1, hd / 2 - 0.3); ang = math.atan2(hd / 2 - 0.3, b - a - 0.1)
            for y0 in (0.3, hd / 2):
                cu = (a + b) / 2; cv = y0 + (hd / 2 - 0.3) / 2
                f.box(cu - L / 2, cu + L / 2, cv - 0.06, cv + 0.06, 0.025, 0.05, TI, jit(c, 0.05), rot=ang)
        hx = a + 0.04 if b < u1 else a + 0.04
        for y in (0.3, hd - 0.3):   # iron strap hinges
            f.box(a + 0.02, a + min(0.6, (b - a) * 0.6), y - 0.03, y + 0.03, 0.055, 0.065, IR, C_IRN)
    if top_light:
        window(f, u, hd + 0.08, w_ - 0.15, 0.3, panes=(3, 1), shutters=None, lintel=False, sill=False)
    # heavy timber lintel + stone jambs + worn step
    f.box(u0 - 0.35, u1 + 0.35, h_, h_ + 0.32, 0.0, 0.2, TI, jit((0.4, 0.38, 0.35)))
    for a, b in ((u0 - 0.2, u0), (u1, u1 + 0.2)):
        f.box(a, b, 0.0, h_, 0.0, 0.12, ST, jit((0.56, 0.57, 0.58)))
    f.box(u0 - 0.15, u1 + 0.15, -0.06, 0.12, 0.0, 0.45, ST, jit((0.5, 0.51, 0.52)))

def returns(f, H, depth):
    for u in (-f.W / 2 - 0.0, f.W / 2):
        f.box(u - 0.05, u + 0.05, 0.0, H, -depth, 0.03, ST, jit(C_ST))

BOARDED = []

def pf_boards(f, objname, items):
    """kitbash: Polyfork 'Timber Deck Tile' (4 planks) stood up and nailed over windows; mapped onto the fitted wall."""
    out = []
    for k, (ff, u, v, ww, wh) in enumerate(items):
        o = G.pf('timber-deck-tile-39324d', '%s_%d' % (objname, k), C_FR)
        me = o.data; rot = random.uniform(-0.12, 0.12)
        for vt in me.vertices:
            x, y, z = vt.co                                      # tile: 0.4 x 0.4, planks along y, 0.05 thick
            uu = x / 0.4 * ww; vv = y / 0.4 * wh
            uu, vv = uu * math.cos(rot) - vv * math.sin(rot), uu * math.sin(rot) + vv * math.cos(rot)
            vt.co = ff.world(u + uu, v + vv, 0.09 + z * 0.8)
        G.assign_by_colour(o, [], M_BOARD); o['source'] = 'polyfork timber-deck-tile-39324d (boarded window)'
        out.append(o)
    return out

def pf_plinth(f, objname, u0, u1, h=0.8):
    """kitbash: Polyfork 'Landscape Block Retaining Wall' (4 x 0.8 m) as a stone plinth / stall riser along the base."""
    n = max(1, round((u1 - u0) / 4.0)); W = (u1 - u0) / n; out = []
    for k in range(n):
        o = G.pf('landscape-block-retaining-wall-2732a2', '%s_%d' % (objname, k), C_FR)
        for vt in o.data.vertices:
            x, y, z = vt.co
            vt.co = f.world(u0 + (k + 0.5) * W + x / 4.0 * W * 1.005, z / 0.8 * h, (y + 0.15) * 0.6)
        G.weather(o, subdiv=0, disp=0.0)
        G.assign_by_colour(o, [], M_STONE); o['source'] = 'polyfork landscape-block-retaining-wall-2732a2 (plinth)'
        out.append(o)
    return out

# ------------------------------------------------------------------ the four buildings (cx, front_y, W, D, H from build_world_v3.py)
BLD = {'WarehouseNo3': (-27.5, -26.0, 13.0, 10.0, 8.0), 'Tavern': (-14.0, -26.5, 9.0, 8.0, 6.4),
       'Chandlery': (0.0, -34.0, 10.0, 8.0, 7.0), 'GreyHarbourTimes': (13.0, -26.5, 9.0, 8.0, 6.7)}
REPORT = {}; FACES = {}
for n in ('PF_WarehouseShutter_0', 'PF_WarehouseShutter_1', 'PF_ChandleryWindow_0', 'PF_ChandleryWindow_1', 'PF_ChandleryWindow_2',
          'PF_TavernDoor', 'PF_TimesDoor', 'PF_ChandleryAwning_0', 'PF_ChandleryAwning_1'):
    retire(n)

def front(name):
    cx, fy, W, D, H = BLD[name]; body = OBJ['PF_%s_Body' % name]
    return Facade(name + '_Front', body, (cx, fy, 0), (0, 1, 0), W, H), body

made = []
# 1 WAREHOUSE No.3: ashlar ground floor, two big plank cargo doors, weatherboard above, loft hoist door + beam
f, body = front('WarehouseNo3'); holes = []; W, H = f.W, f.H; G0 = 3.3
plank_door(f, -3.1, 3.3, 2.85, holes, double=True); plank_door(f, 3.1, 3.3, 2.85, holes, double=True)
window(f, 0.0, 1.2, 0.9, 1.2, panes=(2, 2), shutters=None, boarded=True, holes=holes)
ashlar(f, -W / 2, W / 2, 0.0, G0, holes)
f.box(-W / 2, W / 2, G0 - 0.05, G0 + 0.22, 0.0, 0.16, TI, jit((0.42, 0.4, 0.37)))            # timber bressummer
uh = []
plank_door(f, 0.0, 1.35, 1.9, None, braced=True) if False else None
window(f, -4.3, 4.6, 1.0, 1.35, panes=(3, 2), shutters='hanging', holes=uh)
window(f, 4.3, 4.6, 1.0, 1.35, panes=(3, 2), shutters=None, boarded=True, holes=uh)
# loft door (built as a raised plank door) above the sign, hoist beam under the gable
fl = []
for k in range(6):
    a = -0.7 + 1.4 * k / 6; b = -0.7 + 1.4 * (k + 1) / 6
    f.box(a + 0.006, b - 0.006, 5.35, 7.2, -0.02, 0.03, TI, jit(C_TI, 0.08))
for y in (5.6, 6.9): f.box(-0.65, 0.65, y - 0.07, y + 0.07, 0.03, 0.06, TI, jit(C_TI))
f.box(-0.95, 0.95, 7.2, 7.5, 0.0, 0.2, TI, jit((0.4, 0.38, 0.35))); f.box(-0.95, 0.95, 5.15, 5.35, 0.0, 0.18, ST, jit(C_ST))
uh.append((-1.0, 1.0, 5.1, 7.55)); uh.append((-2.25, 2.25, 4.2, 5.0))    # sign board stays (WAREHOUSE No.3)
f.box(-0.11, 0.11, 7.55, 7.8, 0.0, 1.35, TI, jit((0.38, 0.36, 0.33)))   # hoist beam
f.box(-0.03, 0.03, 6.3, 7.55, 1.2, 1.25, IR, C_IRN)                       # hook chain
boards(f, -W / 2, W / 2, G0 + 0.22, H, uh)
returns(f, H, f.skin + 0.3)
made.append(f.build('V4F_WarehouseNo3_Front')); made += pf_boards(f, 'V4F_WarehouseNo3_Boards', BOARDED); BOARDED.clear()
REPORT['WarehouseNo3'] = dict(prot=f.prot, skin=f.skin, fit=[float(x) for x in f.c]); FACES['WarehouseNo3'] = f

# 2 TAVERN: ashlar ground floor, plank door, three small-pane windows (porch roof above), weatherboard upper floor
f, body = front('Tavern'); holes = []; W, H = f.W, f.H; G0 = 3.0
plank_door(f, 1.5, 1.1, 2.15, holes, top_light=True)
window(f, -1.1, 0.95, 1.0, 1.35, panes=(3, 2), shutters='closed', holes=holes)
window(f, -3.3, 0.95, 1.0, 1.35, panes=(3, 2), shutters=None, holes=holes)
window(f, 3.4, 0.95, 0.9, 1.35, panes=(2, 2), shutters=None, boarded=True, holes=holes)
ashlar(f, -W / 2, W / 2, 0.0, G0, holes)
f.box(-W / 2, W / 2, G0 - 0.05, G0 + 0.2, 0.0, 0.15, TI, jit((0.42, 0.4, 0.37)))
uh = []
for k, (u, s) in enumerate(((-3.1, 'open'), (-1.05, 'open'), (1.05, 'hanging'), (3.1, 'closed'))):
    window(f, u, 3.85, 0.95, 1.3, panes=(3, 2), shutters=s, boarded=(k == 2), holes=uh)
boards(f, -W / 2, W / 2, G0 + 0.2, H, uh)
f.box(-W / 2 - 0.1, W / 2 + 0.1, H - 0.28, H - 0.02, 0.0, 0.22, TI, jit((0.4, 0.38, 0.35)))   # eaves fascia
returns(f, H, f.skin + 0.3)
made.append(f.build('V4F_Tavern_Front')); made += pf_boards(f, 'V4F_Tavern_Boards', BOARDED); BOARDED.clear()
REPORT['Tavern'] = dict(prot=f.prot, skin=f.skin, fit=[float(x) for x in f.c]); FACES['Tavern'] = f

# 3 SHIP CHANDLER: Georgian timber shopfront (two small-pane shop windows on a Polyfork stone plinth, door with top light),
#   fascia under the existing sign; lime render with three sash windows upstairs
f, body = front('Chandlery'); holes = []; W, H = f.W, f.H; G0 = 3.4
for u in (-2.9, 2.9):
    window(f, u, 0.95, 2.3, 1.85, panes=(5, 2), shutters=None, lintel=False, sill=True, holes=holes)
    f.box(u - 1.25, u + 1.25, 0.8, 0.88, 0.0, 0.22, PW, jit(C_PW))            # stall-riser cap
plank_door(f, 0.0, 1.15, 2.35, holes, top_light=True, braced=False)
f.quad([(-W / 2, 0.0, 0.0), (W / 2, 0.0, 0.0), (W / 2, G0, 0.0), (-W / 2, G0, 0.0)], TI, (0.3, 0.29, 0.28))
for u in (-W / 2 + 0.15, -1.55, 1.55, W / 2 - 0.15):                            # pilasters
    f.box(u - 0.17, u + 0.17, 0.0, G0, 0.0, 0.14, PW, jit(C_PW))
pf = pf_plinth(f, 'V4F_Chandlery_Plinth', -W / 2 + 0.32, -1.72, 0.8) + pf_plinth(f, 'V4F_Chandlery_PlinthR', 1.72, W / 2 - 0.32, 0.8)
f.box(-W / 2 - 0.05, W / 2 + 0.05, G0 - 0.42, G0, 0.0, 0.2, PW, jit(C_PW))           # fascia (sign board sits above)
f.box(-W / 2 - 0.12, W / 2 + 0.12, G0, G0 + 0.12, 0.0, 0.3, PW, jit(C_PW))           # cornice ledge
uh = [(-2.6, 2.6, G0 + 0.4, G0 + 1.25)]
for u, s in ((-3.2, 'open'), (0.0, None), (3.2, 'closed')):
    window(f, u, 4.85, 1.0, 1.4, panes=(3, 2), shutters=s, holes=uh)
render(f, -W / 2, W / 2, G0 + 0.12, H)
returns(f, H, f.skin + 0.3)
made.append(f.build('V4F_Chandlery_Front')); made += pf; made += pf_boards(f, 'V4F_Chandlery_Boards', BOARDED); BOARDED.clear()
REPORT['Chandlery'] = dict(prot=f.prot, skin=f.skin, fit=[float(x) for x in f.c]); FACES['Chandlery'] = f

# 4 GREY HARBOUR TIMES: ashlar ground floor, press-office small-pane window, plank door, weatherboard + 3 windows upstairs
f, body = front('GreyHarbourTimes'); holes = []; W, H = f.W, f.H; G0 = 3.05
plank_door(f, -2.4, 1.1, 2.15, holes, top_light=True)
window(f, 1.0, 0.85, 2.2, 1.5, panes=(5, 2), shutters=None, holes=holes)
window(f, 3.55, 1.0, 0.75, 1.25, panes=(2, 2), shutters=None, boarded=True, holes=holes)
ashlar(f, -W / 2, W / 2, 0.0, G0, holes)
f.box(-W / 2, W / 2, G0 - 0.05, G0 + 0.2, 0.0, 0.15, TI, jit((0.42, 0.4, 0.37)))
uh = [(-2.95, 2.95, 3.2, 3.95)]                                                      # GREY HARBOUR TIMES sign
for k, (u, s) in enumerate(((-2.6, 'open'), (0.0, 'closed'), (2.6, None))):
    window(f, u, 4.3, 0.95, 1.3, panes=(3, 2), shutters=s, boarded=(k == 2), holes=uh)
boards(f, -W / 2, W / 2, G0 + 0.2, H, uh, miss=0.08)
returns(f, H, f.skin + 0.3)
made.append(f.build('V4F_GreyHarbourTimes_Front')); made += pf_boards(f, 'V4F_GreyHarbourTimes_Boards', BOARDED); BOARDED.clear()
REPORT['GreyHarbourTimes'] = dict(prot=f.prot, skin=f.skin, fit=[float(x) for x in f.c]); FACES['GreyHarbourTimes'] = f

# ---- side walls: the modern ground-floor band wraps the corners, so both sides get an ashlar/board ground floor
for name, (cx, fy, W, D, H) in BLD.items():
    body = OBJ['PF_%s_Body' % name]
    for sgn in (-1, 1):
        f = Facade('%s_Side%+d' % (name, sgn), body, (cx + sgn * W / 2, fy - D / 2, 0), (sgn, 0, 0), D, H)
        holes = []
        if random.random() < 0.8:
            window(f, random.uniform(-1.5, 1.5), 1.0, 0.85, 1.2, panes=(2, 2), shutters=random.choice(['closed', None, 'open']),
                   boarded=random.random() < 0.6, holes=holes)
        top = 3.0
        if name in ('Tavern', 'GreyHarbourTimes'):
            ashlar(f, -D / 2, D / 2, 0.0, top, holes)
        else:
            ashlar(f, -D / 2, D / 2, 0.0, 1.1, holes); boards(f, -D / 2, D / 2, 1.1, top, holes, miss=0.07)
        f.box(-D / 2, D / 2, top - 0.02, top + 0.16, 0.0, 0.13, TI, jit((0.42, 0.4, 0.37)))
        made.append(f.build('V4F_%s_Side%s' % (name, 'W' if sgn < 0 else 'E'))); made += pf_boards(f, 'V4F_%s_SideBoards%s' % (name, 'W' if sgn < 0 else 'E'), BOARDED); BOARDED.clear()

# ---- signs: keep every v3 sign board / text in front of the new face (push out where the face now stands proud)
def push_sign(names, fac_y):
    for n in names:
        o = OBJ.get(n)
        if not o: continue
        bpy.context.view_layer.update()
        a = min((o.matrix_world @ v.co).y for v in o.data.vertices)
        need = fac_y - a + 0.02
        if need > 0: o.location.y += need; print('SIGN pushed', n, round(need, 3))
bpy.context.view_layer.update()
# the face (incl. the proudest weatherboard / block, w = 0.09) at the sign's centre
push_sign(['EXP_SignBoard_WH', 'EXP_SignText_WH'], FACES['WarehouseNo3'].world(0.0, 4.6, 0.09).y)
push_sign(['EXP_SignBoard_Chand', 'EXP_SignText_Chand'], FACES['Chandlery'].world(0.0, 4.25, 0.32).y)
push_sign(['EXP_SignBoard_Times', 'EXP_SignText_Times'], FACES['GreyHarbourTimes'].world(0.0, 3.55, 0.09).y)

# ---- budget: decimate nothing big here; just count
ft = {o.name: G.tris(o) for o in made}
print('FRONTS', len(made), 'objects', sum(ft.values()), 'tris')

# ------------------------------------------------------------------ PAVING: one flat surface per area, joints in vertex colour only
for o in list(OBJ):
    if o.name.startswith(('PF_QuayFlag_', 'PF_PierJointFlag_', 'PF_PlazaSett_')): retire(o.name)

def paving(name, x0, x1, y0, y1, z, row=(0.75, 1.1), length=(0.8, 1.6), joint=0.035, base=(0.5, 0.51, 0.53), extra=()):
    bm = bmesh.new(); cl = bm.loops.layers.color.new('Color')
    def q(p, col, zz):
        f = bm.faces.new([bm.verts.new((x, y, zz)) for x, y in p])
        for l in f.loops: l[cl] = (*col, 1.0)
    for (a0, a1, b0, b1) in ((x0, x1, y0, y1),) + tuple(extra):
        q([(a0, b0), (a1, b0), (a1, b1), (a0, b1)], (0.27, 0.275, 0.28), z - 0.004)       # mortar bed
        y = b0; r = 0
        while y < b1 - 0.02:
            h = min(random.uniform(*row), b1 - y); x = a0 - (random.uniform(0, length[0]) if r else 0)
            while x < a1:
                L = random.uniform(*length); a, b = max(x, a0), min(x + L, a1)
                if b - a > 0.1:
                    g = random.uniform(0.82, 1.12); worn = 0.9 if random.random() < 0.12 else 1.0
                    q([(a + joint / 2, y + joint / 2), (b - joint / 2, y + joint / 2), (b - joint / 2, y + h - joint / 2), (a + joint / 2, y + h - joint / 2)],
                      tuple(min(1, c * g * worn) for c in base), z)
                x += L
            y += h; r += 1
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = False
    me.materials.append(M_PAVE)
    o = bpy.data.objects.new(name, me); C_PAVE.objects.link(o)
    o['source'] = 'hand-built in Blender (v4 continuous paving, replaces v3 flagstone/sett tiles)'
    return o
# names keep 'QuayFlag' / 'PlazaSett' so godot-pier/tools/blender/build_town.py still files them as Ground
street = paving('EXP_QuayFlagStreet', -36.0, 18.45, -25.5, -17.5, 0.0, extra=((-2.2, 2.2, -17.5, -16.0), (-8.4, -4.8, -17.5, -16.02)))
plaza = paving('EXP_PlazaSettSurface', -6.0, 6.0, -34.0, -25.5, 0.003, row=(0.22, 0.3), length=(0.3, 0.5), joint=0.03, base=(0.46, 0.47, 0.49))
print('PAVING', G.tris(street), G.tris(plaza))

json.dump(dict(fronts=ft, fronts_total=sum(ft.values()), facade=REPORT, paving=dict(street=G.tris(street), plaza=G.tris(plaza)),
               retired=[o.name for o in RET.objects]),
          open(os.path.join(os.path.dirname(bpy.data.filepath), 'work', 'fronts_step2.json'), 'w'), indent=1)
bpy.ops.wm.save_mainfile(compress=True)
print('SAVED', bpy.data.filepath)
