"""The Watcher of Grey Harbour - MPFB 2 character build (headless).

Run:
  /workspace/tools/blender/current/blender -b -P build_watcher.py -- [out_dir] [samples] [res_pct] [mode]
    mode: "full"    -> renders front + 3/4, saves packed .blend, exports GLB + FBX
          "preview" -> quick low-res renders (front, 3/4, face close-up) into out_dir/work, no exports

Everything is built from MPFB (CC0 MakeHuman system assets) plus meshes modelled here in Python
(coat, beanie, backdrop).  No external assets.
"""
import bpy, bmesh, os, sys, math, importlib, random
import numpy as np
from mathutils import Vector, Matrix, Quaternion

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OUT = argv[0] if len(argv) > 0 else "/workspace/watcher-grey-harbour/3d-mpfb"
SAMPLES = int(argv[1]) if len(argv) > 1 else 96
RES_PCT = int(argv[2]) if len(argv) > 2 else 100
MODE = argv[3] if len(argv) > 3 else "full"
WORK = os.path.join(OUT, "work"); TEX = os.path.join(WORK, "tex")
os.makedirs(TEX, exist_ok=True)
random.seed(7); np.random.seed(7)

def dynamic_import(pkg, key):
    for amod in list(sys.modules):
        if amod.endswith(pkg):
            return getattr(importlib.import_module(amod), key)
    raise ValueError("MPFB module %s not loaded" % pkg)

HumanService = dynamic_import("mpfb.services.humanservice", "HumanService")
AssetService = dynamic_import("mpfb.services.assetservice", "AssetService")
TargetService = dynamic_import("mpfb.services.targetservice", "TargetService")
ExportService = dynamic_import("mpfb.services.exportservice", "ExportService")
ObjectService = dynamic_import("mpfb.services.objectservice", "ObjectService")
HOP = dynamic_import("mpfb.entities.objectproperties", "HumanObjectProperties")

for ob in list(bpy.data.objects):
    bpy.data.objects.remove(ob, do_unlink=True)

# =====================================================================================
# 1. Body: macros + face/body targets
# =====================================================================================
MACROS = dict(gender=1.0, age=0.73,        # 0.5 = 25 y, 1.0 = 90 y  -> 0.73 ~ 55 y
              muscle=0.25, weight=0.12,    # low muscle, low weight -> gaunt
              height=0.63, proportions=0.55)
TARGETS = {
    # long, thin, pointed nose with a drooping tip
    "nose-scale-vert-incr": 1.0, "nose-scale-depth-incr": 0.9, "nose-point-width-decr": 1.0, "nose-trans-down": 0.15,
    "nose-volume-decr": 0.3, "nose-septumangle-decr": 0.3,
    "nose-width1-decr": 0.5, "nose-width2-decr": 0.6, "nose-width3-decr": 0.5, "nose-point-down": 0.55,
    "nose-hump-incr": 0.25, "nose-flaring-decr": 0.3, "nose-nostrils-width-decr": 0.3,
    # hollow cheeks, prominent cheekbones, narrow gaunt face
    "l-cheek-volume-decr": 1.0, "r-cheek-volume-decr": 1.0, "l-cheek-inner-decr": 1.0, "r-cheek-inner-decr": 1.0,
    "l-cheek-bones-incr": 0.5, "r-cheek-bones-incr": 0.5,
    "head-fat-decr": 1.0, "head-oval": 0.6, "head-scale-horiz-decr": 0.35, "head-age-incr": 0.6,
    "head-scale-vert-incr": 0.15, "chin-width-decr": 0.35, "chin-height-incr": 0.2, "chin-prominent-incr": 0.15,
    "forehead-temple-decr": 0.8,
    # droopy, heavy-lidded, sad eyes
    "l-eye-corner2-down": 0.6, "r-eye-corner2-down": 0.6, "l-eye-eyefold-down": 0.7, "r-eye-eyefold-down": 0.7,
    "l-eye-height2-decr": 0.35, "r-eye-height2-decr": 0.35, "l-eye-bag-incr": 0.6, "r-eye-bag-incr": 0.6,
    "l-eye-eyefold-angle-down": 0.4, "r-eye-eyefold-angle-down": 0.4, "l-eye-push1-in": 0.25, "r-eye-push1-in": 0.25,
    "eyebrows-angle-down": 0.45, "eyebrows-trans-down": 0.2,
    # downturned, thin mouth
    "mouth-angles-down": 0.6, "mouth-upperlip-volume-decr": 0.3, "mouth-lowerlip-volume-decr": 0.2,
    "mouth-laugh-lines-in": 0.4,
    # thin neck, narrow slight torso
    "measure-neck-circ-decr": 0.6, "torso-scale-horiz-decr": 0.15, "torso-muscle-pectoral-decr": 0.4,
    "measure-waist-circ-decr": 0.3,
}

basemesh = HumanService.create_human()
for k, v in MACROS.items():
    HOP.set_value(k, v, entity_reference=basemesh)
TargetService.reapply_macro_details(basemesh)
for name, val in TARGETS.items():
    p = TargetService.target_full_path(name)
    if p is None:
        print("TARGET MISSING", name); continue
    TargetService.load_target(basemesh, p, weight=val)
print("TARGETS loaded", len(TARGETS))

MAT = "GAMEENGINE"
HAIR_ASSET = os.environ.get("WATCHER_HAIR", "short02")
skin = AssetService.find_asset_absolute_path("old_caucasian_male.mhmat", asset_subdir="skins")
HumanService.set_character_skin(skin, basemesh, skin_type=MAT)

rig = HumanService.add_builtin_rig(basemesh, "game_engine")
print("RIG", rig.name, len(rig.data.bones))

ASSETS = [
    ("eyes", "high-poly.mhclo", "Eyes"),
    ("eyebrows", "eyebrow009.mhclo", "Eyebrows"),
    ("eyelashes", "eyelashes01.mhclo", "Eyelashes"),
    ("teeth", "teeth_base.mhclo", "Teeth"),
    ("tongue", "tongue01.mhclo", "Tongue"),
    ("hair", HAIR_ASSET + ".mhclo", "Hair"),
    ("clothes", "male_casualsuit01.mhclo", "Clothes"),
    ("clothes", "shoes03.mhclo", "Clothes"),
]
added = {}
for subdir, fname, atype in ASSETS:
    p = AssetService.find_asset_absolute_path(fname, asset_subdir=subdir)
    if p is None:
        print("SKIP", fname); continue
    before = set(bpy.data.objects)
    HumanService.add_mhclo_asset(p, basemesh, asset_type=atype, material_type=MAT)
    new = [o for o in bpy.data.objects if o not in before and o.type == 'MESH']
    added[fname.split(".")[0]] = new[0] if new else None
    print("ADDED", fname, [o.name for o in new])
bpy.context.view_layer.update()

hair_ob = added.get(HAIR_ASSET); suit_ob = added.get("male_casualsuit01"); boots_ob = added.get("shoes03")
eyes_ob = added.get("high-poly"); brows_ob = added.get("eyebrow009")

# =====================================================================================
# helpers
# =====================================================================================
def world_verts(ob):
    """Evaluated (targets + fitted) vertex positions in world space, rest pose."""
    saved = [(m, m.show_viewport) for m in ob.modifiers]
    for m, _ in saved: m.show_viewport = False
    bpy.context.view_layer.update()
    dg = bpy.context.evaluated_depsgraph_get()
    e = ob.evaluated_get(dg); me = e.to_mesh()
    co = np.empty(len(me.vertices) * 3, dtype=np.float64); me.vertices.foreach_get("co", co)
    co = co.reshape(-1, 3)
    mw = np.array(ob.matrix_world)
    co = co @ mw[:3, :3].T + mw[:3, 3]
    e.to_mesh_clear()
    for m, v in saved: m.show_viewport = v
    bpy.context.view_layer.update()
    return co

def group_weights(ob, names):
    """Sum of weights of the given vertex groups per vertex (on the original mesh)."""
    idx = {ob.vertex_groups[n].index for n in names if n in ob.vertex_groups}
    w = np.zeros(len(ob.data.vertices))
    for v in ob.data.vertices:
        s = 0.0
        for g in v.groups:
            if g.group in idx: s += g.weight
        w[v.index] = s
    return w

def base_color_image(mat):
    if not mat or not mat.use_nodes: return None, None
    for n in mat.node_tree.nodes:
        if n.type == 'BSDF_PRINCIPLED':
            s = n.inputs["Base Color"]
            if s.is_linked:
                src = s.links[0].from_node
                # walk back through simple nodes to the image
                seen = 0
                while src.type != 'TEX_IMAGE' and seen < 6:
                    ins = [i for i in src.inputs if i.is_linked]
                    if not ins: break
                    src = ins[0].links[0].from_node; seen += 1
                if src.type == 'TEX_IMAGE':
                    return src, n
            return None, n
    return None, None

