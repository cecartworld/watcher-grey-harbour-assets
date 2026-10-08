"""
Retarget a CMU mocap BVH walk (cgspeed/Hahne BVH conversion) onto the Watcher's MPFB
game_engine rig, with world-space rotation-delta retargeting, root-motion scaling by leg length,
analytic 2-bone leg IK for foot locking / ground contact, and coat skirt re-weighting.

Run:
  blender -b watcher-mpfb.blend -P retarget_walk.py -- <bvh> <src_start> <n_frames> <out.blend>
Output: character with an action 'Watcher_Walk' (root motion on pelvis), studio objects removed.
"""
import bpy, sys, math, json
import numpy as np
from mathutils import Vector, Matrix, Quaternion

argv = sys.argv[sys.argv.index('--') + 1:]
BVH, SRC_START, NF, OUT = argv[0], int(argv[1]), int(argv[2]), argv[3]
STEP = 5                     # 120 fps mocap -> 24 fps
GROUND_Z = 0.0               # deck surface in character space (pier offset applied later by object placement)
ARM_MIN_ABDUCT = math.radians(13)   # keep upper arms at least this far from hanging straight down (coat sleeves vs torso shell)
ARM_SWING_SCALE = 0.85       # scale forward/back arm swing (keeps coat shoulders calm)
HEAD_PITCH = math.radians(12)       # held head pitch (top of head tipped forward = looking slightly down); eyes still read from a low camera
SPINE_UNBEND = 0.5          # take back some of the source slump (fraction of spine flexion removed)

sc = bpy.context.scene
rig = bpy.data.objects['Human.rig']
# ---------------------------------------------------------------- remove studio
for n in ('Cyclorama', 'KeyLight', 'Camera'):
    o = bpy.data.objects.get(n)
    if o: bpy.data.objects.remove(o, do_unlink=True)

# ---------------------------------------------------------------- import BVH
bpy.ops.import_anim.bvh(filepath=BVH, global_scale=1.0, frame_start=1, use_fps_scale=False,
                        rotate_mode='NATIVE', axis_forward='-Z', axis_up='Y')
src = bpy.context.object
src.name = 'SRC_BVH'

MAP = {  # target : source
    'pelvis': 'Hips', 'spine_01': 'LowerBack', 'spine_02': 'Spine', 'spine_03': 'Spine1',
    'neck_01': 'Neck', 'head': 'Head',
    'clavicle_l': 'LeftShoulder', 'upperarm_l': 'LeftArm', 'lowerarm_l': 'LeftForeArm', 'hand_l': 'LeftHand',
    'clavicle_r': 'RightShoulder', 'upperarm_r': 'RightArm', 'lowerarm_r': 'RightForeArm', 'hand_r': 'RightHand',
    'thigh_l': 'LeftUpLeg', 'calf_l': 'LeftLeg', 'foot_l': 'LeftFoot', 'ball_l': 'LeftToeBase',
    'thigh_r': 'RightUpLeg', 'calf_r': 'RightLeg', 'foot_r': 'RightFoot', 'ball_r': 'RightToeBase',
}
# direction "tip" joints for the source bones (bone head -> this joint's head)
SRC_TIP = {'Hips': None, 'LowerBack': 'Spine', 'Spine': 'Spine1', 'Spine1': 'Neck', 'Neck': 'Neck1', 'Head': None,
           'LeftShoulder': 'LeftArm', 'LeftArm': 'LeftForeArm', 'LeftForeArm': 'LeftHand', 'LeftHand': 'LeftFingerBase*',
           'RightShoulder': 'RightArm', 'RightArm': 'RightForeArm', 'RightForeArm': 'RightHand', 'RightHand': 'RightFingerBase*',
           'LeftUpLeg': 'LeftLeg', 'LeftLeg': 'LeftFoot', 'LeftFoot': 'LeftToeBase', 'LeftToeBase': '*',
           'RightUpLeg': 'RightLeg', 'RightLeg': 'RightFoot', 'RightFoot': 'RightToeBase', 'RightToeBase': '*'}

