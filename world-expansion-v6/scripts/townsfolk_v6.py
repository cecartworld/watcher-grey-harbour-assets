"""v6 townsfolk pass on the v5 character source blends (v5 files untouched; output V6/work/src/<Name>.blend + V6/townsfolk/<Name>.glb):
 1. clipping: (a) skirts flare into the 1840s bell shape (radius x(1 + k*h^1.6) from hip to hem, k = 0.24 skirts,
    0.12 coat skirts, 0.08 tail coats; aprons/pinafores that ride on a skirt get the same flare), the DockWorker's apron hem
    is pushed 3.5 cm forward; (b) every cloth shell is inflated 4 mm (coats/jerseys/bodices) along its rest normals.
    Measured before/after over the whole walk cycle with v5's tube/panel metric (legs through skirts) and a BVH metric
    (body + leg vertices outside the nearest cloth surface, within that cloth's height band).
 2. palette: look_v6.char_colour() (readable mid-tone costumes as in the references; skin/eyes/hair unchanged).
blender -b V5/work/src/<Name>.blend -t 2 --factory-startup -P scripts/townsfolk_v6.py -- <Name> <V6 dir>"""
import bpy, sys, os, json, math
from mathutils import Vector
from mathutils.bvhtree import BVHTree
a = sys.argv[sys.argv.index('--') + 1:]; NAME, ROOT = a[0], a[1]
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
sys.path.insert(0, '/workspace/watcher-grey-harbour/world-expansion-v5-townsfolk/scripts')
import tf_lib as T, look_v6 as LK
sc = bpy.context.scene
rig = [o for o in bpy.data.objects if o.type == 'ARMATURE'][0]
meshes = [o for o in bpy.data.objects if o.type == 'MESH' and o.parent == rig]
def M(n): return bpy.data.objects.get(NAME + '_' + n)
TUBES = [o for o in (M('Skirt'), M('CoatSkirt'), M('CoatTails')) if o]
PANELS = [o for o in (M('Apron'),) if o]
LEGS = [o for o in (M('Trousers'), M('Boots'), M('Breeches'), M('Stockings')) if o]
BODY = M('Body')
CLOTH = [o for o in meshes if o not in LEGS + [BODY] and not any(k in o.name for k in ('Eyes', 'Hair', 'Beard', 'Boots', 'Pipe', 'Cane', 'Sack', 'CapPeak'))]
ad = rig.animation_data
walk = [t for t in ad.nla_tracks if t.name == NAME + '_Walk'][0]
WACT = walk.strips[0].action
NW = int(round(WACT.frame_range[1] - WACT.frame_range[0])); F0 = int(round(WACT.frame_range[0])) + 1; WF = range(F0, F0 + NW)
def use_walk_action():           # metrics as in v5: the walk action assigned directly, NLA muted
    for t in ad.nla_tracks: t.mute = True
    ad.action = WACT
    if hasattr(ad, 'action_slot') and WACT.slots: ad.action_slot = WACT.slots[0]
use_walk_action()
legs_for = LEGS + ([M('Skirt')] if NAME == 'GirlPinafore' and M('Skirt') else [])
def tube_metric():
    r = {}
    if TUBES: r['tube'] = T.clip_metric(sc, rig, TUBES, [], LEGS, WF)
    if PANELS: r['panel'] = T.clip_metric(sc, rig, [], PANELS, legs_for, WF)
    return r
INNER = ([BODY] if BODY else []) + LEGS
def _snap(dg):
    out = {}
    for o in CLOTH + INNER:
        e = o.evaluated_get(dg); me = e.to_mesh(); mw = o.matrix_world
        out[o.name] = ([mw @ v.co for v in me.vertices], [tuple(p.vertices) for p in me.polygons]); e.to_mesh_clear()
    return out
