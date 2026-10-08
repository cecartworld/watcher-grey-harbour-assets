"""
Make a COPY of the Watcher (3d-mpfb/watcher-mpfb.blend is only read, never written) with two real coat pockets.
Run: blender -b 3d-mpfb/watcher-mpfb.blend -P build_pocket_model.py -- <out.blend> <pocket_frames.json>

Per side (wearer's left/right), at hip height just forward of the side seam (where the old fake flaps sat, matching the
slanted welts in reference/watcher-turnaround-grid.jpg):
  1. a gentle ease bulge in the coat over the pocket bag (max ~1.6 cm, smooth falloff) so a hand fits under the shell
  2. a slanted slit (16 cm x 1.2 cm, top-forward / bottom-back, 22 deg off vertical) cut through the Coat base mesh
     (bisect + delete, so UVs and skin weights are interpolated; Solidify adds the slit's rim/thickness)
  3. a slim welt strip on the front lip of the slit (CoatButtonsFlaps; the old box pocket flaps are removed)
  4. an inner pocket bag (new object CoatPocketBags, dark lining, two lens-shaped sheets closed at the sides and bottom,
     hanging down-forward from the slit, ~23 cm deep, ~3.4 cm slot) skinned from the surrounding coat weights
The coat skirt re-weighting used by the Kimodo retarget is baked in here (flag 'skirt_reweighted' on the objects).
Writes pocket_frames.json (rest-space pocket frame + skin weights) for the hand IK in retarget_pockets.py.
"""
import bpy, bmesh, sys, math, json
import numpy as np
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree

argv = sys.argv[sys.argv.index('--') + 1:]
OUT, FRAMES = argv[0], argv[1]
rig = bpy.data.objects['Human.rig']; bones = rig.data.bones
coat = bpy.data.objects['Coat']; trim = bpy.data.objects['CoatButtonsFlaps']
assert (coat.matrix_world - Matrix()).median_scale if False else True
for o in (coat, trim): assert all(abs(coat.matrix_world[i][j] - (1 if i == j else 0)) < 1e-6 for i in range(4) for j in range(4))

Z0 = 1.05                  # slit centre height (pelvis head 1.031, crotch 0.953); high enough for a ~135 deg elbow
NORMAL_GOAL = 72.0         # coat-surface normal angle from the front at the slit centre (side seam = 90): slightly forward of the seam
SLANT = math.radians(22)   # slit off vertical, top toward the front
L, W = 0.16, 0.012         # slit length / width
BAG_DOWN = math.radians(75)  # bag hangs mostly down (slightly forward), 75 deg below horizontal in the coat surface
D = 0.24                   # bag depth along its axis
DO = 0.017                 # outer bag sheet depth below the coat's outer (base) surface (solidify 12 mm + 5 mm; wrinkles masked here)
TK = 0.034                 # max slot thickness
BULGE = 0.016

# ------------------------------------------------ skirt re-weighting (identical to retarget_kimodo.py), baked in once
def smoothstep(e0, e1, x):
    t = min(max((x - e0) / (e1 - e0), 0.0), 1.0); return t * t * (3 - 2 * t)
CROTCH_Z = bones['thigh_l'].head_local.z - 0.06
def reweight_skirt(ob):
    vg = {g.name: g for g in ob.vertex_groups}
    for n in ('pelvis', 'thigh_l', 'thigh_r', 'calf_l', 'calf_r'):
        if n not in vg: vg[n] = ob.vertex_groups.new(name=n)
    gi = {g.index: g.name for g in ob.vertex_groups}
    for v in ob.data.vertices:
        co = ob.matrix_world @ v.co
        blend = 1.0 - smoothstep(CROTCH_Z - 0.02, CROTCH_Z + 0.10, co.z)
        if blend <= 0: continue
        w = {gi[g.group]: g.weight for g in v.groups}
        legs = sum(w.get(n, 0) for n in ('thigh_l', 'thigh_r', 'calf_l', 'calf_r'))
        if legs < 1e-4: continue
        other = {k: x for k, x in w.items() if k not in ('thigh_l', 'thigh_r', 'calf_l', 'calf_r')}
        tL = smoothstep(-0.09, 0.09, co.x)
        nw = dict(other); nw['pelvis'] = nw.get('pelvis', 0) + legs * 0.12
        nw['thigh_l'] = legs * 0.88 * tL; nw['thigh_r'] = legs * 0.88 * (1 - tL); nw['calf_l'] = 0.0; nw['calf_r'] = 0.0
        final = {k: (1 - blend) * w.get(k, 0) + blend * nw.get(k, 0) for k in set(w) | set(nw)}
        s_ = sum(final.values())
        for k, x in final.items():
            if k not in vg: vg[k] = ob.vertex_groups.new(name=k)
            if x / s_ > 1e-4: vg[k].add([v.index], x / s_, 'REPLACE')
            else: vg[k].remove([v.index])
    ob['skirt_reweighted'] = True
