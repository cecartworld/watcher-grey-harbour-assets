"""Salvoltar_Figure_PLACEHOLDER.glb - the swappable fortune-teller automaton for INT_ARCADE's Salvoltar cabinet.
PLACEHOLDER look (CEC will send the real reference): waist-up gentleman automaton with a Salvador Dali face - long waxed moustache
whose tips sweep straight up past the cheeks, wide intense staring eyes under heavy arched brows, slicked dark hair (v2: no bowler, glossy, combed straight back),
teal suit, white shirt, gold tie, long pale hands hovering over the crystal ball (the ball is NOT part of the figure: it is
INT_ARCADE_Salvoltar_Orb_Glow on the cabinet).
Local space (Godot): root = the cabinet's INT_ARCADE_Salvoltar_FigureMount (waist pivot) at the origin, +Y up, figure faces +Z,
its left hand is +X. Orb centre in this space: (0, 0.02, 0.24), radius 0.11.
Rig: root, spine, chest, neck, head, jaw, brow, eyelid_L/R, upperarm/forearm/hand L/R, fingers_L/R_1/_2 (2-bone finger groups).
v2: smooth joint skinning (2-bone blends across spine/neck/shoulder/elbow/wrist); fingers, jaw, lids rigid. Clips: Salvoltar_Idle (4 s loop), Salvoltar_Fortune (8 s: wake, gaze with hands circling the
orb, speak, left hand gestures to the FORTUNE slot, back to idle pose).
Colour: vertex colour with a soft studio + purple-orb underlight baked in (same tone as the v3 interiors), so it matches the room
under an unshaded material. One material, one draw call.
blender -b --factory-startup -P build_salvoltar_figure.py  ->  glb/Salvoltar_Figure_PLACEHOLDER.glb, blend/Salvoltar_Figure_PLACEHOLDER.blend"""
import bpy, bmesh, math, json, os, sys
from mathutils import Vector, Matrix, Euler, Quaternion
from mathutils.bvhtree import BVHTree
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(HERE); sys.path.insert(0, HERE)
bpy.ops.wm.read_factory_settings(use_empty=True)
import arcade_kit as K
from arcade_kit import MB, g
sc = bpy.context.scene; sc.render.fps = 24
C = dict(skin=(0.56, 0.545, 0.53), skind=(0.42, 0.40, 0.39), hair=(0.03, 0.027, 0.03), hat=(0.026, 0.025, 0.03), band=(0.075, 0.065, 0.075),
         suit=(0.075, 0.40, 0.40), suitd=(0.05, 0.28, 0.29), hairhi=(0.13, 0.12, 0.13), shirt=(0.62, 0.62, 0.60), tie=(0.56, 0.38, 0.07), vest=(0.07, 0.065, 0.075),
         eyew=(0.80, 0.80, 0.78), iris=(0.016, 0.014, 0.018), irisr=(0.10, 0.07, 0.04), brow=(0.025, 0.022, 0.025), lip=(0.16, 0.07, 0.07), mouth=(0.03, 0.01, 0.012))
M = K.mat_vc('Salvoltar_Figure_VC')
PARTS = []    # (object, bone)
def part(bone, name, build, smooth=False):
    m = MB(); build(m); o = m.tomesh('SF_' + name, [M], smooth=smooth); PARTS.append((o, bone)); return o
# ---------------- body ----------------
part('spine', 'Torso', lambda m: m.loftg([(-0.14, 0.150, 0.100, 0, 0.0), (-0.02, 0.146, 0.098, 0, 0.0), (0.12, 0.155, 0.102, 0, 0.005), (0.20, 0.165, 0.105, 0, 0.004)], 16, C['suit'], (True, False)))
part('chest', 'Chest', lambda m: m.loftg([(0.20, 0.165, 0.105, 0, 0.004), (0.28, 0.182, 0.108, 0, 0.0), (0.36, 0.200, 0.100, 0, -0.01), (0.41, 0.186, 0.090, 0, -0.015), (0.445, 0.105, 0.068, 0, -0.012)], 16, C['suit'], (False, True)))
def front(y, x=0.0):    # approx jacket front surface z at height y (for the shirt / tie / lapels)
    hz = 0.105 if y < 0.28 else 0.108 - (y - 0.28) * 0.22; cz = 0.004 - max(0, y - 0.2) * 0.07
    hx = 0.165 + (y - 0.2) * 0.2; t = min(0.95, abs(x) / hx); return cz + hz * math.sqrt(1 - t * t)