def image_to_np(img):
    w, h = img.size
    a = np.empty(w * h * 4, dtype=np.float32); img.pixels.foreach_get(a)
    return a.reshape(h, w, 4)

def np_to_image(arr, name, path):
    h, w = arr.shape[:2]
    img = bpy.data.images.new(name, w, h, alpha=True)
    img.pixels.foreach_set(np.ascontiguousarray(arr, dtype=np.float32).ravel())
    img.filepath_raw = path; img.file_format = 'PNG'; img.save()
    img.filepath = path
    return img

def retexture(ob, fn, tag):
    """Apply fn(np_rgba)->np_rgba to the base colour texture of every material on ob."""
    if ob is None: return
    for slot in ob.material_slots:
        node, bsdf = base_color_image(slot.material)
        if node is None or node.image is None:
            print("no image on", ob.name, slot.material.name if slot.material else None); continue
        arr = image_to_np(node.image)
        arr = fn(arr)
        node.image = np_to_image(arr, "%s_%s" % (tag, slot.material.name), os.path.join(TEX, "%s.png" % tag))
        print("RETEXTURED", ob.name, tag)

def lum(a): return (0.2126 * a[..., 0] + 0.7152 * a[..., 1] + 0.0722 * a[..., 2])[..., None]

def set_bsdf(ob, **kw):
    if ob is None: return
    for slot in ob.material_slots:
        m = slot.material
        if not m or not m.use_nodes: continue
        for n in m.node_tree.nodes:
            if n.type == 'BSDF_PRINCIPLED':
                for k, v in kw.items():
                    if k in n.inputs and not n.inputs[k].is_linked: n.inputs[k].default_value = v

# =====================================================================================
# 2. Skin: paler, greyer, weathered + stubble + tired under-eyes (painted into the texture, so it exports)
# =====================================================================================
bm_co = world_verts(basemesh)
lips_w = group_weights(basemesh, ["lips"]); body_w = group_weights(basemesh, ["body"])
L = bm_co[lips_w > 0.5].mean(axis=0)                               # mouth centre
Eyl = bm_co[group_weights(basemesh, ["joint-l-eye"]) > 0.5].mean(axis=0)
Eyr = bm_co[group_weights(basemesh, ["joint-r-eye"]) > 0.5].mean(axis=0)
print("LIPS", L, "EYES", Eyl, Eyr)

def smooth01(x): x = np.clip(x, 0, 1); return x * x * (3 - 2 * x)

def stubble_weight(p):
    dx = np.abs(p[:, 0] - L[0]); dz = p[:, 2] - L[2]; dy = p[:, 1] - L[1]   # -y is the front
    top = 0.024 + 0.35 * dx                        # upper-lip line rising to the sideburns
    w = smooth01((top - dz) / 0.012)
    w *= smooth01((dz + 0.105 - 0.5 * np.clip(dy, 0, None)) / 0.025)   # under chin / neck limit
    w *= smooth01((0.095 - dy) / 0.02)             # stop in front of the ears
    w *= smooth01((dx - 0.012) / 0.01) * (dz > -0.004) + (dz <= -0.004)  # keep the lips clean
    w *= smooth01((0.03 + 0.0 - np.abs(dz)) / 0.03) * 0 + 1
    return w

def undereye_weight(p):
    w = np.zeros(len(p))
    for E in (Eyl, Eyr):
        d = p - E
        r = np.sqrt((d[:, 0] / 0.028) ** 2 + ((d[:, 2] + 0.018) / 0.014) ** 2)
        w = np.maximum(w, smooth01(1 - r) * (d[:, 1] < 0.0))
    return w

stub_v = stubble_weight(bm_co) * (body_w > 0.5) * (lips_w < 0.3)
eye_v = undereye_weight(bm_co) * (body_w > 0.5)

def cheek_hollow_weight(p):
    """Soft hollows under the cheekbones and at the temples (painted shading for a gaunter face)."""
    w = np.zeros(len(p))
    for sx in (1, -1):
        d = p - np.array([sx * 0.048, L[1] + 0.03, L[2] + 0.022])
        r = np.sqrt((d[:, 0] / 0.02) ** 2 + (d[:, 2] / 0.02) ** 2 + (d[:, 1] / 0.05) ** 2)
        w = np.maximum(w, smooth01(1 - r))
        _ec = (Eyl + Eyr) / 2; d = p - np.array([sx * 0.062, _ec[1] + 0.03, _ec[2] + 0.035])
        r = np.sqrt((d[:, 0] / 0.02) ** 2 + (d[:, 2] / 0.022) ** 2 + (d[:, 1] / 0.03) ** 2)
        w = np.maximum(w, 0.6 * smooth01(1 - r))
    return w
cheek_v = cheek_hollow_weight(bm_co) * (body_w > 0.5)

def raster_mask(ob, vweights, size):
    """Rasterise per-vertex weights into UV space (size x size), max-blend per triangle."""
    me = ob.data; uvl = me.uv_layers.active.data
    mask = np.zeros((size, size), dtype=np.float32)
    for poly in me.polygons:
        vids = list(poly.vertices)
        wv = vweights[vids]
        if wv.max() <= 0.001: continue
        uvs = [uvl[li].uv for li in poly.loop_indices]
        for t in range(1, len(vids) - 1):
            tri = [0, t, t + 1]
            P = np.array([[uvs[i][0] * size, uvs[i][1] * size] for i in tri]); W = wv[tri]
            x0, y0 = np.floor(P.min(axis=0)).astype(int); x1, y1 = np.ceil(P.max(axis=0)).astype(int)
            x0, y0 = max(x0, 0), max(y0, 0); x1, y1 = min(x1, size - 1), min(y1, size - 1)
            if x1 < x0 or y1 < y0: continue
            xs, ys = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
            (ax, ay), (bx, by), (cx, cy) = P
            den = (by - cy) * (ax - cx) + (cx - bx) * (ay - cy)
            if abs(den) < 1e-9: continue
            l1 = ((by - cy) * (xs - cx) + (cx - bx) * (ys - cy)) / den
            l2 = ((cy - ay) * (xs - cx) + (ax - cx) * (ys - cy)) / den
            l3 = 1 - l1 - l2
            inside = (l1 >= -0.02) & (l2 >= -0.02) & (l3 >= -0.02)
            val = l1 * W[0] + l2 * W[1] + l3 * W[2]
            sub = mask[y0:y1 + 1, x0:x1 + 1]
            sub[inside] = np.maximum(sub[inside], val[inside])
    return mask

def blur(a, r=2):
    out = a.copy()
    for _ in range(r):
        out = (out + np.roll(out, 1, 0) + np.roll(out, -1, 0) + np.roll(out, 1, 1) + np.roll(out, -1, 1)) / 5.0
    return out

def skin_fn(arr):
    h, w = arr.shape[:2]
    rgb = arr[..., :3]
    g = lum(rgb)
    # paler + greyer, slightly cool: weathered, sun-starved harbour skin
    rgb = rgb * 0.8 + g * np.array([1.0, 0.97, 0.95]) * 0.2
    rgb = rgb * 0.86
    sm = raster_mask(basemesh, stub_v, w); em = raster_mask(basemesh, eye_v, w)
    sm = blur(sm, 3); em = blur(em, 6)
    dots = (np.random.rand(h, w) > 0.55).astype(np.float32)
    dots = 0.6 * dots + 0.4 * blur(dots, 1)
    s = sm[..., None]
    rgb = rgb * (1 - 0.30 * s) * np.array([0.93, 0.95, 1.0]) ** s     # grey-blue shadow of the beard
    rgb = rgb * (1 - 0.55 * s * dots[..., None])                           # individual stubble dots
    cm = blur(raster_mask(basemesh, cheek_v, w), 8)[..., None]
    rgb = rgb * (1 - 0.3 * cm) * np.array([0.94, 0.92, 0.96]) ** cm      # hollow cheeks / temples
    e = em[..., None]
    rgb = rgb * (1 - 0.42 * e) * np.array([0.92, 0.86, 0.92]) ** e        # tired, darker under-eyes
    arr[..., :3] = np.clip(rgb, 0, 1)
    return arr

retexture(basemesh, skin_fn, "watcher_skin")
set_bsdf(basemesh, Roughness=0.62)

