"""Grey Harbour v6: low-poly herring gull + food scraps (run headless in Blender 4.5, factory startup).
Gull faces Blender +Y (= Godot -Z), feet on z=0 at the origin, ~0.62 m long, ~1.6 m span.
Clips (24 fps, in place; the controller moves the node): Flap, Glide, Land, IdleLook, Hop, PeckEat, TakeOff.
Outputs: gulls/seagull_v6.glb, gulls/gull_food_v6.glb, work/gull/gull_v6.blend, work/gull/gull_v6.json"""
import bpy, bmesh, math, json, os, sys
from mathutils import Vector, Matrix, Quaternion
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
import tf_lib as T
R = math.radians
for o in list(bpy.data.objects): bpy.data.objects.remove(o)

def mat(name, col, rough=0.85, spec=0.2):
    m = bpy.data.materials.new(name); m.use_nodes = True
    b = m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = (*col, 1); b.inputs['Roughness'].default_value = rough
    b.inputs['Specular IOR Level'].default_value = spec
    m.diffuse_color = (*col, 1); return m
# v6 world gull values (look_v6 FLAT_DIRECT): white 0.66, wing 0.3, beak (0.75,0.52,0.06); tip near-black ink
M = dict(white=mat('GH_V6Gull_White', (0.66, 0.66, 0.67)), wing=mat('GH_V6Gull_Wing', (0.30, 0.31, 0.335)),
         tip=mat('GH_V6Gull_Tip', (0.022, 0.022, 0.025)), beak=mat('GH_V6Gull_Beak', (0.75, 0.52, 0.06)),
         leg=mat('GH_V6Gull_Leg', (0.55, 0.36, 0.30)), eye=mat('GH_V6Gull_Eye', (0.01, 0.01, 0.01), 0.4, 0.5),
         spot=mat('GH_V6Gull_BeakSpot', (0.45, 0.06, 0.04)))
MI = {k: i for i, k in enumerate(M)}

bm = bmesh.new(); dl = bm.verts.layers.deform.verify()
GROUPS = ['root', 'body', 'neck', 'head', 'tail', 'wing_in.R', 'wing_mid.R', 'wing_out.R', 'wing_in.L', 'wing_mid.L', 'wing_out.L', 'leg.R', 'leg.L']
GI = {g: i for i, g in enumerate(GROUPS)}
def V(co, g):
    v = bm.verts.new(co); v[dl][GI[g]] = 1.0; return v
def F(vs, m):
    f = bm.faces.new(vs); f.material_index = MI[m]; return f
def loft(rings, mats, cap0=True, cap1=True):
    """rings: list of (list of (x,y,z), group); consecutive rings joined by quads; mats per segment"""
    vr = [[V(p, g) for p in pts] for pts, g in rings]
    for i in range(len(vr) - 1):
        a, b = vr[i], vr[i + 1]; n = len(a)
        for k in range(n): F([a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]], mats[i])
    if cap0: F(list(reversed(vr[0])), mats[0])
    if cap1: F(vr[-1], mats[-1])
    return vr
def ring(y, zc, rx, rz, n=8, x0=0.0, rot=0.0):
    return [(x0 + rx * math.cos(2 * math.pi * k / n + rot), y, zc + rz * math.sin(2 * math.pi * k / n + rot)) for k in range(n)]
# body -> neck -> head (one loft so it stays closed); y forward
B = [(-0.19, 0.205, 0.035, 0.022, 'body'), (-0.12, 0.195, 0.066, 0.055, 'body'), (-0.03, 0.18, 0.082, 0.072, 'body'),
     (0.06, 0.183, 0.077, 0.072, 'body'), (0.115, 0.2, 0.058, 0.06, 'body'), (0.15, 0.235, 0.041, 0.043, 'neck'),
     (0.168, 0.262, 0.037, 0.038, 'neck'), (0.185, 0.29, 0.042, 0.042, 'head'), (0.222, 0.304, 0.045, 0.043, 'head'),
     (0.255, 0.298, 0.034, 0.032, 'head'), (0.274, 0.29, 0.019, 0.018, 'head')]