for o in (coat, trim): reweight_skirt(o)

# ------------------------------------------------ helpers
def coat_bvh():
    bm = bmesh.new(); bm.from_mesh(coat.data); bm.normal_update()
    t = BVHTree.FromBMesh(bm); return t, bm
def is_arm_vert(v, gi):
    return sum(g.weight for g in v.groups if gi[g.group].startswith(('upperarm', 'lowerarm', 'hand'))) > 0.3
gi = {g.index: g.name for g in coat.vertex_groups}
body_vids = np.array([v.index for v in coat.data.vertices if not is_arm_vert(v, gi)])

def pocket_frame(side, THETA=None):
    sg = 1 if side == 'l' else -1
    if THETA is None:   # search the ray angle that gives the wanted surface-normal angle (coat is not left/right symmetric)
        best = min((abs(pocket_frame(side, math.radians(a))['nang'] - NORMAL_GOAL), a) for a in range(60, 100))
        THETA = math.radians(best[1])
    co = np.array([v.co[:] for v in coat.data.vertices])[body_vids]
    ring = co[np.abs(co[:, 2] - Z0) < 0.012]
    cy = 0.5 * (ring[:, 1].min() + ring[:, 1].max())
    c = Vector((0, cy, Z0)); d = Vector((sg * math.sin(THETA), -math.cos(THETA), 0))
    tree, bm = coat_bvh()
    hit, nrm, fi, dist = tree.ray_cast(c + d * 0.8, -d)
    bm.free()
    assert hit is not None, side
    n = nrm.normalized()
    if n.dot(d) < 0: n = -n
    up = (Vector((0, 0, 1)) - n * n.z).normalized()
    fwd = up.cross(n).normalized()
    if fwd.y > 0: fwd = -fwd
    t = (fwd * math.sin(SLANT) + up * math.cos(SLANT)).normalized()          # bottom-back -> top-front
    s = (fwd * math.cos(BAG_DOWN) - up * math.sin(BAG_DOWN)).normalized()    # bag axis, down-forward
    w = n.cross(t).normalized()
    if w.dot(s) < 0: w = -w                                                   # in-surface, toward the bag/front lip
    nang = math.degrees(math.atan2(abs(n.x), -n.y))
    return dict(c=hit, n=n, up=up, fwd=fwd, t=t, s=s, w=w, nang=nang, theta=math.degrees(THETA))

FR = {s_: pocket_frame(s_) for s_ in 'lr'}
THETAS = {s_: math.radians(FR[s_]['theta']) for s_ in 'lr'}

# ------------------------------------------------ 1. ease bulge over the bag
def bulge_amount(p, F):
    Bc = F['c'] + F['s'] * 0.085
    dlt = p - Bc
    r = math.sqrt((dlt.dot(F['s']) / 0.14) ** 2 + (dlt.dot(F['t']) / 0.12) ** 2 + (dlt.dot(F['n']) / 0.07) ** 2)
    return BULGE * (1 - smoothstep(0.0, 1.0, r))
for vi in body_vids:
    v = coat.data.vertices[int(vi)]
    for F in FR.values():
        a = bulge_amount(v.co, F)
        if a > 0: v.co += F['n'] * a
coat.data.update()
FR = {s_: pocket_frame(s_, THETAS[s_]) for s_ in 'lr'}    # re-take the frames on the eased surface (same ray angle)
for s_, F in FR.items(): print("POCKET", s_, "pos", tuple(round(x, 3) for x in F['c']), "ray angle %.0f" % F['theta'], "normal angle %.1f" % F['nang'])