def src_state(frame):
    sc.frame_set(frame)
    R, P, D = {}, {}, {}
    for pb in src.pose.bones:
        M = src.matrix_world @ pb.matrix
        R[pb.name] = M.to_quaternion(); P[pb.name] = M.to_translation()
    for pb in src.pose.bones:
        t = SRC_TIP.get(pb.name)
        if t is None: D[pb.name] = None
        elif t == '*': D[pb.name] = (src.matrix_world @ pb.tail) - P[pb.name]
        elif t.endswith('*'):   # hand -> finger base (the BVH finger base shares the wrist position, so use its tail)
            j = t[:-1]
            D[pb.name] = P[j] - P[pb.name] if (P[j] - P[pb.name]).length > 1e-4 else (src.matrix_world @ src.pose.bones[j].tail) - P[pb.name]
        else: D[pb.name] = P[t] - P[pb.name]
    return R, P, D

# ---------------------------------------------------------------- target rest data
bones = rig.data.bones
order = sorted(bones, key=lambda b: len(b.parent_recursive))
REST = {b.name: b.matrix_local.copy() for b in bones}
REL = {b.name: (REST[b.parent.name].inverted() @ REST[b.name]) if b.parent else REST[b.name] for b in bones}
def tgt_dir(n):
    b = bones[n]
    if n.startswith('hand_'):
        return bones['middle_01_' + n[-1]].head_local - b.head_local
    return b.tail_local - b.head_local
RREST = {n: REST[n].to_quaternion() for n in REST}
BASIS0 = {pb.name: pb.matrix_basis.to_quaternion() for pb in rig.pose.bones}   # keeps the relaxed finger curl from the build

# ---------------------------------------------------------------- reference (T-pose, frame 1)
R0, P0, D0 = src_state(1)
lr = P0['LeftUpLeg'] - P0['RightUpLeg']; fwd = lr.cross(Vector((0, 0, 1))); fwd.z = 0; fwd.normalize()
R_face = Vector((0, -1, 0)).rotation_difference(fwd).inverted()   # yaw that turns the source T-pose to face -Y
REF = {}
for t, s in MAP.items():
    q = R_face @ R0[s]
    if D0[s] is not None and t not in ('pelvis',):
        d = (R_face @ D0[s]).normalized()
        q = d.rotation_difference(tgt_dir(t).normalized()) @ q
    REF[t] = q
src_leg = (P0['LeftLeg'] - P0['LeftUpLeg']).length + (P0['LeftFoot'] - P0['LeftLeg']).length
tgt_leg = bones['thigh_l'].length + bones['calf_l'].length
S = tgt_leg / src_leg
print("RETARGET scale m/unit %.4f  R_face %s" % (S, tuple(round(v, 3) for v in R_face.to_euler())))

# travel direction of the chosen window -> heading correction W (walk toward -Y in character space)
_, Pa, _ = src_state(SRC_START); _, Pb, _ = src_state(SRC_START + STEP * (NF - 1))
trav = (Pb['Hips'] - Pa['Hips']); trav.z = 0
W = trav.normalized().rotation_difference(Vector((0, -1, 0)))
W = Quaternion((0, 0, 1), W.to_euler().z)   # yaw only
print("RETARGET travel %.2f units, heading fix %.1f deg" % (trav.length, math.degrees(W.to_euler().z)))
origin = Pa['Hips'].copy(); origin.z = 0