def covered_set():
    """rest pose: inner (body/leg) vertices lying just UNDER a cloth shell (within 3 cm, on the inner side)"""
    rig.data.pose_position = 'REST'; sc.frame_set(F0); S = _snap(bpy.context.evaluated_depsgraph_get()); cov = []
    for c in CLOTH:
        vs, fs = S[c.name]; bvh = BVHTree.FromPolygons(vs, fs)
        for o in INNER:
            for i, w in enumerate(S[o.name][0]):
                loc, nrm, idx, d = bvh.find_nearest(w, 0.03)
                if loc is not None and (w - loc).dot(nrm) < -0.0005: cov.append((c.name, o.name, i, idx))
    rig.data.pose_position = 'POSE'; return cov
def bvh_metric(frames, cov, tol=0.004):
    """covered body/leg vertices that come OUT through their cloth during the walk (signed distance to the cloth > 4 mm)"""
    tot = 0; worst = 0; dmax = 0.0; fp = 0; n = 0; by = {}
    for f in frames:
        sc.frame_set(f); S = _snap(bpy.context.evaluated_depsgraph_get()); cnt = 0; n += 1
        trees = {c.name: BVHTree.FromPolygons(*S[c.name]) for c in CLOTH}
        for cn, on, i, _ in cov:
            w = S[on][0][i]; loc, nrm, idx, d = trees[cn].find_nearest(w, 0.08)
            if loc is None: continue
            s = (w - loc).dot(nrm)
            if s > tol:
                cnt += 1; dmax = max(dmax, s); kk = cn.replace(NAME + '_', '') + '<' + on.replace(NAME + '_', ''); by[kk] = by.get(kk, 0) + 1
                ob_ = bpy.data.objects[on]; gs = ob_.data.vertices[i].groups
                gs = [g for g in gs if ob_.vertex_groups[g.group].name in rig.data.bones]
                if gs:
                    gm = max(gs, key=lambda g: g.weight); bn = ob_.vertex_groups[gm.group].name
                    by['@' + bn] = by.get('@' + bn, 0) + 1
        tot += cnt; worst = max(worst, cnt); fp += 1 if cnt else 0
    return dict(frames=n, covered_vertices=len(cov), frames_poking=fp, sum_count=tot, max_count=worst, max_depth=round(dmax, 4), by_pair=by)
SAMPLE = range(F0, F0 + NW, 2)
COV = covered_set(); COV_ALL = list(COV)
before = dict(tube=tube_metric(), bvh=bvh_metric(SAMPLE, COV))
print('BEFORE', NAME, json.dumps(before))
# ---- geometry fixes in rest space (mesh local coords; the rig rest pose is the bind pose)
pel = rig.data.bones['pelvis'].head_local; hip_z = rig.data.bones['thigh_l'].head_local.z
def edit_co(o, fn):
    """apply fn(local co) -> new co to the base mesh and to every shape key by the same delta"""
    me = o.data
    keys = me.shape_keys.key_blocks if me.shape_keys else None
    for i, v in enumerate(me.vertices):
        n = fn(v.co.copy(), v.normal.copy()); d = n - v.co
        v.co = n
        if keys:
            for kb in keys: kb.data[i].co += d
    me.update()
def to_local(o, p): return o.matrix_parent_inverse.inverted() @ p if o.parent_type == 'OBJECT' else p
FLARE = {'Skirt': 0.24, 'CoatSkirt': 0.12, 'CoatTails': 0.08}
changes = {}
for o in TUBES + ([M('Apron')] if NAME == 'GirlPinafore' and M('Apron') else []):
    key = o.name[len(NAME) + 1:]; k = FLARE.get(key, 0.24 if key == 'Apron' else 0.1)
    mwi = o.matrix_world.inverted() @ rig.matrix_world
    c = mwi @ pel; hz = (mwi @ Vector((0, 0, hip_z))).z
    zmin = min(v.co.z for v in o.data.vertices)
    def fl(co, nrm, c=c, hz=hz, zmin=zmin, k=k):
        h = max(0.0, min(1.0, (hz - co.z) / max(0.05, hz - zmin)))
        s = 1.0 + k * h ** 1.6
        return Vector((c.x + (co.x - c.x) * s, c.y + (co.y - c.y) * s, co.z))
    edit_co(o, fl); changes[o.name] = 'flare k=%.2f' % k
