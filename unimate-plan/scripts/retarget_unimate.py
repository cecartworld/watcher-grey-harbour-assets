"""
Retarget UniMate-generated motions (animated GLBs written by UniMate's run_animate_motion.sh onto
Watcher_canonical.glb, 30 fps) onto the Watcher's original MPFB game_engine rig (Human.rig), resampled
to 24 fps. Variant of rig-walk/scripts/retarget_walk.py (world-space rotation-delta retargeting, root
motion scaled by leg length, ground snap, foot-contact locking with analytic 2-bone leg IK, upper-arm
abduction/swing limits, head roll damping, coat skirt re-weighting).

Differences from retarget_walk.py:
  * source = imported UniMate GLB armature (same bone names as the target -> identity MAP, 22 core bones)
  * reference pose = the source armature's rest pose (canonical A-pose), not frame 1
  * 30 -> 24 fps by fractional-frame sampling of the source action
  * heading: 'travel' (direction of root travel -> -Y) when the root moves > 0.5 m, else 'facing'
    (initial facing -> -Y)
  * head pitch / roll corrections are done in the body's facing frame (so turn-arounds don't break),
    and head pitch keeps HEAD_KEEP of the generated motion's own pitch instead of a fixed hold
  * several motions in one run: one action per motion, all kept (fake user) in one output .blend

Run (Blender 4.5 headless, CPU):
  blender -b 3d-mpfb/watcher-mpfb.blend -P retarget_unimate.py -- <out.blend> <report.json> <motion.glb> [...]
Output: actions 'Watcher_UniMate_<stem>' on Human.rig (last one assigned), studio objects removed.
"""
import bpy, sys, math, json, os
import numpy as np
from mathutils import Vector, Matrix, Quaternion

argv = sys.argv[sys.argv.index('--') + 1:]
OUT, REPORT, GLBS = argv[0], argv[1], argv[2:]
SRC_FPS, DST_FPS = 30.0, 24.0
GROUND_Z = 0.0
ARM_MIN_ABDUCT = math.radians(13)
ARM_SWING_SCALE = 0.85
HEAD_PITCH = math.radians(12)   # pull-to target for the head pitch
HEAD_KEEP = 0.6                 # fraction of the generated head pitch (relative to HEAD_PITCH) that is kept
SPINE_UNBEND = 0.3              # less than retarget_walk's 0.5: UniMate prompts ask for hunched shoulders
TRAVEL_HEADING_MIN = 0.5        # m of root travel above which the travel direction defines the heading

sc = bpy.context.scene
rig = bpy.data.objects['Human.rig']
for n in ('Cyclorama', 'KeyLight', 'Camera'):
    o = bpy.data.objects.get(n)
    if o: bpy.data.objects.remove(o, do_unlink=True)

CORE = ['pelvis', 'spine_01', 'spine_02', 'spine_03', 'neck_01', 'head',
        'clavicle_l', 'upperarm_l', 'lowerarm_l', 'hand_l', 'clavicle_r', 'upperarm_r', 'lowerarm_r', 'hand_r',
        'thigh_l', 'calf_l', 'foot_l', 'ball_l', 'thigh_r', 'calf_r', 'foot_r', 'ball_r']
MAP = {n: n for n in CORE}
SRC_TIP = {'pelvis': None, 'spine_01': 'spine_02', 'spine_02': 'spine_03', 'spine_03': 'neck_01', 'neck_01': 'head',
           'head': None}
for s in 'lr':
    SRC_TIP.update({'clavicle_' + s: 'upperarm_' + s, 'upperarm_' + s: 'lowerarm_' + s, 'lowerarm_' + s: 'hand_' + s,
                    'hand_' + s: 'middle_01_' + s, 'thigh_' + s: 'calf_' + s, 'calf_' + s: 'foot_' + s,
                    'foot_' + s: 'ball_' + s, 'ball_' + s: '*'})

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
def import_source(path):
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=path)
    new = [o for o in bpy.data.objects if o not in before]
    arm = [o for o in new if o.type == 'ARMATURE']
    assert len(arm) == 1, [o.name for o in new]
    return arm[0], new

