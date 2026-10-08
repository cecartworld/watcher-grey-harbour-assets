"""Grey Harbour v4: one 1840s townsperson (background extra) as a game-ready GLB with a looping walk + idle.
Built headless in Blender 4.5 from MPFB 2 (CC0 MakeHuman base mesh, 53-bone 'game_engine' rig, low-poly eyes) plus
procedural period clothing: body-surface shells pushed out along the normals (coats, smocks, jerseys, trousers, boots,
bodices), lathed hats (top hat, sou'wester, knit cap, flat cap), a bonnet shell, skirt / coat-tail tubes, aprons and shawls.
The walk is the CMU 91_14 walk already used by the Watcher (appended read-only from rig-walk/work/char_anim.blend),
re-expressed for this rig's pelvis, cut to a seamless in-place loop and given small per-character posture offsets.
Template: godot-pier/tools/blender/build_revenant.py (Watcher Bot's; copied read-only to scripts/ref_build_revenant_godotpier.py).
Clips: <Name>_Walk (in-place loop) and <Name>_Idle (4 s standing loop).  Same bone names as revenant.glb / watcher-game.glb.
Run (no --factory-startup: MPFB must load):
  blender -b -t 2 -P build_townsperson.py -- <Name> <out.glb>
"""
import bpy, bmesh, sys, os, math, importlib, random, json
import numpy as np
from mathutils import Vector, Matrix, Quaternion
argv = sys.argv[sys.argv.index('--') + 1:]
NAME, OUT = argv[0], os.path.abspath(argv[1])
assert 'world-expansion-v4' in OUT
WALK_BLEND = '/workspace/watcher-grey-harbour/rig-walk/work/char_anim.blend'
SRC_DIR = os.path.join(os.path.dirname(os.path.dirname(OUT)), 'work', 'townsfolk_src')
os.makedirs(SRC_DIR, exist_ok=True)

# ------------------------------------------------------------------ palette (linear RGB, cold & desaturated, ink-friendly)
P = dict(skin=(0.50, 0.45, 0.42), skin_pale=(0.56, 0.52, 0.50), eye=(0.10, 0.11, 0.12),
         hair_dk=(0.045, 0.042, 0.040), hair_br=(0.09, 0.075, 0.065), hair_gr=(0.30, 0.30, 0.31), beard_gr=(0.22, 0.22, 0.23),
         oilskin=(0.075, 0.085, 0.080), oilskin_y=(0.26, 0.25, 0.19), navy=(0.030, 0.038, 0.060), navy2=(0.045, 0.055, 0.085),
         wool_gr=(0.13, 0.135, 0.145), wool_dk=(0.06, 0.062, 0.068), cream=(0.40, 0.40, 0.38), white=(0.70, 0.71, 0.72),
         slate=(0.07, 0.08, 0.10), plum=(0.11, 0.095, 0.11), canvas=(0.30, 0.29, 0.26), leather=(0.075, 0.062, 0.055),
         black=(0.022, 0.022, 0.025), boot=(0.03, 0.03, 0.032), tweed=(0.14, 0.13, 0.12), greyblue=(0.16, 0.18, 0.22))

# ------------------------------------------------------------------ the cast
#   macros: MPFB macro values.  hat: topper|souwester|beanie|flatcap|bonnet|scarf|None.   pose: armature-X offsets (rad, + = bow forward)
CAST = {
 'FishermanOilskin': dict(macros=dict(gender=1.0, age=0.62, muscle=0.55, weight=0.62, height=0.52, proportions=0.5),
    hair='hair_gr', beard='beard_gr', hat=('souwester', 'oilskin'), top=('smock', 'oilskin'), skirt=('coat', 'oilskin', 0.47, 0),
    legs=('trousers', 'wool_dk'), feet=('seaboots', 'boot'), pose={'spine_03': 0.05, 'head': -0.10, 'neck_01': -0.04}, speed_scale=0.95,
    role='old fisherman in a tarred oilskin smock, sou\'wester and sea boots'),
 'FishermanKnit': dict(macros=dict(gender=1.0, age=0.45, muscle=0.6, weight=0.55, height=0.55, proportions=0.5),
    hair='hair_br', beard='hair_br', hat=('beanie', 'wool_dk'), top=('peacoat', 'navy'), skirt=('coat', 'navy', 0.30, 18),
    legs=('trousers', 'wool_gr'), feet=('seaboots', 'boot'), pose={'head': -0.16, 'neck_01': -0.05}, speed_scale=1.0,
    role='fisherman in a knitted watch cap, heavy navy pea coat and sea boots (the hauling-the-net crews)'),
 'SailorStriped': dict(macros=dict(gender=1.0, age=0.30, muscle=0.5, weight=0.35, height=0.6, proportions=0.6),
    hair='hair_dk', beard=None, hat=('beanie', 'navy2'), top=('jersey', 'navy'), skirt=None,
    legs=('bells', 'navy2'), feet=('shoes', 'black'), pose={'head': -0.18, 'neck_01': -0.06, 'spine_03': -0.04}, speed_scale=1.08,
    role='young sailor in a striped knit jersey, watch cap and bell-bottom trousers'),
 'DockWorker': dict(macros=dict(gender=1.0, age=0.40, muscle=0.8, weight=0.55, height=0.58, proportions=0.5),
    hair='hair_dk', beard='hair_dk', hat=('flatcap', 'tweed'), top=('shirt_rolled', 'canvas'), vest='leather', apron='leather', skirt=None,
    legs=('trousers', 'wool_dk'), feet=('seaboots', 'boot'), pose={'spine_03': 0.04, 'head': -0.12}, speed_scale=1.0,
    role='stevedore in a flat cap, rolled shirt-sleeves, waistcoat and a long leather apron'),
 'GentlemanTopHat': dict(macros=dict(gender=1.0, age=0.58, muscle=0.35, weight=0.30, height=0.56, proportions=0.7),
    hair='hair_gr', beard=None, hat=('topper', 'black'), top=('frock', 'black'), skirt=('tails', 'black', 0.5, 70),
    legs=('trousers', 'wool_gr'), feet=('shoes', 'black'), pose={'head': -0.20, 'neck_01': -0.07, 'spine_03': -0.07, 'spine_02': -0.03}, speed_scale=0.9,
    role='gentleman in a black frock coat, waistcoat, white stock and a top hat'),
 'WomanBonnet': dict(macros=dict(gender=0.0, age=0.42, muscle=0.3, weight=0.4, height=0.45, proportions=0.6),
    hair='hair_br', beard=None, hat=('bonnet', 'cream'), top=('bodice', 'slate'), skirt=('dress', 'slate', 0.0, 0),
    shawl='plum', collar='white', legs=None, feet=('shoes', 'black'),
    pose={'head': -0.15, 'neck_01': -0.05, 'lowerarm_l': -0.45, 'lowerarm_r': -0.45},
    speed_scale=0.95, role='woman in a coal-scuttle bonnet, dark dress with a white collar and a shawl held close'),
 'GirlPinafore': dict(macros=dict(gender=0.0, age=0.15, muscle=0.3, weight=0.4, height=0.5, proportions=0.5),
    hair='hair_br', beard=None, hat=('scarf', 'greyblue'), top=('bodice', 'greyblue'), skirt=('dress', 'greyblue', 0.30, 0), apron='white',
    legs=None, feet=('boots_short', 'boot'), pose={'head': -0.18, 'neck_01': -0.06}, speed_scale=1.15,
    role='girl in a grey-blue dress, white pinafore, headscarf and buttoned boots'),
 'BoyCap': dict(macros=dict(gender=1.0, age=0.17, muscle=0.4, weight=0.4, height=0.5, proportions=0.5),
    hair='hair_dk', beard=None, hat=('flatcap', 'wool_dk'), top=('jacket', 'tweed'), skirt=None,
    legs=('breeches', 'wool_dk'), feet=('boots_short', 'boot'), pose={'head': -0.18, 'neck_01': -0.06}, speed_scale=1.15,
    role='boy in a cloth cap, short jacket, knee breeches with stockings and boots'),
}
C = CAST[NAME]
# the source take (CMU 91_14 'DepressedWalk') slumps forward: straighten everyone, then add each character's own posture
BASE_POSE = {'spine_01': -0.10, 'spine_02': -0.08, 'spine_03': -0.06}
C['pose'] = {k: BASE_POSE.get(k, 0.0) + C['pose'].get(k, 0.0) for k in set(BASE_POSE) | set(C['pose'])}
random.seed(hash(NAME) % 1000); np.random.seed(hash(NAME) % 1000)