# loft rings along y: ring() gives points in x-z plane at y
rings = [([(p[0], y, p[2]) for p in ring(y, zc, rx, rz, 8, rot=math.pi / 8)], g) for y, zc, rx, rz, g in B]
loft(rings, ['white'] * (len(rings) - 1))
# grey mantle (back) as a slightly proud saddle over the body top
def saddle():
    pts = [(-0.15, 0.24, 0.045), (-0.06, 0.258, 0.07), (0.04, 0.258, 0.066), (0.1, 0.25, 0.045)]
    top = [V((-w * 0.5, y, z + 0.004), 'body') for y, z, w in pts] + [V((w * 0.5, y, z + 0.004), 'body') for y, z, w in reversed(pts)]
    mid = [V((0, y, z + 0.012), 'body') for y, z, w in pts]
    n = len(pts)
    for i in range(n - 1):
        F([top[i], top[i + 1], mid[i + 1], mid[i]], 'wing')
        j = 2 * n - 1 - i
        F([mid[i], mid[i + 1], top[j - 1], top[j]], 'wing')
saddle()
# beak: 4-sided, yellow with a red gonys spot on the lower tip
bb = [ring(0.27, 0.289, 0.014, 0.011, 4, rot=math.pi / 4), ring(0.305, 0.284, 0.009, 0.008, 4, rot=math.pi / 4)]
vr = loft([([(p[0], 0.27, p[2]) for p in bb[0]], 'head'), ([(p[0], 0.305, p[2]) for p in bb[1]], 'head')], ['beak'], cap0=False, cap1=False)
tip = V((0, 0.338, 0.278), 'head')
for k in range(4):
    F([vr[1][k], vr[1][(k + 1) % 4], tip], 'spot' if k == 2 else 'beak')
# eyes
for s in (1, -1):
    c = Vector((s * 0.039, 0.236, 0.31)); e = 0.0065
    vs = [V(c + Vector(d) * e, 'head') for d in ((0, 1, 0), (0, 0, 1), (0, -1, 0), (0, 0, -1))]
    out = V(c + Vector((s * e, 0, 0)), 'head')
    for k in range(4): F([vs[k], vs[(k + 1) % 4], out] if s > 0 else [vs[(k + 1) % 4], vs[k], out], 'eye')
# tail: flat tapered slab, white with the grey upper
tv = [V(p, 'tail') for p in [(-0.03, -0.16, 0.215), (0.03, -0.16, 0.215), (0.055, -0.33, 0.215), (-0.055, -0.33, 0.215)]]
bv = [V(p, 'tail') for p in [(-0.03, -0.16, 0.2), (0.03, -0.16, 0.2), (0.055, -0.33, 0.205), (-0.055, -0.33, 0.205)]]
F(tv, 'white'); F(list(reversed(bv)), 'white')
for k in range(4): F([bv[k], bv[(k + 1) % 4], tv[(k + 1) % 4], tv[k]], 'white')
# wings: diamond-section slabs along +-x; root at the shoulder (x 0.05, z 0.235)
WZ = 0.235
WS = [  # x, front y, back y, thickness, group(after this station), material(of the segment ending here)
    (0.045, 0.085, -0.075, 0.014, 'wing_in', None), (0.25, 0.08, -0.085, 0.013, 'wing_mid', 'wing'),
    (0.45, 0.065, -0.075, 0.011, 'wing_out', 'wing'), (0.62, 0.03, -0.07, 0.009, 'wing_out', 'wing'),
    (0.80, -0.03, -0.075, 0.004, 'wing_out', 'tip')]
def wing(s):
    side = '.R' if s > 0 else '.L'; prev = None
    for i, (x, yf, yb, t, g, m) in enumerate(WS):
        ym = yf * 0.62 + yb * 0.38
        # station verts belong to the bone that owns the segment AFTER them, except the last (wing_out)
        grp = (g if i < len(WS) - 1 else 'wing_out') + side
        if i > 0 and WS[i - 1][4] != g and i < len(WS) - 1: grp = WS[i - 1][4] + side   # joint verts follow the inner bone
        pts = [(s * x, yf, WZ), (s * x, ym, WZ + t), (s * x, yb, WZ), (s * x, ym, WZ - t * 0.5)]
        cur = [V(p, grp) for p in pts]
        if prev:
            for k in range(4):
                q = [prev[k], prev[(k + 1) % 4], cur[(k + 1) % 4], cur[k]]
                F(q if s > 0 else list(reversed(q)), m if k in (0, 1) else ('white' if m == 'wing' else m))
        else:
            F(cur if s < 0 else list(reversed(cur)), 'wing')
        prev = cur
    F(list(reversed(prev)) if s < 0 else prev, 'tip')