# ---------------------------------------------------------------- per-frame world rotations + pelvis position
def swing_twist_limit_arm(side, Rw, Rp):
    """Clamp upper-arm adduction and scale fwd/back swing, working on the world direction."""
    n = 'upperarm_' + side
    d = Rw[n] @ (RREST[n].inverted() @ tgt_dir(n).normalized())
    # body frame from the pelvis/spine_03 world rotation
    Rb = Rw['spine_03']
    fwd_b = Rb @ (RREST['spine_03'].inverted() @ Vector((0, -1, 0)))
    up_b = Rb @ (RREST['spine_03'].inverted() @ Vector((0, 0, 1)))
    lat = fwd_b.cross(up_b).normalized() * (-1 if side == 'l' else 1)   # points outward for this side
    # decompose d: down/fwd/lateral
    dn = d.dot(-up_b); fw = d.dot(fwd_b); la = d.dot(lat)
    fw *= ARM_SWING_SCALE
    ang = math.atan2(la, max(dn, 1e-4))
    if ang < ARM_MIN_ABDUCT:
        la = math.tan(ARM_MIN_ABDUCT) * math.sqrt(dn * dn)
    nd = (-up_b * dn + fwd_b * fw + lat * la).normalized()
    q = d.rotation_difference(nd)
    # rotate the whole arm chain (upperarm, lowerarm, hand) by q in world space about the shoulder
    for b in ('upperarm_', 'lowerarm_', 'hand_'):
        Rw[b + side] = q @ Rw[b + side]

frames = []
for f in range(NF):
    Rs, Ps, _ = src_state(SRC_START + STEP * f)
    Rw = {}
    for t, s in MAP.items():
        Dlt = (R_face @ Rs[s]) @ REF[t].inverted()
        Rw[t] = W @ Dlt @ RREST[t]
    # posture tweaks
    for n, k in (('spine_01', SPINE_UNBEND), ('spine_02', SPINE_UNBEND), ('spine_03', SPINE_UNBEND)):
        pn = bones[n].parent.name
        loc = (Rw[pn] @ REL[n].to_quaternion()).inverted() @ Rw[n]
        Rw[n] = Rw[pn] @ REL[n].to_quaternion() @ Quaternion().slerp(loc, 1 - k)
    for side in 'lr':
        swing_twist_limit_arm(side, Rw, None)
    ppos = W @ ((Ps['Hips'] - origin) * S)
    frames.append((Rw, ppos))

# ---------------------------------------------------------------- head/neck stabilisation
# 91_14 looks at the floor (~70 deg) for most of the take and lifts the head near the end. Re-aim the
# head to a steady "looking ahead and a little down" pitch, keeping 25 % of the mocap's own nodding.
def pitch_of(Rw, n):
    d = Rw[n] @ (RREST[n].inverted() @ tgt_dir(n).normalized())
    return math.atan2(-d.y, d.z)       # + = top of the bone tipped forward (toward -y, the walk direction)
hp = np.array([pitch_of(Rw, 'head') for Rw, _ in frames]); hp_mean = hp.mean()
rest_p = {n: pitch_of(RREST, n) for n in ('spine_03', 'neck_01', 'head')}
print('RETARGET rest pitches', {k: round(math.degrees(v), 1) for k, v in rest_p.items()})
for (Rw, _), p_ in zip(frames, hp):
    want_h = HEAD_PITCH + 0.25 * (p_ - hp_mean)
    # neck keeps its rest offset (MPFB neck is tipped ~18 deg forward at rest) and splits the torso/head change
    want_n = rest_p['neck_01'] + 0.5 * (pitch_of(Rw, 'spine_03') - rest_p['spine_03']) + 0.5 * (want_h - rest_p['head'])
    Rw['neck_01'] = Quaternion((1, 0, 0), want_n - pitch_of(Rw, 'neck_01')) @ Rw['neck_01']
    Rw['head'] = Quaternion((1, 0, 0), want_h - pitch_of(Rw, 'head')) @ Rw['head']
# damp the mocap head/neck side-tilt (roll) so the chin doesn't dip into the high stand collar
def roll_of(Rw, n):
    x = Rw[n] @ (RREST[n].inverted() @ Vector((1, 0, 0)))
    return math.atan2(-x.z, x.x)       # rotation about +y that produced this tilt
rolls = []
for Rw, _ in frames:
    for n, k in (('neck_01', 0.6), ('head', 0.75)):
        r = roll_of(Rw, n) - roll_of(Rw, 'spine_03') * 0.5
        rolls.append(math.degrees(r))
        Rw[n] = Quaternion((0, 1, 0), -k * r) @ Rw[n]
