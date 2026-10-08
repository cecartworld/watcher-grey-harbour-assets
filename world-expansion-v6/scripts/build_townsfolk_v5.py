"""Grey Harbour v5 townsfolk: give one townsperson its own walk, idles, talk + listen loops, a prop and a clothing re-weight.
Opens the v4 per-character source blend (read-only: ../world-expansion-v4/work/townsfolk_src/<Name>.blend), writes
  townsfolk/<Name>.glb, work/src/<Name>.blend, work/src/<Name>.json   (all inside world-expansion-v5-townsfolk/)
Motion: the CMU 91_14 walk loop already on the rig (v4), re-timed and procedurally re-shaped per character (swing scaling about
the mean, posture, bounce, sway, stance, arm modes incl. IK holds), feet re-planted with analytic 2-bone leg IK.
Idles / Talk / Listen are hand-keyed channels (pelvis, spine, head, shoulders, IK hand targets) on a standing base pose.
Run:  blender -b <v4 src blend> -t 2 --factory-startup --python-exit-code 1 -P build_townsfolk_v5.py -- <Name> <v5 root>"""
import bpy, bmesh, sys, os, math, json, random
from mathutils import Vector, Matrix, Quaternion
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import tf_lib as T
from tf_lib import Pose, Rig, qrot, qpow, qmean, cyc, XA, YA, ZA
argv = sys.argv[sys.argv.index('--') + 1:]
NAME, ROOT = argv[0], os.path.abspath(argv[1])
assert ROOT.endswith('world-expansion-v5-townsfolk'), ROOT
SRC_BLEND = bpy.data.filepath
assert 'world-expansion-v4' in SRC_BLEND and NAME in os.path.basename(SRC_BLEND)
OUT_GLB = os.path.join(ROOT, 'townsfolk', NAME + '.glb'); OUT_BLEND = os.path.join(ROOT, 'work', 'src', NAME + '.blend')
OUT_JSON = os.path.join(ROOT, 'work', 'src', NAME + '.json')
FPS = 24; sc = bpy.context.scene; sc.render.fps = FPS
random.seed(7)
rig_ob = [o for o in bpy.data.objects if o.type == 'ARMATURE'][0]
R = Rig(rig_ob); BONES = R.names
meshes = [o for o in bpy.data.objects if o.type == 'MESH' and o.parent == rig_ob]
def M(n): return bpy.data.objects.get(NAME + '_' + n)
rest = R.rest
def rh(n): return rest[n].translation.copy()
HIP_Z = rh('thigh_l').z; KNEE_Z = rh('calf_l').z; ANK_Z = rh('foot_l').z; SH_Z = rh('upperarm_l').z
body = M('Body')
eyes = M('Eyes')
EYE = sum((v.co for v in eyes.data.vertices), Vector()) / len(eyes.data.vertices)
HEIGHT = max(v.co.z for o in meshes for v in o.data.vertices if not o.name.endswith(('TopHat', 'Bonnet', 'Souwester', 'Beanie', 'FlatCap', 'CapPeak')))
S = HEIGHT / 1.70
ARM_L = R.length('upperarm_l', 'lowerarm_l') + R.length('lowerarm_l', 'hand_l')
print("BODY", NAME, "h %.3f s %.3f hip %.3f knee %.3f sh %.3f eye %s armL %.3f" % (HEIGHT, S, HIP_Z, KNEE_Z, SH_Z, tuple(round(c, 3) for c in EYE), ARM_L))

# ------------------------------------------------------------------ base (v4) walk loop
base_act = bpy.data.actions[NAME + '_Walk']
BASE = T.sample_action(rig_ob, base_act, BONES)[:32]          # keys 1..32, cyclic
NB = len(BASE)
def contact(P, side):
    return min(P.head('foot_' + side).z - rh('foot_' + side).z, P.head('ball_' + side).z - rh('ball_' + side).z)
cb = []
for fr in BASE:
    P = Pose(R, fr); P.fk(); cb.append(min(contact(P, 'l'), contact(P, 'r')))
C_REF = min(cb)
# ------------------------------------------------------------------ per-character style
# frames: walk cycle length @24 fps.  stride/knee/arm: swing scale.  lean/head: rad (+ = forward/down).  side: lateral weight
# shift (m, x S).  bounce: extra pelvis rise at single support (m, x S).  hop: skip height (m, x S).  roll_u: upper-body roll.
# stance: extra half-width (m).  toe: toe-out (rad).  arms: per side 'swing' | 'stiff' | anchor name (IK hold).
STY = {
 'FishermanOilskin': dict(frames=40, stride=0.78, knee=1.12, arm=0.55, elbow=0.22, lean=0.15, head=0.10, side=0.024, bounce=0.010,
                          roll_u=0.05, stance=0.02, toe=0.12, shoulders=(-0.05, -0.05), hips=1.0, desc='weary, heavy old-man trudge: slow 40-frame cycle, short shuffling steps, bent back, small stiff arm swing, side-to-side weight shift'),
 'FishermanKnit': dict(frames=34, stride=0.95, knee=1.0, arm=1.0, elbow=0.0, lean=0.08, head=0.12, side=0.012, bounce=0.006, twist=0.07,
                       roll_u=0.02, stance=0.01, toe=0.08, shoulders=(0.13, 0.13), arms=dict(l='pocket_l', r='pocket_r'), hips=1.0,
                       desc='steady plod with both hands deep in the pea-coat pockets, shoulders hunched against the cold, chin tucked'),
 'SailorStriped': dict(frames=34, stride=1.0, knee=0.9, arm=1.15, arm_out=0.20, elbow=0.15, lean=-0.02, head=0.03, head_bias=0.07, side=0.045,
                       bounce=0.004, roll_u=0.11, roll_p=0.05, stance=0.05, toe=0.16, hips=1.0, desc="rolling sea-legs gait: wide stance, big side-to-side weight roll of the upper body, arms swinging out from the sides"),
 'DockWorker': dict(frames=38, stride=0.80, knee=1.25, arm=0.6, elbow=0.30, lean=0.30, head=-0.12, head_roll=0.14, side=0.02, bounce=0.012,
                    roll_u=0.03, stance=0.03, toe=0.10, shoulders=(0.0, 0.10), arms=dict(r='sack_hold'), hips=1.0,
                    desc='bent forward under a sack on the right shoulder (right hand steadying it), short heavy knee-bent steps, head tilted away from the load'),
 'GentlemanTopHat': dict(frames=34, stride=1.12, knee=0.70, arm=1.0, elbow=0.0, lean=-0.05, head=0.03, head_bias=0.10, side=0.006, bounce=0.0,
                         roll_u=0.0, stance=0.0, toe=0.20, hips=0.6, arms=dict(l='behind_back', r='stiff'), stiff_swing=1.35,
                         desc='stiff and upright: long straight-kneed strides, chest out, chin up, left hand behind the back, right arm swinging a walking cane stiffly from the shoulder'),
 'WomanBonnet': dict(frames=22, stride=0.72, knee=0.95, arm=1.0, lean=0.05, head=0.02, side=0.015, bounce=0.004, roll_u=0.0, stance=0.0,
                     toe=0.05, hips=1.4, arms=dict(l='shawl_l', r='shawl_r'), desc='brisk, quick short steps (22-frame cycle) with a little hip sway, both hands holding the shawl closed at the breast'),
 'GirlPinafore': dict(frames=22, stride=1.0, knee=1.15, arm=1.6, elbow=0.5, lean=-0.02, head=-0.03, side=0.01, bounce=0.0, hop=0.07,
                      roll_u=0.03, stance=0.0, toe=0.05, hips=1.0, desc='skipping: a step-hop on each foot (both feet leave the ground), lifted knees (kept inside the dress), big bent-arm swing'),
 'BoyCap': dict(frames=20, stride=1.25, knee=1.35, arm=1.45, elbow=0.7, lean=0.14, head=-0.08, side=0.0, bounce=0.012, twist=0.05,
                roll_u=0.0, stance=0.0, toe=0.04, hips=1.0, desc='darting: fast 20-frame cycle, long low strides, forward lean, pumping bent arms (the controller adds stop-look-dart bursts)'),
}[NAME]

def side_sign(sd): return 1.0 if sd == 'l' else -1.0

# ------------------------------------------------------------------ standing base pose
# arms + fingers from the walk's passing frame (feet closest together), legs re-planted by IK at a natural stance
bf = min(range(NB), key=lambda k: abs((Pose(R, BASE[k]).head('foot_l') - Pose(R, BASE[k]).head('foot_r')).y))
STAND = Pose(R, BASE[bf])
for n in ('pelvis', 'thigh_l', 'calf_l', 'foot_l', 'ball_l', 'thigh_r', 'calf_r', 'foot_r', 'ball_r', 'Root'):
    STAND.B[n] = Matrix.Identity(4)