# hair: near-black with a faint brown, keep alpha
retexture(hair_ob, lambda a: np.concatenate([np.clip(lum(a[..., :3]) * np.array([0.26, 0.24, 0.22]) + 0.012, 0, 1), a[..., 3:]], -1), "watcher_hair")
set_bsdf(hair_ob, Roughness=0.55)
retexture(brows_ob, lambda a: np.concatenate([np.clip(a[..., :3] * 0.22, 0, 1), a[..., 3:]], -1), "watcher_brows")

# suit (worn under the coat): dark shirt + dark slim trousers
def suit_fn(a):
    g = lum(a[..., :3])
    a[..., :3] = np.clip(g * np.array([0.24, 0.245, 0.26]) + 0.012, 0, 1)
    return a
retexture(suit_ob, suit_fn, "watcher_suit")
set_bsdf(suit_ob, Roughness=0.8)
# boots: black, worn
retexture(boots_ob, lambda a: np.concatenate([np.clip(lum(a[..., :3]) * np.array([0.55, 0.53, 0.5]), 0, 1), a[..., 3:]], -1), "watcher_boots")
set_bsdf(boots_ob, Roughness=0.55)

# eyes: completely white (no iris / pupil), wet but not emissive
if eyes_ob:
    em = bpy.data.materials.new("WatcherEyesWhite"); em.use_nodes = True
    eb = em.node_tree.nodes["Principled BSDF"]
    eb.inputs["Base Color"].default_value = (0.80, 0.79, 0.76, 1)
    eb.inputs["Roughness"].default_value = 0.12
    if "Coat Weight" in eb.inputs:
        eb.inputs["Coat Weight"].default_value = 0.8; eb.inputs["Coat Roughness"].default_value = 0.02
    if "Specular IOR Level" in eb.inputs: eb.inputs["Specular IOR Level"].default_value = 0.6
    for slot in eyes_ob.material_slots: slot.material = em
    print("EYES white")

# =====================================================================================
# 3. Rig pose: MPFB rest pose is already an A-pose (upper arms ~42 deg from vertical).
#    Straighten the forearms a little so the whole arm reads ~45 deg out, relax the fingers.
# =====================================================================================
bones = rig.data.bones
def bone_vec(n): b = bones[n]; return (b.tail_local - b.head_local)
for side in ("l", "r"):
    ua = bone_vec("upperarm_" + side).normalized()
    print("ARM", side, "upperarm angle from down %.1f" % math.degrees(ua.angle(Vector((0, 0, -1)))))

bpy.context.view_layer.objects.active = rig
bpy.ops.object.mode_set(mode='POSE')

def rotate_pose_bone_world(pb, axis_world, angle):
    """Rotate a pose bone about a world/armature-space axis through its head."""
    R = Matrix.Rotation(angle, 4, axis_world)
    M = pb.matrix.copy(); head = M.to_translation()
    Mn = Matrix.Translation(head) @ R @ Matrix.Translation(-head) @ M
    pb.matrix = Mn
    bpy.context.view_layer.update()

FOREARM_STRAIGHTEN = math.radians(14)
FINGER_CURL = {"01": 10, "02": 16, "03": 12}
THUMB_CURL = {"01": 0, "02": 8, "03": 10}
for side in ("l", "r"):
    pbs = rig.pose.bones
    # forearm: rotate back toward the upper-arm line (reduce the forward bend at the elbow)
    ua = (pbs["upperarm_" + side].tail - pbs["upperarm_" + side].head).normalized()
    la = (pbs["lowerarm_" + side].tail - pbs["lowerarm_" + side].head).normalized()
    ax = la.cross(ua)
    if ax.length > 1e-4:
        ang = min(FOREARM_STRAIGHTEN, la.angle(ua) * 0.5)
        rotate_pose_bone_world(pbs["lowerarm_" + side], ax.normalized(), ang)
    # palm normal: from index/pinky knuckle line and hand direction; sign so that it points toward the thumb side
    hand = pbs["hand_" + side]
    hdir = (pbs["middle_01_" + side].head - hand.head).normalized()
    across = (pbs["index_01_" + side].head - pbs["pinky_01_" + side].head).normalized()
    palm = hdir.cross(across).normalized()
    thumb_off = pbs["thumb_02_" + side].head - pbs["index_01_" + side].head
    if palm.dot(thumb_off) < 0: palm = -palm
    for f in ("index", "middle", "ring", "pinky", "thumb"):
        table = THUMB_CURL if f == "thumb" else FINGER_CURL
        for seg in ("01", "02", "03"):
            pb = pbs["%s_%s_%s" % (f, seg, side)]
            d = (pb.tail - pb.head).normalized()
            axis = d.cross(palm).normalized()          # rotating d toward palm
            a = math.radians(table[seg] * (1.15 if f == "pinky" else 1.0))
            if a: rotate_pose_bone_world(pb, axis, a)
bpy.ops.object.mode_set(mode='OBJECT')
bpy.context.view_layer.update()
for side in ("l", "r"):
    pbs = rig.pose.bones
    arm = (pbs["hand_" + side].head - pbs["upperarm_" + side].head)
    print("POSED ARM", side, "shoulder->wrist angle from down %.1f" % math.degrees(arm.angle(Vector((0, 0, -1)))))

# =====================================================================================
# 4. Coat (modelled): lofted convex-hull shell of torso+legs, sleeves along the arm bones,
#    raised collar, double-breasted overlap, buttons, pocket flaps. Skinned by weight transfer.
# =====================================================================================
ARM_GROUPS = [g.name for g in basemesh.vertex_groups if any(g.name.startswith(p) for p in
              ("upperarm", "lowerarm", "hand", "index", "middle", "ring", "pinky", "thumb"))]
HEAD_GROUPS = ["head", "neck_01"]
body_mask = body_w > 0.5
arm_w_b = group_weights(basemesh, ARM_GROUPS); head_w_b = group_weights(basemesh, HEAD_GROUPS)
suit_co = world_verts(suit_ob)
arm_w_s = group_weights(suit_ob, ARM_GROUPS); head_w_s = group_weights(suit_ob, HEAD_GROUPS)
P_all = np.concatenate([bm_co[body_mask], suit_co])
Aw = np.concatenate([arm_w_b[body_mask], arm_w_s]); Hw = np.concatenate([head_w_b[body_mask], head_w_s])
_sh = np.array([np.array(rig.matrix_world @ rig.data.bones["upperarm_" + sd].head_local) for sd in ("l", "r")])
_near_sh = np.minimum(np.linalg.norm(P_all - _sh[0], axis=1), np.linalg.norm(P_all - _sh[1], axis=1)) < 0.075
torso_pts = P_all[((Aw < 0.35) | _near_sh) & (Hw < 0.5)]   # shoulder caps belong to the body shell
arm_pts = P_all[Aw > 0.5]

def rb(n): return rig.matrix_world @ bones[n].head_local
def rt(n): return rig.matrix_world @ bones[n].tail_local
knee_z = rb("calf_l").z; neck_z = rb("neck_01").z; crotch_z = rb("thigh_l").z - 0.06
shoulder_z = rb("upperarm_l").z
HEM_Z = knee_z - 0.05
print("Z levels knee %.3f crotch %.3f shoulder %.3f neck %.3f" % (knee_z, crotch_z, shoulder_z, neck_z))

def hull2d(pts):
    pts = sorted(set(map(tuple, np.round(pts, 5))))
    if len(pts) < 3: return np.array(pts)
    def cross(o, a, b): return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])
    lo, up = [], []
    for p in pts:
        while len(lo) >= 2 and cross(lo[-2], lo[-1], p) <= 0: lo.pop()
        lo.append(p)
    for p in reversed(pts):
        while len(up) >= 2 and cross(up[-2], up[-1], p) <= 0: up.pop()
        up.append(p)
    return np.array(lo[:-1] + up[:-1])

def ray_hull_radius(hull, c, angles):
    """Distance from c to the hull boundary along each angle (hull must contain c)."""
    r = np.zeros(len(angles))
    A = hull - c; B = np.roll(A, -1, axis=0)
    for i, t in enumerate(angles):
        d = np.array([math.cos(t), math.sin(t)])
        best = 0.0
        for a, b in zip(A, B):
            e = b - a
            den = d[0] * (-e[1]) - d[1] * (-e[0])
            if abs(den) < 1e-12: continue
            s = (a[0] * (-e[1]) - a[1] * (-e[0])) / den
            u = (d[0] * a[1] - d[1] * a[0]) / den
            if s > 0 and -1e-6 <= u <= 1 + 1e-6: best = max(best, s)
        r[i] = best
    return r