def shirt(m):
    m.quadg([(0.062, 0.445, front(0.445, 0.062) + 0.002), (0.0, 0.215, front(0.215) + 0.002), (-0.062, 0.445, front(0.445, 0.062) + 0.002)], C['vest'])
    m.quadg([(0.046, 0.445, front(0.445, 0.046) + 0.005), (0.0, 0.25, front(0.25) + 0.005), (-0.046, 0.445, front(0.445, 0.046) + 0.005)], C['shirt'])
    for sgn in (1, -1):    # lapels: from the collar down the V, rolled outward
        m.quadg([(sgn * 0.064, 0.445, front(0.445, 0.064) + 0.004), (sgn * 0.108, 0.37, front(0.37, 0.108) + 0.006), (sgn * 0.05, 0.255, front(0.255, 0.05) + 0.006), (sgn * 0.004, 0.21, front(0.21) + 0.004)][::sgn], C['suitd'])
    m.boxg(-0.017, 0.017, 0.408, 0.44, front(0.42) + 0.004, front(0.42) + 0.022, C['tie'])          # knot
    m.quadg([(0.010, 0.41, front(0.41) + 0.012), (-0.010, 0.41, front(0.41) + 0.012), (-0.022, 0.29, front(0.29) + 0.011), (0.0, 0.265, front(0.265) + 0.011), (0.022, 0.29, front(0.29) + 0.011)][::-1], C['tie'])
    for yb in (0.255, 0.215): m.cylg((0.0, yb, front(yb) - 0.002), (0.0, yb, front(yb) + 0.008), 0.007, 0.007, 6, C['band'])   # jacket buttons
part('chest', 'ShirtTie', shirt)
part('chest', 'Collar', lambda m: m.cylg((0, 0.43, -0.006), (0, 0.50, -0.004), 0.052, 0.045, 12, C['shirt'], caps=False))
for sgn, sd in ((1, 'L'), (-1, 'R')):
    part('chest', 'Shoulder_' + sd, lambda m, s=sgn: m.sphereg((s * 0.176, 0.386, -0.012), (0.06, 0.05, 0.068), C['suit'], 10, 6))
part('neck', 'Neck', lambda m: m.cylg((0, 0.42, -0.006), (0, 0.545, 0.0), 0.041, 0.039, 10, C['skin'], caps=False), smooth=True)
# ---------------- head (Dali) ----------------
HC = (0.0, 0.64, 0.01); HR = (0.083, 0.113, 0.098)
def surf_z(x, y):    # front surface z of the head ellipsoid (with the narrowed jaw) at Godot (x, y)
    t = min(1.0, max(0.0, (HC[1] - 0.01 - y) / HR[1])); hx = HR[0] * (1.0 - 0.28 * t)
    q = 1.0 - (x / hx) ** 2 - ((y - HC[1]) / HR[1]) ** 2
    return HC[2] + HR[2] * math.sqrt(max(0.0, q))
def head(m):
    fs = m.sphereg(HC, HR, C['skin'], 20, 14)
    for f in fs:          # narrow the jaw / chin: x squeezed below the cheekbones
        for v in f.verts:
            yy = v.co.z
            if yy < HC[1] - 0.01 and not v.tag:
                t = min(1.0, (HC[1] - 0.01 - yy) / HR[1]); v.co.x *= (1.0 - 0.28 * t); v.tag = True
    m.cylg((0, 0.652, 0.097), (0, 0.604, 0.113), 0.006, 0.0105, 6, C['skin'])                          # nose
    m.sphereg((0, 0.604, 0.108), (0.012, 0.009, 0.009), C['skin'], 8, 6)                                # nose tip
    for sgn in (1, -1):
        m.sphereg((sgn * 0.083, 0.645, 0.0), (0.012, 0.028, 0.02), C['skind'], 8, 6)                   # ears
    m.quadg([(0.02, 0.572, 0.096), (-0.02, 0.572, 0.096), (-0.02, 0.578, 0.096), (0.02, 0.578, 0.096)][::-1], C['mouth'])   # mouth slit
    for sgn in (1, -1):   # v2 Dali moustache: long, thin, waxed - out under the nose, straight up past the cheeks, tips curling in toward the eyes
        Q = [(0.003, 0.593), (0.020, 0.589), (0.038, 0.589), (0.053, 0.596), (0.064, 0.611), (0.071, 0.630), (0.074, 0.652), (0.073, 0.674),
             (0.068, 0.694), (0.061, 0.708), (0.054, 0.715)]
        P = [(sgn * x, y, max(surf_z(x, y) + 0.011, 0.0)) for (x, y) in Q]
        P = [(x, y, max(z + 0.012, 0.0)) for (x, y, z) in P]   # v2b: clear of the jaw mesh (the first pass sank into it)
        P[0] = (sgn * 0.003, 0.593, 0.122); P[1] = (sgn * 0.020, 0.589, max(P[1][2], 0.120))
        m.tubeg(P, [0.0068, 0.0062, 0.0052, 0.0043, 0.0036, 0.003, 0.0025, 0.002, 0.0016, 0.0012, 0.0007], 6, C['brow'])
    for sgn in (1, -1):   # v2 wide, staring, intense: bigger whites, small dark iris with a brown ring, white all round it
        m.sphereg((sgn * 0.034, 0.665, 0.086), (0.0215, 0.0215, 0.0185), C['eyew'], 12, 8)
        m.cylg((sgn * 0.034, 0.665, 0.1022), (sgn * 0.034, 0.665, 0.1046), 0.0074, 0.0072, 12, C['irisr'])
        m.cylg((sgn * 0.034, 0.665, 0.1046), (sgn * 0.034, 0.665, 0.1052), 0.0046, 0.0044, 10, C['iris'])
        m.sphereg((sgn * 0.034, 0.665, 0.084), (0.025, 0.0235, 0.0205), C['skind'], 10, 6, keep=lambda p: p.y < -0.62)   # thin lower lid only