def dyn(pkg, key):
    for m in list(sys.modules):
        if m.endswith(pkg): return getattr(importlib.import_module(m), key)
    raise ValueError(pkg)
HumanService = dyn("mpfb.services.humanservice", "HumanService")
AssetService = dyn("mpfb.services.assetservice", "AssetService")
TargetService = dyn("mpfb.services.targetservice", "TargetService")
ExportService = dyn("mpfb.services.exportservice", "ExportService")
ObjectService = dyn("mpfb.services.objectservice", "ObjectService")
HOP = dyn("mpfb.entities.objectproperties", "HumanObjectProperties")
for ob in list(bpy.data.objects): bpy.data.objects.remove(ob, do_unlink=True)
sc = bpy.context.scene; sc.render.fps = 24

# ------------------------------------------------------------------ 1. body (as build_revenant.py)
basemesh = HumanService.create_human()
for k, v in C['macros'].items(): HOP.set_value(k, v, entity_reference=basemesh)
TargetService.reapply_macro_details(basemesh)
rig = HumanService.add_builtin_rig(basemesh, "game_engine")
p = AssetService.find_asset_absolute_path("low-poly.mhclo", asset_subdir="eyes")
HumanService.add_mhclo_asset(p, basemesh, asset_type="Eyes", material_type="GAMEENGINE")
bpy.context.view_layer.update()
root = ExportService.create_character_copy(basemesh, name_suffix="_x")
xbody = ObjectService.find_object_of_type_amongst_nearest_relatives(root, "Basemesh")
ExportService.bake_modifiers_remove_helpers(xbody, bake_masks=True, bake_subdiv=False, remove_helpers=True, also_proxy=True)
kids = [c for c in ObjectService.get_list_of_children(root) if c.type == 'MESH']
for ob in kids:
    bpy.context.view_layer.objects.active = ob
    for s in bpy.context.selected_objects: s.select_set(False)
    ob.select_set(True)
    if ob.data.shape_keys: bpy.ops.object.shape_key_remove(all=True, apply_mix=True)
    for m in list(ob.modifiers):
        if m.type != 'ARMATURE':
            try: bpy.ops.object.modifier_apply(modifier=m.name)
            except Exception: ob.modifiers.remove(m)
for ob in list(bpy.data.objects):
    if ob not in kids and ob != root: bpy.data.objects.remove(ob, do_unlink=True)
rig = root; rig.name = NAME + '.rig'
body = xbody; body.name = NAME + '_Body'
eyes = [k for k in kids if k != xbody]
for e in eyes: e.name = NAME + '_Eyes'
bones = rig.data.bones
def bh(n): return rig.matrix_world @ bones[n].head_local
def bt(n): return rig.matrix_world @ bones[n].tail_local

def dominant(ob):
    names = {g.index: g.name for g in ob.vertex_groups}
    bn = set(b.name for b in bones)
    dom = []
    for v in ob.data.vertices:
        best = max([g for g in v.groups if names[g.group] in bn], key=lambda g: g.weight, default=None)
        dom.append(names[best.group] if best else '')
    return dom
def sstep(a, b, x): t = min(max((x - a) / (b - a), 0), 1); return t * t * (3 - 2 * t)
MATS = {}
def mat(key):
    if key in MATS: return MATS[key]
    m = bpy.data.materials.new('%s_%s' % (NAME, key)); m.use_nodes = True
    bsdf = m.node_tree.nodes['Principled BSDF']
    bsdf.inputs['Base Color'].default_value = tuple(P[key]) + (1,)
    bsdf.inputs['Roughness'].default_value = 0.35 if key.startswith('oilskin') or key in ('black', 'boot') else 0.85
    m.diffuse_color = tuple(P[key]) + (1,)
    MATS[key] = m; return m