if NAME == 'DockWorker' and M('Apron'):
    o = M('Apron'); zmin = min(v.co.z for v in o.data.vertices); zmax = max(v.co.z for v in o.data.vertices)
    edit_co(o, lambda co, n: co + Vector((0, -0.035 * max(0.0, min(1.0, (zmax - 0.25 - co.z) / max(0.05, zmax - 0.25 - zmin))) ** 1.2, 0)))
    changes[o.name] = 'hem pushed 3.5 cm forward'
for o in CLOTH:
    edit_co(o, lambda co, n: co + n * 0.004); changes[o.name] = changes.get(o.name, '') + ' +4mm inflate'
# (b2) upper garments follow the body exactly: their skin weights are replaced by the body's, interpolated from the
# 4 nearest body vertices (bind pose, inverse-distance). Tubes (skirts / coat skirts / tails) keep v5's tuned tube weights.
from mathutils.kdtree import KDTree
UPPER = [o for o in CLOTH if any(k in o.name for k in ('Coat', 'Jersey', 'Bodice', 'Collar', 'Shawl', 'Waistcoat'))
         and not any(k in o.name for k in ('CoatSkirt', 'CoatTails'))]
if BODY and UPPER:
    bw = BODY.matrix_world; bv = BODY.data.vertices; kd = KDTree(len(bv))
    for i, v in enumerate(bv): kd.insert(bw @ v.co, i)
    kd.balance(); gname = {g.index: g.name for g in BODY.vertex_groups}
    for o in UPPER:
        ow = o.matrix_world; new = []; ogn = {g.index: g.name for g in o.vertex_groups}
        HZW = (rig.matrix_world @ Vector((0, 0, hip_z))).z
        lv = [(L_.matrix_world @ q.co) for L_ in LEGS if not any(k in L_.name for k in ('Boots',)) for q in L_.data.vertices]
        kdl = None
        if lv:
            kdl = KDTree(len(lv))
            for ii, q in enumerate(lv): kdl.insert(q, ii)
            kdl.balance()
        for v in o.data.vertices:
            acc = {}; tw = 0.0
            for (co, j, d) in kd.find_n(ow @ v.co, 4):
                w_ = 1.0 / max(d, 0.002); tw += w_
                for g in bv[j].groups:
                    if g.weight > 0.001: acc[gname[g.group]] = acc.get(gname[g.group], 0.0) + g.weight * w_
            bwts = {k: x / tw for k, x in acc.items()}
            # only from the waist up: below the hips the coat keeps its own (v5) weights, blended over 10 cm
            t_ = max(0.0, min(1.0, ((ow @ v.co).z - (HZW + 0.05)) / 0.10))
            if kdl is not None:                     # and never where the garment overlaps trousers / breeches
                _, _, dl = kdl.find(ow @ v.co); t_ = min(t_, max(0.0, min(1.0, (dl - 0.05) / 0.05)))
            own = {ogn[g.group]: g.weight for g in v.groups}
            keys = set(bwts) | set(own)
            new.append({k: bwts.get(k, 0.0) * t_ + own.get(k, 0.0) * (1 - t_) for k in keys})
        for g in list(o.vertex_groups): o.vertex_groups.remove(g)
        for i, gw in enumerate(new):
            for k, x in gw.items():
                if x < 0.005: continue
                vg = o.vertex_groups.get(k) or o.vertex_groups.new(name=k); vg.add([i], x, 'REPLACE')
        changes[o.name] = changes.get(o.name, '') + ' skin weights from body'