part('head', 'Head', head, smooth=True)
def hair(m):    # v2: slicked straight back, dark and glossy, a high widow's-peak hairline; NO bowler any more (CEC: slicked dark hair must read)
    m.sphereg((HC[0], HC[1] + 0.006, HC[2] - 0.008), (HR[0] * 1.07, HR[1] * 1.05, HR[2] * 1.08), C['hair'], 18, 12,
              keep=lambda p: (p.y > 0.42 and not (p.z > 0.62 and p.y < 0.72 and abs(p.x) > 0.12)) or (p.y > -0.3 and p.z < -0.05))
    for k in range(5):   # comb lines / shine streaks running front to back over the crown
        xo = (k - 2) * 0.022; pts = []
        for j in range(9):
            a = math.radians(-35 + j * 22); yy = HC[1] + 0.006 + HR[1] * 1.055 * math.cos(a) ; zz = HC[2] - 0.008 + HR[2] * 1.085 * math.sin(-a) + 0.0
            sx = math.sqrt(max(0.0, 1 - (xo / (HR[0] * 1.07)) ** 2)); pts.append((xo, HC[1] + 0.006 + (yy - HC[1] - 0.006) * sx, HC[2] - 0.008 + (zz - HC[2] + 0.008) * sx))
        m.tubeg(pts, [0.0026] * len(pts), 4, C['hairhi'])
    for sgn in (1, -1): m.boxg(sgn * 0.084 - 0.006, sgn * 0.084 + 0.006, 0.625, 0.685, 0.012, 0.04, C['hair'])   # slick sideburns
part('head', 'Hair', hair, smooth=True)
part('jaw', 'Jaw', lambda m: (m.sphereg((0, 0.553, 0.05), (0.045, 0.026, 0.045), C['skin'], 10, 6, keep=lambda p: not (p.z > 0.55 and p.y > 0.2)),   # v2b: drop the front-top so the moustache is not swallowed
 m.quadg([(0.018, 0.567, 0.093), (-0.018, 0.567, 0.093), (-0.016, 0.571, 0.095), (0.016, 0.571, 0.095)][::-1], C['lip']),
                                 m.boxg(-0.005, 0.005, 0.54, 0.556, 0.084, 0.094, C['brow'])), smooth=True)   # chin, lower lip, chin strip
def brows(m):    # v2: high, sharply arched - the startled Dali stare
    for sgn in (1, -1):
        m.beamg((sgn * 0.012, 0.692, 0.1), (sgn * 0.034, 0.712, 0.098), 0.009, C['brow'], 0.006)
        m.beamg((sgn * 0.034, 0.712, 0.098), (sgn * 0.06, 0.696, 0.084), 0.008, C['brow'], 0.005)
