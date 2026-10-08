"""The player's ghostly revenant, built headless in Blender 4.5 from MPFB 2 (CC0 MakeHuman assets) plus a
procedural hooded, tattered shroud. Same 53-bone 'game_engine' rig as the Watcher, so the CMU 91_14 walk
(appended read-only from ../../../rig-walk/work/char_anim.blend) plays on it directly.
Clips: Revenant_Walk (in-place gait loop, 1.5 s) and Revenant_Float (8 s hover idle).
Vertex colour COLOR_0.r = 'tatter' factor (1 at hems / sleeve ends / hood rim) for the ghost shader.
Run: blender -b -P build_revenant.py -- <out.glb>      (no --factory-startup: MPFB must load)"""
import bpy, bmesh, sys, os, math, importlib, random
import numpy as np
from mathutils import Vector, Matrix, Quaternion
argv = sys.argv[sys.argv.index('--') + 1:]
OUT = argv[0]
WALK_BLEND = '/workspace/watcher-grey-harbour/rig-walk/work/char_anim.blend'
random.seed(13); np.random.seed(13)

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

# ------------------------------------------------------------------ 1. body
MACROS = dict(gender=0.62, age=0.42, muscle=0.3, weight=0.18, height=0.68, proportions=0.6)
TARGETS = {"l-cheek-volume-decr": 0.8, "r-cheek-volume-decr": 0.8, "head-fat-decr": 0.8, "head-oval": 0.5,
           "l-cheek-bones-incr": 0.4, "r-cheek-bones-incr": 0.4, "measure-neck-circ-decr": 0.5,
           "l-eye-eyefold-down": 0.4, "r-eye-eyefold-down": 0.4}
basemesh = HumanService.create_human()
for k, v in MACROS.items(): HOP.set_value(k, v, entity_reference=basemesh)
TargetService.reapply_macro_details(basemesh)
for n, v in TARGETS.items():
    p = TargetService.target_full_path(n)
    if p: TargetService.load_target(basemesh, p, weight=v)
rig = HumanService.add_builtin_rig(basemesh, "game_engine")
p = AssetService.find_asset_absolute_path("low-poly.mhclo", asset_subdir="eyes")
before = set(bpy.data.objects)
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
            except Exception as e: ob.modifiers.remove(m)
# drop the original (non-export) character
for ob in list(bpy.data.objects):
    if ob not in kids and ob != root: bpy.data.objects.remove(ob, do_unlink=True)
rig = root; rig.name = 'Revenant.rig'
print("KIDS", [(k.name, len(k.data.vertices), len(k.vertex_groups)) for k in kids])
body = xbody; body.name = 'Revenant_Body'
eyes = [k for k in kids if k != xbody]
for e in eyes: e.name = 'Revenant_Eyes'
print("BODY", body.name, len(body.data.vertices), "EYES", [e.name for e in eyes])
bones = rig.data.bones
def bh(n): return rig.matrix_world @ bones[n].head_local
FWD = Vector((0, -1, 0)); LEFT = Vector((1, 0, 0))

def dominant(ob):
    names = {g.index: g.name for g in ob.vertex_groups}
    bn = set(b.name for b in bones)
    dom = []
    for v in ob.data.vertices:
        best = max([g for g in v.groups if names[g.group] in bn], key=lambda g: g.weight, default=None)
        dom.append(names[best.group] if best else '')
    return dom

def mat(name, rgba):
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    m.use_nodes = True
    m.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = rgba
    return m

def keep_only(ob, keep_fn):
    dom = dominant(ob)
    bm = bmesh.new(); bm.from_mesh(ob.data)
    bm.verts.ensure_lookup_table()
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not keep_fn(dom[v.index], v)], context='VERTS')
    bm.to_mesh(ob.data); bm.free()

def sstep(a, b, x): t = min(max((x - a) / (b - a), 0), 1); return t * t * (3 - 2 * t)