print("RETARGET head/neck roll before damping: %.1f..%.1f deg" % (min(rolls), max(rolls)))
print("RETARGET head pitch src-mapped mean %.1f deg (range %.1f..%.1f) -> held near %.1f" % (
    math.degrees(hp_mean), math.degrees(hp.min()), math.degrees(hp.max()), math.degrees(HEAD_PITCH)))

# ---------------------------------------------------------------- FK helpers
def fk(Rw, ppos):
    """World (armature-space) rotation + head position for every bone."""
    RW, PW = {}, {}
    for b in order:
        n = b.name
        if b.parent is None:
            RW[n] = RREST[n]; PW[n] = REST[n].to_translation(); continue
        p = b.parent.name
        if n == 'pelvis': PW[n] = ppos.copy()
        else: PW[n] = PW[p] + RW[p] @ REL[n].to_translation()
        RW[n] = Rw[n] if n in Rw else RW[p] @ REL[n].to_quaternion() @ BASIS0[n]
    return RW, PW

# sole contact points in rest (from the boot mesh): heel under the ankle, toe near the tip
SOLE_Z = -0.028
def sole_points(RW, PW, side):
    fh = bones['foot_' + side].head_local; bh = bones['ball_' + side].head_local
    heel_r = Vector((fh.x, 0.03, SOLE_Z)); toe_r = Vector((bh.x, -0.17, SOLE_Z))
    Mf = Matrix.Translation(PW['foot_' + side]) @ RW['foot_' + side].to_matrix().to_4x4() @ REST['foot_' + side].inverted()
    Mb = Matrix.Translation(PW['ball_' + side]) @ RW['ball_' + side].to_matrix().to_4x4() @ REST['ball_' + side].inverted()
    return Mf @ heel_r, Mb @ toe_r

# ---------------------------------------------------------------- ground height: put the planted soles on the deck
raw = [fk(Rw, pp) for Rw, pp in frames]
lows = []
for RW, PW in raw:
    lows.append(min(min(p.z for p in sole_points(RW, PW, s)) for s in 'lr'))
lows = np.array(lows)
dz = GROUND_Z - np.percentile(lows, 20)
print("RETARGET ground shift %.3f  (lowest-sole range %.3f..%.3f)" % (dz, lows.min(), lows.max()))
frames = [(Rw, pp + Vector((0, 0, dz))) for Rw, pp in frames]
raw = [fk(Rw, pp) for Rw, pp in frames]

# ---------------------------------------------------------------- contact detection + locking
def contacts(side, which):
    pts = np.array([list(sole_points(RW, PW, side)[which]) for RW, PW in raw])
    vel = np.zeros(len(pts)); vel[1:] = np.linalg.norm(np.diff(pts[:, :2], axis=0), axis=1) * 24
    vel[0] = vel[1]
    c = (pts[:, 2] < GROUND_Z + 0.035) & (vel < 0.35)
    # remove 1-frame blips
    c2 = c.copy()
    for i in range(1, len(c) - 1):
        if c[i] and not c[i - 1] and not c[i + 1]: c2[i] = False
    return pts, c2, vel

def run_locks(pts, c):
    target = pts.copy(); w = np.zeros(len(pts))
    i = 0
    while i < len(c):
        if c[i]:
            j = i
            while j + 1 < len(c) and c[j + 1]: j += 1
            anchor = pts[i, :2]     # pin where the contact starts
            for k in range(i, j + 1):
                target[k, :2] = anchor; target[k, 2] = GROUND_Z; w[k] = 1.0
            # soft edges
            for e, k in ((1, i - 1), (1, j + 1)):
                if 0 <= k < len(c) and w[k] < 0.5:
                    target[k, :2] = anchor; target[k, 2] = max(pts[k, 2], GROUND_Z); w[k] = 0.5
            i = j + 1
        else: i += 1
    return target, w