def smooth_circ(r, k=2):
    for _ in range(k): r = (np.roll(r, 1) + 2 * r + np.roll(r, -1)) / 4
    return r

NA = 72
ang = np.linspace(-math.pi / 2, 3 * math.pi / 2, NA, endpoint=False)   # angle 0 index = front (-y)
FRONT = -math.pi / 2
zs = np.arange(HEM_Z, neck_z + 0.001, 0.014)
rings = []; centers = []
for z in zs:
    sl = torso_pts[np.abs(torso_pts[:, 2] - z) < 0.02][:, :2]
    if len(sl) < 8:
        rings.append(None); centers.append(None); continue
    c = np.array([0.0, (sl[:, 1].min() + sl[:, 1].max()) / 2])
    h = hull2d(sl)
    rings.append(ray_hull_radius(h, c, ang)); centers.append(c)
# fill gaps / smooth vertically
for i in range(len(rings)):
    if rings[i] is None:
        j = i - 1 if i > 0 and rings[i - 1] is not None else i + 1
        rings[i] = rings[j].copy(); centers[i] = centers[j].copy()
R = np.array(rings); C = np.array(centers)
# a coat hangs: below the widest hip ring it can only grow (gentle flare)
hip_idx = [i for i, z in enumerate(zs) if crotch_z - 0.02 < z < crotch_z + 0.16]
ih = max(hip_idx, key=lambda i: R[i].mean())
for i in range(ih - 1, -1, -1):
    R[i] = np.maximum(R[i], R[i + 1] * 1.004)
    C[i] = C[i + 1] * 0.7 + C[i] * 0.3
# between chest and hip the coat also skims straight (no waist suppression)
ic = [i for i, z in enumerate(zs) if z < shoulder_z - 0.12][-1]
for i in range(ih + 1, ic):
    t = (i - ih) / max(1, ic - ih)
    straight = R[ih] * (1 - t) + R[ic] * t
    R[i] = np.maximum(R[i], straight * 0.97)
for _ in range(3):
    R[1:-1] = (R[:-2] + 2 * R[1:-1] + R[2:]) / 4
R = np.array([smooth_circ(r, 2) for r in R])
C[:, 1] = np.convolve(np.pad(C[:, 1], 3, mode='edge'), np.ones(7) / 7, mode='valid')

# offsets: ease over suit, more ease + cloth folds toward the hem
zn = (zs - HEM_Z) / (neck_z - HEM_Z)
off = 0.018 + 0.03 * np.clip((crotch_z + 0.1 - zs) / (crotch_z + 0.1 - HEM_Z), 0, 1)
fold_amp = 0.022 * np.clip((crotch_z + 0.05 - zs) / (crotch_z + 0.05 - HEM_Z), 0, 1) ** 1.3
phase = np.random.rand(3) * 6.28
folds = (np.sin(ang[None, :] * 7 + phase[0] + zs[:, None] * 3) * 0.6 +
         np.sin(ang[None, :] * 11 + phase[1] - zs[:, None] * 5) * 0.4)
R2 = R + off[:, None] + fold_amp[:, None] * folds
# double-breasted overlap: wearer's left front panel sits slightly proud of the right one
SEAM_A = FRONT + math.radians(-26)          # visible front edge (on the wearer's right of centre)
def adiff(a, b): return (a - b + math.pi) % (2 * math.pi) - math.pi
panel = np.array([1.0 if -0.05 < adiff(a, SEAM_A) < math.radians(60) else 0.0 for a in ang])
R2 += 0.006 * panel[None, :]

V_BOTTOM = shoulder_z - 0.2                     # bottom of the chest "V" opening
V_TOP_HALF = math.radians(26)
V_CENTER = FRONT + math.radians(-4)
C_TOP = 0.085                                      # raised collar height (back)

def r_at(i, a):
    """Shell radius of ring i at an arbitrary angle (periodic interpolation)."""
    aa = (a - ang[0]) % (2 * math.pi)
    xp = np.concatenate([ang - ang[0], [2 * math.pi]]); fp = np.concatenate([R2[i], [R2[i][0]]])
    return float(np.interp(aa, xp, fp))

def gap_half(z):
    if z <= V_BOTTOM: return 0.0
    return V_TOP_HALF * min(1.0, (z - V_BOTTOM) / (neck_z - V_BOTTOM)) ** 0.75

# open rings: each ring runs from the right edge of the V round the back to the left edge,
# so the V opening has clean straight edges; below the V the two ends coincide and get welded.
bm = bmesh.new()
NAO = NA
grid = []
for i, z in enumerate(zs):
    g = gap_half(z)
    row = []
    for j in range(NAO + 1):
        a = V_CENTER + g + (2 * math.pi - 2 * g) * j / NAO
        r = r_at(i, a); c = C[i]
        row.append(bm.verts.new(Vector((c[0] + r * math.cos(a), c[1] + r * math.sin(a), z))))
    grid.append(row)
# collar rows: continue the top ring upwards, flaring out a little then turning back in (stand collar)
g = gap_half(neck_z)
KC = 6
_np = bm_co[body_mask & (head_w_b > 0.3)]
_np = _np[np.abs(_np[:, 2] - (neck_z + 0.05)) < 0.02][:, :2]
NECK_R = ray_hull_radius(hull2d(_np), C[-1], ang)
def neck_r_at(a):
    aa = (a - ang[0]) % (2 * math.pi)
    return float(np.interp(aa, np.concatenate([ang - ang[0], [2 * math.pi]]), np.concatenate([NECK_R, [NECK_R[0]]])))
def collar_r(a, t):
    r0 = r_at(len(zs) - 1, a); tgt = min(r0, neck_r_at(a) + 0.055)
    return r0 + (tgt - r0) * 0.6 * t ** 0.8 + 0.008 * math.sin(math.pi * t)
for k in range(1, KC + 1):
    t = k / KC
    row = []
    for j in range(NAO + 1):
        a = V_CENTER + g + (2 * math.pi - 2 * g) * j / NAO
        endness = min(j, NAO - j) / NAO             # 0 at the front edges, 0.5 at the back
        h = C_TOP * (0.75 + 0.5 * endness)
        r = collar_r(a, t)
        c = C[-1]
        row.append(bm.verts.new(Vector((c[0] + r * math.cos(a), c[1] + 0.012 * t + r * math.sin(a), neck_z + h * t))))
    grid.append(row)
for i in range(len(grid) - 1):
    for j in range(NAO):
        bm.faces.new((grid[i][j], grid[i][j + 1], grid[i + 1][j + 1], grid[i + 1][j]))
bmesh.ops.remove_doubles(bm, verts=[v for row in grid for v in (row[0], row[-1])], dist=1e-4)
# lapels: roll the edges of the V outwards a little
for row_i, row in enumerate(grid):
    z = row[0].co.z if row[0].is_valid else None
    for v in (row[0], row[-1]):
        if v.is_valid and v.is_boundary and v.co.z > V_BOTTOM - 0.005:
            n = Vector((v.co.x, v.co.y - C[-1][1], 0)).normalized()
            v.co += n * 0.01

# sleeves: loft along upperarm -> lowerarm -> wrist, using the POSED bone chain for placement is not
# needed: the coat is built in rest pose and skinned, the armature does the posing.
def sleeve(side):
    pts = [rb("upperarm_" + side), rb("lowerarm_" + side), rb("hand_" + side)]
    shoulder_dir = (pts[0] - pts[1]).normalized()
    start = pts[0] + shoulder_dir * 0.03
    path = [start] + pts
    # sample
    samples = []
    for a, b in zip(path[:-1], path[1:]):
        n = max(2, int((b - a).length / 0.025))
        for k in range(n): samples.append(a.lerp(b, k / n))
    samples.append(path[-1] + (path[-1] - path[-2]).normalized() * 0.015)
    # smooth path
    S = [Vector(s) for s in samples]
    for _ in range(3):
        S = [S[0]] + [(S[k - 1] + S[k] * 2 + S[k + 1]) / 4 for k in range(1, len(S) - 1)] + [S[-1]]
    my_pts = arm_pts[(arm_pts[:, 0] > 0) == (side == "l")]
    NS = 32; sang = np.linspace(0, 2 * math.pi, NS, endpoint=False)
    frames = []; radii = []
    up = Vector((0, 0, 1))
    for k, P in enumerate(S):
        T = (S[min(k + 1, len(S) - 1)] - S[max(k - 1, 0)]).normalized()
        U = T.cross(Vector((0, -1, 0))).normalized(); Vv = T.cross(U).normalized()
        d = my_pts - np.array(P)
        along = d @ np.array(T)
        sl = d[np.abs(along) < 0.018]
        if len(sl) < 6:
            radii.append(radii[-1] if radii else np.full(NS, 0.06)); frames.append((P, U, Vv)); continue
        q = np.stack([sl @ np.array(U), sl @ np.array(Vv)], 1)
        h = hull2d(q); cc = np.array([0.0, 0.0])
        try:
            r = ray_hull_radius(h, cc, sang)
        except Exception:
            r = np.full(NS, 0.05)
        r[r < 0.02] = np.median(r)
        radii.append(r); frames.append((P, U, Vv))
    Rr = np.array(radii)
    for _ in range(6): Rr[1:-1] = (Rr[:-2] + 2 * Rr[1:-1] + Rr[2:]) / 4
    Rr = np.array([smooth_circ(r, 4) for r in Rr])
    nS = len(S)
    ease = np.array([0.013 + 0.004 * math.sin(k * 0.9) for k in range(nS)])
    ease[-3:] += np.array([0.004, 0.008, 0.01])      # cuff
    # at the shoulder, don't let the sleeve be thinner than the torso shell there
    sb = bmesh.new()
    rows = []
    for k in range(nS):
        P, U, Vv = frames[k]
        row = []
        for j in range(NS):
            r = Rr[k, j] + ease[k] + 0.002 * math.sin(j * 3 + k * 1.7)
            row.append(sb.verts.new(P + (U * math.cos(sang[j]) + Vv * math.sin(sang[j])) * r))
        rows.append(row)
    for k in range(nS - 1):
        for j in range(NS):
            sb.faces.new((rows[k][j], rows[k][(j + 1) % NS], rows[k + 1][(j + 1) % NS], rows[k + 1][j]))
    return sb