def dup(ob, name):
    c = ob.copy(); c.data = ob.data.copy(); c.name = name; bpy.context.scene.collection.objects.link(c)
    return c

from collections import Counter
print("DOMHIST", Counter(dominant(body)).most_common(25)); print("MW", body.matrix_world, rig.matrix_world, "hipz", bh('thigh_l'), bh('head'))
# ------------------------------------------------------------------ 2. shroud pieces from the body surface
UPPER = {'spine_01', 'spine_02', 'spine_03', 'clavicle_l', 'clavicle_r', 'upperarm_l', 'upperarm_r', 'lowerarm_l', 'lowerarm_r', 'pelvis'}
HEADB = {'head', 'neck_01'}
top_head = max((body.matrix_world @ v.co).z for v in body.data.vertices)
wrist_l, wrist_r = bh('hand_l'), bh('hand_r')
elb_l, elb_r = bh('lowerarm_l'), bh('lowerarm_r')
hip_z = bh('thigh_l').z
torso = dup(body, 'Shroud_Torso')
keep_only(torso, lambda d, v: d in UPPER and v.co.z > hip_z - 0.02)
# push out along normals; sleeves widen toward the wrist
me = torso.data
for v in me.vertices:
    p = v.co
    off = 0.022
    for wr, el in ((wrist_l, elb_l), (wrist_r, elb_r)):
        seg = wr - el; t = (p - el).dot(seg) / seg.length_squared
        if -0.2 < t < 1.3 and (p - (el + seg * min(max(t, 0), 1))).length < 0.12:
            off = max(off, 0.025 + 0.055 * max(0.0, min(1.0, t)) ** 1.5)
    v.co = p + v.normal * off
# extend the sleeves past the wrist as ragged cuffs: move boundary verts near the wrists out along the forearm
bm = bmesh.new(); bm.from_mesh(me)
inner = [v for v in bm.verts if not v.is_boundary]
for _ in range(25):
    bmesh.ops.smooth_vert(bm, verts=inner, factor=0.6, use_axis_x=True, use_axis_y=True, use_axis_z=True)
for wr, el in ((wrist_l, elb_l), (wrist_r, elb_r)):
    d = (wr - el).normalized()
    ring = [v for v in bm.verts if v.is_boundary and (v.co - wr).length < 0.11]
    if ring:
        ext = bmesh.ops.extrude_vert_indiv(bm, verts=ring) if False else None
        res = bmesh.ops.extrude_edge_only(bm, edges=list({e for v in ring for e in v.link_edges if e.is_boundary}))
        nv = [g for g in res['geom'] if isinstance(g, bmesh.types.BMVert)]
        for v in nv:
            v.co += d * (0.06 + 0.07 * random.random()) + Vector((0, 0, -0.03))
bm.to_mesh(me); bm.free()

# hood: a lathed shell around the skull that drapes to the shoulders, open at the face
hcen = (bh('head') * 0.35 + rig.matrix_world @ bones['head'].tail_local * 0.65) + Vector((0, 0.012, -0.02))
nk = bh('neck_01'); sh_w = abs(bh('upperarm_l').x - bh('upperarm_r').x) * 0.5
NLAT, NLON = 16, 28
bm = bmesh.new(); grid = []
for i in range(NLAT + 1):
    th = math.radians(4 + 168 * i / NLAT)            # 0 = crown, 172 = down at the shoulders
    row = []
    for j in range(NLON):
        ph = 2 * math.pi * j / NLON                  # 0 = straight ahead (-Y)
        d = Vector((math.sin(th) * math.sin(ph), -math.sin(th) * math.cos(ph), math.cos(th)))
        r = 0.118 + 0.012 * max(0, -d.y)             # roomier at the back
        if th > math.radians(95):                     # below the jaw: flare out over the shoulders
            t = (th - math.radians(95)) / math.radians(77)
            r = r + t * (sh_w * 0.85)
        pt = hcen + Vector((d.x * r * 0.92, d.y * r * 1.05, d.z * r * (1.06 if d.z > 0 else 1.0)))
        if d.y > 0.2 and d.z > 0.0: pt += Vector((0, 0.035 * d.y * d.z, 0.02 * d.y))   # peak at the back
        if th > math.radians(95):
            pt.z = min(pt.z, hcen.z - 0.11 - 0.17 * (th - math.radians(95)) / math.radians(77))
        row.append(bm.verts.new(pt))
    grid.append(row)
