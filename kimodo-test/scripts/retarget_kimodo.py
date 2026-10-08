"""
Retarget NVIDIA Kimodo (Kimodo-SOMA-RP) motions onto the Watcher's MPFB game_engine rig (Human.rig),
30 -> 24 fps. Variant of unimate-plan/scripts/retarget_unimate.py (same world-space rotation-delta retarget,
leg-length root scaling, ground snap, foot-contact locking with analytic 2-bone leg IK, upper-arm
abduction/swing limits, head roll damping, coat skirt re-weighting) so the comparison with UniMate is fair.

Source = Kimodo NPZ (posed_joints [T,77,3], global_rot_mats [T,77,3,3], root_positions [T,3]; SOMA 77-joint
skeleton, Y-up, metres, facing +Z, rest = T-pose with identity global rotations). No import step: the
SOMA rest pose is recovered from the NPZ itself (offset_j = G_parent^T (P_j - P_parent), constant to 1e-6).
Kimodo frame -> Blender frame: (x, y, z) -> (x, -z, y), so the character faces -Y like the Watcher.

Joint map (target <- SOMA77; direction tip in brackets):
  pelvis<-Hips | spine_01<-Spine1[Spine2] | spine_02<-Spine2[Chest] | spine_03<-Chest[Neck1]
  neck_01<-Neck2[Head] (global rot = Neck1+Neck2 combined) | head<-Head[HeadEnd]
  clavicle<-Shoulder[Arm] | upperarm<-Arm[ForeArm] | lowerarm<-ForeArm[Hand] | hand<-Hand[HandMiddle1]
  thigh<-Leg[Shin] | calf<-Shin[Foot] | foot<-Foot[ToeBase] | ball<-ToeBase[ToeEnd]
  Fingers: not mapped (Kimodo fingers are a fixed relaxed pose); the Watcher keeps the build's finger curl.
  Unused: HeadEnd, Jaw, Eyes, Neck1 (folded into Neck2), finger chains, ToeEnd.

Run: blender -b 3d-mpfb/watcher-mpfb.blend -P retarget_kimodo.py -- <out.blend> <report.json> <motion.npz> [...]
Output: actions 'Watcher_Kimodo_<stem>' (fake user) on Human.rig in one .blend.
"""
import bpy, sys, math, json, os
import numpy as np
from mathutils import Vector, Matrix, Quaternion

argv = sys.argv[sys.argv.index('--') + 1:]
OUT, REPORT, GLBS = argv[0], argv[1], argv[2:]   # GLBS = Kimodo NPZ files
SRC_FPS, DST_FPS = 30.0, 24.0
GROUND_Z = 0.0
ARM_MIN_ABDUCT = math.radians(13)
ARM_SWING_SCALE = 0.85
HEAD_PITCH = math.radians(12)   # pull-to target for the head pitch
HEAD_KEEP = 0.6                 # fraction of the generated head pitch (relative to HEAD_PITCH) that is kept
SPINE_UNBEND = 0.3              # same as the UniMate run, for a like-for-like comparison
USE_KIMODO_CONTACTS = True     # drive foot locking from Kimodo's foot_contacts labels (UniMate had none)
TRAVEL_HEADING_MIN = 0.5        # m of root travel above which the travel direction defines the heading

sc = bpy.context.scene
rig = bpy.data.objects['Human.rig']
for n in ('Cyclorama', 'KeyLight', 'Camera'):
    o = bpy.data.objects.get(n)
    if o: bpy.data.objects.remove(o, do_unlink=True)

CORE = ['pelvis', 'spine_01', 'spine_02', 'spine_03', 'neck_01', 'head',
        'clavicle_l', 'upperarm_l', 'lowerarm_l', 'hand_l', 'clavicle_r', 'upperarm_r', 'lowerarm_r', 'hand_r',
        'thigh_l', 'calf_l', 'foot_l', 'ball_l', 'thigh_r', 'calf_r', 'foot_r', 'ball_r']
