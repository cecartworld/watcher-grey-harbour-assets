"""Grey Harbour Tavern characters (v6 ink look): 7 regulars (INT_TAVERN_Patron_*.glb) + 5 MEAT Clown Convention attendees
(EVENT_MeatClown_Attendee_*.glb). One Blender run builds them all (one job).
Local space (Godot): origin = floor under the seat centre (stools: floor under the stool), +Y up, MODEL FRONT = +Z (glTF / Godot
MODEL_FRONT): instance each GLB as a child of its seat empty with an identity transform - the seat empty's +Z faces the table.
Rig (20 bones): root, hips, spine, chest, neck, head, jaw, upperarm/forearm/hand _L/_R, thigh/shin/foot _L/_R. Low-poly parts,
smooth 2-bone blends at every body joint (no rigid elbows/knees), props rigid on their bone. Vertex colour with a warm lantern key
baked in (same tone recipe as the v3 interiors), one material, one draw call each. Looping idle clips (24 fps):
Drink, Laugh, Talk, Toast, Snore, Cards (seated), Wipe, Greet (standing). Each character carries 3 clips that suit its props.
Each GLB has a COL_<name>-convcolonly box (Watcher: disable it with the node when the character is hidden).
blender -b --factory-startup -P build_tavern_chars.py [-- Name ...]   ->  glb/chars/*.glb + scripts/tavern_chars_build.json"""
import bpy, bmesh, math, json, os, sys, random
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(HERE); sys.path.insert(0, HERE)
import arcade_kit as K
from arcade_kit import MB, g
OUT = os.path.join(ROOT, 'glb', 'chars'); os.makedirs(OUT, exist_ok=True)
ONLY = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
S = math.sin; PI = math.pi
def ss(t): t = max(0.0, min(1.0, t)); return t * t * (3 - 2 * t)
# ------------------------------------------------------------------ palette
P = dict(skin=(0.56, 0.42, 0.33), skinr=(0.58, 0.36, 0.28), skinp=(0.62, 0.50, 0.42), skino=(0.50, 0.40, 0.34), clown=(0.80, 0.78, 0.74),
         black=(0.03, 0.03, 0.035), iron=(0.16, 0.16, 0.17), gold=(0.55, 0.40, 0.12), cream=(0.66, 0.62, 0.52), white=(0.74, 0.73, 0.70),
         wood=(0.30, 0.19, 0.10), woodd=(0.18, 0.11, 0.06), pewter=(0.42, 0.42, 0.44), boot=(0.07, 0.05, 0.04), brown=(0.24, 0.15, 0.09),
         red=(0.45, 0.07, 0.05), navy=(0.06, 0.08, 0.17), green=(0.10, 0.24, 0.12), yellow=(0.62, 0.48, 0.08), hair_w=(0.70, 0.69, 0.66),
         hair_b=(0.04, 0.03, 0.03), hair_r=(0.30, 0.12, 0.05), hair_g=(0.30, 0.29, 0.28), eye=(0.02, 0.02, 0.025), lip=(0.30, 0.10, 0.09))