for i in range(NLAT):
    for j in range(NLON):
        jj = (j + 1) % NLON
        ph = 2 * math.pi * (j + 0.5) / NLON; th = math.radians(4 + 168 * (i + 0.5) / NLAT)
        fwd_ang = abs(((ph + math.pi) % (2 * math.pi)) - math.pi)
        # face opening: wide at the face, closing in under the chin into a front slit
        if math.radians(52) < th < math.radians(128) and fwd_ang < math.radians(58 - max(0, (math.degrees(th) - 100)) * 1.6):
            continue
        if th >= math.radians(128) and fwd_ang < math.radians(12):
            continue
        bm.faces.new((grid[i][j], grid[i][jj], grid[i + 1][jj], grid[i + 1][j]))
bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
hme = bpy.data.meshes.new('Shroud_Hood'); bm.to_mesh(hme); bm.free()
hood = bpy.data.objects.new('Shroud_Hood', hme); bpy.context.scene.collection.objects.link(hood)
for nm in [g.name for g in body.vertex_groups]: hood.vertex_groups.new(name=nm)
for v in hood.data.vertices:
    zrel = (hcen.z - v.co.z)
    wh = 1.0 - sstep(0.05, 0.16, zrel)
    wn = (1 - wh) * (1 - sstep(0.14, 0.26, zrel))
    ws = max(0.0, 1 - wh - wn)
    hood.vertex_groups['head'].add([v.index], wh, 'REPLACE')
    if wn > 0: hood.vertex_groups['neck_01'].add([v.index], wn, 'REPLACE')
    if ws > 0:
        lat = v.co.x / max(sh_w, 0.1)
        hood.vertex_groups['spine_03'].add([v.index], ws * 0.7, 'REPLACE')
        hood.vertex_groups['clavicle_l'].add([v.index], ws * 0.3 * sstep(-0.3, 0.6, lat), 'REPLACE')
        hood.vertex_groups['clavicle_r'].add([v.index], ws * 0.3 * (1 - sstep(-0.3, 0.6, lat)), 'REPLACE')
hood.parent = rig
hood.modifiers.new('Armature', 'ARMATURE').object = rig

# ------------------------------------------------------------------ 3. skirt (tube from waist to near the ground)
pel = bh('pelvis')
_dom = dominant(body)
bverts = [body.matrix_world @ v.co for v in body.data.vertices if _dom[v.index] in ('pelvis', 'spine_01', 'spine_02', 'thigh_l', 'thigh_r')]
def radius_at(z, ang, band=0.03):
    best = 0.08
    d = Vector((math.cos(ang), math.sin(ang), 0))
    for p in bverts:
        if abs(p.z - z) < band:
            q = Vector((p.x - pel.x, p.y - pel.y, 0))
            if q.length > 0 and q.normalized().dot(d) > 0.97: best = max(best, q.length)
    return best
SEG = 40; z_top = hip_z + 0.12; z_bot = 0.10; NR = 14
top_r = [radius_at(z_top, TAU) + 0.028 for TAU in [2 * math.pi * i / SEG for i in range(SEG)]]
hip_r = [radius_at(hip_z - 0.06, 2 * math.pi * i / SEG) + 0.03 for i in range(SEG)]
bm = bmesh.new(); rings = []
hem_drop = [0.0] * SEG
for i in range(SEG):   # ragged hem: strips of random length
    hem_drop[i] = random.uniform(-0.02, 0.13) * (1 if i % 2 == 0 else 0.6)