part('brow', 'Brows', brows)
for sgn, sd in ((1, 'L'), (-1, 'R')):   # upper lids: a skin cap over the top of each eye (rotate down to blink)
    part('eyelid_' + sd, 'Lid_' + sd, lambda m, s=sgn: m.sphereg((s * 0.034, 0.665, 0.086), (0.0228, 0.0228, 0.0198), C['skind'], 10, 8, keep=lambda p: p.y > 0.78), smooth=True)   # v2: lids pulled high = wide stare
# ---------------- arms + hands ----------------
SH = (0.188, 0.382, -0.012); EL = (0.236, 0.19, 0.03); WR = (0.152, 0.128, 0.186)
def side(p, s): return (s * p[0], p[1], p[2])
HAND = {}
for sgn, sd in ((1, 'L'), (-1, 'R')):
    part('upperarm_' + sd, 'UpperArm_' + sd, lambda m, s=sgn: m.tubeg([side(SH, s), side(EL, s)], [0.05, 0.043], 10, C['suit']), smooth=True)
    part('forearm_' + sd, 'Forearm_' + sd, lambda m, s=sgn: (m.tubeg([side(EL, s), side(WR, s)], [0.043, 0.036], 10, C['suit']),
                                                           m.cylg(side((0.157, 0.131, 0.177), s), side((0.149, 0.126, 0.192), s), 0.034, 0.033, 10, C['shirt'])), smooth=True)
    # hand frame: palm faces the orb (centre (0, 0.02, 0.24)); fwd along +z (slightly in), across = palm width direction
    pc = Vector(side((0.122, 0.13, 0.232), sgn)); orb = Vector((0, 0.02, 0.24)); nrm = (orb - pc).normalized()
    fwd = Vector((0, 0, 1)); fwd = (fwd - nrm * fwd.dot(nrm)).normalized(); acr = nrm.cross(fwd).normalized()
    HAND[sd] = (pc, nrm, fwd, acr)
    def palm(m, pc=pc, nrm=nrm, fwd=fwd, acr=acr):
        Q = lambda a, b, c: tuple(pc + fwd * a + acr * b + nrm * c)
        for (a0, a1) in ((-0.042, 0.036),):
            for c0 in (-0.009, 0.009):
                pass
        corners = [Q(a, b, c) for a in (-0.042, 0.036) for b in (-0.03, 0.03) for c in (-0.009, 0.009)]
        bm = m.bm; vs = [bm.verts.new(g(*p)) for p in corners]
        idx = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
        m.paint([bm.faces.new([vs[i] for i in f]) for f in idx], C['skin'])
    part('hand_' + sd, 'Palm_' + sd, palm)
    def fingers(m, seg, pc=pc, nrm=nrm, fwd=fwd, acr=acr, s=sgn):
        for k, (b, ln, spread) in enumerate(((-0.024, 0.040, -0.22), (-0.008, 0.046, -0.07), (0.008, 0.045, 0.07), (0.024, 0.038, 0.22))):
            base = pc + fwd * 0.036 + acr * b
            d1 = (fwd * math.cos(spread) + acr * math.sin(spread)); d1 = (d1 * math.cos(0.35) + nrm * math.sin(0.35)).normalized()   # long spread fingers, curled toward the ball
            p1 = base + d1 * ln; d2 = (d1 * math.cos(0.5) + nrm * math.sin(0.5)).normalized(); p2 = p1 + d2 * ln * 0.8
            if seg == 1: m.tubeg([tuple(base), tuple(p1)], [0.0085, 0.0075], 6, C['skin'])
            else: m.tubeg([tuple(p1), tuple(p2)], [0.0075, 0.0055], 6, C['skin'])
        if seg == 1:   # thumb, on the side toward the body centre
            tb = pc + fwd * 0.0 + acr * (-0.032 * (1 if s > 0 else -1)) ; td = (fwd * 0.6 - acr * 0.6 * (1 if s > 0 else -1) + nrm * 0.5).normalized()
            m.tubeg([tuple(tb), tuple(tb + td * 0.04), tuple(tb + td * 0.04 + fwd * 0.025)], [0.009, 0.008, 0.006], 6, C['skin'])
    part('fingers_%s_1' % sd, 'Fingers1_' + sd, lambda m, f=fingers: f(m, 1), smooth=True)
    part('fingers_%s_2' % sd, 'Fingers2_' + sd, lambda m, f=fingers: f(m, 2), smooth=True)