def bm_to_object(b, name):
    me = bpy.data.meshes.new(name); b.to_mesh(me); b.free()
    ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob)
    return ob

# --- skin weights: k-nearest body vertices (clean body verts only, no MPFB helper geometry) ---
DEFORM = [b.name for b in rig.data.bones if b.use_deform]
_gi = {basemesh.vertex_groups[n].index: k for k, n in enumerate(DEFORM) if n in basemesh.vertex_groups}
BW = np.zeros((len(basemesh.data.vertices), len(DEFORM)), dtype=np.float32)
for v in basemesh.data.vertices:
    for g in v.groups:
        k = _gi.get(g.group)
        if k is not None: BW[v.index, k] = g.weight
body_idx = np.where(body_mask)[0]
SET_TORSO = body_idx[(arm_w_b[body_idx] < 0.35) & (head_w_b[body_idx] < 0.6)]
SET_ARM = body_idx[arm_w_b[body_idx] > 0.2]
SET_HEADNECK = body_idx[head_w_b[body_idx] > 0.3]

def assign_weights(ob, src_idx, k=8):
    co = np.array([ob.matrix_world @ v.co for v in ob.data.vertices])
    src = bm_co[src_idx]; W = BW[src_idx]
    out = np.zeros((len(co), W.shape[1]), dtype=np.float32)
    for s0 in range(0, len(co), 800):
        blk = co[s0:s0 + 800]
        d2 = ((blk[:, None, :] - src[None, :, :]) ** 2).sum(-1)
        nn = np.argpartition(d2, k, axis=1)[:, :k]
        dd = np.take_along_axis(d2, nn, 1)
        wt = 1.0 / (np.sqrt(dd) + 0.01) ** 2
        wt /= wt.sum(1, keepdims=True)
        out[s0:s0 + 800] = (W[nn] * wt[..., None]).sum(1)
    out /= np.maximum(out.sum(1, keepdims=True), 1e-6)
    for kk, name in enumerate(DEFORM):
        col = out[:, kk]; nz = np.where(col > 0.01)[0]
        if len(nz) == 0: continue
        vg = ob.vertex_groups.get(name) or ob.vertex_groups.new(name=name)
        for vi in nz: vg.add([int(vi)], float(col[vi]), 'REPLACE')

coat_body = bm_to_object(bm, "Coat")
sl_l = bm_to_object(sleeve("l"), "CoatSleeveL"); sl_r = bm_to_object(sleeve("r"), "CoatSleeveR")
assign_weights(coat_body, SET_TORSO)
assign_weights(sl_l, SET_ARM[bm_co[SET_ARM][:, 0] > 0]); assign_weights(sl_r, SET_ARM[bm_co[SET_ARM][:, 0] < 0])
# join sleeves into the coat
bpy.ops.object.select_all(action='DESELECT')
for o in (coat_body, sl_l, sl_r): o.select_set(True)
bpy.context.view_layer.objects.active = coat_body
bpy.ops.object.join()
coat = coat_body
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
bpy.ops.mesh.normals_make_consistent(inside=False); bpy.ops.object.mode_set(mode='OBJECT')
# UVs (for export friendliness)
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=0.01); bpy.ops.object.mode_set(mode='OBJECT')
for p in coat.data.polygons: p.use_smooth = True

# buttons (2 x 3, double-breasted) and pocket flaps, placed on the shell surface
def surface_point(z, a):
    i = int(np.clip(np.searchsorted(zs, z), 1, len(zs) - 1))
    r = r_at(i, a); c = C[i]
    p = Vector((c[0] + r * math.cos(a), c[1] + r * math.sin(a), zs[i])); n = Vector((math.cos(a), math.sin(a), 0))
    return p, n

extras = []
button_mat = bpy.data.materials.new("CoatButton"); button_mat.use_nodes = True
bsdf = button_mat.node_tree.nodes["Principled BSDF"]
bsdf.inputs["Base Color"].default_value = (0.012, 0.012, 0.013, 1); bsdf.inputs["Roughness"].default_value = 0.35
for row, z in enumerate([V_BOTTOM - 0.02, V_BOTTOM - 0.16, V_BOTTOM - 0.30]):
    for a in (FRONT - math.radians(15), FRONT + math.radians(15)):
        p, n = surface_point(z, a)
        bpy.ops.mesh.primitive_cylinder_add(vertices=16, radius=0.013, depth=0.006, location=p + n * 0.012)
        b = bpy.context.active_object; b.rotation_euler = n.to_track_quat('Z', 'Y').to_euler()
        b.data.materials.append(button_mat); b.name = "CoatButton"; extras.append(b)
for side_a in (FRONT + math.radians(66), FRONT - math.radians(66)):
    p, n = surface_point(crotch_z - 0.01, side_a)
    bpy.ops.mesh.primitive_cube_add(size=1, location=p + n * 0.008)
    fl = bpy.context.active_object; fl.scale = (0.15, 0.008, 0.045)
    fl.rotation_euler = (0, 0, math.atan2(n.y, n.x) - math.pi / 2)
    bev = fl.modifiers.new("bevel", 'BEVEL'); bev.width = 0.003; bev.segments = 2
    fl.name = "CoatPocketFlap"; extras.append(fl)
# join extras (flaps take the coat material, buttons keep their own)
coat_mat = bpy.data.materials.new("CoatWool"); coat_mat.use_nodes = True
coat.data.materials.append(coat_mat); coat.data.materials.append(button_mat)
for e in extras:
    if e.name.startswith("CoatPocketFlap"):
        e.data.materials.append(coat_mat)
        bpy.context.view_layer.objects.active = e
        bpy.ops.object.modifier_apply(modifier="bevel")
bpy.ops.object.select_all(action='DESELECT')
for e in extras: e.select_set(True)
bpy.context.view_layer.objects.active = extras[0]
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
bpy.ops.object.join()
coat_trim = bpy.context.active_object; coat_trim.name = "CoatButtonsFlaps"
assign_weights(coat_trim, SET_TORSO)

# inner dark knit layer (high-neck jumper / wound scarf) filling the coat's V, like the reference
sc = bmesh.new(); srows = []
sz = np.arange(V_BOTTOM - 0.04, neck_z + 0.075, 0.012)
for z in sz:
    i = int(np.clip(np.searchsorted(zs, z), 0, len(zs) - 1))
    s_ = smooth01((z - (neck_z - 0.09)) / 0.1)
    row = []
    for j in range(NA):
        a = ang[j]
        r_in = r_at(i, a) - 0.012
        r_neck = neck_r_at(a) + 0.014 + 0.004 * math.sin(a * 5 + z * 60)
        r = r_in * (1 - s_) + min(r_in, r_neck) * s_
        c = C[i] if i < len(C) else C[-1]
        row.append(sc.verts.new(Vector((c[0] + r * math.cos(a), c[1] + r * math.sin(a), z))))
    srows.append(row)
for i in range(len(srows) - 1):
    for j in range(NA):
        sc.faces.new((srows[i][j], srows[i][(j + 1) % NA], srows[i + 1][(j + 1) % NA], srows[i + 1][j]))