STAND.fk()
FOOT_T = {}; FOOT_R = {}
for sd in ('l', 'r'):
    sg = side_sign(sd)
    FOOT_T[sd] = Vector((sg * 0.095 * S, rh('foot_' + sd).y + 0.01, rh('foot_' + sd).z))
    FOOT_R[sd] = qrot(ZA, sg * STY['toe']).to_matrix() @ rest['foot_' + sd].to_3x3()
STAND.translate_world('pelvis', (0, 0.005, -0.012 * S))
def plant_legs(P, targets=FOOT_T, rots=FOOT_R, extra=None):
    for sd in ('l', 'r'):
        t = targets[sd] + (extra[sd] if extra and sd in extra else Vector())
        knee = P.head('calf_' + sd)
        P.ik2('thigh_' + sd, 'calf_' + sd, 'foot_' + sd, t, knee + Vector((0, -0.6, 0.05)), keep_end_rot=rots[sd])
        P.set_world_rot('ball_' + sd, rots[sd] @ (rest['foot_' + sd].to_3x3().inverted() @ rest['ball_' + sd].to_3x3()))
def posture(P, lean, head, head_roll=0.0, shoulders=(0, 0)):
    for n, w in (('spine_01', 0.3), ('spine_02', 0.35), ('spine_03', 0.35)):
        if lean: P.rotate_world(n, qrot(XA, lean * w))
    if head: P.rotate_world('neck_01', qrot(XA, head * 0.4)); P.rotate_world('head', qrot(XA, head * 0.6))
    if head_roll: P.rotate_world('neck_01', qrot(YA, head_roll * 0.5)); P.rotate_world('head', qrot(YA, head_roll * 0.5))
    for sd, a in zip(('l', 'r'), shoulders):
        if a: P.rotate_world('clavicle_' + sd, qrot(YA, -a if sd == 'l' else a))
posture(STAND, STY['lean'] * 0.6, STY['head'] * 0.6, STY.get('head_roll', 0) * 0.8, STY.get('shoulders', (0, 0)))
plant_legs(STAND)
STAND.fk()
STAND_M = {n: m.copy() for n, m in STAND.M.items()}

# ------------------------------------------------------------------ anchors (points in the stand pose, carried by a bone)
ANCH = {}
def anchor(name, bone, p): ANCH[name] = (bone, Vector(p))
def anchor_pt(P, name):
    bone, p = ANCH[name]
    if bone is None: return p.copy()
    return P.M[bone] @ (STAND_M[bone].inverted() @ p)
def sh(sd): return STAND_M['upperarm_' + sd].translation
def off_pt(sd, o):
    sg = side_sign(sd); return sh(sd) + ARM_L * Vector((sg * o[0], o[1], o[2]))
for sd in ('l', 'r'):
    anchor('hang_' + sd, 'spine_03', STAND_M['hand_' + sd].translation)
    anchor('pocket_' + sd, 'pelvis', Vector((side_sign(sd) * 0.165 * S, rh('pelvis').y - 0.075 * S, HIP_Z - 0.035 * S)))
    anchor('hip_' + sd, 'pelvis', Vector((side_sign(sd) * 0.20 * S, rh('pelvis').y + 0.02 * S, HIP_Z + 0.07 * S)))
anchor('shawl_r', 'spine_03', Vector((-0.035 * S, rh('spine_03').y - 0.155 * S, SH_Z - 0.14 * S)))
anchor('shawl_l', 'spine_03', Vector((0.045 * S, rh('spine_03').y - 0.165 * S, SH_Z - 0.20 * S)))
anchor('behind_back', 'pelvis', Vector((0.03 * S, rh('pelvis').y + 0.17 * S, HIP_Z + 0.06 * S)))
anchor('clasp_l', 'pelvis', Vector((0.03 * S, rh('pelvis').y - 0.16 * S, HIP_Z - 0.06 * S)))
anchor('clasp_r', 'pelvis', Vector((-0.03 * S, rh('pelvis').y - 0.165 * S, HIP_Z - 0.04 * S)))
anchor('back_clasp_l', 'pelvis', Vector((0.02 * S, rh('pelvis').y + 0.16 * S, HIP_Z - 0.02 * S)))
anchor('back_clasp_r', 'pelvis', Vector((-0.02 * S, rh('pelvis').y + 0.165 * S, HIP_Z - 0.0 * S)))
HEADP = STAND_M['head'].translation
MOUTH = Vector((0.0, min(v.co.y for v in body.data.vertices if abs(v.co.x) < 0.02 and abs(v.co.z - (EYE.z - 0.07 * S)) < 0.015), EYE.z - 0.07 * S))
anchor('chin_l', 'head', MOUTH + Vector((0.01, -0.02, -0.05 * S)))
anchor('brow_r', 'head', Vector((-0.02, EYE.y - 0.05 * S, EYE.z + 0.03 * S)))
anchor('cap_r', 'head', Vector((-0.04 * S, HEADP.y + 0.01, HEIGHT + 0.0)))
anchor('mouth_r', 'head', MOUTH + Vector((-0.03, -0.05, -0.02)))
anchor('watch_l', 'spine_03', Vector((0.05 * S, rh('spine_03').y - 0.17 * S, SH_Z - 0.30 * S)))
anchor('watch_up_l', 'spine_03', Vector((0.02 * S, rh('spine_03').y - 0.32 * S, SH_Z - 0.22 * S)))

# ------------------------------------------------------------------ props (skinned rigidly to one bone; built in the stand pose)
PROP = {}
def mat(key, rgb, rough=0.8):
    m = bpy.data.materials.get(NAME + '_' + key)
    if m: return m
    m = bpy.data.materials.new(NAME + '_' + key); m.use_nodes = True
    b = m.node_tree.nodes['Principled BSDF']; b.inputs['Base Color'].default_value = tuple(rgb) + (1,); b.inputs['Roughness'].default_value = rough
    m.diffuse_color = tuple(rgb) + (1,); return m
def skin_prop(name, bm, bone, mats):
    me = bpy.data.meshes.new(NAME + '_' + name); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(NAME + '_' + name, me); sc.collection.objects.link(o)
    o.parent = rig_ob; o.modifiers.new('Armature', 'ARMATURE').object = rig_ob
    to_rest = rest[bone] @ STAND_M[bone].inverted()
    me.transform(to_rest)
    vg = o.vertex_groups.new(name=bone); vg.add(list(range(len(me.vertices))), 1.0, 'REPLACE')
    for m_ in mats: me.materials.append(m_)
    for p in me.polygons: p.use_smooth = True
    meshes.append(o); return o
def tube_between(bm, a, b, r0, r1, seg=8, cap=True):
    a, b = Vector(a), Vector(b); d = (b - a).normalized()
    u = d.orthogonal().normalized(); v = d.cross(u)
    ra = [bm.verts.new(a + (u * math.cos(2 * math.pi * i / seg) + v * math.sin(2 * math.pi * i / seg)) * r0) for i in range(seg)]
    rb = [bm.verts.new(b + (u * math.cos(2 * math.pi * i / seg) + v * math.sin(2 * math.pi * i / seg)) * r1) for i in range(seg)]
    for i in range(seg):
        j = (i + 1) % seg; bm.faces.new((ra[i], ra[j], rb[j], rb[i]))
    if cap: bm.faces.new(list(reversed(ra))); bm.faces.new(rb)
CANE = None
if NAME == 'GentlemanTopHat':
    # malacca walking cane with a pale knob; the right hand rests on it in the standing pose, tip planted forward-right
    P = STAND.copy(); P.fk()
    tip = Vector((-0.25 * S, rh('foot_r').y - 0.30 * S, 0.0))
    knob = Vector((-0.235 * S, rh('foot_r').y - 0.22 * S, P.head('hand_r').z + 0.07))
    for it in range(4):                                   # hand head -> palm offset, iterate so the palm sits on the knob
        palm_off = (P.head('middle_01_r') - P.head('hand_r')) * 0.55
        P.ik2('upperarm_r', 'lowerarm_r', 'hand_r', knob - palm_off + Vector((0, 0, 0.0)), sh('r') + Vector((-0.3, 0.3, -0.4)))
    palm = P.head('hand_r') + (P.head('middle_01_r') - P.head('hand_r')) * 0.55
    knob = palm + Vector((0, 0, 0.03))
    STAND = P; STAND.fk(); STAND_M = {n: m.copy() for n, m in STAND.M.items()}
    bm = bmesh.new()
    tube_between(bm, knob, tip + (knob - tip).normalized() * 0.015, 0.011, 0.009, seg=8)
    tube_between(bm, knob + Vector((0, 0, -0.03)), knob + Vector((0, 0, 0.022)), 0.019, 0.017, seg=10)
    o = skin_prop('Cane', bm, 'hand_r', [mat('cane', (0.055, 0.042, 0.034), 0.5)])
    CANE = dict(len=(tip - knob).length, dir_local=(STAND_M['hand_r'].to_3x3().inverted() @ (tip - knob).normalized()),
                knob_local=(STAND_M['hand_r'].inverted() @ knob), tip=tip, knob=knob)
    anchor('cane_knob', None, knob); PROP['cane'] = o.name
