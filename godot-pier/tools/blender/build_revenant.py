"""The player's ghostly revenant, built headless in Blender 4.5 from MPFB 2 (CC0 MakeHuman assets) plus a
procedural hooded, tattered shroud. Same 53-bone 'game_engine' rig as the Watcher, so the CMU 91_14 walk
(appended read-only from ../../../rig-walk/work/char_anim.blend) plays on it directly.
Clips: Revenant_Glide (2 s float-walk, used when moving), Revenant_Float (8 s hover idle) and Revenant_Walk
(CMU in-place gait loop, kept as an option). Round 2: softened, hollow-eyed face; relaxed closed hands.
Round 3: a loose hooded burial robe (no body-shaped shell), bell sleeves over the hands, a deep forward cowl.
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
# ------------------------------------------------------------------ 2. round 3: a loose burial robe, bell sleeves, deep cowl
# (round 2 used a skin-tight shell pushed off the body, which read as an unclothed mannequin)
UPPER = {'spine_01', 'spine_02', 'spine_03', 'clavicle_l', 'clavicle_r', 'pelvis', 'neck_01'}
ARMS = ('upperarm', 'lowerarm', 'hand', 'index', 'middle', 'ring', 'pinky', 'thumb')
top_head = max((body.matrix_world @ v.co).z for v in body.data.vertices)
hip_z = bh('thigh_l').z
pel = bh('pelvis')
sh_l, sh_r = bh('upperarm_l'), bh('upperarm_r')
sh_w = abs(sh_l.x - sh_r.x) * 0.5
z_sh = (sh_l.z + sh_r.z) * 0.5
nk = bh('neck_01')
_dom = dominant(body)
tverts = [body.matrix_world @ v.co for v in body.data.vertices if not _dom[v.index].startswith(ARMS) and _dom[v.index] not in ('head',)]
def extents(z, band=0.035):
    ps = [p for p in tverts if abs(p.z - z) < band]
    if not ps: return pel.x, pel.y, 0.12, 0.1
    xs = [p.x for p in ps]; ys = [p.y for p in ps]
    return (min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2, (max(xs) - min(xs)) / 2, (max(ys) - min(ys)) / 2
SEG = 40
z_neck = nk.z + 0.03
z_bot = 0.07
# ring heights: neck collar, a sloping shoulder cape, chest to hips, then the long drape to the hem
zs = [z_neck, z_neck - 0.035, z_sh + 0.03, z_sh - 0.02]
z = z_sh - 0.09
while z > hip_z: zs.append(z); z -= 0.075
z = hip_z
while z > z_bot + 0.04: zs.append(z); z -= 0.085
zs.append(z_bot)
cx0, cy_ch, rx_ch, ry_ch = extents(z_sh - 0.16)
rings_spec = []
prev_rx, prev_ry = 0.0, 0.0
for k, zk in enumerate(zs):
    if k == 0:   rx, ry, cy = 0.075, 0.07, nk.y
    elif k == 1: rx, ry, cy = 0.12, 0.10, nk.y
    elif k == 2: rx, ry, cy = sh_w + 0.03, ry_ch + 0.035, cy_ch
    else:
        cxm, cym, rxm, rym = extents(zk)
        rx = max(rxm + 0.055, prev_rx * 0.985 if zk < z_sh else 0, sh_w + 0.05 if k == 3 else 0)
        ry = max(rym + 0.06, prev_ry * 0.985 if zk < z_sh else 0)
        cy = cy_ch * 0.6 + cym * 0.4
        if zk < hip_z:   # below the hips the cloth falls free and flares toward the hem
            s = (hip_z - zk) / (hip_z - z_bot)
            rx *= 1.0 + 0.32 * s ** 1.2; ry *= 1.0 + 0.55 * s ** 1.1
    prev_rx, prev_ry = rx, ry
    rings_spec.append((zk, cy, rx, ry))
hem_drop = [random.uniform(-0.02, 0.15) * (1 if i % 2 == 0 else 0.55) for i in range(SEG)]
bm = bmesh.new(); rings = []; robe_tat = []
for k, (zk, cy, rx, ry) in enumerate(rings_spec):
    s = (z_neck - zk) / (z_neck - z_bot)
    ring = []
    for i in range(SEG):
        a = 2 * math.pi * i / SEG
        fold = 0.012 * math.sin(a * 7 + s * 6) * min(1.0, s * 2.0)        # soft vertical folds
        zz = zk - (hem_drop[i] * ((s - 0.6) / 0.4) ** 2 if s > 0.6 else 0.0)
        ring.append(bm.verts.new((pel.x + (rx + fold) * math.cos(a), cy + (ry + fold) * math.sin(a), zz)))
        robe_tat.append(sstep(0.62, 1.0, s))
    rings.append(ring)
for k in range(len(rings) - 1):
    for i in range(SEG):
        j = (i + 1) % SEG
        bm.faces.new((rings[k][i], rings[k][j], rings[k + 1][j], rings[k + 1][i]))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
robe_me = bpy.data.meshes.new('Shroud_Robe'); bm.to_mesh(robe_me); bm.free()
robe = bpy.data.objects.new('Shroud_Robe', robe_me); bpy.context.scene.collection.objects.link(robe)
for nm in [g.name for g in body.vertex_groups]: robe.vertex_groups.new(name=nm)
zs3, zs2, zs1 = bh('spine_03').z, bh('spine_02').z, bh('spine_01').z
def robe_w(co):
    zz, lat = co.z, (co.x - pel.x) / max(sh_w, 0.1)
    w = {}
    def add(n, x):
        if x > 1e-3: w[n] = w.get(n, 0) + x
    if zz >= z_sh - 0.04:
        t = sstep(z_sh - 0.04, z_neck, zz)
        add('neck_01', 0.4 * t); r = 1 - 0.4 * t
        add('spine_03', r * 0.55); add('clavicle_l', r * 0.45 * sstep(-0.4, 0.4, lat)); add('clavicle_r', r * 0.45 * (1 - sstep(-0.4, 0.4, lat)))
    elif zz >= zs2:
        t = sstep(zs2, zs3, zz); add('spine_03', t); add('spine_02', 1 - t)
    elif zz >= zs1:
        t = sstep(zs1, zs2, zz); add('spine_02', t); add('spine_01', 1 - t)
    elif zz >= hip_z:
        t = sstep(hip_z, zs1, zz); add('spine_01', t); add('pelvis', 1 - t)
    else:
        s = (hip_z - zz) / (hip_z - z_bot)
        wp = max(0.2, 1.0 - 1.8 * s); rest = 1 - wp
        wl = sstep(-0.6, 0.6, (co.x - pel.x) / 0.16)
        add('pelvis', wp); add('thigh_l', rest * wl * 0.8); add('thigh_r', rest * (1 - wl) * 0.8); add('spine_01', rest * 0.2)
    return w
for v in robe.data.vertices:
    for n, x in robe_w(v.co).items(): robe.vertex_groups[n].add([v.index], x, 'REPLACE')
robe.parent = rig; robe.modifiers.new('Armature', 'ARMATURE').object = rig

# bell sleeves: tubes along shoulder -> elbow -> wrist -> past the fingertips (the hands stay hidden inside)
sleeves = []; sleeve_tats = []
for sd in ('l', 'r'):
    P0 = bh('upperarm_' + sd); P1 = bh('lowerarm_' + sd); P2 = bh('hand_' + sd)
    tip = rig.matrix_world @ bones['middle_03_' + sd].tail_local
    P3 = P2 + (tip - P2).normalized() * ((tip - P2).length + 0.05)
    P0 = P0 + (P0 - P1).normalized() * 0.03
    pts = [P0, P1, P2, P3]; L = [0.0]
    for i in range(3): L.append(L[-1] + (pts[i + 1] - pts[i]).length)
    rad = [0.075, 0.078, 0.105, 0.145]
    NR_S, NS = 14, 18
    bm = bmesh.new(); srings = []; tats = []
    end_ext = [random.uniform(0.0, 0.07) for _ in range(NS)]
    for k in range(NR_S + 1):
        a_len = L[-1] * k / NR_S
        seg = min(2, max(0, next((i for i in range(3) if a_len <= L[i + 1] + 1e-6), 2)))
        u = (a_len - L[seg]) / max(L[seg + 1] - L[seg], 1e-6)
        C = pts[seg].lerp(pts[seg + 1], u); T = (pts[seg + 1] - pts[seg]).normalized()
        r = rad[seg] + (rad[seg + 1] - rad[seg]) * u
        N = T.cross(Vector((0, -1, 0))).normalized(); B = T.cross(N).normalized()
        ring = []
        for i in range(NS):
            ang = 2 * math.pi * i / NS
            p = C + (N * math.cos(ang) + B * math.sin(ang)) * r
            if k == NR_S: p += T * end_ext[i] + Vector((0, 0, -0.02))
            ring.append(bm.verts.new(p)); tats.append(sstep(L[-1] - 0.16, L[-1], a_len))
        srings.append((ring, a_len))
    for k in range(NR_S):
        for i in range(NS):
            j = (i + 1) % NS
            bm.faces.new((srings[k][0][i], srings[k][0][j], srings[k + 1][0][j], srings[k + 1][0][i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    sme = bpy.data.meshes.new('Shroud_Sleeve_' + sd); bm.to_mesh(sme); bm.free()
    sl = bpy.data.objects.new('Shroud_Sleeve_' + sd, sme); bpy.context.scene.collection.objects.link(sl)
    for nm in [g.name for g in body.vertex_groups]: sl.vertex_groups.new(name=nm)
    vi = 0
    for ring, a_len in srings:
        if a_len < 0.05:   w = {'clavicle_' + sd: 0.45, 'upperarm_' + sd: 0.55}
        elif a_len < L[1] - 0.05: w = {'upperarm_' + sd: 1.0}
        elif a_len < L[1] + 0.05:
            t = sstep(L[1] - 0.05, L[1] + 0.05, a_len); w = {'upperarm_' + sd: 1 - t, 'lowerarm_' + sd: t}
        elif a_len < L[2] - 0.03: w = {'lowerarm_' + sd: 1.0}
        elif a_len < L[2] + 0.03:
            t = sstep(L[2] - 0.03, L[2] + 0.03, a_len); w = {'lowerarm_' + sd: 1 - t, 'hand_' + sd: t}
        else: w = {'hand_' + sd: 1.0}
        for _ in ring:
            for n, x in w.items():
                if x > 1e-3: sl.vertex_groups[n].add([vi], x, 'REPLACE')
            vi += 1
    sl.parent = rig; sl.modifiers.new('Armature', 'ARMATURE').object = rig
    sleeves.append(sl); sleeve_tats.append(tats)

# hood: a deep cowl whose front projects well past the face (so the face sits in shadow), with a ragged
# mantle over the shoulders and upper chest
def back_drape(dy, dz):
    # round 5: how far the back of the cowl hangs out behind the skull: a little at the crown, more and more toward
    # the nape, so the side silhouette slopes from the crown down to the shoulders like cloth instead of a dome
    b = max(0.0, dy)
    return (b ** 1.5) * (0.015 + 0.075 * sstep(0.85, -0.17, dz))
hcen = (bh('head') * 0.35 + rig.matrix_world @ bones['head'].tail_local * 0.65) + Vector((0, 0.012, -0.02))
NLAT, NLON = 22, 32
TH_MAX = 172
bm = bmesh.new(); grid = []
for i in range(NLAT + 1):
    th = math.radians(2 + (TH_MAX - 2) * i / NLAT)
    row = []
    for j in range(NLON):
        ph = 2 * math.pi * j / NLON
        d = Vector((math.sin(th) * math.sin(ph), -math.sin(th) * math.cos(ph), math.cos(th)))
        r = 0.142 + 0.015 * max(0, -d.y)
        if th > math.radians(100):                    # below the jaw: the mantle flares over the shoulders
            t = (th - math.radians(100)) / math.radians(TH_MAX - 100)
            r0 = r * math.sin(math.radians(100))
            rxm = r0 * 0.95 + t * (sh_w + 0.11 - r0 * 0.95); rym = r0 * 1.05 + t * (ry_ch + 0.075 - r0 * 1.05)
            hx, hy = math.sin(ph), -math.cos(ph)
            fw = sstep(0.05, 0.85, -hy) * (1 - t)
            pt = hcen + Vector((hx * rxm, hy * rym - 0.125 * fw + back_drape(hy, -0.17) * (1 - sstep(0.0, 0.45, t)), 0))
            pt.z = hcen.z + math.cos(math.radians(100)) * r - 0.46 * t ** 0.85 + 0.015 * math.sin(ph * 5) * t
        else:
            # round 4: looser cloth, not a shell: wider at the sides, a soft point that falls back off the crown,
            # slack that sags on the sides and back, and vertical folds, so the side view stops reading as a helmet
            # round 5 (2 Oct): much more drape. The crown slumps (no dome), the point is a long soft fold that falls
            # back and down the nape, the back and sides hang slack and bag out above the mantle, and a few deep,
            # irregular folds run down from the crown; the brim no longer comes to a beak
            side = abs(d.x)
            pt = hcen + Vector((d.x * (r * 0.97 + 0.03 * side), d.y * r * 1.05, d.z * r * (0.98 if d.z > 0 else 1.0)))
            back = max(0.0, d.y)
            crown = sstep(0.55, 1.0, d.z)
            pt.z -= 0.018 * crown * (1.0 - 0.6 * back)                                                       # slumped crown
            pt += Vector((0, back_drape(d.y, d.z), -0.018 * back * crown))           # the back hangs down the nape, no bun
            pt.z -= 0.05 * side * sstep(-0.3, 0.5, d.z) * sstep(0.15, 0.9, side)                             # slack sags at the sides
            pt += Vector((d.x, 0, 0)) * 0.025 * sstep(-0.6, 0.1, d.z) * (1.0 - sstep(0.4, 0.9, -d.y))        # cloth bells out low on the sides
            fold = (0.017 * math.sin(ph * 5.0 + th * 1.6 + 0.7) + 0.008 * math.sin(ph * 11.0 - th * 3.1)) \
                * sstep(math.radians(28), math.radians(95), th) * (1 - 0.8 * sstep(0.25, 0.85, -d.y))
            pt += Vector((d.x, d.y, 0)).normalized() * fold if (abs(d.x) + abs(d.y)) > 1e-3 else Vector()
            fw = sstep(0.05, 0.85, -d.y)
            pt += Vector((0, -0.125 * fw * (1.0 - 0.3 * crown), 0))                                          # cowl projects forward
            pt.z -= 0.035 * fw * sstep(0.2, 0.9, d.z)                                                        # brim droops over the brow
        row.append(bm.verts.new(pt))
    grid.append(row)
for i in range(NLAT):
    for j in range(NLON):
        jj = (j + 1) % NLON
        ph = 2 * math.pi * (j + 0.5) / NLON; th = math.radians(2 + (TH_MAX - 2) * (i + 0.5) / NLAT)
        fwd_ang = abs(((ph + math.pi) % (2 * math.pi)) - math.pi)
        dg = math.degrees(th)
        # a narrower face opening than round 2, closing under the chin (no neck slit)
        rag = 2.0 * math.sin(j * 2.3 + i * 1.7)       # a ragged, uneven opening edge
        if 50 < dg < 118 and fwd_ang < math.radians(39 + rag - max(0.0, dg - 98) * 1.7):
            continue
        bm.faces.new((grid[i][j], grid[i][jj], grid[i + 1][jj], grid[i + 1][j]))
bm.faces.new(list(reversed(grid[0])))     # v5: close the tiny crown ring (it showed as a black dot from the front)
bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
hme = bpy.data.meshes.new('Shroud_Hood'); bm.to_mesh(hme); bm.free()
hood = bpy.data.objects.new('Shroud_Hood', hme); bpy.context.scene.collection.objects.link(hood)
for nm in [g.name for g in body.vertex_groups]: hood.vertex_groups.new(name=nm)
for v in hood.data.vertices:
    zrel = (hcen.z - v.co.z)
    wh = 1.0 - sstep(0.06, 0.17, zrel)
    wn = (1 - wh) * (1 - sstep(0.15, 0.27, zrel))
    ws = max(0.0, 1 - wh - wn)
    hood.vertex_groups['head'].add([v.index], wh, 'REPLACE')
    if wn > 0: hood.vertex_groups['neck_01'].add([v.index], wn, 'REPLACE')
    if ws > 0:
        lat = v.co.x / max(sh_w, 0.1)
        low = sstep(0.3, 0.5, zrel)
        hood.vertex_groups['spine_03'].add([v.index], ws * 0.6 * (1 - 0.4 * low), 'REPLACE')
        if low > 0: hood.vertex_groups['spine_02'].add([v.index], ws * 0.24 * low, 'REPLACE')
        hood.vertex_groups['clavicle_l'].add([v.index], ws * 0.4 * sstep(-0.3, 0.6, lat), 'REPLACE')
        hood.vertex_groups['clavicle_r'].add([v.index], ws * 0.4 * (1 - sstep(-0.3, 0.6, lat)), 'REPLACE')
hood.parent = rig
hood.modifiers.new('Armature', 'ARMATURE').object = rig

# ------------------------------------------------------------------ 4. body: keep only the head (the hands stay inside the sleeves)
keep_only(body, lambda d, v: d == 'head')
# 4b. round 2: soften the face into a spectral, featureless mask (no doll nose/lips/eyelids) with sunken sockets
hd = bh('head')
eyec = []
for e in eyes:
    vs = [e.matrix_world @ v.co for v in e.data.vertices]
    for sg in (1, -1):
        side = [c for c in vs if c.x * sg > 0]
        if side: eyec.append(sum(side, Vector()) / len(side))
dom = dominant(body)
bm = bmesh.new(); bm.from_mesh(body.data); bm.verts.ensure_lookup_table()
face = [v for v in bm.verts if dom[v.index] == 'head' and v.co.y < hd.y - 0.025]
print("FACE verts", len(face), "eye centres", eyec)
for it in range(45):
    bmesh.ops.smooth_vert(bm, verts=face, factor=0.75, use_axis_x=True, use_axis_y=True, use_axis_z=True)
# round 3: press the front of the face back into a smooth, shallow skull-mask so no nose, lips or cheeks survive
face_y = (sum(c.y for c in eyec) / len(eyec)) if eyec else hd.y - 0.07
for v in face:
    v.co.y = max(v.co.y, face_y - 0.004)
for it in range(12):
    bmesh.ops.smooth_vert(bm, verts=face, factor=0.6, use_axis_x=True, use_axis_y=True, use_axis_z=True)
R_SOCK = 0.036
for v in face:
    for c in eyec:
        d = math.hypot(v.co.x - c.x, (v.co.z - c.z) * 1.25)
        if d < R_SOCK:
            v.co.y += 0.024 * (1 - (d / R_SOCK) ** 2)
# round 4 cut the front of the head off below the sockets, which left a hard horizontal edge across the dark face.
# round 5 (2 Oct): no cut. Below the sockets the face recedes smoothly back into the skull and narrows, so there is
# no chin, jaw or cut edge to catch light or ink; it all sinks into the hood's shadow
eye_z = (sum(c.z for c in eyec) / len(eyec)) if eyec else hd.z
for v in bm.verts:
    if v.co.y < hd.y + 0.03:
        k = sstep(0.015, 0.075, eye_z - v.co.z)
        if k > 0:
            v.co.y += 0.07 * k * (1.0 - sstep(-0.04, 0.02, v.co.y - hd.y))
            v.co.x *= 1.0 - 0.18 * k
for it in range(6):
    bmesh.ops.smooth_vert(bm, verts=[v for v in bm.verts if v.co.z < eye_z - 0.01 and v.co.y < hd.y], factor=0.5,
                          use_axis_x=True, use_axis_y=True, use_axis_z=True)
bm.to_mesh(body.data); bm.free()
# round 5 (2 Oct): no face mesh at all by default (REV_FACE=recess keeps the receded mask above). Any head shape inside
# the cowl read as a skull mask or a snout once lit; now the cowl's own dark interior is the face, with the two
# hollow sockets hanging in it. Also 4.9k fewer triangles (mobile)
if os.environ.get('REV_FACE', 'none') == 'none':
    bpy.data.objects.remove(body, do_unlink=True)
    body = None
for e in eyes:   # wider, deeper: dark hollow sockets with a faint glow far inside (see revenant.gd)
    for v in e.data.vertices:
        c = min(eyec, key=lambda c: (v.co - c).length)
        dv = v.co - c
        v.co = c + Vector((dv.x * 1.25, dv.y * 0.6, dv.z * 0.95)) + Vector((0, 0.016, -0.003))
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
def set_tatter(ob, vals):
    ca = ob.data.color_attributes.new('Col', 'FLOAT_COLOR', 'POINT')
    for i, a in enumerate(vals): ca.data[i].color = (a, 0.0, 0.0, 1.0)
set_tatter(robe, robe_tat)
for sl, tv in zip(sleeves, sleeve_tats): set_tatter(sl, tv)
tatter_mask(hood, 3)
for ob in [b_ for b_ in [body] if b_] + eyes:
    ca = ob.data.color_attributes.new('Col', 'FLOAT_COLOR', 'POINT')
    for d in ca.data: d.color = (0, 0, 0, 1)
# ------------------------------------------------------------------ 6. materials + decimation
M_ROBE = mat('Revenant_Shroud', (0.75, 0.8, 0.85, 1)); M_SKIN = mat('Revenant_Skin', (0.8, 0.84, 0.88, 1)); M_EYE = mat('Revenant_Eyes', (0.9, 0.95, 1, 1))
for ob, m in ((robe, M_ROBE), (hood, M_ROBE)) + (((body, M_SKIN),) if body else ()) + tuple((s_, M_ROBE) for s_ in sleeves) + tuple((e, M_EYE) for e in eyes):
    ob.data.materials.clear(); ob.data.materials.append(m)
DEC = {'Revenant_Body': 0.6}
tot = 0
for ob in [b_ for b_ in [robe, hood, body] if b_] + sleeves + eyes:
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
AX = {}
for n in pbs.keys():
    AX[(n, 'SIDE')] = lax(n, SIDE); AX[(n, 'FWD')] = lax(n, FWD); AX[(n, 'UP')] = lax(n, UP)
def ax(n, a): return AX[(n, a)]
def probe_sign(n, a, probe, metric, ang=0.3):
    """sign of a rotation of bone n about world axis a that increases metric(probe position)"""
    r0 = pbs[n].matrix_basis.copy(); res = []
    for sg in (1, -1):
        pbs[n].matrix_basis = r0 @ Quaternion(ax(n, a), sg * ang).to_matrix().to_4x4()
        bpy.context.view_layer.update(); res.append(metric(pbs[probe].head.copy()))
    pbs[n].matrix_basis = r0; bpy.context.view_layer.update()
    return 1 if res[0] > res[1] else -1
S = {}
for sd in ('l', 'r'):
    S['arm_down_' + sd] = probe_sign('upperarm_' + sd, 'FWD', 'hand_' + sd, lambda p: -abs(p.x))
    S['arm_back_' + sd] = probe_sign('upperarm_' + sd, 'SIDE', 'hand_' + sd, lambda p: p.y)
    S['thigh_back_' + sd] = probe_sign('thigh_' + sd, 'SIDE', 'foot_' + sd, lambda p: p.y)
    S['knee_' + sd] = probe_sign('calf_' + sd, 'SIDE', 'foot_' + sd, lambda p: p.y)
    S['toe_' + sd] = probe_sign('foot_' + sd, 'SIDE', 'ball_' + sd, lambda p: -p.z)
S['lean'] = probe_sign('spine_02', 'SIDE', 'head', lambda p: -p.y)
print("SIGNS", S)
# relaxed, closed hands: curl each phalanx toward the palm and pull the fingers together (no more splayed rest pose)
def hand_rot(sd, curl=1.0):
    out = {}
    M = lambda n: pbs[n + '_' + sd]
    hh = M('hand').head; mid = (M('middle_01').tail - M('middle_01').head).normalized()
    s_ax = (M('index_01').head - M('pinky_01').head).normalized()
    nrm = mid.cross(s_ax).normalized()
    if nrm.dot(M('thumb_01').head - (M('index_01').head + M('pinky_01').head) * 0.5) < 0: nrm = -nrm
    for f, k in (('index', 1.0), ('middle', 1.05), ('ring', 1.1), ('pinky', 1.15)):
        for j, a in ((1, 0.35), (2, 0.5), (3, 0.35)):
            n = '%s_0%d_%s' % (f, j, sd); pb = pbs[n]
            b = (pb.tail - pb.head).normalized()
            w = b.cross(nrm).normalized()
            q = Quaternion((pb.matrix.to_3x3().normalized().inverted() @ w).normalized(), a * k * curl)
            if j == 1 and f != 'middle':   # close the spread toward the middle finger
                dang = b.angle(mid); wa = b.cross(mid)
                if wa.length > 1e-6:
                    q = Quaternion((pb.matrix.to_3x3().normalized().inverted() @ wa.normalized()).normalized(), dang * 0.7) @ q
            out[n] = q
    for j, a in ((2, 0.25), (3, 0.3)):
        n = 'thumb_0%d_%s' % (j, sd); pb = pbs[n]
        b = (pb.tail - pb.head).normalized(); w = b.cross(nrm)
        if w.length > 1e-6: out[n] = Quaternion((pb.matrix.to_3x3().normalized().inverted() @ w.normalized()).normalized(), a * curl)
    pb = pbs['thumb_01_' + sd]; b = (pb.tail - pb.head).normalized(); wa = b.cross(mid)
    if wa.length > 1e-6: out['thumb_01_' + sd] = Quaternion((pb.matrix.to_3x3().normalized().inverted() @ wa.normalized()).normalized(), b.angle(mid) * 0.3)
    return out
HANDS = {**hand_rot('l'), **hand_rot('r')}
def key_action(name, nfr, fn):
    act = bpy.data.actions.new(name); rig.animation_data.action = act
    for f in range(nfr + 1):
        rot = fn(f); rot = {**HANDS, **rot}
        for pb in pbs:
            loc, r0, _ = base[pb.name].decompose()
            pb.rotation_mode = 'QUATERNION'
            pb.rotation_quaternion = r0 @ rot[pb.name] if pb.name in rot else r0
            pb.location = loc
            pb.keyframe_insert('rotation_quaternion', frame=f + 1, group=pb.name)
    for fc in act.fcurves:
        for kp in fc.keyframe_points: kp.interpolation = 'LINEAR'
    return act
FPS = 24; NFL = 8 * FPS; T = 2 * math.pi
def Q(n, a, ang): return Quaternion(ax(n, a), ang)
def float_pose(f):
    t = f / FPS
    br = math.sin(T * t / 4); sw = math.sin(T * t / 8); dr = math.sin(T * t / 8 + 1.1)
    return {
        'spine_02': Q('spine_02', 'SIDE', -0.012 * br),
        'spine_03': Q('spine_03', 'SIDE', -0.018 * br - 0.06),
        'neck_01': Q('neck_01', 'UP', 0.04 * dr),
        'head': Q('head', 'UP', 0.06 * dr) @ Q('head', 'SIDE', -0.06),
        # arms hang close to the shroud, a little forward, drifting
        'upperarm_l': Q('upperarm_l', 'FWD', S['arm_down_l'] * (0.58 + 0.025 * br)) @ Q('upperarm_l', 'SIDE', -S['arm_back_l'] * (0.10 + 0.03 * sw)),
        'upperarm_r': Q('upperarm_r', 'FWD', S['arm_down_r'] * (0.58 + 0.025 * br)) @ Q('upperarm_r', 'SIDE', -S['arm_back_r'] * (0.10 - 0.03 * sw)),
        'lowerarm_l': Q('lowerarm_l', 'SIDE', 0.25 + 0.04 * math.sin(T * t / 4 + 0.7)),
        'lowerarm_r': Q('lowerarm_r', 'SIDE', 0.25 + 0.04 * math.sin(T * t / 4 + 2.0)),
        'thigh_l': Q('thigh_l', 'SIDE', 0.10 + 0.05 * sw),
        'thigh_r': Q('thigh_r', 'SIDE', 0.04 - 0.05 * sw),
        'calf_l': Q('calf_l', 'SIDE', -0.22 - 0.06 * sw),
        'calf_r': Q('calf_r', 'SIDE', -0.30 + 0.06 * sw),
        'foot_l': Q('foot_l', 'SIDE', 0.45), 'foot_r': Q('foot_r', 'SIDE', 0.5),
    }
fl = key_action('Revenant_Float', NFL, float_pose)
# glide: 2 s loop. Leans into the drift, arms trail back, legs swept back and pointed under the skirt with a soft
# alternating sway (no foot plants): reads as being carried rather than walking.
NGL = 2 * FPS
def glide_pose(f):
    t = f / NGL; ph = T * t
    sw = math.sin(ph); sw2 = math.sin(2 * ph)
    return {
        'spine_01': Q('spine_01', 'SIDE', S['lean'] * 0.05),
        'spine_02': Q('spine_02', 'SIDE', S['lean'] * (0.07 + 0.01 * sw2)) @ Q('spine_02', 'FWD', 0.02 * sw),
        'spine_03': Q('spine_03', 'SIDE', S['lean'] * 0.03) @ Q('spine_03', 'UP', 0.025 * sw),
        'neck_01': Q('neck_01', 'SIDE', -S['lean'] * 0.06),
        'head': Q('head', 'SIDE', -S['lean'] * 0.07) @ Q('head', 'UP', -0.02 * sw),
        'upperarm_l': Q('upperarm_l', 'FWD', S['arm_down_l'] * (0.52 + 0.02 * sw2)) @ Q('upperarm_l', 'SIDE', S['arm_back_l'] * (0.30 + 0.05 * sw)),
        'upperarm_r': Q('upperarm_r', 'FWD', S['arm_down_r'] * (0.52 + 0.02 * sw2)) @ Q('upperarm_r', 'SIDE', S['arm_back_r'] * (0.30 - 0.05 * sw)),
        'lowerarm_l': Q('lowerarm_l', 'SIDE', 0.15 + 0.05 * math.sin(ph + 0.8)),
        'lowerarm_r': Q('lowerarm_r', 'SIDE', 0.15 + 0.05 * math.sin(ph + 0.8 + math.pi)),
        'thigh_l': Q('thigh_l', 'SIDE', S['thigh_back_l'] * (0.16 + 0.07 * sw)),
        'thigh_r': Q('thigh_r', 'SIDE', S['thigh_back_r'] * (0.16 - 0.07 * sw)),
        'calf_l': Q('calf_l', 'SIDE', S['knee_l'] * (0.30 + 0.08 * math.sin(ph + 0.6))),
        'calf_r': Q('calf_r', 'SIDE', S['knee_r'] * (0.30 - 0.08 * math.sin(ph + 0.6))),
        'foot_l': Q('foot_l', 'SIDE', S['toe_l'] * 0.55), 'foot_r': Q('foot_r', 'SIDE', S['toe_r'] * 0.55),
    }
gl = key_action('Revenant_Glide', NGL, glide_pose)
rig.animation_data.action = None
for pb in pbs: pb.matrix_basis = Matrix.Identity(4)
bpy.data.actions.remove(walk)
for a in (loop, fl, gl):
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