def retarget(path):
    stem = os.path.splitext(os.path.basename(path))[0]
    sc.render.fps = int(SRC_FPS); sc.render.fps_base = 1.0
    src, new_objs = import_source(path)
    act_src = src.animation_data.action
    f0, f1 = act_src.frame_range
    n_src = int(round(f1 - f0)) + 1
    NF = int((n_src - 1) * DST_FPS / SRC_FPS) + 1
    def src_state(x):
        fi = int(math.floor(x)); sc.frame_set(fi, subframe=x - fi)
        R, P, D = {}, {}, {}
        for pb in src.pose.bones:
            M = src.matrix_world @ pb.matrix
            R[pb.name] = M.to_quaternion(); P[pb.name] = M.to_translation()
        for n, t in SRC_TIP.items():
            pb = src.pose.bones[n]
            if t is None: D[n] = None
            elif t == '*': D[n] = (src.matrix_world @ pb.tail) - P[n]
            else: D[n] = P[t] - P[n]
        return R, P, D
    def src_frame(f):   # destination frame index (0-based) -> source frame
        return f0 + f * SRC_FPS / DST_FPS
    # reference = source rest pose
    R0, P0, D0 = {}, {}, {}
    for b in src.data.bones:
        M = src.matrix_world @ b.matrix_local
        R0[b.name] = M.to_quaternion(); P0[b.name] = M.to_translation()
    for n, t in SRC_TIP.items():
        b = src.data.bones[n]
        if t is None: D0[n] = None
        elif t == '*': D0[n] = (src.matrix_world @ b.tail_local) - P0[n]
        else: D0[n] = P0[t] - P0[n]
    lr = P0['thigh_l'] - P0['thigh_r']; fwd = lr.cross(Vector((0, 0, 1)))
    R_face = yaw_to_negY(fwd)
    REF = {}
    for t, s in MAP.items():
        q = R_face @ R0[s]
        if D0[s] is not None and t != 'pelvis':
            d = (R_face @ D0[s]).normalized()
            q = d.rotation_difference(tgt_dir(t).normalized()) @ q
        REF[t] = q
    src_leg = (P0['calf_l'] - P0['thigh_l']).length + (P0['foot_l'] - P0['calf_l']).length
    S = tgt_leg / src_leg
    # heading
    _, Pa, _ = src_state(src_frame(0)); _, Pb, _ = src_state(src_frame(NF - 1))
    trav = (Pb['pelvis'] - Pa['pelvis']); trav.z = 0
    trav_m = trav.length * S
    if trav_m > TRAVEL_HEADING_MIN:
        heading = 'travel'; W = yaw_to_negY(R_face @ trav)
    else:
        heading = 'facing'
        lr1 = Pa['thigh_l'] - Pa['thigh_r']; W = yaw_to_negY(R_face @ lr1.cross(Vector((0, 0, 1))))
    origin = Pa['pelvis'].copy(); origin.z = 0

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
        ppos = W @ (R_face @ ((Ps['pelvis'] - origin) * S))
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

    # remove the imported source before keying (frame changes would otherwise also evaluate it)
    for o in new_objs:
        if o.name in bpy.data.objects: bpy.data.objects.remove(o, do_unlink=True)
    if act_src.users == 0: bpy.data.actions.remove(act_src)
    if rig.animation_data is None: rig.animation_data_create()
    act = bpy.data.actions.new('Watcher_UniMate_' + stem); act.use_fake_user = True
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
    pel = np.array([list(fr[1]) for fr in frames])
    info = dict(action=act.name, src_frames=n_src, dst_frames=NF, scale=round(S, 4), heading=heading,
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