if NAME == 'FishermanOilskin':
    # short clay pipe clenched in the right corner of the mouth (rigid to the head)
    a = MOUTH + Vector((-0.018 * S, 0.004, -0.004)); b = a + Vector((-0.022, -0.075, -0.028)) * S
    bm = bmesh.new(); tube_between(bm, a, b, 0.0045, 0.005, seg=6)
    tube_between(bm, b + Vector((0, 0, -0.008)), b + Vector((0, -0.004, 0.026 * S)), 0.010, 0.013, seg=8)
    o = skin_prop('Pipe', bm, 'head', [mat('clay', (0.42, 0.40, 0.37), 0.7)])
    anchor('pipe_bowl', 'head', b + Vector((-0.012, -0.012, -0.012))); PROP['pipe'] = o.name
if NAME == 'DockWorker':
    # a grain / coal sack across the right shoulder (rigid to spine_03); the right hand steadies its front end
    c = Vector((-0.165 * S, rh('spine_03').y + 0.05 * S, SH_Z + 0.085 * S))
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=2, radius=1.0)
    for v in bm.verts:
        x, y, z = v.co
        y2 = y * 0.27 * S; x2 = x * 0.125 * S; z2 = z * 0.10 * S
        z2 -= 0.06 * S * (y ** 2) * (1 if z < 0.3 else 0.4)        # drape over the shoulder at both ends
        x2 += 0.015 * math.sin(3.1 * y + 1.3 * z); z2 += 0.012 * math.sin(4.0 * x + 2.0 * y)
        v.co = c + Vector((x2, y2, z2))
    o = skin_prop('Sack', bm, 'spine_03', [mat('sackcloth', (0.27, 0.26, 0.23), 0.95)])
    anchor('sack_hold', 'spine_03', c + Vector((-0.02 * S, -0.27 * S, -0.03 * S))); PROP['sack'] = o.name

# ------------------------------------------------------------------ arm helpers
def elbow_pole(P, sd, out=0.35, back=0.35, down=-0.25):
    sg = side_sign(sd)
    return P.head('upperarm_' + sd) + Vector((sg * out, back, down))
def arm_to(P, sd, target, pole=None):
    P.ik2('upperarm_' + sd, 'lowerarm_' + sd, 'hand_' + sd, target, pole if pole is not None else elbow_pole(P, sd))
def flex_elbow(P, sd, a):
    up = P.rot('upperarm_' + sd) @ R.seg('upperarm_' + sd, 'lowerarm_' + sd)
    lo = P.rot('lowerarm_' + sd) @ R.seg('lowerarm_' + sd, 'hand_' + sd)
    ax = up.cross(lo)
    if ax.length < 1e-4: ax = Vector((1, 0, 0))
    P.rotate_world('lowerarm_' + sd, qrot(ax, a))
def cane_set(P, dir_world):
    """turn the right hand so the cane points along dir_world"""
    cur = P.rot('hand_r') @ CANE['dir_local']
    P.rotate_world('hand_r', cur.normalized().rotation_difference(Vector(dir_world).normalized()))
def cane_tip(P):
    k = P.M['hand_r'] @ CANE['knob_local']; return k, k + (P.rot('hand_r') @ CANE['dir_local']).normalized() * CANE['len']
def point_finger(P, sd, w):
    if w <= 0: return
    for n in ('index_01_', 'index_02_', 'index_03_'):
        q = P.B[n + sd].to_quaternion(); P.B[n + sd] = Quaternion().slerp(q, 1 - w).to_matrix().to_4x4()
    P.fk()