scarf = bm_to_object(sc, "InnerKnitCollar")
for p_ in scarf.data.polygons: p_.use_smooth = True
bpy.ops.object.select_all(action='DESELECT'); scarf.select_set(True); bpy.context.view_layer.objects.active = scarf
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
bpy.ops.mesh.normals_make_consistent(inside=False)
bpy.ops.uv.cylinder_project(direction='ALIGN_TO_OBJECT', align='POLAR_ZY', scale_to_bounds=True)
bpy.ops.object.mode_set(mode='OBJECT')
for l_ in scarf.data.uv_layers.active.data: l_.uv = (l_.uv[0] * 5.0, l_.uv[1] * 1.5)
assign_weights(scarf, np.union1d(SET_TORSO, SET_HEADNECK))
for p in coat_trim.data.polygons: p.use_smooth = True

# wool material: dark charcoal, rough, a little sheen, fine fibre bump + larger wear variation
nt = coat_mat.node_tree; N = nt.nodes; Ln = nt.links
b = N["Principled BSDF"]
b.inputs["Base Color"].default_value = (0.012, 0.0125, 0.014, 1)
b.inputs["Roughness"].default_value = 0.88
if "Sheen Weight" in b.inputs: b.inputs["Sheen Weight"].default_value = 0.06; b.inputs["Sheen Tint"].default_value = (0.5, 0.52, 0.56, 1)
tc = N.new("ShaderNodeTexCoord"); nz = N.new("ShaderNodeTexNoise"); nz.inputs["Scale"].default_value = 420; nz.inputs["Detail"].default_value = 6
nz2 = N.new("ShaderNodeTexNoise"); nz2.inputs["Scale"].default_value = 9; nz2.inputs["Detail"].default_value = 3
bump = N.new("ShaderNodeBump"); bump.inputs["Strength"].default_value = 0.25; bump.inputs["Distance"].default_value = 0.002
Ln.new(tc.outputs["Object"], nz.inputs["Vector"]); Ln.new(tc.outputs["Object"], nz2.inputs["Vector"])
Ln.new(nz.outputs["Fac"], bump.inputs["Height"]); Ln.new(bump.outputs["Normal"], b.inputs["Normal"])
mix = N.new("ShaderNodeMix"); mix.data_type = 'RGBA'; mix.blend_type = 'MULTIPLY'
mix.inputs["Factor"].default_value = 0.5
Ln.new(nz2.outputs["Fac"], mix.inputs[6]); mix.inputs[7].default_value = (0.028, 0.029, 0.031, 1)
# keep a flat base colour for exporters; the procedural variation only drives roughness
mr = N.new("ShaderNodeMapRange"); mr.inputs["To Min"].default_value = 0.78; mr.inputs["To Max"].default_value = 0.95
Ln.new(nz2.outputs["Fac"], mr.inputs["Value"]); Ln.new(mr.outputs["Result"], b.inputs["Roughness"])
N.remove(mix)

# cloth-like wrinkles + thickness + smoothing (modifier stack)
wr = bpy.data.textures.new("CoatWrinkles", 'CLOUDS'); wr.noise_scale = 0.09; wr.noise_depth = 2
dsp = coat.modifiers.new("Wrinkles", 'DISPLACE'); dsp.texture = wr; dsp.strength = 0.012; dsp.mid_level = 0.5
sol = coat.modifiers.new("Solidify", 'SOLIDIFY'); sol.thickness = 0.012; sol.offset = -1; sol.use_even_offset = False; sol.use_quality_normals = True
sub = coat.modifiers.new("Subdivision", 'SUBSURF'); sub.levels = 1; sub.render_levels = 2

# =====================================================================================
# 5. Beanie (modelled): cap fitted over the skull, slanted rim, folded cuff, knit rib normal map
# =====================================================================================
head_pts = bm_co[(group_weights(basemesh, ["head"]) > 0.5) & body_mask]
Hc = head_pts.mean(axis=0)
Eyc = (Eyl + Eyr) / 2
# rim plane: at the brows in front, lower at the back (just above the nape)
front_rim = Vector((0, Eyc[1] - 0.06, Eyc[2] + 0.045)); back_rim = Vector((0, Eyc[1] + 0.2, Eyc[2] - 0.01))
# keep the ears fully exposed: the rim must pass above the ear tops
EAR_PTS = bm_co[(group_weights(basemesh, ["ears"]) > 0.5) & body_mask]
ear_y = float(EAR_PTS[:, 1].mean()); ear_top = float(EAR_PTS[:, 2].max())
_zt = ear_top + 0.008
_zr = front_rim.z + (back_rim.z - front_rim.z) * (ear_y - front_rim.y) / (back_rim.y - front_rim.y)
if _zr < _zt:
    back_rim.z = front_rim.z + (_zt - front_rim.z) * (back_rim.y - front_rim.y) / (ear_y - front_rim.y)
print("EARS top %.3f y %.3f rim-at-ear %.3f -> back rim z %.3f" % (ear_top, ear_y, _zr, back_rim.z))
axis = Vector((0, -(front_rim.z - back_rim.z), (front_rim.y - back_rim.y) * -1)).normalized()
axis = Vector((0, (back_rim.z - front_rim.z), -(back_rim.y - front_rim.y))).normalized()
if axis.z < 0: axis = -axis
C0 = Vector((0, Hc[1] + 0.005, 0))
# centre on the rim plane under the skull centre
t_ = ((front_rim - Vector((0, C0.y, Hc[2]))).dot(axis))
C0 = Vector((0, C0.y, Hc[2])) + axis * t_
e1 = Vector((1, 0, 0)); e2 = axis.cross(e1).normalized()
env = head_pts - np.array(C0)
env_n = env / np.linalg.norm(env, axis=1, keepdims=True); env_r = np.linalg.norm(env, axis=1)
NPHI, NTH = 64, 20
phis = np.linspace(0, 2 * math.pi, NPHI, endpoint=False)
ths = np.linspace(0, math.radians(92), NTH)
RB = np.zeros((NTH, NPHI))
for i, th in enumerate(ths):
    for j, ph in enumerate(phis):
        d = axis * math.cos(th) + (e1 * math.cos(ph) + e2 * math.sin(ph)) * math.sin(th)
        cs = env_n @ np.array(d)
        sel = cs > math.cos(math.radians(9))
        RB[i, j] = env_r[sel].max() if sel.any() else np.nan
for i in range(NTH):
    row = RB[i]; m = np.isnan(row)
    if m.all(): RB[i] = RB[i - 1]
    elif m.any(): row[m] = np.nanmean(row); RB[i] = row
for _ in range(3):
    RB = np.array([smooth_circ(r, 1) for r in RB]); RB[1:-1] = (RB[:-2] + 2 * RB[1:-1] + RB[2:]) / 4
RB[0] = RB[0].mean()
bb = bmesh.new(); uv_rows = []
rows = []
CUFF = 0.035
for i, th in enumerate(ths):
    row = []
    for j, ph in enumerate(phis):
        d = axis * math.cos(th) + (e1 * math.cos(ph) + e2 * math.sin(ph)) * math.sin(th)
        slouch = 0.012 * max(0.0, math.cos(th)) ** 2   # a bit of volume on top
        r = RB[i, j] + 0.016 + slouch
        p = C0 + d * r
        row.append(bb.verts.new(p))
    rows.append(row)
# cuff: folded band, stands 6 mm proud of the cap, from the rim up CUFF metres
rim = rows[-1]
cuff_rows = []
for k, (lift, out) in enumerate([(0.0, 0.004), (0.004, 0.008), (CUFF - 0.004, 0.008), (CUFF, 0.002)]):
    row = []
    for j, ph in enumerate(phis):
        rv = rim[j].co; radial = Vector((rv - C0)); radial -= axis * radial.dot(axis); radial.normalize()
        row.append(bb.verts.new(rv + axis * lift + radial * out))
    cuff_rows.append(row)
uv = bb.loops.layers.uv.new("UVMap")
def quad(a, b_, c, d, uvs):
    f = bb.faces.new((a, b_, c, d))
    for l, u in zip(f.loops, uvs): l[uv].uv = u
    return f
for i in range(NTH - 1):
    for j in range(NPHI):
        u0, u1 = j / NPHI, (j + 1) / NPHI; v0, v1 = 1 - i / (NTH - 1) * 0.8, 1 - (i + 1) / (NTH - 1) * 0.8
        quad(rows[i][j], rows[i + 1][j], rows[i + 1][(j + 1) % NPHI], rows[i][(j + 1) % NPHI],
             [(u0 * 4, v0), (u0 * 4, v1), (u1 * 4, v1), (u1 * 4, v0)])