for k in range(NR + 1):
    s = k / NR
    z = z_top + (z_bot - z_top) * s
    ring = []
    for i in range(SEG):
        a = 2 * math.pi * i / SEG
        r0 = top_r[i] * (1 - min(s * 3, 1)) + hip_r[i] * min(s * 3, 1)
        r = r0 * (1.0 + 0.55 * max(0, s - 0.2) ** 1.2) + 0.015 * math.sin(a * 7 + s * 9)
        zz = z - (hem_drop[i] * s ** 3 if k == NR else hem_drop[i] * s ** 4)
        ring.append(bm.verts.new((pel.x + r * math.cos(a), pel.y + r * math.sin(a), zz)))
    rings.append(ring)
for k in range(NR):
    for i in range(SEG):
        j = (i + 1) % SEG
        bm.faces.new((rings[k][i], rings[k][j], rings[k + 1][j], rings[k + 1][i]))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
skirt_me = bpy.data.meshes.new('Shroud_Skirt'); bm.to_mesh(skirt_me); bm.free()
skirt = bpy.data.objects.new('Shroud_Skirt', skirt_me); bpy.context.scene.collection.objects.link(skirt)
for nm in [g.name for g in body.vertex_groups]: skirt.vertex_groups.new(name=nm)
for v in skirt.data.vertices:
    s = (z_top - v.co.z) / (z_top - z_bot)
    wp = max(0.18, 1.0 - 2.0 * max(0, s - 0.05))
    lat = (v.co.x - pel.x) / 0.16
    wl = sstep(-0.9, 0.9, lat)          # character left = +X
    rest = 1 - wp
    skirt.vertex_groups['pelvis'].add([v.index], wp, 'REPLACE')
    if rest > 0:
        if s < 0.12:
            skirt.vertex_groups['spine_01'].add([v.index], rest, 'REPLACE')
        else:
            skirt.vertex_groups['thigh_l'].add([v.index], rest * wl * 0.85, 'REPLACE')
            skirt.vertex_groups['thigh_r'].add([v.index], rest * (1 - wl) * 0.85, 'REPLACE')
            skirt.vertex_groups['spine_01'].add([v.index], rest * 0.15, 'REPLACE')
skirt.parent = rig
am = skirt.modifiers.new('Armature', 'ARMATURE'); am.object = rig

# ------------------------------------------------------------------ 4. body: keep only what shows (head, neck, hands)
keep_only(body, lambda d, v: d in {'head', 'neck_01'} or d.startswith(('hand_', 'index', 'middle', 'ring', 'pinky', 'thumb')))
# ------------------------------------------------------------------ 5. tatter mask in COLOR_0 (1 at open edges, fading inward)
def tatter_mask(ob, hops=4, extra=None):
    bm = bmesh.new(); bm.from_mesh(ob.data); bm.verts.ensure_lookup_table()
    dist = {v.index: 0 for v in bm.verts if v.is_boundary}
    front = list(dist)
    for h in range(1, hops + 1):
        nxt = []
        for i in front:
            for e in bm.verts[i].link_edges:
                o = e.other_vert(bm.verts[i]).index
                if o not in dist: dist[o] = h; nxt.append(o)
        front = nxt
    val = [max(0.0, 1.0 - dist.get(v.index, hops + 1) / (hops + 1)) for v in bm.verts]
    if extra:
        val = [max(a, extra(bm.verts[i].co)) for i, a in enumerate(val)]
    bm.free()
    ca = ob.data.color_attributes.new('Col', 'FLOAT_COLOR', 'POINT')
    for i, a in enumerate(val): ca.data[i].color = (a, 0.0, 0.0, 1.0)
    return ca
tatter_mask(torso, 3)
tatter_mask(hood, 3)
tatter_mask(skirt, 0, extra=lambda co: sstep(0.45, 1.0, (z_top - co.z) / (z_top - z_bot)))
for ob in [body] + eyes:
    ca = ob.data.color_attributes.new('Col', 'FLOAT_COLOR', 'POINT')
    for d in ca.data: d.color = (0, 0, 0, 1)