# ---------------- armature ----------------
arm_d = bpy.data.armatures.new('Salvoltar_Rig'); arm = bpy.data.objects.new('Salvoltar_Figure_PLACEHOLDER', arm_d); sc.collection.objects.link(arm)
bpy.context.view_layer.objects.active = arm; bpy.ops.object.mode_set(mode='EDIT')
BONES = {}
def bone(name, h, t, parent=None):
    b = arm_d.edit_bones.new(name); b.head = g(*h); b.tail = g(*t); b.roll = 0.0
    if parent: b.parent = arm_d.edit_bones[parent]; b.use_connect = False
    BONES[name] = (h, t, parent); return b
bone('root', (0, 0, 0), (0, 0.1, 0)); bone('spine', (0, 0.0, 0), (0, 0.2, 0), 'root'); bone('chest', (0, 0.2, 0), (0, 0.42, 0), 'spine')
bone('neck', (0, 0.42, -0.005), (0, 0.53, 0.0), 'chest'); bone('head', (0, 0.53, 0.0), (0, 0.78, 0.0), 'neck')
bone('jaw', (0, 0.59, 0.0), (0, 0.62, 0.0), 'head'); bone('brow', (0, 0.69, 0.08), (0, 0.72, 0.08), 'head')
for sgn, sd in ((1, 'L'), (-1, 'R')):
    bone('eyelid_' + sd, (sgn * 0.034, 0.664, 0.087), (sgn * 0.034, 0.69, 0.087), 'head')
    bone('upperarm_' + sd, side(SH, sgn), side(EL, sgn), 'chest'); bone('forearm_' + sd, side(EL, sgn), side(WR, sgn), 'upperarm_' + sd)
    pc, nrm, fwd, acr = HAND[sd]
    bone('hand_' + sd, side(WR, sgn), tuple(pc + fwd * 0.036), 'forearm_' + sd)
    bone('fingers_%s_1' % sd, tuple(pc + fwd * 0.036), tuple(pc + fwd * 0.076 + nrm * 0.014), 'hand_' + sd)
    bone('fingers_%s_2' % sd, tuple(pc + fwd * 0.076 + nrm * 0.014), tuple(pc + fwd * 0.105 + nrm * 0.035), 'fingers_%s_1' % sd)
bpy.ops.object.mode_set(mode='OBJECT')
# ---------------- join + skin ----------------
for o, bn in PARTS:
    vg = o.vertex_groups.new(name=bn); vg.add(list(range(len(o.data.vertices))), 1.0, 'REPLACE')
for o in bpy.context.selected_objects: o.select_set(False)
body = PARTS[0][0]
for o, _ in PARTS: o.select_set(True)
bpy.context.view_layer.objects.active = body; bpy.ops.object.join(); body.name = 'Salvoltar_Figure'; body.data.name = 'Salvoltar_Figure'
for bn in BONES:
    if bn not in body.vertex_groups: body.vertex_groups.new(name=bn)
body.parent = arm; mod = body.modifiers.new('Armature', 'ARMATURE'); mod.object = arm
# v2 smooth joint skinning (CEC: the joints were rigid). Every part starts rigid on its bone; around each joint the verts of the two
# bones it links are blended across the joint plane: w_child = smoothstep(0.5 + s / 2r), s = signed distance along the child bone.
def _smooth_joints():
    JOINTS = [('spine', 'chest', 0.07), ('chest', 'neck', 0.045), ('neck', 'head', 0.04)]
    for sd in 'LR': JOINTS += [('chest', 'upperarm_' + sd, 0.065), ('upperarm_' + sd, 'forearm_' + sd, 0.055), ('forearm_' + sd, 'hand_' + sd, 0.03)]
    gi = {vg.name: vg.index for vg in body.vertex_groups}; me = body.data; nblend = 0
    for P_, C_, r in JOINTS:
        h, t, _ = BONES[C_]; J = Vector(h); dvec = (Vector(t) - J).normalized()
        for v in me.vertices:
            gs = {body.vertex_groups[ge.group].name: ge.weight for ge in v.groups if ge.weight > 0}
            if not gs or not set(gs) <= {P_, C_}: continue
            pg = Vector((v.co.x, v.co.z, -v.co.y))                    # Blender -> Godot
            if (pg - J).length > r * 1.5: continue
            u = max(0.0, min(1.0, 0.5 + (pg - J).dot(dvec) / (2 * r))); w = u * u * (3 - 2 * u)
            body.vertex_groups[C_].add([v.index], w, 'REPLACE'); body.vertex_groups[P_].add([v.index], 1.0 - w, 'REPLACE'); nblend += 1
    return nblend