# ------------------------------------------------ 2. slit
bm = bmesh.new(); bm.from_mesh(coat.data)
def region(F, cond=None):
    fs = []
    for f in bm.faces:
        cc = f.calc_center_median()
        if (cc - F['c']).length > 0.14 or f.normal.dot(F['n']) < 0.2: continue
        if cond and not cond(cc - F['c']): continue
        fs.append(f)
    es = list({e for f in fs for e in f.edges}); vs = list({v for f in fs for v in f.verts})
    return fs + es + vs
for side, F in FR.items():
    bm.normal_update()
    for off, ax, other, lim in ((W / 2, 'w', 't', L / 2 + 0.03), (-W / 2, 'w', 't', L / 2 + 0.03),
                                (L / 2, 't', 'w', W / 2 + 0.02), (-L / 2, 't', 'w', W / 2 + 0.02)):
        g = region(F, lambda d_, o=other, l=lim: abs(d_.dot(F[o])) < l)
        bmesh.ops.bisect_plane(bm, geom=g, dist=1e-6, plane_co=F['c'] + F[ax] * off, plane_no=F[ax])
        bm.normal_update()
    kill = [f for f in bm.faces if (f.calc_center_median() - F['c']).length < 0.12 and f.normal.dot(F['n']) > 0.2
            and abs((f.calc_center_median() - F['c']).dot(F['w'])) < W / 2 and abs((f.calc_center_median() - F['c']).dot(F['t'])) < L / 2]
    print("SLIT", side, "faces removed", len(kill))
    bmesh.ops.delete(bm, geom=kill, context='FACES')
bm.to_mesh(coat.data); bm.free(); coat.data.update()
# sanity: every coat vertex still fully weighted
dv = coat.data.vertices
bad = [v.index for v in dv if abs(sum(g.weight for g in v.groups if coat.vertex_groups[g.group].name in bones) - 1) > 0.05]
print("COAT verts", len(dv), "badly weighted", len(bad))

# wrinkle displacement masked around the pockets so the slit edges / welt stay clean
mask = coat.vertex_groups.new(name='WrinkleMask')
for v in coat.data.vertices:
    m = 1.0
    for F in FR.values():
        dl_ = v.co - F['c']
        a_ = max(0.0, abs(dl_.dot(F['t'])) - L / 2); b_ = max(0.0, abs(dl_.dot(F['w'])) - W / 2)
        if abs(dl_.dot(F['n'])) > 0.1: continue
        m = min(m, smoothstep(0.03, 0.10, math.hypot(a_, b_)))
    mask.add([v.index], m, 'REPLACE')
coat.modifiers['Wrinkles'].vertex_group = 'WrinkleMask'
dg = bpy.context.evaluated_depsgraph_get()
suit_tree = BVHTree.FromObject(bpy.data.objects['Human.male_casualsuit01'], dg)
def suit_gap(q, nrm):
    hit = suit_tree.ray_cast(q + nrm * 0.001, -nrm, 0.2)
    return hit[3] if hit[0] is not None else 0.2

# ------------------------------------------------ skin-weight sampling from the coat (rest pose)
CO = np.array([v.co[:] for v in coat.data.vertices]); deform = [b.name for b in bones if b.use_deform]
gi = {g.index: g.name for g in coat.vertex_groups}
WT = []
for v in coat.data.vertices:
    WT.append({gi[g.group]: g.weight for g in v.groups if gi[g.group] in deform and g.weight > 1e-4})
ISARM = np.array([sum(x for k, x in w.items() if k.startswith(('upperarm', 'lowerarm', 'hand'))) > 0.3 for w in WT])
def sample_weights(p, k=6):
    d2 = ((CO - np.array(p[:])) ** 2).sum(1); d2[ISARM] = 1e9
    nn = np.argpartition(d2, k)[:k]; wt = 1 / (np.sqrt(d2[nn]) + 0.005) ** 2; wt /= wt.sum()
    out = {}
    for i, a in zip(nn, wt):
        for b, x in WT[i].items(): out[b] = out.get(b, 0) + a * x
    s_ = sum(out.values()); return {b: x / s_ for b, x in out.items() if x / s_ > 1e-3}