wing(1); wing(-1)
# legs + webbed feet
for s in (1, -1):
    g = 'leg' + ('.R' if s > 0 else '.L'); x = s * 0.032
    top = [(x + 0.007 * math.cos(a), 0.0 + 0.007 * math.sin(a), 0.15) for a in (0, math.pi / 2, math.pi, 1.5 * math.pi)]
    bot = [(x + 0.005 * math.cos(a), 0.008 + 0.005 * math.sin(a), 0.012) for a in (0, math.pi / 2, math.pi, 1.5 * math.pi)]
    loft([(top, g), (bot, g)], ['leg'], cap0=False)
    fv_t = [V(p, g) for p in [(x, -0.008, 0.012), (x + 0.028, 0.055, 0.004), (x - 0.028, 0.055, 0.004)]]
    fv_b = [V(p, g) for p in [(x, -0.008, 0.002), (x + 0.028, 0.055, 0.0), (x - 0.028, 0.055, 0.0)]]
    F(fv_t, 'leg'); F(list(reversed(fv_b)), 'leg')
    for k in range(3): F([fv_b[k], fv_b[(k + 1) % 3], fv_t[(k + 1) % 3], fv_t[k]], 'leg')
me = bpy.data.meshes.new('Seagull'); bm.normal_update(); bm.to_mesh(me); bm.free()
for m in M.values(): me.materials.append(m)
gull = bpy.data.objects.new('Seagull', me); bpy.context.scene.collection.objects.link(gull)
for g in GROUPS: gull.vertex_groups.new(name=g)
# fix weights: bmesh deform layer index -> group index matches GROUPS order
for p in me.polygons: p.use_smooth = False
# ---- armature
arm = bpy.data.armatures.new('SeagullRig'); rig = bpy.data.objects.new('SeagullRig', arm)
bpy.context.scene.collection.objects.link(rig); bpy.context.view_layer.objects.active = rig
bpy.ops.object.mode_set(mode='EDIT')
def eb(n, h, t, p=None):
    b = arm.edit_bones.new(n); b.head = h; b.tail = t; b.roll = 0
    if p: b.parent = arm.edit_bones[p]; b.use_connect = False
    return b
eb('root', (0, 0, 0), (0, 0.1, 0))
eb('body', (0, -0.04, 0.19), (0, 0.12, 0.2), 'root')
eb('neck', (0, 0.135, 0.22), (0, 0.175, 0.272), 'body')
eb('head', (0, 0.175, 0.272), (0, 0.28, 0.29), 'neck')
eb('tail', (0, -0.15, 0.208), (0, -0.33, 0.21), 'body')
for s, sd in ((1, '.R'), (-1, '.L')):
    eb('wing_in' + sd, (s * 0.045, 0.0, WZ), (s * 0.25, 0.0, WZ), 'body')
    eb('wing_mid' + sd, (s * 0.25, 0.0, WZ), (s * 0.45, 0.0, WZ), 'wing_in' + sd)
    eb('wing_out' + sd, (s * 0.45, 0.0, WZ), (s * 0.80, -0.05, WZ), 'wing_mid' + sd)
    eb('leg' + sd, (s * 0.032, 0.0, 0.15), (s * 0.032, 0.008, 0.012), 'body')
bpy.ops.object.mode_set(mode='OBJECT')
for b in rig.pose.bones: b.rotation_mode = 'QUATERNION'
gull.parent = rig; mod = gull.modifiers.new('Armature', 'ARMATURE'); mod.object = rig
RIG = T.Rig(rig)
# beak tip in head-bone rest space (for the peck solve)
TIP_REST = Vector((0, 0.338, 0.278)); FOOT = {'.R': Vector((0.032, 0.02, 0.0)), '.L': Vector((-0.032, 0.02, 0.0))}