# ------------------------------------------------------------------ 6. materials + decimation
M_ROBE = mat('Revenant_Shroud', (0.75, 0.8, 0.85, 1)); M_SKIN = mat('Revenant_Skin', (0.8, 0.84, 0.88, 1)); M_EYE = mat('Revenant_Eyes', (0.9, 0.95, 1, 1))
for ob, m in ((torso, M_ROBE), (hood, M_ROBE), (skirt, M_ROBE), (body, M_SKIN)) + tuple((e, M_EYE) for e in eyes):
    ob.data.materials.clear(); ob.data.materials.append(m)
DEC = {'Shroud_Torso': 0.6, 'Revenant_Body': 0.6}
tot = 0
for ob in [torso, hood, skirt, body] + eyes:
    bpy.context.view_layer.objects.active = ob
    for s in bpy.context.selected_objects: s.select_set(False)
    ob.select_set(True)
    if ob.name in DEC:
        m = ob.modifiers.new('Dec', 'DECIMATE'); m.ratio = DEC[ob.name]; m.use_collapse_triangulate = True
        bpy.ops.object.modifier_move_to_index(modifier='Dec', index=0); bpy.ops.object.modifier_apply(modifier='Dec')
    bpy.ops.object.shade_smooth()
    ob.data.calc_loop_triangles(); n = len(ob.data.loop_triangles); tot += n
    print("TRIS %-16s %6d" % (ob.name, n))
print("TRIS TOTAL", tot)

# ------------------------------------------------------------------ 7. animation: CMU 91_14 walk (in-place loop) + float idle
with bpy.data.libraries.load(WALK_BLEND, link=False) as (src, dst):
    dst.actions = ['Watcher_Walk']
    dst.armatures = ['Human.rig']
walk = bpy.data.actions['Watcher_Walk']
src_arm = dst.armatures[0]
# the walk's pelvis translation lives in the Watcher pelvis' local frame and is sized for his legs:
# re-express it in this rig's pelvis frame and scale by the pelvis-height ratio
Rw = src_arm.bones['pelvis'].matrix_local.to_3x3()
Rn = rig.data.bones['pelvis'].matrix_local.to_3x3()
SCALE = rig.data.bones['pelvis'].head_local.z / src_arm.bones['pelvis'].head_local.z
print("WALK pelvis scale", SCALE)
pfc = {fc.array_index: fc for fc in walk.fcurves if fc.data_path == 'pose.bones["pelvis"].location'}
if len(pfc) == 3:
    for k in range(len(pfc[0].keyframe_points)):
        v = Vector([pfc[i].keyframe_points[k].co.y for i in range(3)])
        v2 = Rn.inverted() @ (Rw @ v) * SCALE
        for i in range(3):
            pfc[i].keyframe_points[k].co.y = v2[i]
            pfc[i].keyframe_points[k].handle_left.y = v2[i]; pfc[i].keyframe_points[k].handle_right.y = v2[i]
bpy.data.armatures.remove(src_arm)
sc = bpy.context.scene
if rig.animation_data is None: rig.animation_data_create()
rig.animation_data.action = walk
if getattr(rig.animation_data, 'action_slot', None) is None and len(walk.slots):
    rig.animation_data.action_slot = walk.slots[0]
print("WALK slot", rig.animation_data.action_slot)
pbs = rig.pose.bones
missing = [fc.data_path for fc in walk.fcurves if fc.data_path.split('"')[1] not in pbs]
print("WALK fcurves", len(walk.fcurves), "missing bones", len(missing))
NF = int(walk.frame_range[1])
zl = []
for f in range(1, NF + 1):
    sc.frame_set(f); zl.append((rig.matrix_world @ pbs['foot_l'].head).z)