print('SMOOTH-SKIN blended verts', _smooth_joints())
# ---------------- VC bake: soft studio + the orb's purple underlight (rest pose) ----------------
LOOK = dict(gain=3.6, bake_saturation=0.6)
AMB = Vector((0.25, 0.245, 0.27)) * 3.4
LIGHTS = [(g(0.25, 1.4, 1.3), Vector((1.0, 0.72, 0.45)), 2.2),     # warm bulbs high in front
          (g(0.0, 0.02, 0.24), Vector((0.62, 0.30, 0.95)), 0.55),  # the orb (purple, from below)
          (g(-0.6, 0.9, 0.4), Vector((0.55, 0.58, 0.68)), 0.6)]    # cool fill
me = body.data; mw = body.matrix_world
T = BVHTree.FromPolygons([mw @ v.co for v in me.vertices], [list(p.vertices) for p in me.polygons], epsilon=0.0)
ca = me.color_attributes['Col']; dirs = [Vector((math.cos(a) * math.sin(b), math.sin(a) * math.sin(b), math.cos(b))) for a in (0.3, 2.4, 4.5) for b in (0.5, 1.15)]
nm3 = mw.to_3x3()
for p in me.polygons:
    n = (nm3 @ p.normal).normalized(); t1 = n.orthogonal().normalized(); t2 = n.cross(t1)
    for li in p.loop_indices:
        P = mw @ me.vertices[me.loops[li].vertex_index].co; P = P + ((mw @ p.center) - P) * 0.05 + n * 0.003
        occ = sum(1 for d in dirs if T.ray_cast(P, t1 * d.x + t2 * d.y + n * d.z, 0.08)[0] is not None)
        L = AMB * (1.0 - 0.5 * occ / len(dirs))
        for lp, lc, k in LIGHTS:
            dv = lp - P; dist = dv.length; nd = n.dot(dv / dist)
            if nd > 0: L = L + lc * (k * nd / (1.0 + (dist / 0.85) ** 2))
        alb = Vector(ca.data[li].color[:3]); lit = K.tone(alb, L, LOOK); ca.data[li].color = (lit.x, lit.y, lit.z, 1.0)
# ---------------- animation ----------------
pbs = arm.pose.bones
for pb in pbs: pb.rotation_mode = 'QUATERNION'
REST = {b.name: b.matrix_local.copy() for b in arm_d.bones}
AX = dict(x=g(1, 0, 0), y=g(0, 1, 0), z=g(0, 0, 1))
def rot_g(rx=0.0, ry=0.0, rz=0.0):
    """rotation in GODOT axes (degrees): rx pitch (+ = top tips toward +Z, i.e. nod forward), ry yaw (+ = turn toward +X), rz roll"""
    return (Matrix.Rotation(math.radians(ry), 4, AX['y']) @ Matrix.Rotation(math.radians(rx), 4, AX['x']) @ Matrix.Rotation(math.radians(rz), 4, AX['z']))
def set_pose(pose):
    for pb in pbs:
        R = pose.get(pb.name, (0, 0, 0)); Rb = REST[pb.name].to_3x3().to_4x4()
        mb = Rb.inverted() @ rot_g(*R[:3]) @ Rb
        pb.rotation_quaternion = mb.to_quaternion()
        loc = Vector(R[3]) if len(R) > 3 else Vector((0, 0, 0))
        pb.location = Rb.inverted().to_3x3() @ g(*loc) if len(R) > 3 else Vector((0, 0, 0))
def key_all(fr):
    for pb in pbs:
        pb.keyframe_insert('rotation_quaternion', frame=fr); pb.keyframe_insert('location', frame=fr)
S = math.sin; PI = math.pi; DSG = float(os.environ.get('DSG', '1'))   # +1: the left hand sweeps out toward the slot side (probed: hand x 0.13 -> 0.37)
def hover(t, amp, ph):
    """hands circling over the ball: shoulder swing + elbow bend, mirrored, phase ph"""
    a = 2 * PI * t + ph
    return dict(upperarm_L=(amp * 0.6 * S(a), amp * 0.5 * S(a + PI / 2), 0), forearm_L=(amp * S(a + PI / 2), amp * 0.4 * S(a), 0),
                upperarm_R=(amp * 0.6 * S(a + PI), -amp * 0.5 * S(a + PI * 1.5), 0), forearm_R=(amp * S(a + PI * 1.5), -amp * 0.4 * S(a + PI), 0))