SOMA = ['Hips','Spine1','Spine2','Chest','Neck1','Neck2','Head','HeadEnd','Jaw','LeftEye','RightEye',
        'LeftShoulder','LeftArm','LeftForeArm','LeftHand'] + ['LeftHand%s%s' % (f, i) for f, n in (('Thumb', 3), ('Index', 4), ('Middle', 4), ('Ring', 4), ('Pinky', 4)) for i in list(range(1, n + 1)) + ['End']] + \
       ['RightShoulder','RightArm','RightForeArm','RightHand'] + ['RightHand%s%s' % (f, i) for f, n in (('Thumb', 3), ('Index', 4), ('Middle', 4), ('Ring', 4), ('Pinky', 4)) for i in list(range(1, n + 1)) + ['End']] + \
       ['LeftLeg','LeftShin','LeftFoot','LeftToeBase','LeftToeEnd','RightLeg','RightShin','RightFoot','RightToeBase','RightToeEnd']
assert len(SOMA) == 77, len(SOMA)
SI = {n: i for i, n in enumerate(SOMA)}
MAP = {'pelvis': 'Hips', 'spine_01': 'Spine1', 'spine_02': 'Spine2', 'spine_03': 'Chest', 'neck_01': 'Neck2', 'head': 'Head'}
SRC_TIP = {'Hips': None, 'Spine1': 'Spine2', 'Spine2': 'Chest', 'Chest': 'Neck1', 'Neck2': 'Head', 'Head': 'HeadEnd'}
for s, S_ in (('l', 'Left'), ('r', 'Right')):
    MAP.update({'clavicle_' + s: S_ + 'Shoulder', 'upperarm_' + s: S_ + 'Arm', 'lowerarm_' + s: S_ + 'ForeArm', 'hand_' + s: S_ + 'Hand',
                'thigh_' + s: S_ + 'Leg', 'calf_' + s: S_ + 'Shin', 'foot_' + s: S_ + 'Foot', 'ball_' + s: S_ + 'ToeBase'})
    SRC_TIP.update({S_ + 'Shoulder': S_ + 'Arm', S_ + 'Arm': S_ + 'ForeArm', S_ + 'ForeArm': S_ + 'Hand', S_ + 'Hand': S_ + 'HandMiddle1',
                    S_ + 'Leg': S_ + 'Shin', S_ + 'Shin': S_ + 'Foot', S_ + 'Foot': S_ + 'ToeBase', S_ + 'ToeBase': S_ + 'ToeEnd'})
PARENT = {}
for n in SOMA:
    if n == 'Hips': PARENT[n] = None
    elif n in ('Spine1',): PARENT[n] = 'Hips'
    elif n == 'Spine2': PARENT[n] = 'Spine1'
    elif n == 'Chest': PARENT[n] = 'Spine2'
    elif n == 'Neck1': PARENT[n] = 'Chest'
    elif n == 'Neck2': PARENT[n] = 'Neck1'
    elif n == 'Head': PARENT[n] = 'Neck2'
    elif n in ('HeadEnd', 'Jaw', 'LeftEye', 'RightEye'): PARENT[n] = 'Head'
    elif n.endswith('Shoulder'): PARENT[n] = 'Chest'
    elif n.endswith('ForeArm'): PARENT[n] = n.replace('ForeArm', 'Arm')
    elif n.endswith('Arm'): PARENT[n] = n.replace('Arm', 'Shoulder')
    elif n in ('LeftHand', 'RightHand'): PARENT[n] = n.replace('Hand', 'ForeArm')
    elif 'Hand' in n:
        side = 'Left' if n.startswith('Left') else 'Right'; rest_ = n[len(side) + 4:]
        fing = rest_.rstrip('0123456789').replace('End', ''); idx = rest_[len(fing):]
        if idx == '1': PARENT[n] = side + 'Hand'
        elif idx == 'End':
            last = 3 if fing == 'Thumb' else 4; PARENT[n] = side + 'Hand' + fing + str(last)
        else: PARENT[n] = side + 'Hand' + fing + str(int(idx) - 1)
    elif n.endswith('Leg'): PARENT[n] = 'Hips'
    elif n.endswith('Shin'): PARENT[n] = n.replace('Shin', 'Leg')
    elif n.endswith('Foot'): PARENT[n] = n.replace('Foot', 'Shin')
    elif n.endswith('ToeBase'): PARENT[n] = n.replace('ToeBase', 'Foot')
    elif n.endswith('ToeEnd'): PARENT[n] = n.replace('ToeEnd', 'ToeBase')