def pose(p):
    """p: params (degrees / metres). fold 0..1 blends spread wings into the folded-at-rest pose."""
    g = lambda k, d=0.0: p.get(k, d)
    P = T.Pose(RIG)
    P.rotate_world('body', T.qrot((1, 0, 0), R(g('pitch'))))
    if g('roll'): P.rotate_world('body', T.qrot(P.rot('body').col[1], R(g('roll'))))
    Rb = P.rot('body'); side, fwd, up = Rb.col[0].normalized(), Rb.col[1].normalized(), Rb.col[2].normalized()
    P.rotate_world('tail', T.qrot(side, R(-g('tail'))))
    P.rotate_world('neck', T.qrot(side, R(g('neck'))))
    P.rotate_world('head', T.qrot(side, R(g('hpitch'))))
    P.rotate_world('head', T.qrot(up, R(g('hyaw'))))
    if g('hroll'): P.rotate_world('head', T.qrot(P.rot('head').col[1], R(g('hroll'))))
    for s, sd in ((1, '.R'), (-1, '.L')):
        lg = 'leg' + sd
        if g('ground', 1.0) > 0.5:   # standing: legs world-vertical (+ swing about the side axis)
            sw = R(g('legsw' + sd)); P.aim(lg, None, (0, math.sin(sw), -math.cos(sw))) if False else None
            cur = P.rot(lg) @ Vector((0, 1, 0)); tgt = Vector((0, math.sin(sw) * 0.995 + 0.06, -math.cos(sw))).normalized()
            P.rotate_world(lg, cur.rotation_difference(tgt))
        else:
            P.rotate_world(lg, T.qrot(side, R(g('tuck', -80))))
        # spread wing
        S = P.copy(); S.fk()
        S.rotate_world('wing_in' + sd, T.qrot(up, R(s * g('sweep'))))
        S.rotate_world('wing_in' + sd, T.qrot(fwd, R(-s * g('flap_in'))))
        S.rotate_world('wing_mid' + sd, T.qrot(fwd, R(-s * g('flap_mid'))))
        S.rotate_world('wing_out' + sd, T.qrot(fwd, R(-s * g('flap_out'))))
        S.rotate_world('wing_out' + sd, T.qrot(up, R(s * g('sweep_out'))))
        # folded: arm back along the flank (drooped), forearm forward on top, hand back over the tail
        Fp = P.copy(); Fp.fk()
        Fp.rotate_world('wing_in' + sd, T.qrot(up, R(-s * 99)))
        a = Fp.rot('wing_in' + sd).col[1].normalized()
        Fp.rotate_world("wing_in" + sd, T.qrot(a, R(s * 58)))
        Fp.rotate_world('wing_in' + sd, T.qrot(side, R(-8)))
        Fp.rotate_world('wing_mid' + sd, T.qrot(up, R(s * 172)))
        Fp.rotate_world('wing_mid' + sd, T.qrot(side, R(2)))
        Fp.rotate_world('wing_out' + sd, T.qrot(up, R(-s * 176)))
        Fp.rotate_world('wing_out' + sd, T.qrot(side, R(-7)))   # tips lie along / just over the tail
        f = g('fold')
        for wb in ('wing_in', 'wing_mid', 'wing_out'):
            n = wb + sd; qa = S.B[n].to_quaternion(); qb = Fp.B[n].to_quaternion()
            if qa.dot(qb) < 0: qb.negate()
            m4 = qa.slerp(qb, f).to_matrix().to_4x4(); P.B[n] = m4
        P.fk()
    # ground contact: shift the root so the lowest foot touches z=0 (standing) ; flight keeps 'z'
    rb = Matrix.Identity(4)
    if g('ground', 1.0) > 0.5:
        zs = [(P.M['leg' + sd] @ (RIG.rest['leg' + sd].inverted() @ FOOT[sd].to_4d())).z for sd in ('.R', '.L')]
        rb.translation = (g('x'), 0, -min(zs) + g('z'))
    else:
        rb.translation = (g('x'), 0, g('z'))
    P.B['root'] = rb; P.fk()
    return P

def beak_z(P):
    return (P.M['head'] @ (RIG.rest['head'].inverted() @ TIP_REST.to_4d())).z