def idle_pose(u):        # u in 0..1 over the 4 s loop
    P = {'spine': (0.8 * S(2 * PI * u), 0, 0), 'chest': (1.2 * S(2 * PI * u + 0.6), 0, 0), 'neck': (2.0, 2.5 * S(2 * PI * u), 0),
         'head': (4.0 + 1.2 * S(4 * PI * u), 4.5 * S(2 * PI * u + 0.4), 1.5 * S(2 * PI * u))}
    P.update(hover(u, 3.0, 0.0))
    c = 6 + 4 * S(2 * PI * u)
    for sd in 'LR': P['fingers_%s_1' % sd] = (0, 0, 0); P['fingers_%s_2' % sd] = (0, 0, 0)
    bl = max(0.0, 1.0 - abs(u - 0.66) / 0.03)          # one blink at 2.65 s
    for sd in 'LR': P['eyelid_' + sd] = (-80.0 * bl, 0, 0)
    for sd, sg in (('L', 1), ('R', -1)): P['fingers_%s_1' % sd] = (c, 0, 0); P['fingers_%s_2' % sd] = (c * 1.2, 0, 0)
    return P
def lerp_pose(A, B, t):
    out = {}
    for k in set(A) | set(B):
        a = A.get(k, (0, 0, 0)); b = B.get(k, (0, 0, 0)); out[k] = tuple(a[i] + (b[i] - a[i]) * t for i in range(3))
    return out
def ss(t): t = max(0.0, min(1.0, t)); return t * t * (3 - 2 * t)
def fortune_pose(f):      # f = frame 0..192
    base = idle_pose(0.0)
    if f <= 24:            # wake: head lifts, eyes snap wide, brows up
        t = ss(f / 24); P = lerp_pose(base, {'head': (-8, 0, 0), 'neck': (-3, 0, 0), 'chest': (-2, 0, 0)}, t)
        for sd in 'LR': P['eyelid_' + sd] = (12 * t, 0, 0)
        P['brow'] = (0, 0, 0, (0, 0.006 * t, 0))
    elif f <= 96:          # gaze: looks down into the ball, hands circle it (2 turns)
        t = (f - 24) / 72; P = {'head': (16 - 4 * S(4 * PI * t), 5 * S(4 * PI * t), 0), 'neck': (5, 0, 0), 'chest': (3, 0, 0)}
        P.update(hover(t * 2, 11.0 * ss(min(1, t * 4)) * ss(min(1, (1 - t) * 4)) + 3.0, 0.0))
        for sd in 'LR': P['eyelid_' + sd] = (8, 0, 0); P['fingers_%s_1' % sd] = (12 + 8 * S(4 * PI * t), 0, 0); P['fingers_%s_2' % sd] = (16, 0, 0)
        P['brow'] = (0, 0, 0, (0, 0.004, 0))
    elif f <= 144:         # speak: looks up at the customer, jaw talks, small nods
        t = (f - 96) / 48; P = {'head': (-3 + 3 * S(6 * PI * t), 3 * S(2 * PI * t), 2 * S(3 * PI * t)), 'neck': (-2, 0, 0)}
        P.update(hover(0.0, 3.0, 0.0)); P['jaw'] = (-12 * abs(S(5 * PI * t)) * ss(min(1, t * 8)) * ss(min(1, (1 - t) * 8)), 0, 0)
        P['brow'] = (0, 0, 0, (0, 0.004 + 0.003 * abs(S(3 * PI * t)), 0))
        for sd in 'LR': P['eyelid_' + sd] = (10, 0, 0)
    elif f <= 180:         # dispense: the left hand sweeps out and down toward the FORTUNE slot (viewer's right), head follows
        t = ss((f - 144) / 18) if f < 162 else 1.0 - 0.15 * ss((f - 162) / 18)
        P = {'head': (8 * t, 14 * t, 0), 'neck': (2 * t, 6 * t, 0), 'chest': (0, 4 * t, 0),
             'upperarm_L': (-10 * t, 0, DSG * 28 * t), 'forearm_L': (25 * t, 20 * t, DSG * 10 * t), 'hand_L': (-25 * t, 0, 0),
             'fingers_L_1': (-15 * t, 0, 0), 'fingers_L_2': (-10 * t, 0, 0)}
        P.update({k: v for k, v in hover(0.0, 3.0, 0.0).items() if k.endswith('_R')})
        P['brow'] = (0, 0, 0, (0, 0.003, 0))
    else:                  # back to the idle start pose
        t = ss((f - 180) / 12); A = fortune_pose(180); P = lerp_pose(A, base, t)
    return P