def set_mat(ob, key):
    ob.data.materials.clear(); ob.data.materials.append(mat(key))
def new_obj(name, me):
    o = bpy.data.objects.new(name, me); sc.collection.objects.link(o)
    for nm in [g.name for g in body.vertex_groups]: o.vertex_groups.new(name=nm)
    o.parent = rig; o.modifiers.new('Armature', 'ARMATURE').object = rig
    return o
def dup(ob, name):
    c = ob.copy(); c.data = ob.data.copy(); c.name = name; sc.collection.objects.link(c); return c

DOM = dominant(body)
BW = [body.matrix_world @ v.co for v in body.data.vertices]
UPPER = {'spine_01', 'spine_02', 'spine_03', 'clavicle_l', 'clavicle_r', 'upperarm_l', 'upperarm_r', 'lowerarm_l', 'lowerarm_r'}
ARMS_LO = {'lowerarm_l', 'lowerarm_r'}
LEGS = {'pelvis', 'thigh_l', 'thigh_r', 'calf_l', 'calf_r'}
FEET = {'foot_l', 'foot_r', 'ball_l', 'ball_r'}
hip_z = bh('thigh_l').z; knee_z = bh('calf_l').z; ankle_z = bh('foot_l').z
sh_z = bh('upperarm_l').z; sh_w = abs(bh('upperarm_l').x - bh('upperarm_r').x) * 0.5
pel = bh('pelvis'); neck = bh('neck_01'); head_b = bh('head')
headv = [BW[i] for i, d in enumerate(DOM) if d == 'head']
top_z = max(v.z for v in headv); head_r = (max(v.x for v in headv) - min(v.x for v in headv)) / 2
hcy = (max(v.y for v in headv) + min(v.y for v in headv)) / 2
eye_c = sum((sum((e.matrix_world @ v.co for v in e.data.vertices), Vector()) / len(e.data.vertices) for e in eyes), Vector()) / max(1, len(eyes))
eye_z = eye_c.z
HC = Vector((head_b.x, hcy, (top_z + eye_z) / 2 - 0.01))
HEIGHT = top_z
print("BODY", NAME, "height %.3f hip %.3f knee %.3f shoulder %.3f head_r %.3f eye_z %.3f" % (top_z, hip_z, knee_z, sh_z, head_r, eye_z))

def shell(name, keep, off, smooth=6, key='slate'):
    """copy of the body keeping verts where keep(dom, co_world) is True, pushed out by off(co_world) along the normals"""
    o = dup(body, name)
    bm = bmesh.new(); bm.from_mesh(o.data); bm.verts.ensure_lookup_table()
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not keep(DOM[v.index], o.matrix_world @ v.co)], context='VERTS')
    bm.normal_update()
    for v in bm.verts: v.co = v.co + v.normal * off(o.matrix_world @ v.co)
    inner = [v for v in bm.verts if not v.is_boundary]
    for _ in range(smooth): bmesh.ops.smooth_vert(bm, verts=inner, factor=0.5, use_axis_x=True, use_axis_y=True, use_axis_z=True)
    bm.to_mesh(o.data); bm.free(); set_mat(o, key); return o

def weight_rigid(o, groups):
    for v in o.data.vertices:
        for g, w in groups(v.co).items():
            if w > 0: o.vertex_groups[g].add([v.index], w, 'REPLACE')

PARTS = []
# ------------------------------------------------------------------ 2. hair / beard shells (from the head)
def is_face(co):
    fr = (hcy - co.y) / max(head_r, 0.05)              # >0 toward the face (-Y)
    return fr > 0.15 and co.z < eye_z + 0.045
hair = shell(NAME + '_Hair', lambda d, co: d == 'head' and not is_face(co) and (co.z > eye_z + 0.005 or co.y > hcy + 0.025) and co.z > eye_z - 0.07,
             lambda co: 0.007, smooth=2, key=C['hair'])
PARTS.append(hair)
if C.get('beard'):
    beard = shell(NAME + '_Beard', lambda d, co: (d == 'head' and co.z < eye_z - 0.035 and co.y < hcy + 0.01) or (d == 'neck_01' and co.y < neck.y - 0.01 and co.z > eye_z - 0.17),
                  lambda co: 0.010 + 0.022 * sstep(eye_z - 0.05, eye_z - 0.14, co.z), smooth=3, key=C['beard'])
    PARTS.append(beard)

# ------------------------------------------------------------------ 3. upper garment
kind, key = C['top']
def arm_t(co, side):
    sh, el, wr = bh('upperarm_' + side), bh('lowerarm_' + side), bh('hand_' + side)
    return (co - el).dot((wr - el).normalized()) / max((wr - el).length, 1e-3)
if kind in ('smock', 'peacoat', 'frock', 'jacket'):
    o_t = {'smock': 0.03, 'peacoat': 0.028, 'frock': 0.02, 'jacket': 0.02}[kind]
    def off_top(co):
        o_ = o_t
        for s in ('l', 'r'):                                   # wider sleeves toward the cuff for smock / coats
            t = arm_t(co, s)
            if 0 < t < 1.2 and abs(co.x) > sh_w * 0.55: o_ = max(o_, o_t + 0.02 * t)
        return o_
    top = shell(NAME + '_Coat', lambda d, co: (d in UPPER or d == 'pelvis' or (d == 'neck_01' and co.z < neck.z + 0.035)) and co.z > hip_z - 0.06, off_top, smooth=6, key=key)
elif kind == 'jersey':
    top = shell(NAME + '_Jersey', lambda d, co: (d in UPPER or (d == 'pelvis' and co.z > hip_z + 0.02) or (d == 'neck_01' and co.z < neck.z + 0.02)) and co.z > hip_z - 0.0,
                lambda co: 0.014, smooth=5, key=key)
elif kind == 'shirt_rolled':
    top = shell(NAME + '_Shirt', lambda d, co: (d in UPPER and not (d in ARMS_LO and arm_t(co, 'l' if co.x > 0 else 'r') > 0.15)) or (d == 'pelvis' and co.z > hip_z + 0.0) or (d == 'neck_01' and co.z < neck.z + 0.02),
                lambda co: 0.012, smooth=5, key=key)