STAND = dict(fold=1, pitch=8, neck=4, tail=4)
FLYP = dict(fold=0, ground=0, tuck=-80, neck=-12, hpitch=8, tail=2)
def lerpd(a, b, s):
    ks = set(a) | set(b); D = dict(ground=1.0, tuck=-80)
    return {k: a.get(k, D.get(k, 0.0)) + (b.get(k, D.get(k, 0.0)) - a.get(k, D.get(k, 0.0))) * s for k in ks}
sm = T.ease
def clip_fly(n=12):
    out = []
    for i in range(n + 1):
        ph = 2 * math.pi * i / n
        out.append(dict(FLYP, flap_in=6 + 20 * math.sin(ph), flap_mid=3 + 10 * math.sin(ph - 0.5),
                        flap_out=2 + 10 * math.sin(ph - 1.1), sweep=-4 + 6 * math.cos(ph), sweep_out=-10 + 6 * math.cos(ph - 0.6),
                        z=-0.025 * math.sin(ph), pitch=2 * math.cos(ph)))
    return out
def clip_glide(n=48):
    out = []
    for i in range(n + 1):
        ph = 2 * math.pi * i / n
        out.append(dict(FLYP, flap_in=9 + 2.5 * math.sin(ph), flap_mid=3, flap_out=-6 + 2 * math.sin(ph + 1), sweep=-6,
                        sweep_out=-14, roll=3 * math.sin(ph), tail=2 + 2 * math.sin(ph * 2), hyaw=6 * math.sin(ph)))
    return out
def clip_land(n=20):
    out = []; G0 = clip_glide()[0]
    for i in range(n + 1):
        t = i / n
        flare = dict(FLYP, flap_in=58, flap_mid=-10, flap_out=-25, sweep=18, sweep_out=-6, pitch=34, tail=-20, neck=8, tuck=12)
        if t < 0.55: p = lerpd(G0, flare, sm(t / 0.55)); p['flap_in'] += 10 * math.sin(t / 0.55 * math.pi)
        else:
            s = sm((t - 0.55) / 0.45); p = lerpd(dict(flare, ground=1.0, legsw=0), dict(STAND, flap_in=58, sweep=18), s)
            p['ground'] = 1.0
        out.append(p)
    return out
def clip_idle(n=96):
    yaw = [(0, 0), (10, 0), (13, 48), (30, 48), (33, -8), (44, -8), (47, -55), (66, -55), (69, 0), (96, 0)]
    pit = [(0, 0), (30, 0), (33, -10), (44, -10), (47, 4), (69, 0), (80, 0), (84, 14), (90, 14), (96, 0)]
    out = []
    for i in range(n + 1):
        t = i
        out.append(dict(STAND, hyaw=T.cyc(yaw, n, t), hpitch=T.cyc(pit, n, t), hroll=T.cyc([(0, 0), (47, 0), (52, 12), (64, 12), (69, 0)], n, t),
                        neck=4 + 2 * math.sin(2 * math.pi * t / 48)))
    return out
def clip_walk(n=16):
    out = []
    for i in range(n + 1):
        ph = 2 * math.pi * i / n
        out.append(dict(STAND, legsw_R=0, **{'legsw.R': 22 * math.sin(ph), 'legsw.L': -22 * math.sin(ph)},
                        roll=4 * math.sin(ph), neck=4 + 9 * math.sin(2 * ph), hpitch=-6 * math.sin(2 * ph), x=0.006 * math.sin(ph),
                        z=0.022 * abs(math.sin(ph)), pitch=6))   # hop-step: a little lift on every step
    return out
def solve_peck(depth=0.012):
    best = None
    for pitch in range(-10, -46, -2):
        P = pose(dict(STAND, pitch=pitch, neck=-58, hpitch=-38))
        z = beak_z(P)
        if best is None or abs(z - depth) < abs(best[1] - depth): best = (pitch, z)
    return best