zl = np.array(zl); low = zl < zl.min() + 0.006
starts = [i + 1 for i in range(1, NF) if low[i] and not low[i - 1]]
for n in ['Root','pelvis','thigh_l','calf_l','foot_l','spine_01']:
    b=rig.data.bones[n]; print("REST", n, [round(x,3) for x in b.head_local], [round(x,3) for x in b.tail_local], round(b.matrix_local.to_euler().x,3), round(b.matrix_local.to_euler().y,3), round(b.matrix_local.to_euler().z,3))
print("MW", rig.matrix_world.to_euler(), rig.scale)
print("WALK starts", starts, zl.min(), zl.max())
# pick the gait cycle whose end pose best matches its start (thighs/calves/spine/arms rotation keys)
keyb = ['thigh_l', 'thigh_r', 'calf_l', 'calf_r', 'upperarm_l', 'upperarm_r', 'spine_01', 'pelvis']
fcs = [fc for fc in walk.fcurves if fc.data_path.endswith('rotation_quaternion') and fc.data_path.split('"')[1] in keyb]
best = (1e9, 0, 0)
for A0 in range(20, NF - 45):
    for L0 in range(32, 41):
        e = sum((fc.evaluate(A0) - fc.evaluate(A0 + L0)) ** 2 for fc in fcs)
        if e < best[0]: best = (e, A0, L0)
A, L = best[1], best[2]; B = A + L
print("WALK loop", A, B, L)
loop = bpy.data.actions.new('Revenant_Walk')
by_bone = {}
for fc in walk.fcurves:
    bn = fc.data_path.split('"')[1]; prop = fc.data_path.rsplit('.', 1)[1]
    by_bone.setdefault((bn, prop), {})[fc.array_index] = fc
for (bn, prop), comps in by_bone.items():
    n = len(comps)
    vals = np.array([[comps[i].evaluate(f) for i in range(n)] for f in range(A, B + 1)])
    if prop == 'rotation_quaternion':
        q = [Quaternion(v) for v in vals]
        for k in range(1, len(q)):
            if q[k].dot(q[k - 1]) < 0: q[k].negate()
        err = q[-1].inverted() @ q[0]
        vals = np.array([list(qq @ Quaternion().slerp(err, k / L)) for k, qq in enumerate(q)])
    elif prop == 'location':
        drift = vals[-1] - vals[0]
        vals = vals - np.outer(np.arange(len(vals)) / L, drift)
    for i in range(n):
        fc = loop.fcurves.new(comps[i].data_path, index=i, action_group=bn)
        fc.keyframe_points.add(len(vals) - 1)
        for k in range(len(vals) - 1):
            fc.keyframe_points[k].co = (k + 1, vals[k, i]); fc.keyframe_points[k].interpolation = 'LINEAR'
rig.animation_data.action = loop
xs, ys = [], []
for f in range(1, L + 1):
    sc.frame_set(f); p = rig.matrix_world @ pbs['pelvis'].head; xs.append(p.x); ys.append(p.y)
off = Vector((-np.mean(xs), -np.mean(ys), 0))
off_local = rig.data.bones['pelvis'].matrix_local.to_3x3().inverted() @ off
for i in range(3):
    fc = loop.fcurves.find('pose.bones["pelvis"].location', index=i)
    if fc:
        for kp in fc.keyframe_points: kp.co.y += off_local[i]
# float idle: the walk's passing frame for the arms, legs hanging loose, slow breathing and drift
best, bf = 1e9, 1
for f in range(1, L + 1):
    sc.frame_set(f); d = abs((pbs['foot_l'].head - pbs['foot_r'].head).y)
    if d < best: best, bf = d, f
sc.frame_set(bf)
base = {pb.name: pb.matrix_basis.copy() for pb in pbs}
rig.animation_data.action = None
for pb in pbs: pb.matrix_basis = Matrix.Identity(4)
bpy.context.view_layer.update()
for n in base:
    if n not in ('pelvis', 'thigh_l', 'calf_l', 'foot_l', 'ball_l', 'thigh_r', 'calf_r', 'foot_r', 'ball_r', 'Root'):
        pbs[n].matrix_basis = base[n]
    else:
        base[n] = Matrix.Identity(4)