C3 = Matrix(((1, 0, 0), (0, 0, -1), (0, 1, 0)))   # Kimodo (Y-up, +Z fwd) -> Blender (Z-up, -Y fwd)
C3i = C3.transposed()

# ---------------------------------------------------------------- target rest data (shared)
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
if rig.animation_data and rig.animation_data.action:
    rig.animation_data.action = None
for pb in rig.pose.bones:
    pb.location = (0, 0, 0)
BASIS0 = {pb.name: pb.matrix_basis.to_quaternion() for pb in rig.pose.bones}   # keeps the build's finger curl
tgt_leg = bones['thigh_l'].length + bones['calf_l'].length

def yaw_to_negY(fwd):
    """Yaw quaternion (about +Z) that turns the horizontal part of fwd to -Y."""
    if Vector((fwd.x, fwd.y)).length < 1e-6: return Quaternion()
    return Quaternion((0, 0, 1), -math.pi / 2 - math.atan2(fwd.y, fwd.x))

# ---------------------------------------------------------------- coat skirt re-weighting (once)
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
        tL = smoothstep(-0.09, 0.09, co.x)
        leg_new = legs * 0.88
        nw = dict(other)
        nw['pelvis'] = nw.get('pelvis', 0) + legs * 0.12
        nw['thigh_l'] = leg_new * tL; nw['thigh_r'] = leg_new * (1 - tL)
        nw['calf_l'] = 0.0; nw['calf_r'] = 0.0
        final = {k: (1 - blend) * w.get(k, 0) + blend * nw.get(k, 0) for k in set(w) | set(nw)}
        s_ = sum(final.values())
        for k, x in final.items():
            if k not in vg: vg[k] = ob.vertex_groups.new(name=k)
            if x / s_ > 1e-4: vg[k].add([v.index], x / s_, 'REPLACE')
            else: vg[k].remove([v.index])
        changed += 1
    print("RETARGET coat skirt reweighted", ob.name, changed)
for n in ('Coat', 'CoatButtonsFlaps'):
    if n in bpy.data.objects: reweight_skirt(bpy.data.objects[n])

# ---------------------------------------------------------------- per-motion retarget
def load_npz(path):
    d = np.load(path)
    global FC
    FC = d['foot_contacts'].astype(bool) if 'foot_contacts' in d.files else None   # [T,6]: L heel,toe,toe-end, R heel,toe,toe-end
    P = d['posed_joints'].astype(np.float64); G = d['global_rot_mats'].astype(np.float64)
    assert P.shape[1] == 77, P.shape
    # recover the SOMA rest offsets from the data (rest = identity global rotations)
    rest = np.zeros((77, 3)); spread = 0.0
    for n in SOMA[1:]:
        j, p = SI[n], SI[PARENT[n]]
        o = np.einsum('fji,fj->fi', G[:, p], P[:, j] - P[:, p]); spread = max(spread, float(o.std(0).max()))
        rest[j] = rest[p] + o.mean(0)
    return P, G, rest, spread