else:   # bodice
    top = shell(NAME + '_Bodice', lambda d, co: (d in UPPER or (d == 'pelvis' and co.z > hip_z + 0.04) or (d == 'neck_01' and co.z < neck.z + 0.025)),
                lambda co: 0.010, smooth=5, key=key)
PARTS.append(top)
# per-face second materials on the upper garment (stripes, open coat front, smock yoke)
me = top.data; mw = top.matrix_world
if kind == 'jersey':
    top.data.materials.append(mat('cream'))
    for f in me.polygons:
        c = mw @ f.center
        if (abs(c.x) < sh_w * 0.7 or c.z < sh_z - 0.05) and int((c.z - hip_z) / 0.034) % 2 == 1: f.material_index = 1
if kind == 'frock':
    top.data.materials.append(mat('wool_gr')); top.data.materials.append(mat('white'))
    for f in me.polygons:
        c = mw @ f.center
        front = c.y < pel.y - 0.02
        w = 0.035 + 0.11 * sstep(sh_z - 0.02, hip_z + 0.05, c.z)       # lapels open into a V down to the waist
        if front and abs(c.x) < w and c.z < sh_z + 0.03: f.material_index = 2 if (c.z > sh_z - 0.16 and abs(c.x) < 0.045) else 1
if kind == 'peacoat':
    top.data.materials.append(mat('wool_gr'))
    for f in me.polygons:
        c = mw @ f.center
        if c.y < pel.y - 0.02 and abs(c.x) < 0.03 and c.z > sh_z - 0.09: f.material_index = 1   # knitted gansey at the open collar

if C.get('vest'):       # waistcoat over the shirt
    vest = shell(NAME + '_Waistcoat', lambda d, co: d in {'spine_01', 'spine_02', 'spine_03', 'pelvis'} and hip_z + 0.0 < co.z < sh_z + 0.02 and abs(co.x) < sh_w * 0.78,
                 lambda co: 0.022, smooth=4, key=C['vest'])
    PARTS.append(vest)

# ------------------------------------------------------------------ 4. legs + feet
if C.get('legs'):
    lk, lkey = C['legs']
    if lk == 'breeches':
        legs = shell(NAME + '_Breeches', lambda d, co: d in LEGS and co.z > knee_z - 0.06 and co.z < hip_z + 0.12, lambda co: 0.016, smooth=4, key=lkey)
        socks = shell(NAME + '_Stockings', lambda d, co: d in {'calf_l', 'calf_r'} and co.z <= knee_z - 0.03, lambda co: 0.006, smooth=2, key='wool_gr')
        PARTS += [legs, socks]
    else:
        flare = (lambda co: 0.018 + 0.05 * sstep(knee_z, ankle_z, co.z)) if lk == 'bells' else (lambda co: 0.02)
        legs = shell(NAME + '_Trousers', lambda d, co: d in LEGS and co.z < hip_z + 0.12, flare, smooth=4, key=lkey)
        PARTS.append(legs)
fk, fkey = C['feet']
boot_top = {'seaboots': knee_z - 0.02, 'boots_short': ankle_z + 0.13, 'shoes': ankle_z + 0.03}[fk]
boot_off = {'seaboots': 0.03, 'boots_short': 0.02, 'shoes': 0.012}[fk]
boots = shell(NAME + '_Boots', lambda d, co: (d in FEET) or (d in {'calf_l', 'calf_r'} and co.z < boot_top),
              lambda co: boot_off + (0.012 if co.z > ankle_z + 0.1 and fk == 'seaboots' else 0.0), smooth=3, key=fkey)
PARTS.append(boots)

# ------------------------------------------------------------------ 5. tubes: skirts, coat skirts, frock-coat tails
bverts = [BW[i] for i, d in enumerate(DOM) if d in ('pelvis', 'spine_01', 'spine_02', 'thigh_l', 'thigh_r')]
def radius_at(z, ang, band=0.03):
    best = 0.08; d = Vector((math.cos(ang), math.sin(ang), 0))
    for p_ in bverts:
        if abs(p_.z - z) < band:
            q = Vector((p_.x - pel.x, p_.y - pel.y, 0))
            if q.length > 0 and q.normalized().dot(d) > 0.97: best = max(best, q.length)
    return best
def tube(name, z_top, z_bot, flare, open_deg, key, extra=0.03, hem_rag=0.0, SEG=36, NR=10):
    top_r = [radius_at(z_top, 2 * math.pi * i / SEG) + extra for i in range(SEG)]
    hip_r = [radius_at(hip_z - 0.06, 2 * math.pi * i / SEG) + extra + 0.01 for i in range(SEG)]
    bm = bmesh.new(); rings = []
    for k in range(NR + 1):
        s = k / NR; z = z_top + (z_bot - z_top) * s; ring = []
        for i in range(SEG):
            a = 2 * math.pi * i / SEG
            r0 = top_r[i] * (1 - min(s * 3, 1)) + hip_r[i] * min(s * 3, 1)
            r = r0 * (1.0 + flare * max(0, s - 0.15) ** 1.3) + 0.006 * math.sin(a * 9 + s * 5)
            ring.append(bm.verts.new((pel.x + r * math.cos(a), pel.y + r * math.sin(a), z - (hem_rag * random.random() if k == NR else 0))))
        rings.append(ring)
    for k in range(NR):
        for i in range(SEG):
            j = (i + 1) % SEG
            a = 2 * math.pi * (i + 0.5) / SEG
            fwd = abs(((a - 1.5 * math.pi + math.pi) % (2 * math.pi)) - math.pi)      # angle from straight ahead (-Y)
            if open_deg and fwd < math.radians(open_deg) * (0.35 + 0.65 * k / NR): continue
            bm.faces.new((rings[k][i], rings[k][j], rings[k + 1][j], rings[k + 1][i]))
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    m = bpy.data.meshes.new(name); bm.to_mesh(m); bm.free()
    o = new_obj(name, m)
    for v in o.data.vertices:
        s = (z_top - v.co.z) / max(z_top - z_bot, 0.05)
        wp = max(0.2, 1.0 - 2.0 * max(0, s - 0.05)); rest = 1 - wp
        wl = sstep(-0.9, 0.9, (v.co.x - pel.x) / 0.16)
        o.vertex_groups['pelvis'].add([v.index], wp, 'REPLACE')
        if rest > 0:
            if s < 0.12: o.vertex_groups['spine_01'].add([v.index], rest, 'REPLACE')
            else:
                o.vertex_groups['thigh_l'].add([v.index], rest * wl * 0.8, 'REPLACE')
                o.vertex_groups['thigh_r'].add([v.index], rest * (1 - wl) * 0.8, 'REPLACE')
                o.vertex_groups['spine_01'].add([v.index], rest * 0.2, 'REPLACE')
    set_mat(o, key); return o