stats = {}
corr = {}
for side in 'lr':
    ph, ch, vh = contacts(side, 0); pt, ct, vt = contacts(side, 1)
    th, wh = run_locks(ph, ch); tt, wt = run_locks(pt, ct)
    dl = np.zeros((NF, 3))
    for k in range(NF):
        ds = []; ws = []
        if wh[k] > 0: ds.append((th[k] - ph[k])); ws.append(wh[k])
        if wt[k] > 0: ds.append((tt[k] - pt[k])); ws.append(wt[k])
        if ds:
            d = sum(np.array(x) * y for x, y in zip(ds, ws)) / sum(ws)
            dl[k] = d * min(1.0, max(ws))
        # never below the deck
        lowz = min(ph[k, 2], pt[k, 2]) + dl[k, 2]
        if lowz < GROUND_Z: dl[k, 2] += GROUND_Z - lowz
    # smooth the correction a little (3-tap) to avoid pops
    dls = dl.copy()
    for k in range(1, NF - 1): dls[k] = 0.25 * dl[k - 1] + 0.5 * dl[k] + 0.25 * dl[k + 1]
    corr[side] = dls
    stats[side] = dict(heel_contact_frames=int(ch.sum()), toe_contact_frames=int(ct.sum()),
                       mean_abs_corr=float(np.abs(dls[:, :2]).mean()), max_corr=float(np.abs(dls).max()))
print("RETARGET contact stats", json.dumps(stats))

def leg_ik(RW, PW, side, delta):
    """Move the ankle by delta (world) with analytic 2-bone IK; keep the foot's world rotation."""
    th, ca, fo = 'thigh_' + side, 'calf_' + side, 'foot_' + side
    H, K, A = PW[th], PW[ca], PW[fo]
    L1 = (K - H).length; L2 = (A - K).length
    At = A + delta
    d = At - H; dl_ = d.length
    maxl = (L1 + L2) * 0.9995
    if dl_ > maxl: d = d * (maxl / dl_); dl_ = maxl; At = H + d
    a = (L1 * L1 - L2 * L2 + dl_ * dl_) / (2 * dl_); h = math.sqrt(max(L1 * L1 - a * a, 0))
    dn = d.normalized()
    bend = (K - H) - dn * (K - H).dot(dn)
    if bend.length < 1e-6: bend = RW[th] @ Vector((0, 0, -1))  # fallback
    bend.normalize()
    Kt = H + dn * a + bend * h
    q1 = (K - H).rotation_difference(Kt - H)
    RW[th] = q1 @ RW[th]
    ca_dir = q1 @ (A - K)
    q2 = ca_dir.rotation_difference(At - Kt)
    RW[ca] = q2 @ q1 @ RW[ca]
    return RW

# ---------------------------------------------------------------- coat skirt re-weighting
# The coat's k-NN weights make the skirt follow each thigh/calf separately, so the panel between the
# legs tears open in a walk. Below the crotch: calf -> thigh, left/right thigh mixed smoothly across the
# centre line (skirt behaviour), 12 % pelvis damping. Blended in over the hip zone.
def smoothstep(e0, e1, x):
    t = min(max((x - e0) / (e1 - e0), 0.0), 1.0); return t * t * (3 - 2 * t)
CROTCH_Z = bones['thigh_l'].head_local.z - 0.06
def reweight_skirt(ob):
    vg = {g.name: g for g in ob.vertex_groups}
    for n in ('pelvis', 'thigh_l', 'thigh_r', 'calf_l', 'calf_r'):
        if n not in vg: vg[n] = ob.vertex_groups.new(name=n)
    gi = {g.index: g.name for g in ob.vertex_groups}
    changed = 0
    for v in ob.data.vertices:
        co = ob.matrix_world @ v.co
        blend = 1.0 - smoothstep(CROTCH_Z - 0.02, CROTCH_Z + 0.10, co.z)
        if blend <= 0: continue
        w = {gi[g.group]: g.weight for g in v.groups}
        legs = sum(w.get(n, 0) for n in ('thigh_l', 'thigh_r', 'calf_l', 'calf_r'))
        if legs < 1e-4: continue
        other = {k: x for k, x in w.items() if k not in ('thigh_l', 'thigh_r', 'calf_l', 'calf_r')}
        tot = legs + sum(other.values())
        # new leg distribution
        tL = smoothstep(-0.09, 0.09, co.x)
        leg_new = legs * 0.88
        nw = {k: x for k, x in other.items()}
        nw['pelvis'] = nw.get('pelvis', 0) + legs * 0.12
        nw['thigh_l'] = leg_new * tL; nw['thigh_r'] = leg_new * (1 - tL)
        nw['calf_l'] = 0.0; nw['calf_r'] = 0.0
        # blend with original
        final = {}
        for k in set(w) | set(nw):
            final[k] = (1 - blend) * w.get(k, 0) + blend * nw.get(k, 0)
        s_ = sum(final.values())
        for k, x in final.items():
            if k not in vg: vg[k] = ob.vertex_groups.new(name=k)
            if x / s_ > 1e-4: vg[k].add([v.index], x / s_, 'REPLACE')
            else: vg[k].remove([v.index])
        changed += 1
    print("RETARGET coat skirt reweighted", ob.name, changed)