for k in range(3):
    for j in range(NPHI):
        u0, u1 = j / NPHI, (j + 1) / NPHI; v0, v1 = 0.2 * k / 3, 0.2 * (k + 1) / 3
        quad(cuff_rows[k][j], cuff_rows[k][(j + 1) % NPHI], cuff_rows[k + 1][(j + 1) % NPHI], cuff_rows[k + 1][j],
             [(u0 * 4, v0), (u1 * 4, v0), (u1 * 4, v1), (u0 * 4, v1)])
bmesh.ops.remove_doubles(bb, verts=rows[0], dist=1e-5)
beanie = bm_to_object(bb, "Beanie")
for p in beanie.data.polygons: p.use_smooth = True
bpy.ops.object.select_all(action='DESELECT'); beanie.select_set(True); bpy.context.view_layer.objects.active = beanie
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
bpy.ops.mesh.normals_make_consistent(inside=False); bpy.ops.object.mode_set(mode='OBJECT')

# knit normal map (vertical ribs + stitch chevrons), generated here
KW, KH = 1024, 1024
yy, xx = np.mgrid[0:KH, 0:KW].astype(np.float32)
ribs = 64
u = xx / KW * ribs; v = yy / KH * ribs * 2.2
hgt = np.abs(np.sin(math.pi * u)) ** 0.6 * 0.7 + 0.3 * np.abs(np.sin(math.pi * (v + np.abs((u % 1) - 0.5)))) ** 0.8
gx = (np.roll(hgt, -1, 1) - np.roll(hgt, 1, 1)) * 2.5; gy = (np.roll(hgt, -1, 0) - np.roll(hgt, 1, 0)) * 2.5
nrm = np.stack([-gx, -gy, np.ones_like(gx)], -1); nrm /= np.linalg.norm(nrm, axis=-1, keepdims=True)
knit = np.concatenate([nrm * 0.5 + 0.5, np.ones((KH, KW, 1), np.float32)], -1)
knit_img = np_to_image(knit, "beanie_knit_normal", os.path.join(TEX, "beanie_knit_normal.png"))
knit_img.colorspace_settings.name = 'Non-Color'
bmat = bpy.data.materials.new("BeanieKnit"); bmat.use_nodes = True
N = bmat.node_tree.nodes; Ln = bmat.node_tree.links; b = N["Principled BSDF"]
b.inputs["Base Color"].default_value = (0.034, 0.035, 0.038, 1); b.inputs["Roughness"].default_value = 0.95
if "Sheen Weight" in b.inputs: b.inputs["Sheen Weight"].default_value = 0.08
ti = N.new("ShaderNodeTexImage"); ti.image = knit_img
nm = N.new("ShaderNodeNormalMap"); nm.inputs["Strength"].default_value = 1.2
Ln.new(ti.outputs["Color"], nm.inputs["Color"]); Ln.new(nm.outputs["Normal"], b.inputs["Normal"])
beanie.data.materials.append(bmat)
smat = bmat.copy(); smat.name = "InnerKnit"
smat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.018, 0.018, 0.02, 1)
scarf.data.materials.append(smat)
ssol = scarf.modifiers.new("Solidify", 'SOLIDIFY'); ssol.thickness = 0.005; ssol.offset = -1
ssub = scarf.modifiers.new("Subdivision", 'SUBSURF'); ssub.levels = 1; ssub.render_levels = 2
bsol = beanie.modifiers.new("Solidify", 'SOLIDIFY'); bsol.thickness = 0.006; bsol.offset = -1
bsub = beanie.modifiers.new("Subdivision", 'SUBSURF'); bsub.levels = 1; bsub.render_levels = 2

# tuck the hair that would poke through the beanie (hair below the rim stays out, shoulder length)
if hair_ob:
    hco = world_verts(hair_ob)
    me = hair_ob.data
    # hair mesh is not shape-keyed, so original coords == fitted coords
    imw = hair_ob.matrix_world.inverted()
    moved = 0
    for vi, p in enumerate(hco):
        d = Vector(p) - C0
        h = d.dot(axis)
        if h < -0.004: continue
        r = d.length; dn = d.normalized()
        th = math.acos(max(-1, min(1, dn.dot(axis))))
        ph = math.atan2(dn.dot(e2), dn.dot(e1)) % (2 * math.pi)
        i = int(round(th / ths[-1] * (NTH - 1))); j = int(round(ph / (2 * math.pi) * NPHI)) % NPHI
        i = min(i, NTH - 1)
        lim = RB[i, j] + 0.008
        if r > lim:
            me.vertices[vi].co = imw @ (C0 + dn * lim); moved += 1
    me.update(); print("HAIR tucked verts", moved)
    # remove the fringe that falls over the face, lengthen the rest toward the shoulders,
    # and tuck what would cut through the raised coat collar
    hco = world_verts(hair_ob)
    bmh = bmesh.new(); bmh.from_mesh(me)
    bmh.verts.ensure_lookup_table()
    brow_z = Eyc[2] + 0.05
    kill = []
    for f in bmh.faces:
        c = sum((Vector(hco[v.index]) for v in f.verts), Vector()) / len(f.verts)
        if abs(c.x) < 0.075 and c.y < Eyc[1] + 0.045 and L[2] - 0.08 < c.z < brow_z + 0.03:
            kill.append(f)
    # short hair: clear everything that covers the ears (ears fully exposed)
    ey0, ey1 = EAR_PTS[:, 1].min() - 0.012, EAR_PTS[:, 1].max() + 0.008
    ez0, ez1 = EAR_PTS[:, 2].min() - 0.012, EAR_PTS[:, 2].max() + 0.01
    ex = np.abs(EAR_PTS[:, 0]).min() - 0.012
    ear_kill = 0
    for f in bmh.faces:
        if f in kill: continue
        c = sum((Vector(hco[v.index]) for v in f.verts), Vector()) / len(f.verts)
        if ey0 < c.y < ey1 and ez0 < c.z < ez1 and abs(c.x) > ex:
            kill.append(f); ear_kill += 1
    print("HAIR ear faces removed", ear_kill)
    bmesh.ops.delete(bmh, geom=kill, context='FACES')
    bmesh.ops.delete(bmh, geom=[v for v in bmh.verts if not v.link_faces], context='VERTS')
    z_ear = Eyc[2] - 0.02
    ctr = Vector((C[-1][0], C[-1][1], 0))
    for v in bmh.verts:
        w = hair_ob.matrix_world @ v.co
        if w.z < neck_z + C_TOP + 0.01 and w.z > neck_z - 0.1:
            d = Vector((w.x, w.y, 0)) - ctr
            a = math.atan2(d.y, d.x)
            tt = min(1.0, max(0.0, (w.z - neck_z) / C_TOP))
            lim = collar_r(a, tt) - 0.01
            if d.length > lim:
                d = d.normalized() * lim; w.x, w.y = ctr.x + d.x, ctr.y + d.y
        v.co = imw @ w
    # hair hidden inside the coat is dropped (it would only poke through the coat back)
    low = [f for f in bmh.faces if all((hair_ob.matrix_world @ v.co).z < neck_z - 0.05 for v in f.verts)]
    bmesh.ops.delete(bmh, geom=low, context='FACES')
    bmesh.ops.delete(bmh, geom=[v for v in bmh.verts if not v.link_faces], context='VERTS')
    bmh.to_mesh(me); bmh.free(); me.update()
    print("HAIR fringe faces removed", len(kill))

# =====================================================================================
# 6. Skin coat + beanie to the rig
# =====================================================================================
def skin_to_rig(ob, transfer=True, bone=None):
    ob.parent = rig
    ob.matrix_parent_inverse = rig.matrix_world.inverted()
    if bone:
        vg = ob.vertex_groups.new(name=bone); vg.add(range(len(ob.data.vertices)), 1.0, 'REPLACE')
    elif transfer:
        dt = ob.modifiers.new("WeightsFromBody", 'DATA_TRANSFER')
        dt.object = basemesh; dt.use_vert_data = True; dt.data_types_verts = {'VGROUP_WEIGHTS'}
        dt.vert_mapping = 'POLYINTERP_NEAREST'
        dt.layers_vgroup_select_src = 'ALL'; dt.layers_vgroup_select_dst = 'NAME'
        bpy.context.view_layer.objects.active = ob
        bpy.ops.object.datalayout_transfer(modifier=dt.name)
        # move to top and apply
        while ob.modifiers[0] != dt: bpy.ops.object.modifier_move_up(modifier=dt.name)
        bpy.ops.object.modifier_apply(modifier=dt.name)
        # keep only deform-bone groups
        for g in list(ob.vertex_groups):
            if g.name not in rig.data.bones: ob.vertex_groups.remove(g)
    am = ob.modifiers.new("Armature", 'ARMATURE'); am.object = rig
    bpy.context.view_layer.objects.active = ob
    while ob.modifiers[0] != am: bpy.ops.object.modifier_move_up(modifier=am.name)