def retarget(path):
    stem = os.path.splitext(os.path.basename(path))[0]
    P_all, G_all, REST_K, spread = load_npz(path)
    n_src = P_all.shape[0]
    NF = int((n_src - 1) * DST_FPS / SRC_FPS) + 1
    Qk = [[(C3 @ Matrix(G_all[f, j].tolist()) @ C3i).to_quaternion() for j in range(77)] for f in range(n_src)]
    def src_state(x):
        fi = min(int(math.floor(x)), n_src - 1); fj = min(fi + 1, n_src - 1); t = x - fi
        R, P = {}, {}
        for n in set(MAP.values()) | set(v for v in SRC_TIP.values() if v) | {'LeftLeg', 'RightLeg'}:
            j = SI[n]
            R[n] = Qk[fi][j].slerp(Qk[fj][j], t) if t > 1e-6 else Qk[fi][j].copy()
            p = (1 - t) * P_all[fi, j] + t * P_all[fj, j]
            P[n] = C3 @ Vector(p.tolist())
        return R, P, None
    def src_frame(f):   # destination frame index (0-based) -> source frame
        return f * SRC_FPS / DST_FPS
    # reference = SOMA rest (T-pose, identity global rotations), converted to Blender axes
    R0, P0, D0 = {}, {}, {}
    for n in SOMA:
        R0[n] = Quaternion(); P0[n] = C3 @ Vector(REST_K[SI[n]].tolist())
    for n, t in SRC_TIP.items():
        D0[n] = None if t is None else P0[t] - P0[n]
    lr = P0['LeftLeg'] - P0['RightLeg']; fwd = lr.cross(Vector((0, 0, 1)))
    R_face = yaw_to_negY(fwd)
    REF = {}
    for t, s in MAP.items():
        q = R_face @ R0[s]
        if D0[s] is not None and t != 'pelvis':
            d = (R_face @ D0[s]).normalized()
            q = d.rotation_difference(tgt_dir(t).normalized()) @ q
        REF[t] = q
    src_leg = (P0['LeftShin'] - P0['LeftLeg']).length + (P0['LeftFoot'] - P0['LeftShin']).length
    S = tgt_leg / src_leg
    # heading
    _, Pa, _ = src_state(src_frame(0)); _, Pb, _ = src_state(src_frame(NF - 1))
    trav = (Pb['Hips'] - Pa['Hips']); trav.z = 0
    trav_m = trav.length * S
    if trav_m > TRAVEL_HEADING_MIN:
        heading = 'travel'; W = yaw_to_negY(R_face @ trav)
    else:
        heading = 'facing'
        lr1 = Pa['LeftLeg'] - Pa['RightLeg']; W = yaw_to_negY(R_face @ lr1.cross(Vector((0, 0, 1))))
    origin = Pa['Hips'].copy(); origin.z = 0

    def swing_twist_limit_arm(side, Rw):
        n = 'upperarm_' + side
        d = Rw[n] @ (RREST[n].inverted() @ tgt_dir(n).normalized())
        Rb = Rw['spine_03']
        fwd_b = Rb @ (RREST['spine_03'].inverted() @ Vector((0, -1, 0)))
        up_b = Rb @ (RREST['spine_03'].inverted() @ Vector((0, 0, 1)))
        lat = fwd_b.cross(up_b).normalized() * (-1 if side == 'l' else 1)
        dn = d.dot(-up_b); fw = d.dot(fwd_b); la = d.dot(lat)
        fw *= ARM_SWING_SCALE
        ang = math.atan2(la, max(dn, 1e-4))
        if ang < ARM_MIN_ABDUCT:
            la = math.tan(ARM_MIN_ABDUCT) * abs(dn)
        nd = (-up_b * dn + fwd_b * fw + lat * la).normalized()
        q = d.rotation_difference(nd)
        for b in ('upperarm_', 'lowerarm_', 'hand_'):
            Rw[b + side] = q @ Rw[b + side]

    frames = []
    for f in range(NF):
        Rs, Ps, _ = src_state(src_frame(f))
        Rw = {}
        for t, s in MAP.items():
            Dlt = (R_face @ Rs[s]) @ REF[t].inverted()
            Rw[t] = W @ Dlt @ RREST[t]
        for n, k in (('spine_01', SPINE_UNBEND), ('spine_02', SPINE_UNBEND), ('spine_03', SPINE_UNBEND)):
            pn = bones[n].parent.name
            loc = (Rw[pn] @ REL[n].to_quaternion()).inverted() @ Rw[n]
            Rw[n] = Rw[pn] @ REL[n].to_quaternion() @ Quaternion().slerp(loc, 1 - k)
        for side in 'lr':
            swing_twist_limit_arm(side, Rw)
        ppos = W @ (R_face @ ((Ps['Hips'] - origin) * S))
        frames.append((Rw, ppos))

    # head/neck: corrections in the body (spine_03) facing frame
    def body_yaw(Rw):
        f = Rw['spine_03'] @ (RREST['spine_03'].inverted() @ Vector((0, -1, 0)))
        return yaw_to_negY(f)     # world -> body-facing (-Y) frame
    def pitch_of(Rw, n, Y):
        d = Y @ (Rw[n] @ (RREST[n].inverted() @ tgt_dir(n).normalized()))
        return math.atan2(-d.y, d.z)
    def roll_of(Rw, n, Y):
        x = Y @ (Rw[n] @ (RREST[n].inverted() @ Vector((1, 0, 0))))
        return math.atan2(-x.z, x.x)
    rest_p = {n: pitch_of(RREST, n, Quaternion()) for n in ('spine_03', 'neck_01', 'head')}
    hps = []
    for Rw, _ in frames:
        Y = body_yaw(Rw); Yi = Y.inverted()
        p_ = pitch_of(Rw, 'head', Y); hps.append(p_)
        want_h = HEAD_PITCH + HEAD_KEEP * (p_ - HEAD_PITCH)
        want_n = rest_p['neck_01'] + 0.5 * (pitch_of(Rw, 'spine_03', Y) - rest_p['spine_03']) + 0.5 * (want_h - rest_p['head'])
        Rw['neck_01'] = Yi @ Quaternion((1, 0, 0), want_n - pitch_of(Rw, 'neck_01', Y)) @ Y @ Rw['neck_01']
        Rw['head'] = Yi @ Quaternion((1, 0, 0), want_h - pitch_of(Rw, 'head', Y)) @ Y @ Rw['head']
        for n, k in (('neck_01', 0.6), ('head', 0.75)):
            r = roll_of(Rw, n, Y) - roll_of(Rw, 'spine_03', Y) * 0.5
            Rw[n] = Yi @ Quaternion((0, 1, 0), -k * r) @ Y @ Rw[n]

    def fk(Rw, ppos):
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
    SOLE_Z = -0.028
    def sole_points(RW, PW, side):
        fh = bones['foot_' + side].head_local; bh = bones['ball_' + side].head_local
        heel_r = Vector((fh.x, 0.03, SOLE_Z)); toe_r = Vector((bh.x, -0.17, SOLE_Z))
        Mf = Matrix.Translation(PW['foot_' + side]) @ RW['foot_' + side].to_matrix().to_4x4() @ REST['foot_' + side].inverted()
        Mb = Matrix.Translation(PW['ball_' + side]) @ RW['ball_' + side].to_matrix().to_4x4() @ REST['ball_' + side].inverted()
        return Mf @ heel_r, Mb @ toe_r
    raw = [fk(Rw, pp) for Rw, pp in frames]
    lows = np.array([min(min(p.z for p in sole_points(RW, PW, s)) for s in 'lr') for RW, PW in raw])
    dz = GROUND_Z - np.percentile(lows, 20)
    frames = [(Rw, pp + Vector((0, 0, dz))) for Rw, pp in frames]
    raw = [fk(Rw, pp) for Rw, pp in frames]

    def contacts(side, which):
        pts = np.array([list(sole_points(RW, PW, side)[which]) for RW, PW in raw])
        vel = np.zeros(len(pts)); vel[1:] = np.linalg.norm(np.diff(pts[:, :2], axis=0), axis=1) * DST_FPS
        vel[0] = vel[1]
        if FC is not None and USE_KIMODO_CONTACTS:
            # Kimodo's own foot-contact labels (heel = Foot, toe = ToeBase/ToeEnd), sampled at the source frame
            col = (0 if side == 'l' else 3) + which
            c = np.array([FC[min(int(round(src_frame(k))), n_src - 1), col] | (FC[min(int(round(src_frame(k))), n_src - 1), col + 1] if which == 1 else False)
                          for k in range(len(pts))])
        else:
            c = (pts[:, 2] < GROUND_Z + 0.035) & (vel < 0.35)
        c2 = c.copy()
        for i in range(1, len(c) - 1):
            if c[i] and not c[i - 1] and not c[i + 1]: c2[i] = False
        return pts, c2, vel
    def run_locks(pts, c):
        target = pts.copy(); w = np.zeros(len(pts)); i = 0
        while i < len(c):
            if c[i]:
                j = i
                while j + 1 < len(c) and c[j + 1]: j += 1
                anchor = pts[i, :2]
                for k in range(i, j + 1):
                    target[k, :2] = anchor; target[k, 2] = GROUND_Z; w[k] = 1.0
                for k in (i - 1, j + 1):
                    if 0 <= k < len(c) and w[k] < 0.5:
                        target[k, :2] = anchor; target[k, 2] = max(pts[k, 2], GROUND_Z); w[k] = 0.5
                i = j + 1
            else: i += 1
        return target, w
    stats, corr = {}, {}
    for side in 'lr':
        ph, ch, _ = contacts(side, 0); pt, ct, _ = contacts(side, 1)
        th, wh = run_locks(ph, ch); tt, wt = run_locks(pt, ct)
        dl = np.zeros((NF, 3))
        for k in range(NF):
            ds, ws = [], []
            if wh[k] > 0: ds.append(th[k] - ph[k]); ws.append(wh[k])
            if wt[k] > 0: ds.append(tt[k] - pt[k]); ws.append(wt[k])
            if ds:
                d = sum(np.array(x) * y for x, y in zip(ds, ws)) / sum(ws)
                dl[k] = d * min(1.0, max(ws))
            lowz = min(ph[k, 2], pt[k, 2]) + dl[k, 2]
            if lowz < GROUND_Z: dl[k, 2] += GROUND_Z - lowz
        dls = dl.copy()
        for k in range(1, NF - 1): dls[k] = 0.25 * dl[k - 1] + 0.5 * dl[k] + 0.25 * dl[k + 1]
        corr[side] = dls
        stats[side] = dict(heel_contact_frames=int(ch.sum()), toe_contact_frames=int(ct.sum()),
                           mean_abs_corr=float(np.abs(dls[:, :2]).mean()), max_corr=float(np.abs(dls).max()))
    def leg_ik(RW, PW, side, delta):
        th, ca, fo = 'thigh_' + side, 'calf_' + side, 'foot_' + side
        H, K, A = PW[th], PW[ca], PW[fo]
        L1 = (K - H).length; L2 = (A - K).length
        At = A + delta; d = At - H; dl_ = d.length
        maxl = (L1 + L2) * 0.9995
        if dl_ > maxl: d = d * (maxl / dl_); dl_ = maxl; At = H + d
        a = (L1 * L1 - L2 * L2 + dl_ * dl_) / (2 * dl_); h = math.sqrt(max(L1 * L1 - a * a, 0))
        dn = d.normalized()
        bend = (K - H) - dn * (K - H).dot(dn)
        if bend.length < 1e-6: bend = RW[th] @ Vector((0, 0, -1))
        bend.normalize()
        Kt = H + dn * a + bend * h
        q1 = (K - H).rotation_difference(Kt - H)
        RW[th] = q1 @ RW[th]
        q2 = (q1 @ (A - K)).rotation_difference(At - Kt)
        RW[ca] = q2 @ q1 @ RW[ca]
        return RW

    if rig.animation_data is None: rig.animation_data_create()
    act = bpy.data.actions.new('Watcher_Kimodo_' + stem); act.use_fake_user = True
    rig.animation_data.action = act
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
                Md = Matrix.Translation(PW[n]) @ RW[n].to_matrix().to_4x4()
                B = REL[n].inverted() @ REST['Root'].inverted() @ Md
                pb.location = B.to_translation(); q = B.to_quaternion()
                pb.keyframe_insert('location', frame=f + 1, group=n)
            else:
                q = REL[n].to_quaternion().inverted() @ RW[p].inverted() @ RW[n]
            if n in prevq and prevq[n].dot(q) < 0: q.negate()
            prevq[n] = q
            pb.rotation_quaternion = q
            if n in Rw or n == 'pelvis' or n.startswith(('thigh', 'calf')) or f in (0, NF - 1):
                pb.keyframe_insert('rotation_quaternion', frame=f + 1, group=n)
    sc.render.fps = int(DST_FPS); sc.frame_start = 1; sc.frame_end = NF
    # residual foot check on the final action
    res = {}
    for side in 'lr':
        pts = []
        for f in range(1, NF + 1):
            sc.frame_set(f)
            RWm = {pb.name: (rig.matrix_world @ pb.matrix).to_quaternion() for pb in rig.pose.bones}
            PWm = {pb.name: (rig.matrix_world @ pb.matrix).to_translation() for pb in rig.pose.bones}
            pts.append([list(p) for p in sole_points(RWm, PWm, side)])
        pts = np.array(pts); low = pts[:, :, 2].min(1); planted = low < GROUND_Z + 0.01
        slide = 0.0; nn = 0
        for k in range(1, NF):
            if planted[k] and planted[k - 1]:
                i = int(np.argmin(pts[k, :, 2])); slide += np.linalg.norm(pts[k, i, :2] - pts[k - 1, i, :2]); nn += 1
        res[side] = dict(planted_frames=int(planted.sum()), mean_slide_mm_per_frame=round(1000 * slide / max(nn, 1), 2),
                         min_sole_z_mm=round(1000 * float(low.min()), 1))
        # slide of the heel / toe point during the frames the source labels as in contact (Kimodo labels)
        if FC is not None:
            for which, nm in ((0, 'heel'), (1, 'toe')):
                col = (0 if side == 'l' else 3) + which
                lab = np.array([FC[min(int(round(src_frame(k))), n_src - 1), col] for k in range(NF)])
                m = lab[1:] & lab[:-1]
                v = np.linalg.norm(np.diff(pts[:, which, :2], axis=0), axis=1)[m]
                res[side][nm + '_labelled_contact_slide_mm_per_frame'] = round(1000 * float(v.mean()), 2) if len(v) else None
    pel = np.array([list(fr[1]) for fr in frames])
    info = dict(action=act.name, src_frames=n_src, rest_offset_spread=spread, dst_frames=NF, scale=round(S, 4), heading=heading,
                travel_m=round(trav_m, 3), ground_shift=round(float(dz), 4), contacts=stats, foot_check=res,
                pelvis_start=[round(v, 3) for v in pel[0]], pelvis_end=[round(v, 3) for v in pel[-1]],
                head_pitch_src_deg=[round(math.degrees(min(hps)), 1), round(math.degrees(max(hps)), 1)])
    print("RETARGET", stem, json.dumps(info))
    return stem, info

report = {}
for g in GLBS:
    try:
        stem, info = retarget(g)
        report[stem] = info
    except Exception as e:
        import traceback; traceback.print_exc()
        report[os.path.basename(g)] = dict(error=repr(e))
# drop the imported GLB leftovers (meshes, materials, packed textures) so the .blend stays small
bpy.ops.outliner.orphans_purge(do_local_ids=True, do_linked_ids=True, do_recursive=True)
sc.frame_set(1)
json.dump(report, open(REPORT, 'w'), indent=1)
bpy.ops.wm.save_as_mainfile(filepath=OUT)
print("RETARGET saved", OUT, len(report))