if C.get('skirt'):
    sk, skey, sz, sopen = C['skirt']
    if sk == 'dress':
        z_bot = 0.04 if sz == 0 else knee_z - (knee_z - ankle_z) * 0.45
        PARTS.append(tube(NAME + '_Skirt', hip_z + 0.13, z_bot, 0.75, 0, skey, extra=0.025, SEG=40, NR=12))
    elif sk == 'tails':
        PARTS.append(tube(NAME + '_CoatTails', hip_z + 0.07, knee_z - 0.02, 0.18, sopen, skey, extra=0.035, SEG=48, NR=8))
    else:
        PARTS.append(tube(NAME + '_CoatSkirt', hip_z + 0.07, max(knee_z - 0.06, hip_z - (hip_z - knee_z) * (sz / 0.47)), 0.25, sopen, skey, extra=0.04))

# ------------------------------------------------------------------ 6. apron / pinafore (front panel), shawl, collar
def front_y(x, z):
    best = None
    for i, d in enumerate(DOM):
        if d in UPPER or d in LEGS:
            q = BW[i]
            if abs(q.x - x) < 0.035 and abs(q.z - z) < 0.035 and (best is None or q.y < best): best = q.y
    return best if best is not None else pel.y - 0.12
if C.get('apron'):
    if NAME == 'DockWorker': z0, z1, w0, w1 = knee_z - 0.06, sh_z - 0.12, 0.17, 0.12
    else: z0, z1, w0, w1 = knee_z - (knee_z - ankle_z) * 0.35, sh_z - 0.09, 0.15, 0.10
    NXA, NZA = 6, 12
    bm = bmesh.new(); grid = []
    skirt_r = None
    for k in range(NZA + 1):
        z = z0 + (z1 - z0) * k / NZA; w = w0 + (w1 - w0) * k / NZA; row = []
        for i in range(NXA + 1):
            x = pel.x - w + 2 * w * i / NXA
            y = front_y(x, z) - 0.03
            if z < hip_z + 0.1 and C.get('skirt'):     # over a skirt: sit in front of the skirt bell
                s = (hip_z + 0.13 - z) / max(hip_z + 0.13 - 0.04, 0.1)
                y = min(y, pel.y - (radius_at(hip_z - 0.06, 1.5 * math.pi) + 0.045) * (1 + 0.75 * max(0, s - 0.15) ** 1.3) - 0.01)
            elif z < hip_z:
                y = min(y, pel.y - 0.13 - 0.05 * (hip_z - z) / max(hip_z - z0, 0.1))
            row.append(bm.verts.new((x, y, z)))
        grid.append(row)
    for k in range(NZA):
        for i in range(NXA): bm.faces.new((grid[k][i], grid[k][i + 1], grid[k + 1][i + 1], grid[k + 1][i]))
    m = bpy.data.meshes.new(NAME + '_Apron'); bm.to_mesh(m); bm.free()
    ap = new_obj(NAME + '_Apron', m)
    for v in ap.data.vertices:
        if v.co.z > hip_z + 0.05: groups = {'spine_02': 0.5, 'spine_01': 0.5} if v.co.z > hip_z + 0.2 else {'spine_01': 0.6, 'pelvis': 0.4}
        else:
            t = sstep(hip_z + 0.05, z0, v.co.z); wl = sstep(-0.12, 0.12, v.co.x - pel.x)
            groups = {'pelvis': 1 - 0.6 * t, 'thigh_l': 0.6 * t * wl, 'thigh_r': 0.6 * t * (1 - wl)}
        for g, w in groups.items():
            if w > 0.001: ap.vertex_groups[g].add([v.index], w, 'REPLACE')
    set_mat(ap, C['apron']); PARTS.append(ap)
if C.get('shawl'):
    def shawl_keep(d, co):
        if d not in UPPER and d != 'neck_01': return False
        back = sstep(0.0, 0.06, co.y - pel.y)                 # +Y = behind
        lat = min(1.0, abs(co.x - pel.x) / max(sh_w, 0.1))
        zcut = sh_z - 0.20 - 0.26 * back * (1 - lat)           # a V-point down the back
        if d in ARMS_LO: return False
        if d in {'upperarm_l', 'upperarm_r'} and arm_t(co, 'l' if co.x > 0 else 'r') > -0.25: return False
        return co.z > zcut and co.z < neck.z + 0.03
    sh = shell(NAME + '_Shawl', shawl_keep, lambda co: 0.04, smooth=6, key=C['shawl'])
    PARTS.append(sh)
if C.get('collar'):
    bm = bmesh.new(); SEGC = 28; rings = []
    nrad = max(0.055, max((Vector((BW[i].x - neck.x, BW[i].y - neck.y, 0)).length for i, d in enumerate(DOM) if d == 'neck_01' and abs(BW[i].z - (neck.z + 0.03)) < 0.02), default=0.06))
    for k, (dr, dz) in enumerate(((0.012, 0.0), (0.05, -0.03))):
        ring = []
        for i in range(SEGC):
            a = 2 * math.pi * i / SEGC; r = nrad + dr + (0.008 * math.sin(a * 14) if k else 0)
            ring.append(bm.verts.new((neck.x + r * math.cos(a), neck.y + r * math.sin(a), neck.z + 0.03 + dz)))
        rings.append(ring)
    for i in range(SEGC):
        j = (i + 1) % SEGC; bm.faces.new((rings[0][i], rings[0][j], rings[1][j], rings[1][i]))
    m = bpy.data.meshes.new(NAME + '_Collar'); bm.to_mesh(m); bm.free()
    co_ = new_obj(NAME + '_Collar', m)
    for v in co_.data.vertices:
        co_.vertex_groups['spine_03'].add([v.index], 0.6, 'REPLACE'); co_.vertex_groups['neck_01'].add([v.index], 0.4, 'REPLACE')
    set_mat(co_, C['collar']); PARTS.append(co_)