# ------------------------------------------------------------------ WALK
def build_walk():
    st = STY; N = st['frames']
    fr = T.resample_cycle(BASE, N)
    def scale_about(bn, s, ref=None):
        qs = [f[bn].to_quaternion() for f in fr]
        rq = ref if ref is not None else qmean(qs)
        for f, q in zip(fr, qs):
            if rq.dot(q) < 0: q.negate()
            m = (rq @ qpow(rq.inverted() @ q, s)).to_matrix().to_4x4(); m.translation = f[bn].translation; f[bn] = m
    for sd in ('l', 'r'):
        scale_about('thigh_' + sd, st['stride']); scale_about('foot_' + sd, 0.5 + 0.5 * st['stride'])
        # knee: scale about its most extended frame so it never hyper-extends
        ang = []
        for f in fr:
            P = Pose(R, f); P.fk()
            a = (P.head('calf_' + sd) - P.head('thigh_' + sd)).angle(P.head('foot_' + sd) - P.head('calf_' + sd)); ang.append(a)
        k0 = min(range(N), key=lambda k: ang[k])
        scale_about('calf_' + sd, st['knee'] * (0.6 + 0.4 * st['stride']), ref=fr[k0]['calf_' + sd].to_quaternion())
        if (st.get('arms') or {}).get(sd) is None or st['arms'][sd] in ('swing', 'stiff'):
            a_s = st['arm'] * (st.get('stiff_swing', 1.0) if (st.get('arms') or {}).get(sd) == 'stiff' else 1.0)
            scale_about('upperarm_' + sd, a_s); scale_about('lowerarm_' + sd, a_s if (st.get('arms') or {}).get(sd) != 'stiff' else 0.3)
    scale_about('pelvis', st.get('hips', 1.0))
    # pass 1: ground-correct the re-shaped legs, record foot targets + support weights
    tgt, rot, hl, hr, pel = [], [], [], [], []
    for f in fr:
        P = Pose(R, f); P.fk()
        c = min(contact(P, 'l'), contact(P, 'r'))
        P.translate_world('pelvis', (0, 0, C_REF - c))
        tgt.append({sd: P.head('foot_' + sd) for sd in 'lr'}); rot.append({sd: P.rot('foot_' + sd) for sd in 'lr'})
        rot[-1].update({'b' + sd: P.rot('ball_' + sd) for sd in 'lr'})
        hl.append(contact(P, 'l') - C_REF); hr.append(contact(P, 'r') - C_REF); pel.append(P.B['pelvis'].copy())
        f['pelvis'] = P.B['pelvis'].copy()
    wl = [min(1, max(0, 0.5 + (hr[k] - hl[k]) / 0.04)) for k in range(N)]
    wl = [(wl[k - 1] + 2 * wl[k] + wl[(k + 1) % N]) / 4 for k in range(N)]
    lr = [2 * w - 1 for w in wl]                                     # +1: on the left foot, -1: on the right foot
    m1 = [abs(x) for x in lr]; mm = sum(m1) / N
    # ground speed = how fast the planted foot slides back in the in-place loop
    sp = []
    for sd, hh in (('l', hl), ('r', hr)):
        for k in range(N):
            if hh[k] < 0.012 and hh[(k + 1) % N] < 0.012:
                sp.append((tgt[k][sd].y - tgt[(k + 1) % N][sd].y) * FPS)
    sp.sort(); speed = abs(sp[len(sp) // 2]) if sp else 0.7
    # pass 2: style
    out = []
    swing_r = []
    for k, f in enumerate(fr):
        P = Pose(R, f); P.fk()
        x = lr[k]
        hop = st.get('hop', 0) * S * max(0.0, (m1[k] - 0.35) / 0.65) ** 1.5
        dz = st['bounce'] * S * (m1[k] - mm) + hop
        P.translate_world('pelvis', (x * st['side'] * S, 0, dz))
        if st.get('roll_p'): P.rotate_world('pelvis', qrot(YA, -x * st['roll_p']))
        if st.get('twist'):
            ph = 2 * math.pi * k / N
            P.rotate_world('spine_02', qrot(ZA, st['twist'] * 0.5 * math.sin(ph))); P.rotate_world('spine_03', qrot(ZA, st['twist'] * 0.5 * math.sin(ph)))
        if st.get('roll_u'): P.rotate_world('spine_01', qrot(YA, x * st['roll_u'] * 0.5)); P.rotate_world('spine_03', qrot(YA, x * st['roll_u'] * 0.5))
        posture(P, st['lean'], st['head'], st.get('head_roll', 0.0), st.get('shoulders', (0, 0)))
        if st.get('roll_u'): P.rotate_world('neck_01', qrot(YA, -x * st['roll_u'] * 0.8))       # keep the head level
        for sd in ('l', 'r'):
            mode = (st.get('arms') or {}).get(sd, 'swing')
            if st.get('arm_out') and mode == 'swing': P.rotate_world('upperarm_' + sd, qrot(YA, -side_sign(sd) * st['arm_out']))
            if mode == 'swing':
                if st.get('elbow'): flex_elbow(P, sd, st['elbow'])
            elif mode == 'stiff':
                up = P.rot('upperarm_' + sd) @ R.seg('upperarm_' + sd, 'lowerarm_' + sd)
                P.aim('lowerarm_' + sd, 'hand_' + sd, qrot(XA, -0.22).to_matrix() @ up)
                swing_r.append(math.atan2(-up.y, -up.z))
            else:
                arm_to(P, sd, anchor_pt(P, mode))
        if CANE:
            sw = swing_r[-1] if swing_r else 0.0
            knob, _ = cane_tip(P)
            a = 0.30 + 0.9 * sw
            amin = math.acos(max(-1.0, min(1.0, (knob.z - 0.015) / CANE['len'])))
            a = max(a, amin + 0.07)
            cane_set(P, Vector((0.05, -math.sin(a), -math.cos(a))))
        # legs: re-plant (stance width, toe-out, skip lift) with IK; drop the pelvis if a leg cannot reach
        tg = {}
        for sd in ('l', 'r'):
            t = tgt[k][sd].copy(); t.x += side_sign(sd) * st['stance']; t.z += hop; tg[sd] = t
        need = 0.0
        for sd in ('l', 'r'):
            Sx = P.head('thigh_' + sd); L = (R.length('thigh_' + sd, 'calf_' + sd) + R.length('calf_' + sd, 'foot_' + sd)) * 0.995
            D = tg[sd] - Sx
            if D.length > L:
                hz = math.sqrt(max(L * L - D.x ** 2 - D.y ** 2, 0.0)); need = max(need, (-D.z) - hz)
        if need > 0: P.translate_world('pelvis', (0, 0, -need))
        rots = {sd: qrot(ZA, side_sign(sd) * st['toe']).to_matrix() @ rot[k][sd] for sd in 'lr'}
        for sd in ('l', 'r'):
            knee = P.head('calf_' + sd)
            P.ik2('thigh_' + sd, 'calf_' + sd, 'foot_' + sd, tg[sd], knee + Vector((side_sign(sd) * 0.05, -0.6, 0.0)), keep_end_rot=rots[sd])
            P.set_world_rot('ball_' + sd, qrot(ZA, side_sign(sd) * st['toe']).to_matrix() @ rot[k]['b' + sd])
        out.append({n: P.B[n].copy() for n in BONES})
    out.append({n: m.copy() for n, m in out[0].items()})
    return out, speed

# ------------------------------------------------------------------ hand-keyed clips on the standing pose
def resolve(P, sd, v):
    if v is None: return anchor_pt(P, (STY.get('arms') or {}).get(sd, 'hang_' + sd) if (STY.get('arms') or {}).get(sd) not in (None, 'swing', 'stiff') else 'hang_' + sd)
    if isinstance(v, str): return anchor_pt(P, v)
    return P.M['spine_03'] @ (STAND_M['spine_03'].inverted() @ off_pt(sd, v))
def cyc_pair(keys, Tp, t):
    ks = sorted(keys, key=lambda k: k[0]); t = t % Tp
    for i in range(len(ks)):
        t0, v0 = ks[i]; t1, v1 = ks[(i + 1) % len(ks)]
        if i == len(ks) - 1: t1 += Tp
        tt = t if t >= t0 else t + Tp
        if t0 <= tt <= t1: return v0, v1, T.ease((tt - t0) / max(t1 - t0, 1e-6))
    return ks[0][1], ks[0][1], 0.0
HOLD = {sd: (STY.get('arms') or {}).get(sd) for sd in 'lr'}
if NAME == 'GentlemanTopHat': HOLD['r'] = 'cane_knob'
def build_clip(spec):
    Tp = spec['T']; nf = int(round(Tp * FPS)); out = []
    for k in range(nf + 1):
        t = (k % nf) / FPS
        P = STAND.copy(); P.fk()
        br = math.sin(2 * math.pi * t / (Tp / round(Tp / 4.0)))    # breathing, ~4 s, whole number per loop
        px, py, pz = cyc(spec.get('pelvis', [(0, (0, 0, 0))]), Tp, t)
        P.translate_world('pelvis', (px * S, py * S, pz * S - 0.003 * br * S))
        sp_ = cyc(spec.get('spine', [(0, (0, 0, 0))]), Tp, t)
        for n, w in (('spine_01', 0.3), ('spine_02', 0.35), ('spine_03', 0.35)):
            P.rotate_world(n, qrot(XA, sp_[0] * w - (0.012 * br if n == 'spine_03' else 0))); P.rotate_world(n, qrot(ZA, sp_[1] * w)); P.rotate_world(n, qrot(YA, sp_[2] * w))
        hd = list(cyc(spec.get('head', [(0, (0, 0, 0))]), Tp, t)); hd[0] += STY.get('head_bias', 0.0)
        for n, w in (('neck_01', 0.35), ('head', 0.65)):
            P.rotate_world(n, qrot(XA, hd[0] * w)); P.rotate_world(n, qrot(ZA, hd[1] * w)); P.rotate_world(n, qrot(YA, hd[2] * w))
        shd = cyc(spec.get('shoulders', [(0, (0, 0))]), Tp, t)
        for sd, a in zip('lr', shd):
            if a: P.rotate_world('clavicle_' + sd, qrot(YA, -a if sd == 'l' else a))
        ex = {}
        for sd in 'lr':
            if ('foot_' + sd) in spec: ex[sd] = Vector(cyc(spec['foot_' + sd], Tp, t)) * S
        plant_legs(P, extra=ex)
        for sd in 'lr':
            keys = spec.get('hand_' + sd)
            if keys is None and HOLD[sd] is None: continue
            if keys is None: keys = [(0, HOLD[sd])]
            v0, v1, s = cyc_pair(keys, Tp, t)
            if v0 is None and HOLD[sd]: v0 = HOLD[sd]
            if v1 is None and HOLD[sd]: v1 = HOLD[sd]
            if v0 is None and v1 is None and not HOLD[sd]: continue
            a = resolve(P, sd, v0); b = resolve(P, sd, v1); tg = a.lerp(b, s)
            if sd == 'r' and CANE and (v0 == 'cane_knob' or v1 == 'cane_knob'):
                for _ in range(3):
                    palm_off = P.M['hand_r'].to_3x3() @ CANE['knob_local'].to_3d() if False else (P.M['hand_r'] @ CANE['knob_local']) - P.head('hand_r')
                    arm_to(P, 'r', tg - palm_off, sh('r') + Vector((-0.3, 0.3, -0.4)))
                    knob, _ = cane_tip(P); cane_set(P, CANE['tip'] - knob)
            else:
                arm_to(P, sd, tg)
            if CANE and sd == 'r' and not (v0 == 'cane_knob' and v1 == 'cane_knob'):
                knob, tip = cane_tip(P)
                if tip.z < 0.01: cane_set(P, Vector((0.05, -0.6, -0.8)))
        for sd in 'lr':
            if ('point_' + sd) in spec: point_finger(P, sd, cyc(spec['point_' + sd], Tp, t))
        if 'elbow_' + 'l' in spec or 'elbow_r' in spec:
            pass
        out.append({n: P.B[n].copy() for n in BONES})
    return out, nf

# ---- clip specs per character (times in s; hand values: None = hold pose, str = anchor, (out, fwd, up) x arm length from shoulder)
def nods(times, amp=0.10, base=0.0, yaw=0.0):
    ks = []
    for t in times: ks += [(t, (base, yaw, 0.0)), (t + 0.25, (base + amp, yaw, 0.0)), (t + 0.55, (base, yaw, 0.0))]
    return ks
G = {}
G['FishermanOilskin'] = dict(
    Idle=dict(T=8.0, pelvis=[(0, (0, 0, 0)), (4, (0.012, 0, -0.003)), (8, (0, 0, 0))], head=[(0, (0.05, 0, 0)), (4, (0.02, 0.10, 0)), (6.5, (0.06, -0.05, 0))]),
    Idle_Pipe=dict(T=8.0, hand_r=[(0, None), (1.2, 'pipe_bowl'), (3.6, 'pipe_bowl'), (4.6, None)], head=[(0, (0.05, 0, 0)), (1.4, (-0.02, -0.05, 0)), (3.6, (-0.12, 0.05, 0.03)), (5, (0.06, 0.12, 0))],
                   spine=[(0, (0, 0, 0)), (2.0, (-0.04, 0, 0)), (2.8, (0.02, 0, 0)), (4.6, (0, 0, 0))], shoulders=[(0, (0, 0)), (2.0, (0.04, 0.06)), (2.8, (0, 0))]),
    Idle_Sea=dict(T=9.0, head=[(0, (0.04, 0, 0)), (1.5, (-0.05, 0.75, 0)), (6.5, (-0.04, 0.70, 0.03)), (8, (0.04, 0, 0))], spine=[(0, (0, 0, 0)), (1.5, (0, 0.20, 0)), (6.5, (0, 0.18, 0)), (8, (0, 0, 0))],
                  pelvis=[(0, (0, 0, 0)), (2, (0.015, 0, 0)), (7, (0.015, 0, 0)), (8.5, (0, 0, 0))]),
    Talk=dict(T=7.0, hand_r=[(0, None), (1.0, (0.25, -0.85, -0.12)), (2.6, (0.30, -0.88, -0.05)), (3.4, None), (5.2, (0.1, -0.45, -0.55)), (6.2, None)],
              point_r=[(0, 0), (1.0, 1), (2.6, 1), (3.4, 0)], head=[(0, (0.04, 0, 0)), (1.0, (-0.06, -0.35, 0)), (2.8, (-0.04, -0.32, 0)), (3.6, (0.05, 0.02, 0)), (4.6, (0.10, -0.1, 0.05)), (5.0, (0.02, 0.1, -0.03)), (5.6, (0.08, 0, 0))],
              spine=[(0, (0, 0, 0)), (1.0, (0.03, -0.12, 0)), (3.0, (0.02, -0.1, 0)), (4.0, (0.05, 0, 0))], pelvis=[(0, (0, 0, 0)), (3.5, (-0.012, 0, 0)), (7, (0, 0, 0))]),
    Listen=dict(T=7.0, head=nods([1.2, 4.4], 0.08, 0.06) + [(6.5, (0.05, 0.04, 0.04))], hand_r=[(0, None), (2.2, 'pipe_bowl'), (3.6, 'pipe_bowl'), (4.3, None)],
                pelvis=[(0, (0, 0, 0)), (3.5, (0.01, 0, -0.002)), (7, (0, 0, 0))]),
)
G['FishermanKnit'] = dict(
    Idle=dict(T=6.0, pelvis=[(0, (0, 0, 0)), (3, (-0.01, 0, 0))], head=[(0, (0.08, 0, 0)), (3, (0.06, -0.08, 0))], shoulders=[(0, (0.06, 0.06)), (1.5, (0.10, 0.10)), (3, (0.06, 0.06))]),
    Idle_Sea=dict(T=9.0, hand_r=[(0, None), (1.6, 'brow_r'), (6.0, 'brow_r'), (7.2, None)], head=[(0, (0.08, 0, 0)), (1.6, (-0.10, -0.55, 0)), (4.0, (-0.08, -0.75, 0)), (6.0, (-0.10, -0.55, 0)), (7.4, (0.08, 0, 0))],
                  spine=[(0, (0, 0, 0)), (1.6, (-0.03, -0.22, 0)), (6.0, (-0.03, -0.25, 0)), (7.4, (0, 0, 0))], pelvis=[(0, (0, 0, 0)), (1.6, (-0.015, 0, 0)), (6.5, (-0.015, 0, 0)), (8, (0, 0, 0))]),
    Idle_Stamp=dict(T=5.0, foot_l=[(0, (0, 0, 0)), (0.8, (0, 0.02, 0.07)), (1.1, (0, 0, 0)), (5, (0, 0, 0))], foot_r=[(0, (0, 0, 0)), (2.2, (0, 0, 0)), (2.6, (0, 0.02, 0.07)), (2.9, (0, 0, 0))],
                    pelvis=[(0, (0, 0, 0)), (0.8, (-0.03, 0, 0)), (1.6, (0, 0, 0)), (2.6, (0.03, 0, 0)), (3.4, (0, 0, 0))], shoulders=[(0, (0.08, 0.08)), (1.0, (0.16, 0.16)), (3.0, (0.08, 0.08))]),
    Talk=dict(T=6.0, hand_l=[(0, None), (0.9, (0.18, -0.55, -0.50)), (2.4, (0.22, -0.60, -0.45)), (3.3, None)], head=nods([1.0, 2.2], 0.07, 0.05) + [(4.0, (0.06, 0.12, 0)), (5.2, (0.08, 0, 0))],
              spine=[(0, (0, 0, 0)), (1.0, (0.04, 0.08, 0)), (2.6, (0.03, 0.06, 0)), (3.5, (0, 0, 0))], shoulders=[(0, (0.08, 0.08)), (4.2, (0.14, 0.14)), (4.8, (0.08, 0.08))]),
    Listen=dict(T=6.0, head=nods([0.8, 3.6], 0.09, 0.07), pelvis=[(0, (0, 0, 0)), (3, (0.01, 0, 0))], shoulders=[(0, (0.07, 0.07)), (2, (0.10, 0.10)), (4, (0.07, 0.07))]),
)
G['SailorStriped'] = dict(
    Idle=dict(T=4.0, pelvis=[(0, (0, 0, 0)), (2, (0.02, 0, 0))], head=[(0, (-0.03, 0, 0)), (2, (-0.03, 0.15, 0))], hand_l=[(0, 'hip_l')], hand_r=[(0, 'hip_r')]),
    Idle_Hitch=dict(T=6.0, hand_l=[(0, None), (0.8, 'hip_l'), (1.4, 'hip_l'), (2.2, None)], hand_r=[(0, None), (0.8, 'hip_r'), (1.4, 'hip_r'), (2.2, None)],
                    pelvis=[(0, (0, 0, 0)), (0.9, (0, 0, -0.015)), (1.3, (0, 0, 0.01)), (2.0, (0, 0, 0)), (3.5, (0.025, 0, 0)), (5.0, (-0.02, 0, 0))],
                    shoulders=[(0, (0, 0)), (3.0, (0.08, 0)), (3.6, (0, 0.08)), (4.2, (0, 0))], head=[(0, (-0.03, 0, 0)), (3.5, (-0.06, 0.4, 0)), (5, (-0.03, -0.2, 0))]),
    Idle_Sea=dict(T=8.0, head=[(0, (-0.03, 0, 0)), (1.2, (-0.08, -0.7, 0)), (5.5, (-0.10, -0.65, 0)), (7, (-0.03, 0, 0))], spine=[(0, (0, 0, 0)), (1.2, (0, -0.18, 0)), (5.5, (0, -0.2, 0)), (7, (0, 0, 0))],
                  hand_l=[(0, 'back_clasp_l')], hand_r=[(0, 'back_clasp_r')]),
    Talk=dict(T=5.0, hand_l=[(0, None), (0.7, (0.35, -0.5, -0.35)), (1.6, (0.45, -0.45, -0.30)), (2.4, None), (3.6, (0.3, -0.55, -0.4)), (4.3, None)],
              hand_r=[(0, None), (0.7, (0.35, -0.5, -0.35)), (1.6, (0.45, -0.45, -0.30)), (2.4, None), (3.1, (0.15, -0.70, -0.2)), (4.0, None)],
              head=[(0, (-0.03, 0, 0)), (0.8, (-0.08, 0.05, 0.06)), (1.8, (0.04, -0.05, -0.04)), (3.0, (-0.06, 0.1, 0)), (4.2, (0.02, 0, 0))],
              spine=[(0, (0, 0, 0)), (1.0, (-0.04, 0, 0.04)), (2.4, (0.03, 0, -0.03)), (3.6, (0.02, 0.1, 0))], pelvis=[(0, (0, 0, 0)), (1.5, (0.02, 0, 0)), (3.5, (-0.02, 0, 0))]),
    Listen=dict(T=5.0, hand_l=[(0, 'hip_l')], hand_r=[(0, 'hip_r')], head=nods([1.0, 3.2], 0.08, -0.02) + [(2.2, (-0.02, 0.08, 0.06))], pelvis=[(0, (0, 0, 0)), (2.5, (0.025, 0, 0))]),
)
G['DockWorker'] = dict(
    Idle=dict(T=5.0, pelvis=[(0, (0, 0, 0)), (2.5, (-0.01, 0, -0.004))], head=[(0, (-0.05, 0, 0.1)), (2.5, (-0.04, 0.1, 0.1))], spine=[(0, (0.12, 0, 0))]),
    Idle_Shrug=dict(T=6.0, shoulders=[(0, (0, 0.06)), (0.8, (0, 0.20)), (1.1, (0, 0.04)), (1.5, (0, 0.08))], pelvis=[(0, (0, 0, 0)), (0.8, (0, 0, -0.03)), (1.1, (0, 0, 0.01)), (1.6, (0, 0, 0))],
                    hand_l=[(0, None), (2.6, (-0.3, -0.35, 0.42)), (3.0, (-0.1, -0.38, 0.45)), (3.4, (-0.3, -0.35, 0.42)), (4.4, None)], head=[(0, (-0.05, 0, 0.1)), (2.6, (0.12, 0.1, 0.05)), (3.4, (0.12, -0.05, 0.05)), (4.6, (-0.05, 0, 0.1))],
                    spine=[(0, (0.12, 0, 0)), (0.8, (0.20, 0, 0)), (1.6, (0.12, 0, 0))]),
    Talk=dict(T=6.0, hand_l=[(0, None), (0.8, (0.20, -0.65, -0.45)), (1.2, (0.22, -0.72, -0.40)), (1.6, (0.20, -0.65, -0.45)), (2.0, (0.22, -0.72, -0.40)), (2.8, None), (4.2, (0.3, -0.5, -0.5)), (5.0, None)],
              point_l=[(0, 0), (0.8, 1), (2.0, 1), (2.8, 0)], head=[(0, (-0.05, 0, 0.1)), (1.0, (0.02, -0.08, 0.06)), (2.2, (-0.08, 0.05, 0.1)), (4.0, (0.05, 0.1, 0.08)), (5.0, (-0.05, 0, 0.1))],
              spine=[(0, (0.10, 0, 0)), (1.0, (0.16, -0.06, 0)), (2.6, (0.10, 0, 0))], shoulders=[(0, (0, 0.06)), (4.4, (0.08, 0.14)), (4.9, (0, 0.06))]),
    Listen=dict(T=6.0, head=nods([1.0, 3.8], 0.09, -0.04) + [(5.0, (-0.04, 0, 0.12))], spine=[(0, (0.12, 0, 0))], pelvis=[(0, (0, 0, 0)), (3, (0.012, 0, 0))]),
)
G['GentlemanTopHat'] = dict(
    Idle=dict(T=6.0, head=[(0, (-0.08, 0, 0)), (3, (-0.09, 0.12, 0))], hand_l=[(0, 'behind_back')], pelvis=[(0, (0, 0, 0)), (3, (0.006, 0, 0))]),
    Idle_Watch=dict(T=8.0, hand_l=[(0, 'behind_back'), (1.2, 'watch_l'), (1.8, 'watch_up_l'), (4.8, 'watch_up_l'), (5.4, 'watch_l'), (6.6, 'behind_back')],
                    head=[(0, (-0.08, 0, 0)), (1.8, (0.38, 0.05, 0)), (4.8, (0.36, 0.06, 0)), (6.0, (-0.10, -0.15, 0)), (7.2, (-0.08, 0, 0))], spine=[(0, (0, 0, 0)), (1.8, (0.05, 0.05, 0)), (4.8, (0.05, 0.05, 0)), (6.0, (0, 0, 0))]),
    Idle_Survey=dict(T=8.0, hand_l=[(0, 'behind_back')], head=[(0, (-0.08, 0, 0)), (1.5, (-0.12, 0.55, 0)), (3.5, (-0.12, 0.5, 0)), (5.0, (-0.12, -0.5, 0)), (6.5, (-0.10, -0.45, 0))],
                     spine=[(0, (-0.03, 0, 0)), (1.5, (-0.04, 0.12, 0)), (5.0, (-0.04, -0.12, 0)), (7, (-0.03, 0, 0))]),
    Talk=dict(T=7.0, hand_l=[(0, 'behind_back'), (0.9, (0.10, -0.55, -0.38)), (1.7, (0.08, -0.60, -0.25)), (2.6, (0.12, -0.52, -0.40)), (3.4, 'behind_back'), (4.6, (-0.2, -0.38, 0.30)), (5.8, (-0.2, -0.38, 0.30)), (6.4, 'behind_back')],
              point_l=[(0, 0), (1.0, 1), (2.6, 1), (3.3, 0)], head=[(0, (-0.10, 0, 0)), (1.2, (-0.14, 0.05, 0)), (2.0, (-0.06, 0.04, 0)), (2.8, (-0.14, 0, 0)), (4.6, (0.06, -0.1, 0.05)), (5.8, (0.04, -0.1, 0.05)), (6.6, (-0.10, 0, 0))],
              spine=[(0, (-0.04, 0, 0)), (1.6, (-0.07, 0.06, 0)), (3.4, (-0.04, 0, 0))], pelvis=[(0, (0, 0, 0)), (3.5, (0.006, 0, 0))]),
    Listen=dict(T=7.0, hand_l=[(0, 'behind_back'), (1.5, 'chin_l'), (4.5, 'chin_l'), (5.6, 'behind_back')], head=[(0, (-0.06, 0, 0)), (1.5, (0.06, 0.0, 0.05)), (3.0, (0.12, 0.0, 0.06)), (3.3, (0.04, 0.0, 0.05)), (4.5, (0.06, 0, 0.05)), (5.8, (-0.06, 0, 0))],
                pelvis=[(0, (0, 0, 0)), (3.5, (-0.006, 0, 0))]),
)
G['WomanBonnet'] = dict(
    Idle=dict(T=4.0, head=[(0, (0.03, 0, 0)), (1.6, (0.02, -0.15, 0)), (3.0, (0.03, 0.12, 0))], pelvis=[(0, (0, 0, 0)), (2, (0.01, 0, 0))]),
    Idle_Shawl=dict(T=6.0, hand_l=[(0, None), (0.6, (-0.15, -0.30, -0.25)), (1.2, None)], hand_r=[(0, None), (0.6, (-0.18, -0.32, -0.20)), (1.2, None)],
                    shoulders=[(0, (0, 0)), (0.6, (0.12, 0.12)), (1.3, (0.03, 0.03))], head=[(0, (0.03, 0, 0)), (2.0, (0.0, 0.45, 0)), (3.2, (0.0, 0.40, 0)), (4.2, (0.0, -0.45, 0)), (5.2, (0.02, -0.4, 0))],
                    spine=[(0, (0, 0, 0)), (2.0, (0, 0.1, 0)), (4.2, (0, -0.1, 0)), (5.6, (0, 0, 0))]),
    Talk=dict(T=5.0, hand_r=[(0, None), (0.6, (0.12, -0.55, -0.42)), (1.2, (0.18, -0.50, -0.38)), (1.8, (0.10, -0.55, -0.45)), (2.5, None), (3.4, (0.15, -0.48, -0.32)), (4.2, None)],
              head=[(0, (0.03, 0, 0)), (0.7, (0.0, 0.05, 0.08)), (1.6, (0.06, -0.04, -0.05)), (2.6, (0.02, 0.06, 0.07)), (3.6, (0.08, 0, 0)), (4.4, (0.03, 0, 0))],
              spine=[(0, (0, 0, 0)), (1.0, (0.04, 0.05, 0)), (2.5, (0, 0, 0))]),
    Listen=dict(T=5.0, head=nods([0.8, 2.4, 3.8], 0.07, 0.04) + [(1.6, (0.04, 0.0, 0.08))], pelvis=[(0, (0, 0, 0)), (2.5, (0.008, 0, 0))]),
)
G['GirlPinafore'] = dict(
    Idle=dict(T=4.0, hand_l=[(0, 'clasp_l')], hand_r=[(0, 'clasp_r')], pelvis=[(0, (0, 0, 0)), (1, (0.02, 0, 0)), (2, (0, 0, 0)), (3, (-0.02, 0, 0))], spine=[(0, (0, 0, 0)), (1, (0, 0.12, 0)), (3, (0, -0.12, 0))]),
    Idle_Fidget=dict(T=5.0, hand_l=[(0, 'back_clasp_l')], hand_r=[(0, 'back_clasp_r')], pelvis=[(0, (0, 0, 0)), (0.6, (0, 0, 0.03)), (0.9, (0, 0, -0.01)), (1.3, (0, 0, 0.03)), (1.6, (0, 0, -0.01)), (2.0, (0, 0, 0)), (3.5, (0.02, 0, 0)), (4.3, (-0.02, 0, 0))],
                     foot_r=[(0, (0, 0, 0)), (2.6, (0, 0, 0)), (3.0, (0.02, -0.06, 0.08)), (3.4, (0.02, -0.04, 0.05)), (3.8, (0, 0, 0))],
                     head=[(0, (0.0, 0, 0)), (1.0, (-0.08, 0.1, 0.08)), (2.2, (0.10, -0.1, -0.06)), (3.4, (0.12, 0, 0)), (4.4, (0, 0.2, 0))], spine=[(0, (0, 0, 0)), (3.5, (0, 0.2, 0)), (4.3, (0, -0.2, 0))]),
    Talk=dict(T=4.0, hand_l=[(0, 'clasp_l'), (0.5, (0.3, -0.45, -0.45)), (1.2, (0.35, -0.45, -0.40)), (1.8, 'clasp_l')], hand_r=[(0, 'clasp_r'), (0.5, (0.3, -0.45, -0.45)), (1.2, (0.35, -0.45, -0.40)), (1.8, 'clasp_r'), (2.6, (0.2, -0.7, -0.15)), (3.3, 'clasp_r')],
              point_r=[(0, 0), (2.4, 0), (2.6, 1), (3.1, 1), (3.3, 0)], pelvis=[(0, (0, 0, 0)), (0.6, (0, 0, 0.02)), (1.0, (0, 0, 0)), (2.5, (0.015, 0, 0))],
              head=[(0, (0, 0, 0)), (0.6, (-0.08, 0.05, 0.1)), (1.5, (0.04, -0.05, -0.08)), (2.6, (-0.06, 0.15, 0)), (3.4, (0.02, 0, 0))]),
    Listen=dict(T=4.0, hand_l=[(0, 'back_clasp_l')], hand_r=[(0, 'back_clasp_r')], head=nods([0.6, 2.4], 0.1, 0.02) + [(1.4, (0.0, 0.0, 0.12))],
                pelvis=[(0, (0, 0, 0)), (1, (0.02, 0, 0)), (3, (-0.02, 0, 0))], spine=[(0, (0, 0, 0)), (1, (0, 0.15, 0)), (3, (0, -0.15, 0))]),
)
G['BoyCap'] = dict(
    Idle=dict(T=4.0, pelvis=[(0, (0, 0, 0)), (1, (0.02, 0, 0)), (3, (-0.02, 0, 0))], head=[(0, (-0.05, 0, 0)), (1, (-0.05, 0.3, 0)), (2.5, (-0.05, -0.3, 0))], hand_l=[(0, 'pocket_l')]),
    Idle_Fidget=dict(T=6.0, hand_r=[(0, None), (0.8, 'cap_r'), (1.6, 'cap_r'), (2.2, None)], hand_l=[(0, 'pocket_l')],
                     foot_r=[(0, (0, 0, 0)), (3.2, (0, 0.06, 0.05)), (3.6, (0.0, -0.18, 0.06)), (3.9, (0, -0.1, 0.0)), (4.6, (0, 0, 0))],
                     pelvis=[(0, (0, 0, 0)), (3.2, (0.03, 0, 0)), (4.6, (0, 0, 0))], head=[(0, (-0.05, 0, 0)), (0.8, (0.12, 0.05, 0.1)), (2.2, (0.0, 0.0, 0.0)), (3.2, (0.25, -0.05, 0)), (4.6, (-0.05, 0.4, 0)), (5.4, (-0.05, -0.3, 0))]),
    Talk=dict(T=4.0, hand_l=[(0, 'pocket_l'), (0.5, (0.3, -0.5, -0.30)), (1.1, (0.40, -0.45, -0.25)), (1.7, 'pocket_l')], hand_r=[(0, None), (0.4, (0.2, -0.8, -0.05)), (1.4, (0.25, -0.85, 0.05)), (2.0, None), (2.8, (0.4, -0.5, -0.35)), (3.4, None)],
              point_r=[(0, 0), (0.4, 1), (1.4, 1), (2.0, 0)], pelvis=[(0, (0, 0, 0)), (0.5, (0, 0, 0.02)), (0.8, (0, 0, 0)), (2.0, (-0.02, 0, 0)), (3.0, (0.02, 0, 0))],
              head=[(0, (-0.05, 0, 0)), (0.5, (-0.1, -0.3, 0)), (1.4, (-0.08, -0.25, 0)), (2.2, (0.05, 0.05, 0.08)), (3.2, (-0.05, 0.1, -0.05))], spine=[(0, (0, 0, 0)), (0.6, (0.06, -0.12, 0)), (1.6, (0.03, -0.1, 0)), (2.6, (0, 0.05, 0))]),
    Listen=dict(T=4.0, hand_l=[(0, 'pocket_l')], hand_r=[(0, 'pocket_r')], head=nods([0.5, 2.6], 0.12, -0.03) + [(1.5, (-0.04, 0.25, 0)), (3.4, (-0.04, -0.2, 0))],
                pelvis=[(0, (0, 0, 0)), (1, (0.025, 0, 0)), (2, (0, 0, 0)), (3, (-0.025, 0, 0))], foot_l=[(0, (0, 0, 0)), (1.8, (0, 0, 0)), (2.1, (0.0, -0.04, 0.04)), (2.4, (0, 0, 0))]),
)
SPEC = G[NAME]

# ------------------------------------------------------------------ clothing re-weight (skirts, coat skirts / tails, aprons) to cut leg clipping
def sstep(a, b, x): t = min(max((x - a) / (b - a), 0), 1); return t * t * (3 - 2 * t)
TUBES = [o for o in (M('Skirt'), M('CoatSkirt'), M('CoatTails')) if o]
PANELS = [o for o in (M('Apron'),) if o]
LEGS = [o for o in (M('Trousers'), M('Boots'), M('Breeches'), M('Stockings')) if o]
if NAME == 'GirlPinafore' and M('Skirt'): pass
REST_CO = {o.name: [v.co.copy() for v in o.data.vertices] for o in TUBES + PANELS}
PEL = rh('pelvis')
def reweight_tube(o, split, share, pmin, push):
    co = REST_CO[o.name]; zt = max(v.z for v in co); zb = min(v.z for v in co)
    for g in ('pelvis', 'spine_01', 'thigh_l', 'thigh_r'):
        if g not in o.vertex_groups: o.vertex_groups.new(name=g)
    vg = {g.name: g for g in o.vertex_groups}
    for g in vg.values(): g.remove(list(range(len(co))))
    for i, v0 in enumerate(co):
        s = (zt - v0.z) / max(zt - zb, 0.05)
        q = Vector((v0.x - PEL.x, v0.y - PEL.y, 0)); r = q.length
        v = o.data.vertices[i]
        v.co = v0 + (q.normalized() * push * max(0, s - 0.2) ** 1.3 if r > 1e-4 else Vector())
        wp = max(pmin, 1.0 - 2.0 * max(0, s - 0.05)); rest_ = 1 - wp
        wl = sstep(-split, split, (v0.x - PEL.x) / 0.16)
        vg['pelvis'].add([i], wp, 'REPLACE')
        if rest_ > 0:
            if s < 0.12: vg['spine_01'].add([i], rest_, 'REPLACE')
            else:
                if rest_ * share * wl > 1e-4: vg['thigh_l'].add([i], rest_ * share * wl, 'REPLACE')
                if rest_ * share * (1 - wl) > 1e-4: vg['thigh_r'].add([i], rest_ * share * (1 - wl), 'REPLACE')
                vg['spine_01'].add([i], rest_ * (1 - share), 'REPLACE')
    o.data.update()
def reweight_panel(o, split, share, pmin, push):
    co = REST_CO[o.name]; z0 = min(v.z for v in co)
    for g in ('pelvis', 'spine_01', 'spine_02', 'thigh_l', 'thigh_r'):
        if g not in o.vertex_groups: o.vertex_groups.new(name=g)
    vg = {g.name: g for g in o.vertex_groups}
    for g in vg.values(): g.remove(list(range(len(co))))
    for i, v0 in enumerate(co):
        v = o.data.vertices[i]; tt = sstep(HIP_Z + 0.05, z0, v0.z)
        v.co = v0 + Vector((0, -push * tt ** 1.3, 0))
        if v0.z > HIP_Z + 0.05: groups = {'spine_02': 0.5, 'spine_01': 0.5} if v0.z > HIP_Z + 0.2 else {'spine_01': 0.6, 'pelvis': 0.4}
        else:
            wl = sstep(-split, split, (v0.x - PEL.x) / 0.12)
            groups = {'pelvis': max(pmin, 1 - share * tt), 'thigh_l': min(share * tt, 1 - pmin) * wl, 'thigh_r': min(share * tt, 1 - pmin) * (1 - wl)}
        for g, w in groups.items():
            if w > 0.001: vg[g].add([i], w, 'REPLACE')
    o.data.update()
def stretch(o, frames):
    me = o.data; edges = [(e.vertices[0], e.vertices[1]) for e in me.edges]
    L0 = [(me.vertices[a].co - me.vertices[b].co).length for a, b in edges]
    worst = 1.0
    for f in frames:
        sc.frame_set(f); dg = bpy.context.evaluated_depsgraph_get(); e_ = o.evaluated_get(dg); m2 = e_.to_mesh()
        for (a, b), l0 in zip(edges, L0):
            if l0 > 1e-4: worst = max(worst, (m2.vertices[a].co - m2.vertices[b].co).length / l0)
        e_.to_mesh_clear()
    return worst

# ------------------------------------------------------------------ build everything
for o in meshes:
    for mdf in o.modifiers:
        if mdf.type == 'ARMATURE': mdf.object = rig_ob
if rig_ob.animation_data is None: rig_ob.animation_data_create()
for t in list(rig_ob.animation_data.nla_tracks): rig_ob.animation_data.nla_tracks.remove(t)
# baseline clip metric with v4 walk + v4 weights
rig_ob.animation_data.action = base_act
if hasattr(rig_ob.animation_data, 'action_slot') and base_act.slots: rig_ob.animation_data.action_slot = base_act.slots[0]
legs_for = LEGS + ([M('Skirt')] if NAME == 'GirlPinafore' else [])
CM_V4 = T.clip_metric(sc, rig_ob, TUBES, [], LEGS, range(1, 33)) if TUBES else {}
CMP_V4 = T.clip_metric(sc, rig_ob, [], PANELS, legs_for, range(1, 33)) if PANELS else {}
walk_frames, SPEED = build_walk()
NW = len(walk_frames) - 1
walk = T.write_action(rig_ob, NAME + '_Walk_v5tmp', walk_frames)
rig_ob.animation_data.action = walk
if hasattr(rig_ob.animation_data, 'action_slot') and walk.slots: rig_ob.animation_data.action_slot = walk.slots[0]
WF = range(1, NW + 1)
CM_NEW_V4W = T.clip_metric(sc, rig_ob, TUBES, [], LEGS, WF) if TUBES else {}
CMP_NEW_V4W = T.clip_metric(sc, rig_ob, [], PANELS, legs_for, WF) if PANELS else {}
BEST = {}
for o in TUBES + PANELS:
    st0 = stretch(o, WF); best = None
    if NAME == 'GirlPinafore' and o in PANELS: continue          # the pinafore copies the dress weights below (moves with it)
    cands = [(sp, sh_, pm, pu) for sp in (0.9, 0.55, 0.35) for sh_ in (0.8, 0.95, 1.0) for pm in (0.2, 0.1, 0.05) for pu in (0.0, 0.015, 0.03, 0.045)]
    for c in cands:
        (reweight_tube if o in TUBES else reweight_panel)(o, *c)
        m = T.clip_metric(sc, rig_ob, [o] if o in TUBES else [], [o] if o in PANELS else [], legs_for if o in PANELS else LEGS, WF)
        stv = stretch(o, range(1, NW + 1, 3))
        score = m['sum_count'] + 400 * max(0, stv - max(1.75, st0 + 0.15)) + 10 * c[3] * 100
        if best is None or score < best[0]: best = (score, c, m, stv)
    (reweight_tube if o in TUBES else reweight_panel)(o, *best[1])
    BEST[o.name] = dict(params=dict(split=best[1][0], thigh_share=best[1][1], pelvis_min=best[1][2], hem_push_m=best[1][3]), metric=best[2], stretch=round(best[3], 3), stretch_v4_weights=round(st0, 3))
    print("REWEIGHT", o.name, BEST[o.name])
if NAME == 'GirlPinafore' and PANELS and M('Skirt'):
    # pinafore over the dress: copy the dress's skin weights from the nearest dress vertex, so the two layers move together
    from mathutils.kdtree import KDTree
    sk = M('Skirt'); kd = KDTree(len(sk.data.vertices))
    for i, v in enumerate(sk.data.vertices): kd.insert(v.co, i)
    kd.balance(); ap = PANELS[0]; sgn = {g.index: g.name for g in sk.vertex_groups}
    SKR = REST_CO[sk.name]
    for i, v0 in enumerate(REST_CO[ap.name]):
        _, j, _ = kd.find(v0); low = v0.z < HIP_Z + 0.05
        nrm = ap.data.vertices[i].normal.copy(); nrm.z = 0
        ap.data.vertices[i].co = v0 + ((sk.data.vertices[j].co - SKR[j]) + (nrm.normalized() * 0.012 if nrm.length > 1e-4 else Vector())) * (1.0 if low else 0.0)
    for g in ap.vertex_groups: g.remove(list(range(len(ap.data.vertices))))
    for v in ap.data.vertices:
        v0 = REST_CO[ap.name][v.index]
        if v0.z > HIP_Z + 0.08: groups = {'spine_02': 0.5, 'spine_01': 0.5} if v0.z > HIP_Z + 0.2 else {'spine_01': 0.6, 'pelvis': 0.4}
        else:
            _, j, _ = kd.find(v0); groups = {sgn[g.group]: g.weight for g in sk.data.vertices[j].groups}
        for gname, w in groups.items():
            vg_ = ap.vertex_groups.get(gname) or ap.vertex_groups.new(name=gname)
            if w > 0.001: vg_.add([v.index], w, 'REPLACE')
    ap.data.update()
    BEST[ap.name] = dict(params='weights copied from the nearest dress vertex (layers move together)', stretch=round(stretch(ap, range(1, NW + 1, 3)), 3))
CM_FIX = T.clip_metric(sc, rig_ob, TUBES, [], LEGS, WF) if TUBES else {}
CMP_FIX = T.clip_metric(sc, rig_ob, [], PANELS, legs_for, WF) if PANELS else {}
print("CLIP", NAME, "v4walk+v4w", CM_V4, CMP_V4, "| v5walk+v4w", CM_NEW_V4W, CMP_NEW_V4W, "| v5walk+v5w", CM_FIX, CMP_FIX)

ACTS = [(NAME + '_Walk', walk_frames)]
CLIPS = {}
for cn, spec in SPEC.items():
    fr, nf = build_clip(spec); ACTS.append((NAME + '_' + cn, fr)); CLIPS[NAME + '_' + cn] = dict(frames=nf, seconds=spec['T'])
    print("CLIP", cn, nf)
rig_ob.animation_data.action = None
for a in list(bpy.data.actions): bpy.data.actions.remove(a)
for an, fr in ACTS:
    a = T.write_action(rig_ob, an, fr)
    tr = rig_ob.animation_data.nla_tracks.new(); tr.name = an; tr.strips.new(an, 1, a); tr.mute = an != NAME + '_Walk'
# cane-tip / foot ground check over the walk
rig_ob.animation_data.action = bpy.data.actions[NAME + '_Walk']
for t in rig_ob.animation_data.nla_tracks: t.mute = True
mins = []
for f in WF:
    sc.frame_set(f); pb = rig_ob.pose.bones
    mins.append(min(pb['foot_l'].head.z, pb['foot_r'].head.z, pb['ball_l'].head.z, pb['ball_r'].head.z))
GROUND = dict(min_foot_head_z=round(min(mins), 4), max_lowest_joint_z=round(max(mins), 4))
if CANE:
    tz = []
    for f in WF:
        sc.frame_set(f); dg = bpy.context.evaluated_depsgraph_get(); o = bpy.data.objects[PROP['cane']]; e = o.evaluated_get(dg); me = e.to_mesh()
        tz.append(min((o.matrix_world @ v.co).z for v in me.vertices)); e.to_mesh_clear()
    GROUND['cane_min_z'] = round(min(tz), 4)
rig_ob.animation_data.action = None
for t in rig_ob.animation_data.nla_tracks: t.mute = t.name != NAME + '_Walk'
def tris(o): o.data.calc_loop_triangles(); return len(o.data.loop_triangles)
TRI = {o.name: tris(o) for o in meshes}; TOT = sum(TRI.values())
rig_ob['townsperson'] = NAME; rig_ob['walk_speed_mps'] = round(SPEED, 3)
for s_ in bpy.context.selected_objects: s_.select_set(False)
rig_ob.select_set(True)
for o in rig_ob.children: o.select_set(True)
bpy.context.view_layer.objects.active = rig_ob
bpy.ops.export_scene.gltf(filepath=OUT_GLB, export_format='GLB', use_selection=True, export_animations=True,
                          export_animation_mode='NLA_TRACKS', export_force_sampling=True, export_def_bones=False,
                          export_optimize_animation_size=True, export_extras=True, export_yup=True)
bpy.ops.wm.save_as_mainfile(filepath=OUT_BLEND, compress=True)
meta = dict(name=NAME, glb='townsfolk/%s.glb' % NAME, root_node=NAME + '.rig', tris=TOT, tris_by_mesh=TRI, height_m=round(HEIGHT, 3),
            walk=dict(clip=NAME + '_Walk', frames=NW, seconds=round(NW / FPS, 3), ground_speed_mps=round(SPEED, 3), style=STY['desc'],
                      params={k: v for k, v in STY.items() if k not in ('desc',)}),
            clips=CLIPS, props=PROP, ground=GROUND,
            clipping=dict(metric='leg vertices outside the skirt tube / in front of the apron panel, summed over the walk frames',
                          v4_walk_v4_weights=CM_V4 or CMP_V4, v5_walk_v4_weights=CM_NEW_V4W or CMP_NEW_V4W, v5_walk_v5_weights=CM_FIX or CMP_FIX, reweight=BEST))
json.dump(meta, open(OUT_JSON, 'w'), indent=1)
print("EXPORTED", OUT_GLB, "tris", TOT, "speed %.3f" % SPEED, json.dumps(GROUND))