bpy.ops.object.select_all(action='DESELECT')
skin_to_rig(coat, transfer=False)
skin_to_rig(coat_trim, transfer=False)
skin_to_rig(scarf, transfer=False)
skin_to_rig(beanie, bone="head")
bpy.context.view_layer.update()

# =====================================================================================
# 7. Scene: moody grey studio, cyclorama, one soft side key, cool grey-blue ambience
# =====================================================================================
dg = bpy.context.evaluated_depsgraph_get()
mn = Vector((1e9,) * 3); mx = Vector((-1e9,) * 3)
for ob in bpy.data.objects:
    if ob.type != 'MESH' or ob.hide_render: continue
    for c in ob.evaluated_get(dg).bound_box:
        w = ob.matrix_world @ Vector(c); mn = Vector(map(min, mn, w)); mx = Vector(map(max, mx, w))
height = mx.z - mn.z; center = (mn + mx) / 2
print("BOUNDS", tuple(mn), tuple(mx), "height", height)

# cyclorama: floor running into a curved back wall
cb = bmesh.new(); prof = []
for y in np.linspace(-7, 2.5, 20): prof.append((y, 0.0))
for k in range(1, 13):
    a = k / 12 * math.pi / 2; prof.append((2.5 + 2.5 * math.sin(a), 2.5 - 2.5 * math.cos(a)))
prof.append((5.0, 9.0))
cols = [[cb.verts.new((x, y, z + mn.z)) for (y, z) in prof] for x in np.linspace(-9, 9, 2)]
for k in range(len(prof) - 1):
    cb.faces.new((cols[0][k], cols[1][k], cols[1][k + 1], cols[0][k + 1]))
cyc = bm_to_object(cb, "Cyclorama")
for p in cyc.data.polygons: p.use_smooth = True
fm = bpy.data.materials.new("StudioGrey"); fm.use_nodes = True
fb = fm.node_tree.nodes["Principled BSDF"]
fb.inputs["Base Color"].default_value = (0.075, 0.083, 0.095, 1); fb.inputs["Roughness"].default_value = 0.92
cyc.data.materials.append(fm)

scene = bpy.context.scene
scene.render.resolution_x, scene.render.resolution_y = 1080, 1350
scene.render.resolution_percentage = RES_PCT

light_data = bpy.data.lights.new("KeyLight", type='AREA')
light_data.shape = 'RECTANGLE'; light_data.size = 1.6; light_data.size_y = 2.4
light_data.energy = 600; light_data.color = (0.86, 0.92, 1.0)
light = bpy.data.objects.new("KeyLight", light_data); scene.collection.objects.link(light)
ka = math.radians(-62)   # from the character's right-front side
light.location = center + Vector((3.6 * math.sin(ka), -3.6 * math.cos(ka), 1.2))
light.rotation_euler = ((center + Vector((0, 0, 0.35))) - light.location).to_track_quat('-Z', 'Y').to_euler()

world = scene.world or bpy.data.worlds.new("World"); scene.world = world
world.use_nodes = True
bg = world.node_tree.nodes["Background"]
bg.inputs["Color"].default_value = (0.05, 0.062, 0.08, 1); bg.inputs["Strength"].default_value = 0.3

scene.render.engine = 'CYCLES'; scene.cycles.device = 'CPU'
scene.cycles.samples = SAMPLES; scene.cycles.use_denoising = True
scene.cycles.max_bounces = 6
scene.view_settings.view_transform = 'AgX'
try: scene.view_settings.look = 'AgX - Medium High Contrast'
except Exception: pass
scene.view_settings.exposure = 0.0
scene.render.image_settings.file_format = 'PNG'

cam_data = bpy.data.cameras.new("Camera"); cam_data.lens = 70
cam_data.sensor_fit = 'VERTICAL'; cam_data.sensor_height = 24
cam = bpy.data.objects.new("Camera", cam_data); scene.collection.objects.link(cam); scene.camera = cam
vfov = 2 * math.atan(cam_data.sensor_height / 2 / cam_data.lens)

def place_camera(yaw_deg, frame_h, tgt, elev=0.0):
    dist = (frame_h / 2) / math.tan(vfov / 2)
    a = math.radians(yaw_deg)
    cam.location = tgt + Vector((dist * math.sin(a), -dist * math.cos(a), elev))
    cam.rotation_euler = (tgt - cam.location).to_track_quat('-Z', 'Y').to_euler()

def render(path):
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True); print("RENDERED", path)

body_tgt = Vector((center.x, center.y, mn.z + height * 0.5))
head_tgt = Vector((0, Eyc[1], Eyc[2] - 0.02))
if MODE == "preview":
    place_camera(0, height * 1.1, body_tgt, 0.05); render(os.path.join(WORK, "prev-front.png"))
    place_camera(-35, height * 1.1, body_tgt, 0.05); render(os.path.join(WORK, "prev-34.png"))
    place_camera(20, 0.42, head_tgt, 0.03); render(os.path.join(WORK, "prev-face.png"))
    place_camera(-80, 0.45, head_tgt, 0.03); render(os.path.join(WORK, "prev-side.png"))
    place_camera(150, 0.6, head_tgt - Vector((0, 0, 0.08)), 0.03); render(os.path.join(WORK, "prev-back.png"))
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(WORK, "preview.blend"))
    sys.exit(0)

place_camera(0, height * 1.1, body_tgt, 0.05); render(os.path.join(OUT, "watcher-front.png"))
place_camera(-35, height * 1.1, body_tgt, 0.05); render(os.path.join(OUT, "watcher-34.png"))
place_camera(20, 0.42, head_tgt, 0.03); render(os.path.join(WORK, "watcher-face-closeup.png"))
place_camera(0, height * 1.1, body_tgt, 0.05)

# =====================================================================================
# 8. Save packed .blend
# =====================================================================================
try: bpy.ops.file.pack_all()
except Exception as e: print("pack_all failed:", e)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "watcher-mpfb.blend"))
print("SAVED blend")

# =====================================================================================
# 9. Export copy: bake MPFB helpers, apply modifiers, make the A-pose (with relaxed hands) the rest pose
# =====================================================================================
export_root = ExportService.create_character_copy(basemesh, name_suffix="_export")
export_basemesh = ObjectService.find_object_of_type_amongst_nearest_relatives(export_root, "Basemesh")
ExportService.bake_modifiers_remove_helpers(export_basemesh, bake_masks=True, bake_subdiv=True,
                                            remove_helpers=True, also_proxy=True)
kids = [c for c in ObjectService.get_list_of_children(export_root) if c.type == 'MESH']
# copy pose to the export rig
for pb in rig.pose.bones:
    export_root.pose.bones[pb.name].matrix_basis = pb.matrix_basis.copy()
bpy.context.view_layer.update()
for ob in kids:
    bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active = ob
    if ob.data.shape_keys:
        bpy.ops.object.shape_key_remove(all=True, apply_mix=True)
    for m in list(ob.modifiers):
        try:
            bpy.ops.object.modifier_apply(modifier=m.name)
        except Exception as e:
            print("could not apply", ob.name, m.name, e); ob.modifiers.remove(m)
bpy.ops.object.select_all(action='DESELECT')
export_root.select_set(True); bpy.context.view_layer.objects.active = export_root
bpy.ops.object.mode_set(mode='POSE'); bpy.ops.pose.select_all(action='SELECT')
bpy.ops.pose.armature_apply(selected=False); bpy.ops.object.mode_set(mode='OBJECT')
for ob in kids:
    am = ob.modifiers.new("Armature", 'ARMATURE'); am.object = export_root
bpy.ops.object.select_all(action='DESELECT')
export_root.select_set(True)
for ch in kids: ch.select_set(True)
bpy.context.view_layer.objects.active = export_root
bpy.ops.export_scene.fbx(filepath=os.path.join(OUT, "watcher-mpfb.fbx"), use_selection=True,
                         add_leaf_bones=False, bake_anim=False, path_mode='COPY', embed_textures=True)
print("EXPORTED fbx")
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, "watcher-mpfb.glb"), export_format='GLB',
                          use_selection=True, export_apply=True, export_animations=False)
print("EXPORTED glb")