# ------------------------------------------------------------------ 7. hats (lathed around the head axis; rigid to 'head')
def lathe(name, prof, key, cx, cy, seg=24, sx=lambda a: 1.0, cap=True):
    bm = bmesh.new(); rings = []
    for r, z in prof:
        ring = []
        for i in range(seg):
            a = 2 * math.pi * i / seg; s = sx(a)
            ring.append(bm.verts.new((cx + r * s * math.cos(a), cy + r * s * math.sin(a), z)))
        rings.append(ring)
    for k in range(len(rings) - 1):
        for i in range(seg):
            j = (i + 1) % seg; bm.faces.new((rings[k][i], rings[k][j], rings[k + 1][j], rings[k + 1][i]))
    if cap: bm.faces.new(rings[-1][::-1] if prof[-1][1] > prof[0][1] else rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    m = bpy.data.meshes.new(name); bm.to_mesh(m); bm.free()
    o = new_obj(name, m)
    o.vertex_groups['head'].add(list(range(len(o.data.vertices))), 1.0, 'REPLACE')
    set_mat(o, key); return o
hk, hkey = C['hat']
R = head_r * 1.04; T = top_z
if hk == 'topper':
    zb = eye_z + 0.055
    PARTS.append(lathe(NAME + '_TopHat', [(R * 1.6, zb - 0.004), (R * 1.62, zb + 0.008), (R * 1.04, zb + 0.014), (R * 1.0, zb + 0.12), (R * 1.08, zb + 0.235)],
                       hkey, HC.x, hcy + 0.005, sx=lambda a: 1.0 - 0.10 * abs(math.cos(a))))
elif hk == 'souwester':
    zb = eye_z + 0.03
    back = lambda a: 1.0 + 0.55 * max(0.0, math.sin(a)) ** 2      # long brim at the back (+Y)
    PARTS.append(lathe(NAME + '_Souwester', [(R * 1.55, zb - 0.045), (R * 1.5, zb - 0.025), (R * 1.04, zb + 0.005), (R * 1.0, zb + 0.06), (R * 0.85, T + 0.02), (R * 0.4, T + 0.045)],
                       hkey, HC.x, hcy, sx=lambda a: back(a) if a else 1.0))
elif hk == 'beanie':
    zb = eye_z + 0.02
    PARTS.append(lathe(NAME + '_KnitCap', [(R * 1.08, zb), (R * 1.1, zb + 0.035), (R * 1.03, zb + 0.04), (R * 0.98, T - 0.03), (R * 0.7, T + 0.02), (R * 0.25, T + 0.035)], hkey, HC.x, hcy))
elif hk == 'flatcap':
    zb = eye_z + 0.04
    cap = lathe(NAME + '_FlatCap', [(R * 1.02, zb), (R * 1.04, zb + 0.04), (R * 1.18, T - 0.005), (R * 1.05, T + 0.02), (R * 0.4, T + 0.03)], hkey, HC.x, hcy + 0.012)
    PARTS.append(cap)
    bm = bmesh.new(); pts = []
    for i in range(9):
        a = math.pi * 1.5 + (i - 4) / 4 * 0.9
        pts.append((bm.verts.new((HC.x + R * 1.02 * math.cos(a), hcy + R * 1.02 * math.sin(a), zb + 0.005)),
                    bm.verts.new((HC.x + R * 1.55 * math.cos(a) * 0.8, hcy + R * 1.45 * math.sin(a), zb - 0.012))))
    for i in range(8): bm.faces.new((pts[i][0], pts[i + 1][0], pts[i + 1][1], pts[i][1]))
    m = bpy.data.meshes.new(NAME + '_CapPeak'); bm.to_mesh(m); bm.free()
    pk = new_obj(NAME + '_CapPeak', m); pk.vertex_groups['head'].add(list(range(len(pk.data.vertices))), 1.0, 'REPLACE'); set_mat(pk, hkey); PARTS.append(pk)
elif hk in ('bonnet', 'scarf'):
    # coal-scuttle bonnet / headscarf: a shell around the skull, open at the face; the bonnet's rim projects forward as a brim
    NLAT, NLON = 12, 24; bm = bmesh.new(); grid = []
    tmax = 112 if hk == 'bonnet' else 125
    for i in range(NLAT + 1):
        th = math.radians(5 + (tmax - 5) * i / NLAT); row = []
        for j in range(NLON):
            ph = 2 * math.pi * j / NLON
            d = Vector((math.sin(th) * math.sin(ph), -math.sin(th) * math.cos(ph), math.cos(th)))
            r = head_r * (1.13 if hk == 'bonnet' else 1.06) + 0.01 * max(0, d.y)
            pt = HC + Vector((d.x * r * 0.95, d.y * r * 1.08, d.z * r * 1.1 if d.z > 0 else d.z * r))
            row.append(bm.verts.new(pt))
        grid.append(row)
    for i in range(NLAT):
        for j in range(NLON):
            jj = (j + 1) % NLON; ph = 2 * math.pi * (j + 0.5) / NLON; th = math.radians(5 + (tmax - 5) * (i + 0.5) / NLAT)
            fwd = abs(((ph + math.pi) % (2 * math.pi)) - math.pi)
            if th > math.radians(48) and fwd < math.radians(62): continue
            bm.faces.new((grid[i][j], grid[i][jj], grid[i + 1][jj], grid[i + 1][j]))
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
    if hk == 'bonnet':      # brim: extrude the face-opening rim forward and outward
        rim = [e for e in bm.edges if e.is_boundary and all((v.co - HC).y < -0.01 for v in e.verts)]
        res = bmesh.ops.extrude_edge_only(bm, edges=rim)
        for v in [g for g in res['geom'] if isinstance(g, bmesh.types.BMVert)]:
            d = (v.co - HC); d.y = 0
            v.co += Vector((0, -0.09, 0.02)) + (d.normalized() * 0.05 if d.length > 1e-4 else Vector())
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    m = bpy.data.meshes.new(NAME + '_Bonnet'); bm.to_mesh(m); bm.free()
    bo = new_obj(NAME + ('_Bonnet' if hk == 'bonnet' else '_Headscarf'), m)
    for v in bo.data.vertices:
        if v.co.z < eye_z - 0.06: bo.vertex_groups['neck_01'].add([v.index], 0.5, 'REPLACE'); bo.vertex_groups['head'].add([v.index], 0.5, 'REPLACE')
        else: bo.vertex_groups['head'].add([v.index], 1.0, 'REPLACE')
    set_mat(bo, hkey); PARTS.append(bo)

# ------------------------------------------------------------------ 8. body: keep only skin that shows (head, neck, hands; forearms when sleeves are rolled)
show_fore = C['top'][0] == 'shirt_rolled'
keep_body = lambda d, co: d in {'head', 'neck_01'} or d.startswith(('hand_', 'index', 'middle', 'ring', 'pinky', 'thumb')) or (show_fore and d in ARMS_LO)
bm = bmesh.new(); bm.from_mesh(body.data); bm.verts.ensure_lookup_table()
bmesh.ops.delete(bm, geom=[v for v in bm.verts if not keep_body(DOM[v.index], BW[v.index])], context='VERTS')
bm.to_mesh(body.data); bm.free()
set_mat(body, 'skin_pale' if C['macros']['gender'] < 0.5 else 'skin')
for e in eyes: set_mat(e, 'eye')

# ------------------------------------------------------------------ 9. decimate to the budget (< ~16k tris before eyes)
def tris(o): o.data.calc_loop_triangles(); return len(o.data.loop_triangles)
def apply_dec(o, ratio):
    bpy.context.view_layer.objects.active = o
    for s in bpy.context.selected_objects: s.select_set(False)
    o.select_set(True)
    m = o.modifiers.new('Dec', 'DECIMATE'); m.ratio = ratio; m.use_collapse_triangulate = True
    bpy.ops.object.modifier_move_to_index(modifier='Dec', index=0); bpy.ops.object.modifier_apply(modifier='Dec')
meshes = [body] + eyes + PARTS
BUDGET = 16500
tot = sum(tris(o) for o in meshes)
print("TRIS before", tot)
if tot > BUDGET:
    big = [o for o in meshes if tris(o) > 1500 and o not in eyes]
    fixed = sum(tris(o) for o in meshes if o not in big)
    ratio = max(0.2, (BUDGET - fixed) / max(1, sum(tris(o) for o in big)))
    for o in big: apply_dec(o, ratio if o != body else max(ratio, 0.4))
for o in meshes:
    bpy.context.view_layer.objects.active = o
    for s in bpy.context.selected_objects: s.select_set(False)
    o.select_set(True); bpy.ops.object.shade_smooth()
TRI = {o.name: tris(o) for o in meshes}; TOT = sum(TRI.values())
for k, v in TRI.items(): print("TRIS %-28s %6d" % (k, v))
print("TRIS TOTAL", TOT)

# ------------------------------------------------------------------ 10. animation: CMU 91_14 walk -> in-place loop (+ posture), standing idle
with bpy.data.libraries.load(WALK_BLEND, link=False) as (src, dst):
    dst.actions = ['Watcher_Walk']; dst.armatures = ['Human.rig']
walk = bpy.data.actions['Watcher_Walk']; src_arm = dst.armatures[0]
Rw = src_arm.bones['pelvis'].matrix_local.to_3x3(); Rn = rig.data.bones['pelvis'].matrix_local.to_3x3()
SCALE = rig.data.bones['pelvis'].head_local.z / src_arm.bones['pelvis'].head_local.z
pfc = {fc.array_index: fc for fc in walk.fcurves if fc.data_path == 'pose.bones["pelvis"].location'}
for k in range(len(pfc[0].keyframe_points)):
    v = Vector([pfc[i].keyframe_points[k].co.y for i in range(3)]); v2 = Rn.inverted() @ (Rw @ v) * SCALE
    for i in range(3):
        kp = pfc[i].keyframe_points[k]; kp.co.y = v2[i]; kp.handle_left.y = v2[i]; kp.handle_right.y = v2[i]
bpy.data.armatures.remove(src_arm)
if rig.animation_data is None: rig.animation_data_create()
rig.animation_data.action = walk
if getattr(rig.animation_data, 'action_slot', None) is None and len(walk.slots): rig.animation_data.action_slot = walk.slots[0]
pbs = rig.pose.bones
NF = int(walk.frame_range[1])
keyb = ['thigh_l', 'thigh_r', 'calf_l', 'calf_r', 'upperarm_l', 'upperarm_r', 'spine_01', 'pelvis']
fcs = [fc for fc in walk.fcurves if fc.data_path.endswith('rotation_quaternion') and fc.data_path.split('"')[1] in keyb]
best = (1e9, 0, 0)
for A0 in range(20, NF - 45):
    for L0 in range(32, 41):
        e = sum((fc.evaluate(A0) - fc.evaluate(A0 + L0)) ** 2 for fc in fcs)
        if e < best[0]: best = (e, A0, L0)
A, L = best[1], best[2]; B = A + L
# measured travel of the source over the loop (before it is removed) -> walk speed for this body
sc.frame_set(A); p0 = rig.matrix_world @ pbs['pelvis'].head
sc.frame_set(B); p1 = rig.matrix_world @ pbs['pelvis'].head
travel = Vector((p1.x - p0.x, p1.y - p0.y)); SPEED = travel.length / (L / sc.render.fps)
print("WALK loop", A, B, L, "travel", tuple(round(c, 3) for c in travel), "speed m/s %.3f" % SPEED, "pelvis scale %.3f" % SCALE)
loop = bpy.data.actions.new(NAME + '_Walk')
by_bone = {}
for fc in walk.fcurves:
    bn = fc.data_path.split('"')[1]; prop = fc.data_path.rsplit('.', 1)[1]
    by_bone.setdefault((bn, prop), {})[fc.array_index] = fc
XA = Vector((1, 0, 0))
def pose_off(bn):
    ang = C['pose'].get(bn, 0.0)
    if not ang: return None
    ax = (rig.data.bones[bn].matrix_local.to_3x3().inverted() @ XA).normalized()
    return Quaternion(ax, ang)
for (bn, prop), comps in by_bone.items():
    n = len(comps)
    vals = np.array([[comps[i].evaluate(f) for i in range(n)] for f in range(A, B + 1)])
    if prop == 'rotation_quaternion':
        q = [Quaternion(v) for v in vals]
        for k in range(1, len(q)):
            if q[k].dot(q[k - 1]) < 0: q[k].negate()
        err = q[-1].inverted() @ q[0]
        q = [qq @ Quaternion().slerp(err, k / L) for k, qq in enumerate(q)]
        po = pose_off(bn)
        if po is not None: q = [po @ qq for qq in q]
        vals = np.array([list(qq) for qq in q])
    elif prop == 'location':
        drift = vals[-1] - vals[0]; vals = vals - np.outer(np.arange(len(vals)) / L, drift)
    for i in range(n):
        fc = loop.fcurves.new(comps[i].data_path, index=i, action_group=bn)
        fc.keyframe_points.add(len(vals) - 1)
        for k in range(len(vals) - 1):
            fc.keyframe_points[k].co = (k + 1, vals[k, i]); fc.keyframe_points[k].interpolation = 'LINEAR'
rig.animation_data.action = loop
xs, ys, zf = [], [], []
for f in range(1, L + 1):
    sc.frame_set(f); p_ = rig.matrix_world @ pbs['pelvis'].head; xs.append(p_.x); ys.append(p_.y)
    zf.append(min((rig.matrix_world @ pbs['foot_l'].head).z, (rig.matrix_world @ pbs['foot_r'].head).z))
off = Vector((-np.mean(xs), -np.mean(ys), 0))
off_local = rig.data.bones['pelvis'].matrix_local.to_3x3().inverted() @ off
for i in range(3):
    fc = loop.fcurves.find('pose.bones["pelvis"].location', index=i)
    if fc:
        for kp in fc.keyframe_points: kp.co.y += off_local[i]
# standing idle: rest-pose legs, the walk's passing-frame arms (+ posture offsets), slow breathing / head drift
bestd, bf = 1e9, 1
for f in range(1, L + 1):
    sc.frame_set(f); d = abs((pbs['foot_l'].head - pbs['foot_r'].head).y)
    if d < bestd: bestd, bf = d, f
sc.frame_set(bf)
base = {pb.name: pb.matrix_basis.copy() for pb in pbs}
rig.animation_data.action = None
for pb in pbs: pb.matrix_basis = Matrix.Identity(4)
LEGB = ('pelvis', 'thigh_l', 'calf_l', 'foot_l', 'ball_l', 'thigh_r', 'calf_r', 'foot_r', 'ball_r', 'Root')
for n in base:
    if n in LEGB: base[n] = Matrix.Identity(4)
idle = bpy.data.actions.new(NAME + '_Idle'); rig.animation_data.action = idle
FPS = 24; NFL = 4 * FPS
def lax(n, ax): return (rig.data.bones[n].matrix_local.to_3x3().inverted() @ Vector(ax)).normalized()
UP = Vector((0, 0, 1))
for f in range(NFL + 1):
    t = f / FPS; Tq = 2 * math.pi
    br = math.sin(Tq * t / 4); dr = math.sin(Tq * t / 4 + 1.1)
    rot = {'spine_02': Quaternion(lax('spine_02', XA), 0.012 * br), 'spine_03': Quaternion(lax('spine_03', XA), 0.018 * br),
           'neck_01': Quaternion(lax('neck_01', UP), 0.05 * dr), 'head': Quaternion(lax('head', UP), 0.08 * dr)}
    for pb in pbs:
        loc, r0, _ = base[pb.name].decompose()
        pb.rotation_mode = 'QUATERNION'
        q = r0 @ rot[pb.name] if pb.name in rot else r0
        po = pose_off(pb.name)
        if po is not None and pb.name not in LEGB: q = po @ q
        pb.rotation_quaternion = q; pb.location = loc
        pb.keyframe_insert('rotation_quaternion', frame=f + 1, group=pb.name)
        if pb.name == 'pelvis': pb.keyframe_insert('location', frame=f + 1, group=pb.name)
for fc in idle.fcurves:
    for kp in fc.keyframe_points: kp.interpolation = 'LINEAR'
rig.animation_data.action = None
for pb in pbs: pb.matrix_basis = Matrix.Identity(4)
bpy.data.actions.remove(walk)
for a in (loop, idle):
    a.use_fake_user = True
    tr = rig.animation_data.nla_tracks.new(); tr.name = a.name; tr.strips.new(a.name, 1, a)
# ground check over the walk loop (lowest foot joint ~ ankle height)
for o in meshes:
    if o.parent != rig: o.parent = rig
rig['townsperson'] = NAME; rig['walk_speed_mps'] = round(SPEED, 3); rig['role'] = C['role']
for s in bpy.context.selected_objects: s.select_set(False)
rig.select_set(True)
for o in rig.children: o.select_set(True)
bpy.ops.export_scene.gltf(filepath=OUT, export_format='GLB', use_selection=True, export_animations=True,
                          export_animation_mode='NLA_TRACKS', export_force_sampling=True, export_def_bones=False,
                          export_optimize_animation_size=True, export_extras=True, export_yup=True)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(SRC_DIR, NAME + '.blend'))
meta = dict(name=NAME, role=C['role'], glb=os.path.basename(OUT), tris=TOT, tris_by_mesh=TRI, height_m=round(HEIGHT, 3),
            walk_clip=NAME + '_Walk', walk_frames=L, walk_fps=sc.render.fps, idle_clip=NAME + '_Idle', idle_frames=NFL + 1,
            walk_speed_mps=round(SPEED, 3), speed_scale=C['speed_scale'], source_loop=[A, B], min_foot_joint_z=round(min(zf), 3))
json.dump(meta, open(os.path.join(SRC_DIR, NAME + '.json'), 'w'), indent=1)
print("EXPORTED", OUT, json.dumps(meta))