tree, tbm = coat_bvh()
def surf(p):
    q, nrm, fi, d = tree.find_nearest(p)
    return q, nrm

# ------------------------------------------------ 3. welts (replace the old pocket flaps)
tbm2 = bmesh.new(); tbm2.from_mesh(trim.data)
flap_mat = [i for i, m in enumerate(trim.data.materials) if m and m.name == 'CoatWool']
fl = [f for f in tbm2.faces if f.material_index in flap_mat]
print("TRIM removed flap faces", len(fl))
bmesh.ops.delete(tbm2, geom=fl, context='FACES')
bmesh.ops.delete(tbm2, geom=[v for v in tbm2.verts if not v.link_faces], context='VERTS')
wool_idx = flap_mat[0]
new_welt_verts = []
for side, F in FR.items():
    NU = 24; WW = 0.016; H_TOP, H_BOT = 0.003, -0.003
    rows = []
    for i in range(NU + 1):
        u = -L / 2 - 0.004 + (L + 0.008) * i / NU
        col = []
        for ww in (W / 2 - 0.002, W / 2 + WW):
            q, nrm = surf(F['c'] + F['t'] * u + F['w'] * ww)
            nrm = nrm if nrm.dot(F['n']) > 0 else -nrm
            col.append((q + nrm * H_TOP, q + nrm * H_BOT))
        rows.append(col)
    V = [[(tbm2.verts.new(a), tbm2.verts.new(b)) for (a, b) in col] for col in rows]
    for i in range(NU):
        (a0t, a0b), (b0t, b0b) = V[i]; (a1t, a1b), (b1t, b1b) = V[i + 1]
        for quad in ((a0t, a1t, b1t, b0t), (a0b, b0b, b1b, a1b), (a0t, a0b, a1b, a1t), (b0t, b1t, b1b, b0b)):
            f = tbm2.faces.new(quad); f.material_index = wool_idx; f.smooth = True
    for i in (0, NU):
        (at, ab), (bt, bb) = V[i]
        f = tbm2.faces.new((at, bt, bb, ab) if i == 0 else (at, ab, bb, bt)); f.material_index = wool_idx; f.smooth = True
    new_welt_verts += [x for col in V for pair in col for x in pair]
bmesh.ops.recalc_face_normals(tbm2, faces=tbm2.faces[:])
nv0 = len(trim.data.vertices)
dl = tbm2.verts.layers.deform.verify()
tgi = {g.name: g.index for g in trim.vertex_groups}
for v in new_welt_verts:
    for b, x in sample_weights(v.co).items():
        if b not in tgi: tgi[b] = trim.vertex_groups.new(name=b).index
        v[dl][tgi[b]] = x
tbm2.to_mesh(trim.data); tbm2.free(); trim.data.update()