PECK_PITCH, PECK_Z = solve_peck()
def clip_peck(n=36):
    down = dict(STAND, pitch=PECK_PITCH, neck=-58, hpitch=-38); half = dict(STAND, pitch=PECK_PITCH * 0.7, neck=-45, hpitch=-24)
    toss = dict(STAND, pitch=14, neck=22, hpitch=34, hroll=8); keys = [(0, STAND), (6, down), (9, half), (12, down), (15, half), (17, down),
                                                                         (24, toss), (28, dict(toss, hpitch=20)), (31, toss), (36, STAND)]
    out = []
    for i in range(n + 1):
        for (t0, a), (t1, b) in zip(keys, keys[1:]):
            if t0 <= i <= t1: out.append(lerpd(a, b, sm((i - t0) / (t1 - t0)))); break
    return out
def clip_takeoff(n=18):
    crouch = dict(STAND, pitch=-14, z=-0.035, neck=-10, fold=0.35, flap_in=50, flap_mid=-15, flap_out=-20, sweep=12)
    up1 = dict(FLYP, ground=1.0, pitch=18, z=0.05, flap_in=-16, flap_mid=-8, flap_out=-6, sweep=-6, tail=-14)
    up2 = dict(FLYP, pitch=12, flap_in=40, flap_mid=6, flap_out=-10, sweep=10, z=0.18)
    end = clip_fly()[0]; end = dict(end, z=0.32)
    keys = [(0, STAND), (4, crouch), (8, up1), (13, up2), (18, end)]
    out = []
    for i in range(n + 1):
        for (t0, a), (t1, b) in zip(keys, keys[1:]):
            if t0 <= i <= t1:
                p = lerpd(a, b, sm((i - t0) / (t1 - t0)))
                p['ground'] = 1.0 if i <= 8 else 0.0
                if i > 8: p['tuck'] = -80 * sm((i - 8) / 6) if i < 14 else -80
                out.append(p); break
    return out
CLIPS = dict(Flap=clip_fly(), Glide=clip_glide(), Land=clip_land(), IdleLook=clip_idle(), Hop=clip_walk(), PeckEat=clip_peck(), TakeOff=clip_takeoff())
LOOP = dict(Flap=True, Glide=True, Land=False, IdleLook=True, Hop=True, PeckEat=True, TakeOff=False)
ad = rig.animation_data_create(); acts = {}
for name, frames in CLIPS.items():
    basis = [pose(p).B for p in frames]
    act = T.write_action(rig, name, basis, loc_bones=('root',)); acts[name] = act
    tr = ad.nla_tracks.new(); tr.name = name; tr.strips.new(name, 1, act)
ad.action = None
# rest the mesh in the standing idle pose for previews (GLB keeps the bind pose)
for pb in rig.pose.bones: pb.matrix_basis = Matrix.Identity(4)
me.calc_loop_triangles(); TRIS = len(me.loop_triangles)

# ---- food scraps (separate objects, origin on the ground, Blender z-up)
FM = dict(fish=mat('GH_V6Food_FishSkin', (0.30, 0.32, 0.34), 0.5, 0.35), flesh=mat('GH_V6Food_FishFlesh', (0.55, 0.42, 0.40)),
          crust=mat('GH_V6Food_Crust', (0.42, 0.26, 0.12)), crumb=mat('GH_V6Food_Crumb', (0.66, 0.58, 0.44)),
          dark=mat('GH_V6Food_Dark', (0.03, 0.03, 0.035)))
food = []
def mk_obj(name, build, mats):
    bm2 = bmesh.new(); build(bm2); me2 = bpy.data.meshes.new(name); bm2.normal_update(); bm2.to_mesh(me2); bm2.free()
    for m in mats: me2.materials.append(m)
    o = bpy.data.objects.new(name, me2); bpy.context.scene.collection.objects.link(o); food.append(o); return o