def make(name, n, fn, step=3):
    act = bpy.data.actions.new(name); arm.animation_data_create(); arm.animation_data.action = act
    for fr in list(range(0, n, step)) + [n]:
        set_pose(fn(fr)); key_all(fr)
    act.use_fake_user = True
    return act
A_IDLE = make('Salvoltar_Idle', 96, lambda fr: idle_pose(fr / 96.0))
A_FORT = make('Salvoltar_Fortune', 192, fortune_pose)
def sleep_pose(u):        # slumped, eyes shut, slow breathing (2 s loop)
    b = S(2 * PI * u); P = {'spine': (2 + 1.0 * b, 0, 0), 'chest': (3 + 1.2 * b, 0, 0), 'neck': (8, 0, 0), 'head': (20 + 1.5 * b, 0, 4)}
    P.update(hover(0.0, 2.0, 0.0))
    for sd in 'LR': P['eyelid_' + sd] = (-80, 0, 0); P['fingers_%s_1' % sd] = (4, 0, 0); P['fingers_%s_2' % sd] = (5, 0, 0)
    return P
# the Fortune sequence also as separate clips (DESIGN.md names), cut from the same poses so they chain: Sleep (loop) -> Wake -> Gaze -> Speak -> Dispense -> Idle
A_SLEEP = make('Salvoltar_Sleep', 48, lambda fr: sleep_pose(fr / 48.0))
A_WAKE = make('Salvoltar_Wake', 24, lambda fr: lerp_pose(sleep_pose(0.0), fortune_pose(24), ss(fr / 24)))
A_GAZE = make('Salvoltar_Gaze', 72, lambda fr: fortune_pose(24 + fr))
A_SPEAK = make('Salvoltar_Speak', 48, lambda fr: fortune_pose(96 + fr))
A_DISP = make('Salvoltar_Dispense', 48, lambda fr: fortune_pose(144 + fr))
# NLA: one track per clip (exported as separate glTF animations), rest pose = idle frame 0
ad = arm.animation_data; ad.action = None
for act in (A_IDLE, A_FORT, A_SLEEP, A_WAKE, A_GAZE, A_SPEAK, A_DISP):
    tr = ad.nla_tracks.new(); tr.name = act.name; st = tr.strips.new(act.name, 0, act); tr.mute = True
set_pose(idle_pose(0.0))
# ---------------- export ----------------
for o in bpy.context.selected_objects: o.select_set(False)
arm.select_set(True); body.select_set(True); bpy.context.view_layer.objects.active = arm
os.makedirs(os.path.join(ROOT, 'blend'), exist_ok=True)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(ROOT, 'blend', 'Salvoltar_Figure_PLACEHOLDER.blend'))
bpy.ops.export_scene.gltf(filepath=os.path.join(ROOT, 'glb', 'Salvoltar_Figure_PLACEHOLDER.glb'), export_format='GLB', use_selection=True, export_yup=True,
                          export_vertex_color='MATERIAL', export_animations=True, export_animation_mode='NLA_TRACKS', export_force_sampling=True,
                          export_def_bones=False, export_optimize_animation_size=True, export_lights=False, export_cameras=False, export_skins=True)
tris = sum(len(p.vertices) - 2 for p in body.data.polygons)
json.dump(dict(tris=tris, bones=list(BONES.keys()), clips={'Salvoltar_Idle': dict(frames=96, seconds=4.0, loop=True), 'Salvoltar_Fortune': dict(frames=192, seconds=8.0, loop=False, sections=dict(wake=[0, 24], gaze=[24, 96], speak=[96, 144], dispense=[144, 180], return_to_idle=[180, 192])), 'Salvoltar_Sleep': dict(frames=48, seconds=2.0, loop=True), 'Salvoltar_Wake': dict(frames=24, seconds=1.0, loop=False), 'Salvoltar_Gaze': dict(frames=72, seconds=3.0, loop=False), 'Salvoltar_Speak': dict(frames=48, seconds=2.0, loop=False, note='loop or extend while the voice line plays'), 'Salvoltar_Dispense': dict(frames=48, seconds=2.0, loop=False, note='ends on the Idle frame-0 pose')},
               orb_centre_local=[0, 0.02, 0.24], orb_radius=0.11, height_waist_to_hat_top=round(max((mw @ v.co).z for v in body.data.vertices), 3)),
          open(os.path.join(HERE, 'salvoltar_figure_build.json'), 'w'), indent=1)
print('FIGURE tris', tris, 'bones', len(BONES))