# ------------------------------------------------ 4. pocket bags
lining = bpy.data.materials.new('PocketLining'); lining.use_nodes = True
lb = lining.node_tree.nodes['Principled BSDF']; lb.inputs['Base Color'].default_value = (0.006, 0.006, 0.007, 1)
lb.inputs['Roughness'].default_value = 0.9; lining.use_backface_culling = False
lining.diffuse_color = (0.02, 0.02, 0.022, 1)
bag_bm = bmesh.new(); bdl = bag_bm.verts.layers.deform.verify()
bag_groups = {}
frames_out = {}
for side, F in FR.items():
    NU, NV = 12, 16
    us = [(-L / 2 - 0.02) + (L + 0.04) * i / NU for i in range(NU + 1)]
    vs_in = [-0.04, -0.02, 0.0] + [0.008 + (D - 0.008) * (j / NV) ** 1.15 for j in range(NV + 1)]
    def pt(u, v, depth, clamp=False):
        p = F['c'] + F['t'] * u + F['s'] * v
        if v < 0: p = F['c'] + F['t'] * u + F['w'] * v * 1.0   # behind the slit: straight back across the opening
        q, nrm = surf(p); nrm = nrm if nrm.dot(F['n']) > 0 else -nrm
        if clamp:   # near the mouth keep the lining in front of the suit so the slit never shows trousers
            lim = max(DO + 0.002, suit_gap(q, nrm) - 0.004)
            k = smoothstep(0.05, 0.09, v)
            depth = min(depth, lim) * (1 - k) + depth * k
        return q - nrm * depth
    def g(u, v):
        gu = max(0.0, math.cos(math.pi * u / (L + 0.04))) ** 0.6
        gv = smoothstep(-0.04, 0.02, v) * (1 - smoothstep(D * 0.55, D, v))
        return gu * gv
    inner = [[None] * len(vs_in) for _ in us]; outer = [[None] * len(vs_in) for _ in us]
    for i, u in enumerate(us):
        for j, v in enumerate(vs_in):
            gg = g(u, v)
            edge = (i in (0, NU)) or j == len(vs_in) - 1
            inner[i][j] = bag_bm.verts.new(pt(u, v, DO + TK * gg, clamp=True))
            if v >= 0.008:
                outer[i][j] = inner[i][j] if edge else bag_bm.verts.new(pt(u, v, DO))
    for i in range(NU):
        for j in range(len(vs_in) - 1):
            bag_bm.faces.new((inner[i][j], inner[i + 1][j], inner[i + 1][j + 1], inner[i][j + 1]))
            if outer[i][j] is not None and outer[i][j + 1] is not None:
                bag_bm.faces.new((outer[i][j], outer[i][j + 1], outer[i + 1][j + 1], outer[i + 1][j]))
    # pocket frame for the hand IK: slot centre just inside the mouth, axes in rest (armature) space
    P0 = pt(0.0, 0.025, DO + TK * 0.65)
    q_, n_ = surf(F['c']); print("GAP", side, "coat->suit at mouth %.4f" % suit_gap(q_, n_ if n_.dot(F['n']) > 0 else -n_),
          "at bag centre %.4f" % suit_gap(*surf(F['c'] + F['s'] * 0.09)))
    frames_out[side] = dict(slot_mouth=list(P0), c=list(F['c']), n=list(F['n']), t=list(F['t']), s=list(F['s']), w=list(F['w']),
                            up=list(F['up']), fwd=list(F['fwd']), weights=sample_weights(P0),
                            weights_s=sample_weights(P0 + F['s'] * 0.1), weights_t=sample_weights(P0 + F['t'] * 0.1),
                            slit=dict(L=L, W=W, slant_deg=math.degrees(SLANT), z=Z0, ray_angle_deg=F['theta'], normal_angle_deg=round(F['nang'], 1)),
                            bag=dict(depth=D, slot=TK, outer_depth=DO, axis_down_deg=math.degrees(BAG_DOWN)))
bmesh.ops.remove_doubles(bag_bm, verts=bag_bm.verts[:], dist=1e-5)
bmesh.ops.recalc_face_normals(bag_bm, faces=bag_bm.faces[:])
for v in bag_bm.verts:
    for b, x in sample_weights(v.co).items():
        if b not in bag_groups: bag_groups[b] = len(bag_groups)
        v[bdl][bag_groups[b]] = x
me = bpy.data.meshes.new('CoatPocketBags'); bag_bm.to_mesh(me); bag_bm.free()
bag = bpy.data.objects.new('CoatPocketBags', me); coat.users_collection[0].objects.link(bag)
for b, idx in sorted(bag_groups.items(), key=lambda kv: kv[1]): bag.vertex_groups.new(name=b)
me.materials.append(lining)
for p in me.polygons: p.use_smooth = True
bag.parent = rig; bag.matrix_parent_inverse = rig.matrix_world.inverted()
am = bag.modifiers.new('Armature', 'ARMATURE'); am.object = rig
sm = bag.modifiers.new('Subdivision', 'SUBSURF'); sm.levels = 1; sm.render_levels = 1
tree = None; tbm.free()

json.dump(frames_out, open(FRAMES, 'w'), indent=1)
print("BAG verts", len(me.vertices), "faces", len(me.polygons))
print("FRAMES", json.dumps({k: dict(mouth=[round(x, 3) for x in v['slot_mouth']], w=v['weights']) for k, v in frames_out.items()}))
bpy.ops.wm.save_as_mainfile(filepath=OUT, copy=False)
print("SAVED", OUT)