# (c) hidden-surface removal: body faces whose every vertex lies >= 2 mm UNDER a garment in the bind pose can never be
# seen, but they are what pokes through coats/bodices at the shoulders, hips and elbows in motion: delete them.
import bmesh
if BODY:
    rig.data.pose_position = 'REST'; sc.frame_set(F0); dg = bpy.context.evaluated_depsgraph_get()
    S = _snap(dg); hid = set(); bmw = BODY.matrix_world
    for c in CLOTH + LEGS:
        vs, fs = S[c.name]; bvh = BVHTree.FromPolygons(vs, fs)
        for i, w in enumerate(S[BODY.name][0]):
            loc, nrm, idx, d = bvh.find_nearest(w, 0.025)
            if loc is not None and (w - loc).dot(nrm) < -0.002: hid.add(i)
    rig.data.pose_position = 'POSE'
    bm = bmesh.new(); bm.from_mesh(BODY.data); bm.verts.ensure_lookup_table()
    kill = [f for f in bm.faces if all(v.index in hid for v in f.verts)]
    nf0 = len(bm.faces); bmesh.ops.delete(bm, geom=kill, context='FACES_ONLY')
    loose = [v for v in bm.verts if not v.link_faces]; bmesh.ops.delete(bm, geom=loose, context='VERTS')
    bm.to_mesh(BODY.data); bm.free(); BODY.data.update()
    changes[BODY.name] = 'hidden body faces removed under garments: %d of %d' % (len(kill), nf0)
# ---- palette
pal = {}
for m in bpy.data.materials:
    b = LK._bsdf(m)
    if b is None or not m.name.startswith(NAME + '_') or b.inputs['Base Color'].is_linked: continue
    # matte, flat-filled cloth as in the references (no plastic sheen): specular halved, roughness >= 0.8
    b.inputs['Specular IOR Level'].default_value *= 0.5; b.inputs['Roughness'].default_value = max(0.8, b.inputs['Roughness'].default_value)
    c0 = tuple(b.inputs['Base Color'].default_value[:3]); c1 = LK.char_colour(m.name, c0)
    b.inputs['Base Color'].default_value = (*c1, 1.0); pal[m.name] = [[round(x, 3) for x in c0], [round(x, 3) for x in c1]]
COV2 = covered_set()
BN = BODY.name if BODY else ''
COV_A = [c for c in COV_ALL if c[1] != BN] + [c for c in COV2 if c[1] == BN]   # same non-body vertex set as before; body re-measured (re-indexed)
after = dict(tube=tube_metric(), bvh=bvh_metric(SAMPLE, COV_A))
print('AFTER', NAME, json.dumps(after))
def tris(o): o.data.calc_loop_triangles(); return len(o.data.loop_triangles)
TOT = sum(tris(o) for o in meshes)
# ---- export (same options as v5) and save
ad.action = None
for t in ad.nla_tracks: t.mute = t is not walk
for s_ in bpy.context.selected_objects: s_.select_set(False)
rig.select_set(True)
for o in rig.children: o.select_set(True)
bpy.context.view_layer.objects.active = rig
OUT_GLB = os.path.join(ROOT, 'townsfolk', NAME + '.glb')
bpy.ops.export_scene.gltf(filepath=OUT_GLB, export_format='GLB', use_selection=True, export_animations=True,
                          export_animation_mode='NLA_TRACKS', export_force_sampling=True, export_def_bones=False,
                          export_optimize_animation_size=True, export_extras=True, export_yup=True)
os.makedirs(os.path.join(ROOT, 'work', 'src'), exist_ok=True)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(ROOT, 'work', 'src', NAME + '.blend'), compress=True)
rep = dict(name=NAME, tris=TOT, walk_frames=NW, changes=changes, palette=pal, clipping_before=before, clipping_after=after)
json.dump(rep, open(os.path.join(ROOT, 'work', 'src', NAME + '_v6.json'), 'w'), indent=1)
print('EXPORTED', OUT_GLB, 'tris', TOT)