def fish_bit(bm2, L=0.11, head=False):
    # tapered body section + V tail; mat 0 skin, 1 flesh (cut face), 2 dark (eye)
    rr = []
    for y, w, h in ((-L * 0.5, 0.004, 0.006), (-L * 0.25, 0.012, 0.016), (L * 0.15, 0.016, 0.022), (L * 0.5, 0.015, 0.02)):
        rr.append([bm2.verts.new((w * math.cos(a), y, h + h * math.sin(a))) for a in (0, math.pi / 2, math.pi, 1.5 * math.pi)])
    for i in range(3):
        for k in range(4):
            f = bm2.faces.new([rr[i][k], rr[i][(k + 1) % 4], rr[i + 1][(k + 1) % 4], rr[i + 1][k]]); f.material_index = 0
    f = bm2.faces.new(rr[-1]); f.material_index = 2 if head else 1
    t0 = bm2.verts.new((0, -L * 0.5, 0.006)); t1 = bm2.verts.new((0.002, -L * 0.75, 0.022)); t2 = bm2.verts.new((0.002, -L * 0.75, -0.004 + 0.006))
    u0 = bm2.verts.new((-0.002, -L * 0.75, 0.022)); u1 = bm2.verts.new((-0.002, -L * 0.75, 0.002))
    bm2.faces.new([t0, t1, t2]).material_index = 0; bm2.faces.new([u1, u0, t0]).material_index = 0
    bm2.faces.new([t1, u0, u1, t2]).material_index = 0
    if head:   # blunt head cone + eye
        tipv = bm2.verts.new((0, L * 0.72, 0.016))
        for k in range(4): bm2.faces.new([rr[-1][k], rr[-1][(k + 1) % 4], tipv]).material_index = 0
def bread(bm2, w=0.07, d=0.05, h=0.018):
    # crust slab: brown sides/top rim, pale crumb face on top
    pts = [(-w / 2, -d / 2), (w / 2, -d / 2 + 0.006), (w / 2 - 0.004, d / 2), (-w / 2 + 0.006, d / 2 - 0.004)]
    bot = [bm2.verts.new((x, y, 0.0)) for x, y in pts]; top = [bm2.verts.new((x * 0.9, y * 0.9, h)) for x, y in pts]
    bm2.faces.new(list(reversed(bot))).material_index = 0; bm2.faces.new(top).material_index = 1
    for k in range(4): bm2.faces.new([bot[k], bot[(k + 1) % 4], top[(k + 1) % 4], top[k]]).material_index = 0
mk_obj('Food_FishBit', lambda b: fish_bit(b, 0.11), [FM['fish'], FM['flesh'], FM['dark']])
mk_obj('Food_FishHead', lambda b: fish_bit(b, 0.09, True), [FM['fish'], FM['flesh'], FM['dark']])
mk_obj('Food_BreadCrust', lambda b: bread(b), [FM['crust'], FM['crumb']])
mk_obj('Food_BreadCrustSmall', lambda b: bread(b, 0.045, 0.03, 0.014), [FM['crust'], FM['crumb']])
for i, o in enumerate(food): o.location = (1.0 + 0.2 * i, 0, 0)
FT = {}
for o in food: o.data.calc_loop_triangles(); FT[o.name] = len(o.data.loop_triangles)
for o in food: o.location = (0, 0, 0)
for o in food: o['gh_food'] = o.name.split('_', 1)[1]

# ---- export
def sel(objs):
    for o in bpy.context.view_layer.objects: o.select_set(False)
    for o in objs: o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
for t in ad.nla_tracks: t.mute = False
sel([rig, gull])
bpy.ops.export_scene.gltf(filepath=os.path.join(ROOT, 'gulls', 'seagull_v6.glb'), export_format='GLB', use_selection=True, export_animations=True,
                          export_animation_mode='NLA_TRACKS', export_force_sampling=True, export_def_bones=False,
                          export_optimize_animation_size=True, export_extras=True, export_yup=True)
sel(food)
bpy.ops.export_scene.gltf(filepath=os.path.join(ROOT, 'gulls', 'gull_food_v6.glb'), export_format='GLB', use_selection=True,
                          export_animations=False, export_extras=True, export_yup=True, export_apply=True)
for o in food: o.location = (1.0 + 0.2 * food.index(o), 0, 0)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(ROOT, 'work', 'gull', 'gull_v6.blend'), compress=True)
rep = dict(tris=TRIS, food_tris=FT, clips={k: dict(frames=len(v), seconds=round((len(v) - 1) / 24, 3), loop=LOOP[k]) for k, v in CLIPS.items()},
           peck=dict(body_pitch=PECK_PITCH, beak_tip_z=round(PECK_Z, 4)), bones=GROUPS, forward='Blender +Y = Godot -Z', fps=24)
json.dump(rep, open(os.path.join(ROOT, 'work', 'gull', 'gull_v6.json'), 'w'), indent=1)
print('GULL', json.dumps(rep))