bpy.context.view_layer.update()
def lax(n, ax): return (pbs[n].matrix.to_3x3().normalized().inverted() @ Vector(ax)).normalized()
SIDE = Vector((-1, 0, 0)); UP = Vector((0, 0, 1))
fl = bpy.data.actions.new('Revenant_Float'); rig.animation_data.action = fl
FPS = 24; NFL = 8 * FPS
for f in range(NFL + 1):
    t = f / FPS; T = 2 * math.pi
    br = math.sin(T * t / 4); sw = math.sin(T * t / 8); dr = math.sin(T * t / 8 + 1.1)
    rot = {
        'spine_02': Quaternion(lax('spine_02', SIDE), -0.012 * br),
        'spine_03': Quaternion(lax('spine_03', SIDE), -0.018 * br - 0.06),
        'neck_01': Quaternion(lax('neck_01', UP), 0.04 * dr),
        'head': Quaternion(lax('head', UP), 0.06 * dr) @ Quaternion(lax('head', SIDE), -0.06),
        'upperarm_l': Quaternion(lax('upperarm_l', FWD), -0.22 - 0.03 * br) @ Quaternion(lax('upperarm_l', SIDE), 0.10 + 0.03 * sw),
        'upperarm_r': Quaternion(lax('upperarm_r', FWD), 0.22 + 0.03 * br) @ Quaternion(lax('upperarm_r', SIDE), 0.10 - 0.03 * sw),
        'lowerarm_l': Quaternion(lax('lowerarm_l', SIDE), 0.25 + 0.04 * math.sin(T * t / 4 + 0.7)),
        'lowerarm_r': Quaternion(lax('lowerarm_r', SIDE), 0.25 + 0.04 * math.sin(T * t / 4 + 2.0)),
        'thigh_l': Quaternion(lax('thigh_l', SIDE), 0.10 + 0.05 * sw),
        'thigh_r': Quaternion(lax('thigh_r', SIDE), 0.04 - 0.05 * sw),
        'calf_l': Quaternion(lax('calf_l', SIDE), -0.22 - 0.06 * sw),
        'calf_r': Quaternion(lax('calf_r', SIDE), -0.30 + 0.06 * sw),
        'foot_l': Quaternion(lax('foot_l', SIDE), 0.45), 'foot_r': Quaternion(lax('foot_r', SIDE), 0.5),
    }
    for pb in pbs:
        loc, r0, _ = base[pb.name].decompose()
        pb.rotation_mode = 'QUATERNION'
        pb.rotation_quaternion = r0 @ rot[pb.name] if pb.name in rot else r0
        pb.location = loc
        pb.keyframe_insert('rotation_quaternion', frame=f + 1, group=pb.name)
for fc in fl.fcurves:
    for kp in fc.keyframe_points: kp.interpolation = 'LINEAR'
rig.animation_data.action = None
for pb in pbs: pb.matrix_basis = Matrix.Identity(4)
bpy.data.actions.remove(walk)
for a in (loop, fl):
    a.use_fake_user = True
    tr = rig.animation_data.nla_tracks.new(); tr.name = a.name; tr.strips.new(a.name, 1, a)
for ob in bpy.data.objects:
    if ob.type == 'MESH' and ob.parent != rig: ob.parent = rig
for s in bpy.context.selected_objects: s.select_set(False)
rig.select_set(True)
for ob in rig.children: ob.select_set(True)
bpy.ops.export_scene.gltf(filepath=OUT, export_format='GLB', use_selection=True, export_animations=True,
                          export_animation_mode='NLA_TRACKS', export_force_sampling=True, export_vertex_color='ACTIVE',
                          export_def_bones=False, export_optimize_animation_size=True)
bpy.ops.wm.save_as_mainfile(filepath=os.path.splitext(OUT)[0] + '.blend')
print("EXPORTED", OUT)