for n in ('Coat', 'CoatButtonsFlaps'):
    if n in bpy.data.objects: reweight_skirt(bpy.data.objects[n])

# ---------------------------------------------------------------- write the action
if rig.animation_data is None: rig.animation_data_create()
act = bpy.data.actions.new('Watcher_Walk'); rig.animation_data.action = act
for pb in rig.pose.bones: pb.rotation_mode = 'QUATERNION'
prevq = {}
for f in range(NF):
    Rw, pp = frames[f]
    RW, PW = fk(Rw, pp)
    for side in 'lr':
        d = Vector(corr[side][f])
        if d.length > 1e-5: RW = leg_ik(RW, PW, side, d)
    for b in order:
        n = b.name; pb = rig.pose.bones[n]
        if b.parent is None: continue
        p = b.parent.name
        if n == 'pelvis':
            Mp = REST['Root']  # Root has identity basis
            Md = Matrix.Translation(PW[n]) @ RW[n].to_matrix().to_4x4()
            B = REL[n].inverted() @ Mp.inverted() @ Md
            pb.location = B.to_translation(); q = B.to_quaternion()
            pb.keyframe_insert('location', frame=f + 1, group=n)
        else:
            q = REL[n].to_quaternion().inverted() @ RW[p].inverted() @ RW[n]
        if n in prevq and prevq[n].dot(q) < 0: q.negate()
        prevq[n] = q
        pb.rotation_quaternion = q
        if n in Rw or n in ('pelvis',) or n.startswith(('thigh', 'calf')) or f in (0, NF - 1):
            pb.keyframe_insert('rotation_quaternion', frame=f + 1, group=n)
sc.frame_start = 1; sc.frame_end = NF; sc.render.fps = 24
# remove source armature
bpy.data.objects.remove(src, do_unlink=True)

# ---------------------------------------------------------------- measure residual foot slide on the final action
def measure():
    res = {}
    for side in 'lr':
        pts = []
        for f in range(1, NF + 1):
            sc.frame_set(f)
            RW = {pb.name: (rig.matrix_world @ pb.matrix).to_quaternion() for pb in rig.pose.bones}
            PW = {pb.name: (rig.matrix_world @ pb.matrix).to_translation() for pb in rig.pose.bones}
            pts.append([list(p) for p in sole_points(RW, PW, side)])
        pts = np.array(pts)  # NF x 2 x 3
        low = pts[:, :, 2].min(1)
        planted = low < GROUND_Z + 0.01
        # slide of the lowest point while planted
        slide = 0.0; n = 0
        for k in range(1, NF):
            if planted[k] and planted[k - 1]:
                i = int(np.argmin(pts[k, :, 2]))
                slide += np.linalg.norm(pts[k, i, :2] - pts[k - 1, i, :2]); n += 1
        res[side] = dict(planted_frames=int(planted.sum()), mean_slide_mm_per_frame=round(1000 * slide / max(n, 1), 2),
                         min_sole_z_mm=round(1000 * float(low.min()), 1))
    return res
print("RETARGET final foot check", json.dumps(measure()))
sc.frame_set(1)
bpy.ops.wm.save_as_mainfile(filepath=OUT)
print("RETARGET saved", OUT)