# ------------------------------------------------------------------ the 12 characters
CH = [
 dict(name='Hook', file='INT_TAVERN_Patron_Hook', title='One-Hook Harker (pirate captain)', pose='sit', girth=1.08, skin='skinr',
      coat=(0.34, 0.07, 0.05), trim='gold', shirt='cream', trousers=(0.16, 0.11, 0.07), hat='tricorn', hatc='black', beard='full', beardc='hair_b',
      eyepatch='L', hook='L', peg='R', props=['mug_R', 'parrot'], clips=['Laugh', 'Talk', 'Drink']),
 dict(name='OldJory', file='INT_TAVERN_Patron_OldJory', title='Old Jory (one-eyed old salt, glass eye)', pose='sit', girth=1.0, skin='skino',
      coat='navy', trim='iron', shirt='cream', trousers=(0.10, 0.10, 0.12), hat='beanie', hatc='red', beard='full', beardc='hair_w', glass_eye='R',
      props=['mug_R', 'pipe'], clips=['Drink', 'Talk', 'Laugh']),
 dict(name='Silas', file='INT_TAVERN_Patron_Silas', title='Silas Quill (card-sharp)', pose='sit', girth=0.9, skin='skinp',
      coat=(0.30, 0.06, 0.09), coat_arms='white', trim='black', shirt='white', trousers=(0.08, 0.08, 0.09), hat='eyeshade', hatc='green', beard='pencil', beardc='hair_b',
      hair='hair_b', garters=True, props=['cards'], clips=['Cards', 'Talk', 'Laugh']),
 dict(name='Ned', file='INT_TAVERN_Patron_Ned', title='Ned Barrow (weathered sailor)', pose='sit', girth=1.0, skin='skinr',
      coat='navy', stripes=('navy', 'cream'), coat_arms='stripes', trim='navy', shirt='cream', trousers=(0.10, 0.12, 0.20), hat='cap', hatc='white', beard='mutton', beardc='hair_g',
      props=['mug_R'], clips=['Talk', 'Laugh', 'Drink']),
 dict(name='Barnaby', file='INT_TAVERN_Patron_Barnaby', title='Barnaby (drunk singing sailor, on the barrel stool)', pose='sit', seat_h=0.66, girth=1.22, skin='skinr',
      nose='bulb', coat=(0.12, 0.20, 0.34), trim='white', shirt='cream', trousers=(0.14, 0.14, 0.18), hat='none', hair='hair_r', bald=True, beard='stubble', beardc='hair_r',
      neckerchief='red', props=['mug_R'], clips=['Toast', 'Drink', 'Laugh']),
 dict(name='DozyDan', file='INT_TAVERN_Patron_DozyDan', title="Dozy Dan (fisherman in oilskins, asleep)", pose='sit', girth=1.05, skin='skino',
      coat='yellow', trim='yellow', shirt='navy', trousers=(0.20, 0.17, 0.06), hat='souwester', hatc='yellow', beard='full', beardc='hair_g',
      props=['mug_T'], clips=['Snore', 'Talk', 'Laugh']),
 dict(name='Peg', file='INT_TAVERN_Patron_Peg', title='Peg (barmaid, behind the bar)', pose='stand', girth=0.95, skin='skinp', female=True,
      coat=(0.12, 0.26, 0.15), coat_arms='white', trim='cream', shirt='white', skirt=(0.20, 0.11, 0.08), apron='cream', hat='bun', hair='hair_r',
      props=['rag'], clips=['Wipe', 'Talk', 'Laugh']),
 # ---- MEAT Clown Convention attendees (creepy-comic) ----
 dict(name='Brisket', file='EVENT_MeatClown_Attendee_Brisket', title='Brisket (MEAT Clown delegate)', pose='sit', girth=1.25, skin='clown', clown=True,
      coat=(0.34, 0.12, 0.08), marble=(0.55, 0.42, 0.36), trim='cream', shirt='white', trousers=(0.30, 0.10, 0.07), hat='tophat', hatc='black', ruff=('white', 'red'),
      tufts='hair_r', tag=0, props=['mug_R'], clips=['Toast', 'Laugh', 'Talk']),
 dict(name='Saveloy', file='EVENT_MeatClown_Attendee_Saveloy', title='Saveloy (MEAT Clown delegate)', pose='sit', girth=0.95, skin='clown', clown=True,
      coat=(0.50, 0.10, 0.10), dots='cream', trim='cream', shirt='white', trousers=(0.40, 0.08, 0.08), hat='sausage', hatc=(0.52, 0.16, 0.10), ruff=('red', 'cream'),
      tufts=(0.75, 0.40, 0.45), tag=1, props=['mug_R'], clips=['Laugh', 'Talk', 'Toast']),
 dict(name='Chuckles', file='EVENT_MeatClown_Attendee_Chuckles', title='Chuckles (MEAT Clown delegate)', pose='sit', girth=1.05, skin='clown', clown=True,
      coat=(0.62, 0.40, 0.38), marble=(0.75, 0.66, 0.60), trim='red', shirt='white', trousers=(0.20, 0.30, 0.12), hat='cone', hatc='red', ruff=('cream', (0.62, 0.40, 0.38)),
      tufts=(0.85, 0.55, 0.58), bowtie='red', tag=2, props=['mug_R'], clips=['Talk', 'Laugh', 'Toast']),
 dict(name='Gristle', file='EVENT_MeatClown_Attendee_Gristle', title='Gristle (sad MEAT Clown delegate)', pose='sit', girth=0.85, skin='clown', clown=True, sad=True,
      coat=(0.36, 0.30, 0.30), marble=(0.62, 0.58, 0.55), trim='black', shirt='cream', trousers=(0.22, 0.20, 0.20), hat='bowler', hatc='black', ruff=('hair_g', 'cream'),
      tufts='hair_g', tag=3, props=['mug_R'], clips=['Drink', 'Talk', 'Laugh']),
 dict(name='Mortadella', file='EVENT_MeatClown_Attendee_Mortadella', title='Mortadella (MEAT Clown greeter at the sign-in table)', pose='stand', girth=1.2, skin='clown', clown=True,
      coat=(0.70, 0.42, 0.42), dots='white', trim='red', shirt='white', trousers=(0.62, 0.38, 0.38), hat='cone', hatc=(0.70, 0.42, 0.42), ruff=('white', 'red'),
      tufts=(0.85, 0.30, 0.25), tag=4, props=['sausage'], clips=['Greet', 'Talk', 'Laugh']),
]
def col(c): return P[c] if isinstance(c, str) else c
# ------------------------------------------------------------------ build one character
def build(spec):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene; sc.render.fps = 24
    M = K.mat_vc(spec['file'] + '_VC')
    sit = spec['pose'] == 'sit'; DY = (spec.get('seat_h', 0.47) - 0.47) if sit else 0.45; gw = spec.get('girth', 1.0)
    skin = col(spec['skin']); coat = col(spec['coat']); trim = col(spec.get('trim', 'black')); shirt = col(spec.get('shirt', 'cream'))
    rnd = random.Random(spec['name'])
    # ---- skeleton joints (Godot)
    J = {}
    J['root'] = ((0, 0, 0), (0, 0.1, 0))
    J['hips'] = ((0, 0.50 + DY, -0.03), (0, 0.62 + DY, -0.03)); J['spine'] = ((0, 0.62 + DY, -0.03), (0, 0.80 + DY, -0.03))
    J['chest'] = ((0, 0.80 + DY, -0.03), (0, 1.00 + DY, -0.03)); J['neck'] = ((0, 1.00 + DY, -0.025), (0, 1.09 + DY, 0.0))
    J['head'] = ((0, 1.09 + DY, 0.0), (0, 1.34 + DY, 0.0)); J['jaw'] = ((0, 1.135 + DY, 0.02), (0, 1.12 + DY, 0.09))
    SH, EL, WR, HT = {}, {}, {}, {}
    for s_, sd in ((1, 'L'), (-1, 'R')):
        SH[sd] = (s_ * 0.20 * gw, 0.975 + DY, -0.03); EL[sd] = (s_ * 0.235 * gw, 0.73 + DY, 0.0)
        WR[sd] = (s_ * 0.18 * gw, 0.79 + DY, 0.27) if sit else (s_ * 0.22 * gw, 0.79 + DY, 0.22)
        HT[sd] = (WR[sd][0] - s_ * 0.01, WR[sd][1], WR[sd][2] + 0.09)
        J['upperarm_' + sd] = (SH[sd], EL[sd]); J['forearm_' + sd] = (EL[sd], WR[sd]); J['hand_' + sd] = (WR[sd], HT[sd])
        if sit:
            HP = (s_ * 0.1 * gw, 0.50 + DY, -0.02); KN = (s_ * 0.11 * gw, 0.52 + DY, 0.38); AN = (s_ * 0.11 * gw, 0.08 + DY * 0.6, 0.42 + DY * 0.15); TO = (AN[0], AN[1] - 0.05, AN[2] + 0.13)
        else:
            HP = (s_ * 0.1 * gw, 0.95, -0.02); KN = (s_ * 0.1 * gw, 0.52, 0.0); AN = (s_ * 0.1 * gw, 0.08, 0.0); TO = (AN[0], 0.03, 0.13)
        J['thigh_' + sd] = (HP, KN); J['shin_' + sd] = (KN, AN); J['foot_' + sd] = (AN, TO)
    PAR = dict(hips='root', spine='hips', chest='spine', neck='chest', head='neck', jaw='head')
    for sd in 'LR': PAR.update({'upperarm_' + sd: 'chest', 'forearm_' + sd: 'upperarm_' + sd, 'hand_' + sd: 'forearm_' + sd, 'thigh_' + sd: 'hips', 'shin_' + sd: 'thigh_' + sd, 'foot_' + sd: 'shin_' + sd})
    PARTS = []
    def part(bones, build_fn, smooth=True):
        m = MB(); build_fn(m); o = m.tomesh('P%d' % len(PARTS), [M], smooth=smooth); PARTS.append((o, bones if isinstance(bones, list) else [bones])); return o
    HC = (0, 1.205 + DY, 0.01); HR = (0.098 * (1.06 if spec.get('clown') else 1.0), 0.118, 0.106)
    # ---- torso (hips / spine / chest): lofted coat; stripes / marble / dots painted per face ring
    belly = 1.0 + max(0.0, gw - 1.0) * 1.6
    rings = [(0.47 + DY, 0.17 * gw, 0.15 * gw, 0, -0.03), (0.56 + DY, 0.175 * gw, 0.155 * gw * belly, 0, -0.02 + 0.03 * (belly - 1)),
             (0.68 + DY, 0.17 * gw, 0.145 * gw * belly, 0, -0.02 + 0.05 * (belly - 1)), (0.80 + DY, 0.17 * gw, 0.13 * gw * (1 + (belly - 1) * 0.6), 0, -0.02 + 0.03 * (belly - 1)),
             (0.90 + DY, 0.19 * gw, 0.12 * gw, 0, -0.03), (0.97 + DY, 0.185 * gw, 0.11 * gw, 0, -0.035), (1.02 + DY, 0.10, 0.075, 0, -0.03)]
    if not sit: rings = [(0.92, 0.16 * gw, 0.14 * gw, 0, -0.03)] + rings[1:]
    def torso(m):
        fs = m.loftg(rings, 14, coat, (True, True))
        st = spec.get('stripes'); mar = spec.get('marble'); dots = spec.get('dots')
        for f in fs:
            cy = f.calc_center_median().z
            if st and len(f.verts) == 4 and cy > 0.62 + DY: m.paint([f], col(st[int((cy - DY) / 0.035) % 2]))
            if mar and rnd.random() < 0.28: m.paint([f], col(mar))
        if dots:
            for k in range(26):
                a = rnd.uniform(-1.3, 1.3) + (PI if k % 3 == 0 else 0); y = rnd.uniform(0.6, 0.98) + DY
                r_ = [r for r in rings if r[0] >= y][0]; px = r_[1] * math.sin(a) * 1.02; pz = r_[4] + r_[2] * math.cos(a) * 1.02
                m.sphereg((px, y, pz), (0.022, 0.022, 0.012), col(dots), 6, 4)
        # shirt V + lapels at the front, belt
        yb, yt = 0.80 + DY, 0.99 + DY; zf = lambda y: [r for r in rings if r[0] >= y][0][4] + [r for r in rings if r[0] >= y][0][2] - 0.004
        m.quadg([(0.055, yt, zf(yt) + 0.012), (0.0, yb + 0.02, zf(yb) + 0.012), (-0.055, yt, zf(yt) + 0.012)], shirt)
        for s_ in (1, -1): m.quadg([(s_ * 0.06, yt, zf(yt) + 0.016), (s_ * 0.11, yt - 0.06, zf(yt - 0.06) + 0.012), (s_ * 0.02, yb + 0.02, zf(yb) + 0.016)][::s_], trim)
        if spec.get('pose') == 'sit' or True:
            m.cylg((0, 0.60 + DY, -0.02 + 0.03 * (belly - 1)), (0, 0.64 + DY, -0.02 + 0.03 * (belly - 1)), 0.178 * gw * 1.01, 0.178 * gw * 1.01, 14, col('boot'), caps=False)
    part(['hips', 'spine', 'chest'], torso)
    if spec.get('apron'):
        part(['hips', 'spine'], lambda m: m.quadg([(-0.15, 0.62 + DY, 0.15 * gw + 0.02), (0.15, 0.62 + DY, 0.15 * gw + 0.02), (0.2, 0.08, 0.26), (-0.2, 0.08, 0.26)][::-1], col(spec['apron'])), smooth=False)
    if spec.get('skirt'):
        part(['hips'], lambda m: m.loftg([(0.02, 0.27, 0.27, 0, 0.0), (0.5, 0.21, 0.2, 0, -0.01), (0.94, 0.165 * gw, 0.145 * gw, 0, -0.03)], 14, col(spec['skirt']), (False, False)))
    # ---- neck, head, face
    part(['chest', 'neck'], lambda m: m.cylg((0, 0.99 + DY, -0.03), (0, 1.12 + DY, 0.0), 0.05, 0.048, 8, skin, caps=False))
    def head(m):
        m.sphereg(HC, HR, skin, 14, 10)
        nose = spec.get('nose'); cl = spec.get('clown')
        if cl: m.sphereg((0, HC[1] - 0.01, HC[2] + HR[2] + 0.01), (0.035, 0.035, 0.035), (0.62, 0.04, 0.03), 10, 6)            # big red nose
        elif nose == 'bulb': m.sphereg((0, HC[1] - 0.012, HC[2] + HR[2] + 0.004), (0.03, 0.028, 0.028), (0.58, 0.20, 0.16), 8, 6)
        else: m.cylg((0, HC[1] + 0.02, HC[2] + HR[2] - 0.01), (0, HC[1] - 0.025, HC[2] + HR[2] + 0.022), 0.012, 0.022, 6, skin)
        for s_ in (1, -1): m.sphereg((s_ * HR[0], HC[1], HC[2] - 0.005), (0.014, 0.032, 0.022), skin, 6, 4)                    # ears
        ey = HC[1] + 0.022; ez = HC[2] + HR[2] - 0.016
        for s_, sd in ((1, 'L'), (-1, 'R')):
            ex = s_ * 0.038
            if spec.get('eyepatch') == sd:
                m.cylg((ex, ey, ez - 0.004), (ex, ey, ez + 0.012), 0.026, 0.026, 8, col('black'))
                m.tubeg([(ex - s_ * 0.025, ey + 0.012, ez), (-s_ * 0.03, ey + 0.06, ez - 0.01), (-s_ * 0.09, ey + 0.05, HC[2] - 0.02), (-s_ * 0.06, ey + 0.03, HC[2] - 0.1)], [0.004] * 4, 4, col('black'))
                continue
            if cl:                                                                                                        # clown eye diamonds
                m.quadg([(ex, ey + 0.05, ez + 0.006), (ex - 0.016, ey, ez + 0.009), (ex, ey - 0.04, ez + 0.006), (ex + 0.016, ey, ez + 0.009)][::-1 if s_ > 0 else 1], (0.10, 0.10, 0.22))
            white = spec.get('glass_eye') == sd
            m.sphereg((ex, ey, ez + 0.006), (0.018, 0.016, 0.01), col('white') if (white or cl) else (0.62, 0.60, 0.56), 8, 6)
            if not white: m.sphereg((ex, ey - (0.003 if spec.get('sad') else 0), ez + 0.014), (0.008, 0.009, 0.005), col('eye'), 6, 4)
            # brows
            bc = col(spec.get('beardc', 'hair_b')) if not cl else (0.10, 0.08, 0.10)
            inner, outer = (s_ * 0.014, ey + 0.035, ez + 0.008), (s_ * 0.062, ey + 0.03 + (-0.018 if spec.get('sad') else 0.012), ez - 0.006)
            if spec.get('sad'): inner = (s_ * 0.014, ey + 0.05, ez + 0.008)
            m.beamg(inner, outer, 0.012, bc, 0.008)
        if cl:   # painted mouth: wide red grin (sad: down-turned), lips outlined dark
            sg = -1 if spec.get('sad') else 1; my = HC[1] - 0.06
            pts = [(-0.06, my + sg * 0.025, HC[2] + HR[2] - 0.04), (-0.03, my - sg * 0.004, HC[2] + HR[2] - 0.012), (0.0, my - sg * 0.01, HC[2] + HR[2] - 0.006),
                   (0.03, my - sg * 0.004, HC[2] + HR[2] - 0.012), (0.06, my + sg * 0.025, HC[2] + HR[2] - 0.04)]
            m.tubeg(pts, [0.006, 0.011, 0.012, 0.011, 0.006], 6, (0.55, 0.04, 0.04))
        # hair
        hc = col(spec.get('hair', spec.get('beardc', 'hair_b')))
        if spec.get('bald'):
            for s_ in (1, -1): m.sphereg((s_ * HR[0] * 0.9, HC[1] + 0.03, HC[2] - 0.03), (0.03, 0.04, 0.05), hc, 6, 4)
        elif spec.get('hat') in ('eyeshade', 'bun', 'none', 'cap') or spec.get('hair'):
            m.sphereg((HC[0], HC[1] + 0.008, HC[2] - 0.01), (HR[0] * 1.06, HR[1] * 1.04, HR[2] * 1.06), hc, 12, 8, keep=lambda p: p.y > 0.3 or p.z < -0.2)
        if spec.get('tufts'):
            for s_ in (1, -1):
                for k in range(3): m.sphereg((s_ * (HR[0] + 0.02 + 0.015 * k), HC[1] + 0.02 - 0.03 * k, HC[2] - 0.02), (0.04, 0.035, 0.04), col(spec['tufts']), 6, 4)
        if spec.get('hat') == 'bun': m.sphereg((0, HC[1] + 0.06, HC[2] - 0.12), (0.055, 0.05, 0.05), hc, 8, 6)
        if spec.get('female'):
            for s_ in (1, -1): m.sphereg((s_ * 0.03, HC[1] - 0.06, HC[2] + HR[2] - 0.03), (0.016, 0.008, 0.006), col('lip'), 6, 4)
        # beards
        bd = spec.get('beard'); bcol = col(spec.get('beardc', 'hair_b'))
        if bd == 'mutton':
            for s_ in (1, -1): m.sphereg((s_ * (HR[0] - 0.012), HC[1] - 0.045, HC[2] + 0.03), (0.026, 0.06, 0.045), bcol, 6, 4)
        if bd == 'pencil': m.beamg((-0.03, HC[1] - 0.042, HC[2] + HR[2] - 0.012), (0.03, HC[1] - 0.042, HC[2] + HR[2] - 0.012), 0.006, bcol, 0.006)
        if bd == 'full':   # moustache part rides on the head
            m.tubeg([(-0.05, HC[1] - 0.06, HC[2] + HR[2] - 0.03), (0, HC[1] - 0.04, HC[2] + HR[2] - 0.004), (0.05, HC[1] - 0.06, HC[2] + HR[2] - 0.03)], [0.012, 0.016, 0.012], 6, bcol)
    part(['head'], head)
    def jaw(m):
        jc = (0, HC[1] - 0.075, HC[2] + 0.045)
        m.sphereg(jc, (0.07, 0.045, 0.065), skin, 10, 6)
        m.boxg(-0.026, 0.026, HC[1] - 0.068, HC[1] - 0.058, HC[2] + HR[2] - 0.05, HC[2] + HR[2] - 0.035, (0.08, 0.02, 0.02))   # mouth (inner)
        bd = spec.get('beard'); bcol = col(spec.get('beardc', 'hair_b'))
        if bd == 'full': m.sphereg((0, HC[1] - 0.105, HC[2] + 0.05), (0.085, 0.075, 0.075), bcol, 10, 6, keep=lambda p: p.z > -0.1)
        if bd == 'stubble': m.sphereg(jc, (0.072, 0.047, 0.067), tuple(c * 0.8 for c in skin), 10, 6, keep=lambda p: p.y < 0.1 and p.z > 0)
    part(['jaw'], jaw)
    # ---- hats (on the head bone)
    hat = spec.get('hat'); hcol = col(spec.get('hatc', 'black')); top = HC[1] + HR[1]
    def hatg(m):
        if hat == 'tricorn':
            m.cylg((0, top - 0.04, HC[2] - 0.01), (0, top + 0.06, HC[2] - 0.01), 0.108, 0.098, 12, hcol)
            n = 24; inner = []; outer = []
            for i in range(n):
                a = 2 * PI * i / n; rr = 0.20 - 0.035 * math.cos(3 * (a - PI / 2))
                up = 0.075 * (1 - math.cos(3 * (a - PI / 2))) / 2
                inner.append((0.104 * math.cos(a), top - 0.03, HC[2] - 0.01 + 0.104 * math.sin(a))); outer.append((rr * math.cos(a), top - 0.035 + up, HC[2] - 0.01 + rr * math.sin(a)))
            for i in range(n):
                j = (i + 1) % n; m.quadg([inner[i], outer[i], outer[j], inner[j]], hcol); m.quadg([inner[j], outer[j], outer[i], inner[i]], hcol)
            m.tubeg(outer + [outer[0]], [0.006] * (n + 1), 4, col('gold'), caps=False)
        elif hat == 'beanie':
            m.sphereg((0, top - 0.055, HC[2] - 0.01), (HR[0] * 1.1, 0.09, HR[2] * 1.1), hcol, 12, 8, keep=lambda p: p.y > -0.05)
            m.cylg((0, top - 0.07, HC[2] - 0.01), (0, top - 0.03, HC[2] - 0.01), HR[0] * 1.13, HR[0] * 1.12, 12, tuple(c * 0.75 for c in hcol), caps=False)
        elif hat == 'cap':
            m.cylg((0, top - 0.03, HC[2] - 0.01), (0, top + 0.02, HC[2] - 0.01), 0.104, 0.115, 12, hcol)
            m.cylg((0, top - 0.035, HC[2] - 0.01), (0, top - 0.025, HC[2] - 0.01), 0.106, 0.106, 12, col('navy'), caps=False)
            m.boxg(-0.06, 0.06, top - 0.045, top - 0.035, HC[2] + 0.08, HC[2] + 0.14, col('black'))
        elif hat == 'souwester':
            m.sphereg((0, top - 0.045, HC[2] - 0.01), (HR[0] * 1.12, 0.085, HR[2] * 1.12), hcol, 12, 8, keep=lambda p: p.y > -0.05)
            m.cylg((0, top - 0.05, HC[2] - 0.03), (0, top - 0.09, HC[2] - 0.05), 0.12, 0.2, 14, hcol, caps=False)
        elif hat == 'eyeshade':
            m.cylg((0, top - 0.05, HC[2] - 0.0), (0, top - 0.03, HC[2] - 0.0), HR[0] * 1.08, HR[0] * 1.08, 12, col('black'), caps=False)
            m.quadg([(-0.09, top - 0.035, HC[2] + 0.09), (0.09, top - 0.035, HC[2] + 0.09), (0.11, top - 0.065, HC[2] + 0.2), (-0.11, top - 0.065, HC[2] + 0.2)][::-1], (0.08, 0.30, 0.14))
            m.quadg([(-0.09, top - 0.035, HC[2] + 0.09), (0.09, top - 0.035, HC[2] + 0.09), (0.11, top - 0.065, HC[2] + 0.2), (-0.11, top - 0.065, HC[2] + 0.2)], (0.05, 0.20, 0.10))
        elif hat == 'tophat':
            m.cylg((0, top - 0.02, HC[2] - 0.01), (0, top + 0.1, HC[2] - 0.01), 0.055, 0.06, 10, hcol)
            m.cylg((0, top - 0.025, HC[2] - 0.01), (0, top - 0.015, HC[2] - 0.01), 0.09, 0.09, 10, hcol)
            m.cylg((0, top + 0.0, HC[2] - 0.01), (0, top + 0.02, HC[2] - 0.01), 0.057, 0.057, 10, col('red'), caps=False)
        elif hat == 'bowler':
            m.sphereg((0, top - 0.035, HC[2] - 0.01), (0.095, 0.08, 0.1), hcol, 12, 8, keep=lambda p: p.y > -0.1)
            m.cylg((0, top - 0.045, HC[2] - 0.01), (0, top - 0.035, HC[2] - 0.01), 0.14, 0.14, 12, hcol)
        elif hat == 'cone':
            m.cylg((0, top - 0.03, HC[2] - 0.01), (0.02, top + 0.16, HC[2] - 0.03), 0.075, 0.004, 10, hcol, caps=False)
            m.sphereg((0.02, top + 0.165, HC[2] - 0.03), (0.022, 0.022, 0.022), col('white'), 6, 4)
            m.cylg((0, top - 0.01, HC[2] - 0.01), (0.004, top + 0.02, HC[2] - 0.014), 0.072, 0.062, 10, col('white'), caps=False)
        elif hat == 'sausage':   # a curled saveloy for a hat
            pts = [(-0.08, top - 0.02, HC[2]), (-0.04, top + 0.03, HC[2] + 0.01), (0.02, top + 0.06, HC[2]), (0.07, top + 0.1, HC[2] - 0.02), (0.06, top + 0.16, HC[2] - 0.03), (0.02, top + 0.18, HC[2] - 0.02)]
            m.tubeg(pts, [0.03, 0.038, 0.04, 0.038, 0.032, 0.02], 8, hcol)
            m.cylg((0.02, top + 0.18, HC[2] - 0.02), (0.0, top + 0.2, HC[2] - 0.02), 0.006, 0.004, 4, col('cream'))
    if hat and hat not in ('none', 'bun'): part(['head'], hatg, smooth=False)
    if spec.get('ruff'):
        def ruff(m):
            n = 16; a0, b0 = col(spec['ruff'][0]), col(spec['ruff'][1])
            for i in range(n):
                a = 2 * PI * i / n; b = 2 * PI * (i + 1) / n; yy = 1.0 + DY + 0.015 * (i % 2)
                m.quadg([(0.06 * math.cos(a), 1.03 + DY, -0.02 + 0.055 * math.sin(a)), (0.19 * math.cos(a), yy, -0.02 + 0.16 * math.sin(a)),
                         (0.19 * math.cos(b), yy, -0.02 + 0.16 * math.sin(b)), (0.06 * math.cos(b), 1.03 + DY, -0.02 + 0.055 * math.sin(b))], a0 if i % 2 else b0)
                m.quadg([(0.06 * math.cos(b), 1.03 + DY, -0.02 + 0.055 * math.sin(b)), (0.19 * math.cos(b), yy, -0.02 + 0.16 * math.sin(b)),
                         (0.19 * math.cos(a), yy, -0.02 + 0.16 * math.sin(a)), (0.06 * math.cos(a), 1.03 + DY, -0.02 + 0.055 * math.sin(a))], a0 if i % 2 else b0)
        part(['chest'], ruff, smooth=False)
    if spec.get('neckerchief'):
        part(['chest'], lambda m: (m.cylg((0, 0.99 + DY, -0.03), (0, 1.03 + DY, -0.025), 0.068, 0.062, 8, col(spec['neckerchief']), caps=False),
                                   m.quadg([(0.04, 1.0 + DY, 0.07), (0.0, 0.9 + DY, 0.1), (-0.04, 1.0 + DY, 0.07)], col(spec['neckerchief']))), smooth=False)
    if spec.get('bowtie'):
        part(['chest'], lambda m: [m.sphereg((s_ * 0.035, 1.0 + DY, 0.085), (0.04, 0.025, 0.012), col(spec['bowtie']), 6, 4) for s_ in (1, -1)], smooth=False)
    if spec.get('tag') is not None:   # "HELLO my name is" tag (white card, red band) on the left breast
        part(['chest'], lambda m: (m.boxg(0.04, 0.12, 0.87 + DY, 0.92 + DY, 0.115 * gw * (1 + (belly - 1) * 0.5), 0.12 * gw * (1 + (belly - 1) * 0.5) + 0.006, col('white')),
                                   m.boxg(0.04, 0.12, 0.905 + DY, 0.92 + DY, 0.12 * gw * (1 + (belly - 1) * 0.5) + 0.004, 0.12 * gw * (1 + (belly - 1) * 0.5) + 0.008, (0.55, 0.06, 0.05))), smooth=False)
    # ---- arms (one tube shoulder -> elbow -> wrist, two bones), hands / hook
    for s_, sd in ((1, 'L'), (-1, 'R')):
        arm_c = coat if spec.get('coat_arms') is None else (col(spec['stripes'][0]) if spec['coat_arms'] == 'stripes' else col(spec['coat_arms']))
        def armg(m, sd=sd, s_=s_, arm_c=arm_c):
            mid1 = tuple((Vector(SH[sd]) * 0.5 + Vector(EL[sd]) * 0.5)); mid2 = tuple((Vector(EL[sd]) * 0.5 + Vector(WR[sd]) * 0.5))
            fs = m.tubeg([SH[sd], mid1, EL[sd], mid2, WR[sd]], [0.062 * gw, 0.056 * gw, 0.05 * gw, 0.046 * gw, 0.041 * gw], 8, arm_c)
            if spec.get('coat_arms') == 'stripes':
                for f in fs:
                    if (int(f.calc_center_median().z / 0.035)) % 2: m.paint([f], col(spec['stripes'][1]))
            m.sphereg(SH[sd], (0.07 * gw, 0.06, 0.07), arm_c, 8, 6)
            if spec.get('garters'): m.cylg(tuple(Vector(SH[sd]).lerp(Vector(EL[sd]), 0.55)), tuple(Vector(SH[sd]).lerp(Vector(EL[sd]), 0.65)), 0.06 * gw, 0.058 * gw, 8, col('red'), caps=False)
            m.cylg(tuple(Vector(EL[sd]).lerp(Vector(WR[sd]), 0.86)), tuple(Vector(WR[sd])), 0.047 * gw, 0.045 * gw, 8, trim if spec.get('coat_arms') is None else shirt)
        part(['upperarm_' + sd, 'forearm_' + sd], armg)
        def handg(m, sd=sd, s_=s_):
            w = Vector(WR[sd]); d = (Vector(HT[sd]) - w).normalized()
            if spec.get('hook') == sd:
                m.cylg(tuple(w), tuple(w + d * 0.05), 0.035, 0.03, 8, col('wood'))
                c0 = w + d * 0.05; pts = [tuple(c0), tuple(c0 + d * 0.05), tuple(c0 + d * 0.085 + Vector((0, 0.03, 0))), tuple(c0 + d * 0.07 + Vector((0, 0.06, 0))), tuple(c0 + d * 0.04 + Vector((0, 0.065, 0)))]
                m.tubeg(pts, [0.009, 0.008, 0.007, 0.006, 0.003], 6, col('iron')); return
            m.sphereg(tuple(w + d * 0.05), (0.04, 0.032, 0.055), skin if not spec.get('clown') else col('white'), 8, 6)
            m.sphereg(tuple(w + d * 0.03 + Vector((-s_ * 0.035, 0.01, 0))), (0.016, 0.016, 0.03), skin if not spec.get('clown') else col('white'), 6, 4)
        part(['hand_' + sd], handg)
    # ---- legs
    for s_, sd in ((1, 'L'), (-1, 'R')):
        hp, kn = J['thigh_' + sd]; an = J['shin_' + sd][1]; to = J['foot_' + sd][1]
        trc = col(spec.get('trousers', (0.12, 0.10, 0.08)))
        if spec.get('skirt'):
            part(['shin_' + sd], lambda m, an=an: m.sphereg((an[0], 0.05, an[2] + 0.05), (0.05, 0.05, 0.1), col('boot'), 8, 6)); continue
        if spec.get('peg') == sd:
            def legp(m, hp=hp, kn=kn, an=an):
                knee_low = (kn[0], kn[1] - 0.12, kn[2] + 0.02)
                m.tubeg([hp, tuple(Vector(hp).lerp(Vector(kn), 0.5)), kn, knee_low], [0.085 * gw, 0.078 * gw, 0.07, 0.06], 8, trc)
                m.cylg(knee_low, (an[0], 0.0, an[2] + 0.02), 0.04, 0.022, 8, col('wood')); m.cylg((an[0], 0.0, an[2] + 0.02), (an[0], 0.012, an[2] + 0.02), 0.03, 0.03, 8, col('iron'))
            part(['thigh_' + sd, 'shin_' + sd], legp); continue
        def legg(m, hp=hp, kn=kn, an=an):
            m.tubeg([hp, tuple(Vector(hp).lerp(Vector(kn), 0.5)), kn, tuple(Vector(kn).lerp(Vector(an), 0.5)), an], [0.085 * gw, 0.078 * gw, 0.068, 0.058, 0.05], 8, trc)
        part(['thigh_' + sd, 'shin_' + sd], legg)
        part(['foot_' + sd], lambda m, an=an, to=to: (m.sphereg(tuple(Vector(an).lerp(Vector(to), 0.45) + Vector((0, -0.02, 0))), (0.055, 0.045, 0.1), col('boot'), 8, 6),
                                                      m.cylg(tuple(Vector(an) + Vector((0, 0.06, 0))), tuple(Vector(an) - Vector((0, 0.03, 0))), 0.052, 0.05, 8, col('boot')) if spec.get('clown') is None else None))
    # ---- props (rigid on a bone)
    props = spec.get('props', [])
    hR = Vector(WR['R']) + (Vector(HT['R']) - Vector(WR['R'])).normalized() * 0.06
    if 'mug_R' in props:
        def mug(m):
            c = hR + Vector((0.035, -0.02, 0.0)); m.cylg(tuple(c + Vector((0, -0.07, 0))), tuple(c + Vector((0, 0.07, 0))), 0.043, 0.04, 10, col('pewter'))
            m.cylg(tuple(c + Vector((0, 0.06, 0))), tuple(c + Vector((0, 0.072, 0))), 0.036, 0.036, 10, (0.70, 0.66, 0.55))   # froth
            m.boxg(c.x - 0.075, c.x - 0.04, c.y - 0.04, c.y + 0.04, c.z - 0.008, c.z + 0.008, col('pewter'))
        part(['hand_R'], mug, smooth=False)
    if 'mug_T' in props:   # on the table, out of hand (sleeper)
        part(['root'], lambda m: m.cylg((-0.18, 0.75 + DY, 0.5), (-0.18, 0.88 + DY, 0.5), 0.045, 0.042, 10, col('pewter')), smooth=False)
    if 'pipe' in props:
        part(['jaw'], lambda m: (m.beamg((0.03, HC[1] - 0.065, HC[2] + HR[2] - 0.02), (0.07, HC[1] - 0.09, HC[2] + HR[2] + 0.06), 0.01, col('woodd')),
                                  m.cylg((0.07, HC[1] - 0.1, HC[2] + HR[2] + 0.065), (0.07, HC[1] - 0.05, HC[2] + HR[2] + 0.065), 0.018, 0.02, 8, col('wood'))), smooth=False)
    if 'parrot' in props:   # green parrot on the right shoulder
        def parrot(m):
            b = Vector(SH['R']) + Vector((0.0, 0.08, -0.01))
            m.sphereg(tuple(b), (0.04, 0.06, 0.045), (0.12, 0.40, 0.10), 8, 6); m.sphereg(tuple(b + Vector((0, 0.07, 0.015))), (0.032, 0.032, 0.032), (0.14, 0.44, 0.12), 8, 6)
            m.cylg(tuple(b + Vector((0, 0.07, 0.04))), tuple(b + Vector((0, 0.055, 0.07))), 0.012, 0.002, 6, (0.60, 0.42, 0.10))
            m.tubeg([tuple(b + Vector((0, -0.04, -0.03))), tuple(b + Vector((0, -0.12, -0.08)))], [0.025, 0.008], 6, (0.50, 0.08, 0.06))
            for s_ in (1, -1): m.sphereg(tuple(b + Vector((s_ * 0.014, 0.08, 0.035))), (0.006, 0.006, 0.006), col('black'), 4, 3)
        part(['chest'], parrot, smooth=False)
    if 'cards' in props:   # a fan of cards in each hand
        def cards(m, sd):
            h = Vector(WR[sd]) + (Vector(HT[sd]) - Vector(WR[sd])).normalized() * 0.06 + Vector((0, 0.05, 0))
            for k in range(4 if sd == 'L' else 1):
                a = math.radians(-30 + k * 20); c = h + Vector((0.03 * math.sin(a), 0.03 * math.cos(a), 0.0))
                u = Vector((math.cos(a), -math.sin(a), 0)) * 0.03; v = Vector((math.sin(a), math.cos(a), 0)) * 0.045; zz = Vector((0, 0, -0.004 * k))
                m.quadg([tuple(c - u - v + zz), tuple(c + u - v + zz), tuple(c + u + v + zz), tuple(c - u + v + zz)], col('cream'))
                m.quadg([tuple(c - u + v + zz), tuple(c + u + v + zz), tuple(c + u - v + zz), tuple(c - u - v + zz)], (0.42, 0.10, 0.11))
                pc = col('red') if k % 2 else col('black'); q = c + zz + Vector((0, 0, 0.002))
                m.quadg([tuple(q - u * 0.3 - v * 0.2), tuple(q + u * 0.3 - v * 0.2), tuple(q + u * 0.3 + v * 0.2), tuple(q - u * 0.3 + v * 0.2)], pc)
        part(['hand_L'], lambda m: cards(m, 'L'), smooth=False); part(['hand_R'], lambda m: cards(m, 'R'), smooth=False)
    if 'rag' in props:
        part(['hand_R'], lambda m: m.boxg(hR.x - 0.06, hR.x + 0.06, hR.y - 0.05, hR.y - 0.03, hR.z - 0.05, hR.z + 0.07, col('white')), smooth=False)
    if 'sausage' in props:   # the greeter waves a fat sausage
        part(['hand_R'], lambda m: m.tubeg([tuple(hR + Vector((0, -0.08, 0.02))), tuple(hR + Vector((0, 0.04, 0.03))), tuple(hR + Vector((0.02, 0.16, 0.02)))], [0.02, 0.035, 0.022], 8, (0.46, 0.18, 0.12)), smooth=False)
    # ---- armature
    arm_d = bpy.data.armatures.new(spec['file'] + '_Rig'); arm = bpy.data.objects.new(spec['file'], arm_d); sc.collection.objects.link(arm)
    bpy.context.view_layer.objects.active = arm; bpy.ops.object.mode_set(mode='EDIT')
    order = ['root', 'hips', 'spine', 'chest', 'neck', 'head', 'jaw'] + [b + '_' + sd for sd in 'LR' for b in ('upperarm', 'forearm', 'hand', 'thigh', 'shin', 'foot')]
    for bn in order:
        b = arm_d.edit_bones.new(bn); b.head = g(*J[bn][0]); b.tail = g(*J[bn][1]); b.roll = 0.0
        if bn in PAR: b.parent = arm_d.edit_bones[PAR[bn]]
    bpy.ops.object.mode_set(mode='OBJECT')
    # ---- weights: each part -> nearest of its bones (segment distance), then smooth 2-bone joint blends
    def segd(p, a, b):
        a, b = Vector(a), Vector(b); ab = b - a; t = max(0.0, min(1.0, (p - a).dot(ab) / max(1e-9, ab.dot(ab)))); return (p - (a + ab * t)).length
    for o, bones in PARTS:
        for bn in bones: o.vertex_groups.new(name=bn)
        for v in o.data.vertices:
            pg = Vector((v.co.x, v.co.z, -v.co.y)); bn = min(bones, key=lambda b: segd(pg, *J[b])) if len(bones) > 1 else bones[0]
            o.vertex_groups[bn].add([v.index], 1.0, 'REPLACE')
    for o in bpy.context.selected_objects: o.select_set(False)
    body = PARTS[0][0]
    for o, _ in PARTS: o.select_set(True)
    bpy.context.view_layer.objects.active = body; bpy.ops.object.join(); body.name = spec['file'] + '_Mesh'; body.data.name = body.name
    for bn in order:
        if bn not in body.vertex_groups: body.vertex_groups.new(name=bn)
    JOINTS = [('hips', 'spine', 0.07), ('spine', 'chest', 0.07), ('chest', 'neck', 0.045), ('neck', 'head', 0.04)]
    for sd in 'LR': JOINTS += [('chest', 'upperarm_' + sd, 0.07), ('upperarm_' + sd, 'forearm_' + sd, 0.06), ('forearm_' + sd, 'hand_' + sd, 0.03),
                               ('hips', 'thigh_' + sd, 0.08), ('thigh_' + sd, 'shin_' + sd, 0.07), ('shin_' + sd, 'foot_' + sd, 0.04)]
    nbl = 0; me = body.data
    for Pn, Cn, r in JOINTS:
        Jp = Vector(J[Cn][0]); dv = (Vector(J[Cn][1]) - Jp).normalized()
        for v in me.vertices:
            gs = {body.vertex_groups[ge.group].name for ge in v.groups if ge.weight > 0}
            if not gs or not gs <= {Pn, Cn}: continue
            pg = Vector((v.co.x, v.co.z, -v.co.y))
            if (pg - Jp).length > r * 1.5: continue
            u = max(0.0, min(1.0, 0.5 + (pg - Jp).dot(dv) / (2 * r))); w = u * u * (3 - 2 * u)
            body.vertex_groups[Cn].add([v.index], w, 'REPLACE'); body.vertex_groups[Pn].add([v.index], 1.0 - w, 'REPLACE'); nbl += 1
    body.parent = arm; mod = body.modifiers.new('Armature', 'ARMATURE'); mod.object = arm
    # ---- VC bake: warm lantern key from above-front, hearth-ish fill, dim ambient + self AO (v3 tone)
    LOOK = dict(gain=3.2, bake_saturation=0.72)
    AMB = Vector((0.30, 0.25, 0.21)) * 2.6
    LIGHTS = [(g(0.5, 2.5 + DY * 0.3, 1.2), Vector((1.0, 0.70, 0.40)), 2.6), (g(-1.2, 1.2, 0.6), Vector((0.95, 0.55, 0.28)), 0.9), (g(0.2, 1.6, -1.4), Vector((0.55, 0.55, 0.62)), 0.5)]
    mw = body.matrix_world; T = BVHTree.FromPolygons([mw @ v.co for v in me.vertices], [list(p.vertices) for p in me.polygons], epsilon=0.0)
    ca = me.color_attributes['Col']; dirs = [Vector((math.cos(a) * math.sin(b), math.sin(a) * math.sin(b), math.cos(b))) for a in (0.3, 2.4, 4.5) for b in (0.5, 1.15)]
    for p in me.polygons:
        n = p.normal.normalized(); t1 = n.orthogonal().normalized(); t2 = n.cross(t1)
        for li in p.loop_indices:
            Pp = me.vertices[me.loops[li].vertex_index].co; Pp = Pp + (p.center - Pp) * 0.05 + n * 0.003
            occ = sum(1 for d in dirs if T.ray_cast(Pp, t1 * d.x + t2 * d.y + n * d.z, 0.12)[0] is not None)
            L = AMB * (1.0 - 0.45 * occ / len(dirs))
            for lp, lc, k in LIGHTS:
                dvv = lp - Pp; dist = dvv.length; nd = n.dot(dvv / dist)
                if nd > 0: L = L + lc * (k * nd / (1.0 + (dist / 1.6) ** 2))
            alb = Vector(ca.data[li].color[:3]); lit = K.tone(alb, L, LOOK); ca.data[li].color = (lit.x, lit.y, lit.z, 1.0)
    # ---- animation
    pbs = arm.pose.bones
    for pb in pbs: pb.rotation_mode = 'QUATERNION'
    REST = {b.name: b.matrix_local.copy() for b in arm_d.bones}
    AX = dict(x=g(1, 0, 0), y=g(0, 1, 0), z=g(0, 0, 1))
    def rot_g(rx=0.0, ry=0.0, rz=0.0):
        return Matrix.Rotation(math.radians(ry), 4, AX['y']) @ Matrix.Rotation(math.radians(rx), 4, AX['x']) @ Matrix.Rotation(math.radians(rz), 4, AX['z'])
    def set_pose(pose):
        for pb in pbs:
            R = pose.get(pb.name, (0, 0, 0)); Rb = REST[pb.name].to_3x3().to_4x4()
            pb.rotation_quaternion = (Rb.inverted() @ rot_g(*R[:3]) @ Rb).to_quaternion()
            pb.location = Rb.inverted().to_3x3() @ g(*R[3]) if len(R) > 3 else Vector((0, 0, 0))
    def breath(u, k=1.0): return {'spine': (0.8 * k * S(2 * PI * u), 0, 0), 'chest': (1.0 * k * S(2 * PI * u + 0.5), 0, 0)}
    # conventions (Godot axes, degrees): arm rx < 0 swings the hanging upper arm forward/up and lifts the forearm; rz +: left arm out, rz -: right arm out
    def P_drink(u):
        k = ss((u - 0.15) / 0.18) * (1 - ss((u - 0.62) / 0.18)); P = breath(u)
        P.update({'upperarm_R': (-38 * k, -12 * k, 0), 'forearm_R': (-62 * k, -18 * k, 0), 'hand_R': (25 * k * ss((u - 0.3) / 0.1), 0, 0), 'head': (-14 * k, 0, 0), 'neck': (-4 * k, 0, 0), 'jaw': (6 * k, 0, 0)})
        return P
    def P_laugh(u):
        b = S(8 * PI * u); P = {'spine': (-4, 0, 0), 'chest': (-7 + 3 * S(4 * PI * u), 0, 2 * S(2 * PI * u)), 'neck': (-4, 0, 0), 'head': (-14 + 5 * b, 4 * S(2 * PI * u), 0), 'jaw': (16 + 6 * b, 0, 0)}
        sl = abs(S(4 * PI * u)); P.update({'upperarm_L': (-12 - 14 * sl, 0, 4), 'forearm_L': (-10 - 22 * sl, 0, 0), 'hand_L': (10 * sl, 0, 0)})
        return P
    def P_talk(u):
        P = breath(u); P.update({'head': (3 * S(4 * PI * u), 9 * S(2 * PI * u), 2 * S(2 * PI * u + 1)), 'neck': (0, 3 * S(2 * PI * u), 0), 'jaw': (9 * abs(S(7 * PI * u)) * (0.4 + 0.6 * abs(S(2 * PI * u))), 0, 0)})
        P.update({'upperarm_L': (-14 - 8 * S(2 * PI * u), 0, 6), 'forearm_L': (-28 - 16 * S(4 * PI * u), 10 * S(2 * PI * u), 0), 'hand_L': (0, 0, 15 * S(4 * PI * u))})
        return P
    def P_toast(u):
        sw = S(2 * PI * u); P = {'spine': (-2, 0, 3 * sw), 'chest': (-5, 0, 5 * sw), 'neck': (-4, 0, -3 * sw), 'head': (-16 + 4 * S(4 * PI * u), 0, -6 * sw), 'jaw': (14 + 8 * S(6 * PI * u), 0, 0)}
        P.update({'upperarm_R': (-125 + 8 * S(4 * PI * u), 0, -12 + 6 * sw), 'forearm_R': (-25, 0, 0), 'hand_R': (20, 0, 0), 'upperarm_L': (-20, 0, 8 + 6 * sw), 'forearm_L': (-20 + 10 * sw, 0, 0)})
        return P
    def P_snore(u):
        b = S(2 * PI * u); P = {'hips': (4, 0, 0), 'spine': (14 + 1.0 * b, 0, 0), 'chest': (20 + 1.5 * b, 0, 0), 'neck': (12, 0, 0), 'head': (24 - 4 * max(0.0, b), 10, 8), 'jaw': (6 + 6 * max(0.0, b), 0, 0)}
        P.update({'upperarm_L': (-28, 0, 10), 'forearm_L': (-6, 55, 0), 'upperarm_R': (-28, 0, -10), 'forearm_R': (-6, -55, 0), 'hand_L': (10, 0, 0), 'hand_R': (10, 0, 0)})
        return P
    def P_cards(u):
        P = breath(u); lay = ss((u - 0.5) / 0.08) * (1 - ss((u - 0.66) / 0.08)); look = ss((u - 0.78) / 0.06) * (1 - ss((u - 0.94) / 0.05))
        P.update({'head': (16 - 16 * look, 4 * S(2 * PI * u), 0), 'neck': (4, 0, 0)})
        P.update({'upperarm_L': (-28, 0, -6), 'forearm_L': (-48, 28, 0), 'hand_L': (-20, 0, 0)})
        P.update({'upperarm_R': (-28 - 14 * lay, 0, 6), 'forearm_R': (-48 + 34 * lay, -28 + 20 * lay, 0), 'hand_R': (-20 + 30 * lay, 0, 0)})
        return P
    def P_wipe(u):
        a = 4 * PI * u; P = breath(u); P.update({'spine': (6, 0, 0), 'chest': (8, 2 * S(a), 0), 'head': (10 - 10 * ss((u - 0.7) / 0.1) * (1 - ss((u - 0.9) / 0.08)), 6 * S(2 * PI * u), 0)})
        P.update({'upperarm_R': (-48 + 9 * S(a), -10 * math.cos(a), 0), 'forearm_R': (-10 + 8 * math.cos(a), 0, 0), 'hand_R': (25, 0, 0), 'upperarm_L': (-20, 0, 6), 'forearm_L': (-35, 20, 0)})
        return P
    def P_greet(u):
        P = breath(u); w = S(6 * PI * u)
        P.update({'upperarm_R': (-20, 0, -105), 'forearm_R': (-10, 0, -25 + 28 * w), 'hand_R': (0, 0, 10 * w), 'head': (2 * S(4 * PI * u), -10 + 6 * S(2 * PI * u), 4 * w), 'jaw': (10 * abs(S(5 * PI * u)), 0, 0),
                  'upperarm_L': (-10, 0, 6), 'forearm_L': (-30, 15, 0), 'chest': (-3, 0, 3 * w)})
        return P
    CLIP = dict(Drink=(96, P_drink), Laugh=(48, P_laugh), Talk=(72, P_talk), Toast=(96, P_toast), Snore=(96, P_snore), Cards=(72, P_cards), Wipe=(96, P_wipe), Greet=(72, P_greet))
    ad = arm.animation_data_create(); acts = []
    for cn in spec['clips']:
        n, fn = CLIP[cn]; act = bpy.data.actions.new(cn); ad.action = act
        for fr in list(range(0, n, 3)) + [n]:
            set_pose(fn((fr % n) / n)); 
            for pb in pbs: pb.keyframe_insert('rotation_quaternion', frame=fr); pb.keyframe_insert('location', frame=fr)
        act.use_fake_user = True; acts.append(act)
    ad.action = None
    for act in acts:
        tr = ad.nla_tracks.new(); tr.name = act.name; tr.strips.new(act.name, 0, act); tr.mute = True
    set_pose(CLIP[spec['clips'][0]][1](0.0))
    # ---- collider (static box, local), separate node
    cm = MB()
    if sit: cm.boxg(-0.25 * gw, 0.25 * gw, 0.0, 1.25 + DY, -0.24, 0.28, (1, 1, 1))
    else: cm.boxg(-0.2 * gw, 0.2 * gw, 0.0, 1.7, -0.17, 0.17, (1, 1, 1))
    co = cm.tomesh('COL_' + spec['file'] + '-convcolonly', [bpy.data.materials.new('COL')])
    # ---- export
    for o in bpy.context.selected_objects: o.select_set(False)
    for o in (arm, body, co): o.select_set(True)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, spec['file'] + '.blend'))
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, spec['file'] + '.glb'), export_format='GLB', use_selection=True, export_yup=True,
                              export_vertex_color='MATERIAL', export_animations=True, export_animation_mode='NLA_TRACKS', export_force_sampling=True,
                              export_def_bones=False, export_optimize_animation_size=True, export_lights=False, export_cameras=False, export_skins=True)
    tris = sum(len(p.vertices) - 2 for p in me.polygons)
    return dict(file='glb/chars/%s.glb' % spec['file'], title=spec['title'], pose=spec['pose'], seat_h=spec.get('seat_h', 0.47) if sit else None, tris=tris, bones=len(order),
                clips={c: dict(frames=CLIP[c][0], seconds=CLIP[c][0] / 24.0, loop=True) for c in spec['clips']}, default_clip=spec['clips'][0],
                blended_joint_verts=nbl, collider='COL_%s-convcolonly' % spec['file'])
REP = {}
jf = os.path.join(HERE, 'tavern_chars_build.json')
if ONLY and os.path.exists(jf): REP = json.load(open(jf))
for spec in CH:
    if ONLY and spec['name'] not in ONLY: continue
    REP[spec['name']] = build(spec); print('CHAR', spec['name'], REP[spec['name']]['tris'], 'tris', REP[spec['name']]['blended_joint_verts'], 'blended')
json.dump(REP, open(jf, 'w'), indent=1)
print('CHARS DONE', len(REP))
