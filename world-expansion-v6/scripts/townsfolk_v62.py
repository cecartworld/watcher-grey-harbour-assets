"""v6.2 follow-up (2 Oct PT): same as v6.1 plus a stronger WomanBonnet shawl ride + open front, and an Idle/Talk arm search for
GirlPinafore (hands sinking into the apron). Built from townsfolk_v61.py.
v6.1 townsfolk clipping pass (Watcher fix 4) on the v6 sources (work/src_v6/<Name>.blend; v6 GLBs kept in work/src_v6/):
  ride(outer, base, gap): an outer garment that lies on another one is made to ride it: each outer vertex gets the skin weights of
      the nearest point of the base surface (barycentric over that triangle, bind pose) and is pushed out to at least `gap` above it.
      Linear blend skinning is linear in the weights, so the two layers then deform together and keep the gap in every pose.
      Girl: Apron rides the Skirt. Woman: Shawl rides the Bodice. Gentleman: Coat skirt band + CoatTails ride the Trousers (where close).
  hem(skirt, lift, flare): raises a floor-length hem and flares the bottom band so the boots stay inside while stepping.
  open_front(shawl): removes the shawl faces where the clasped hands sit (an open-front shawl, as it is worn).
  carve(garment, hands): pushes garment vertices that the hands reach inward (the body under them was removed in v6).
Measured with scripts/clip_probe_v61.py (radial-ray layered test) over Walk/Idle/Talk, before and after.
blender -b work/src_v6/<Name>.blend -t 2 --factory-startup -P scripts/townsfolk_v61.py -- <Name> <V6 dir> [export=1]"""
import bpy, sys, os, json, math, bmesh
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from mathutils.geometry import barycentric_transform, intersect_point_tri
a = sys.argv[sys.argv.index('--') + 1:]; NAME, ROOT = a[0], a[1]; OPT = dict(x.split('=') for x in a[2:])
sys.path.insert(0, os.path.join(ROOT, 'scripts')); import clip_probe_v61 as CP
sc = bpy.context.scene; rig = [o for o in bpy.data.objects if o.type == 'ARMATURE'][0]
def O(n): return bpy.data.objects.get(NAME + '_' + n)
CLIPS = ('Walk', 'Idle', 'Talk')
def summary(r):
    out = {}
    for k, v in r.items():
        out[k] = dict(sum=v['sum'], max=v['max'], frames_poking=v['frames_poking'], frames=v['frames'], depth=v['depth'])
    return out
before = summary(CP.run(NAME, CLIPS))
rig.data.pose_position = 'REST'; bpy.context.view_layer.update()
def wsnap(o):
    mw = o.matrix_world; return [mw @ v.co for v in o.data.vertices]
def tris_of(o):
    me = o.data; me.calc_loop_triangles(); return [tuple(t.vertices) for t in me.loop_triangles]
def weights(o, i):
    return {o.vertex_groups[g.group].name: g.weight for g in o.data.vertices[i].groups}
def ride(outer, base, gap, band=None, maxd=0.10, falloff=0.05, push=True):
    """band(world_co) -> 0..1 (how much of the ride to apply); maxd: only vertices within maxd of the base; falloff blend zone"""
    bw = wsnap(base); bt = tris_of(base); bvh = BVHTree.FromPolygons(bw, bt)
    ow = wsnap(outer); omi = outer.matrix_world.inverted(); new_w = []; moved = 0
    for i, p in enumerate(ow):
        loc, nrm, ti, d = bvh.find_nearest(p, maxd)
        own = weights(outer, i)
        if loc is None: new_w.append(own); continue
        t = 1.0 if d <= maxd - falloff else max(0.0, (maxd - d) / falloff)
        if band: t *= band(p)
        if t <= 0: new_w.append(own); continue
        tri = bt[ti]; A, B, C = (bw[j] for j in tri)
        # barycentric weights of loc in the triangle
        v0, v1, v2 = B - A, C - A, loc - A; d00, d01, d11 = v0.dot(v0), v0.dot(v1), v1.dot(v1); d20, d21 = v2.dot(v0), v2.dot(v1)
        den = d00 * d11 - d01 * d01 or 1e-12; bv = (d11 * d20 - d01 * d21) / den; bw_ = (d00 * d21 - d01 * d20) / den; bu = 1 - bv - bw_
        acc = {}
        for j, f in zip(tri, (bu, bv, bw_)):
            for k, x in weights(base, j).items(): acc[k] = acc.get(k, 0.0) + x * max(0.0, f)
        s = sum(acc.values()) or 1.0; acc = {k: x / s for k, x in acc.items()}
        new_w.append({k: acc.get(k, 0.0) * t + own.get(k, 0.0) * (1 - t) for k in set(acc) | set(own)})
        if push:
            sd = (p - loc).dot(nrm)
            if sd < gap * t:
                q = p + nrm * (gap * t - sd); outer.data.vertices[i].co = omi @ q; moved += 1
    for g in list(outer.vertex_groups): outer.vertex_groups.remove(g)
    for i, gw in enumerate(new_w):
        for k, x in gw.items():
            if x < 0.004: continue
            vg = outer.vertex_groups.get(k) or outer.vertex_groups.new(name=k); vg.add([i], x, 'REPLACE')
    outer.data.update(); return moved
def radial(o, fn):
    """fn(world co, rel xy from pelvis axis) -> new world co"""
    pel = rig.matrix_world @ rig.data.bones['pelvis'].head_local; mw = o.matrix_world; mi = mw.inverted()
    for v in o.data.vertices:
        p = mw @ v.co; v.co = mi @ fn(p, Vector((p.x - pel.x, p.y - pel.y)))
    o.data.update()
def hem(o, lift, flare, band_h=0.30):
    zs = [(o.matrix_world @ v.co).z for v in o.data.vertices]; z0 = min(zs)
    def fn(p, r):
        h = max(0.0, min(1.0, 1 - (p.z - z0) / band_h))          # 1 at the hem, 0 at band_h above it
        s = 1 + flare * h ** 2
        return Vector((p.x - r.x + r.x * s, p.y - r.y + r.y * s, p.z + lift * h ** 1.5))
    radial(o, fn)
def delete_faces(o, pred):
    mw = o.matrix_world; bm = bmesh.new(); bm.from_mesh(o.data)
    kill = [f for f in bm.faces if pred(mw @ f.calc_center_median())]
    bmesh.ops.delete(bm, geom=kill, context='FACES'); bm.to_mesh(o.data); bm.free(); o.data.update(); return len(kill)
def arm_abduct(deg):
    """rotate upperarm_l/r outward by `deg` in their rest frames in every clip of this character (hands clear the coat tails)"""
    from mathutils import Quaternion
    rig.data.pose_position = 'REST'; bpy.context.view_layer.update(); out = {}
    for side, sx in (('l', 1), ('r', -1)):
        bn = 'upperarm_' + side; pb = rig.pose.bones[bn]; best = None
        hand0 = (rig.matrix_world @ rig.data.bones['hand_' + side].head_local)
        for ax in ((1, 0, 0), (0, 0, 1)):
            for sg in (1, -1):
                q = Quaternion(Vector(ax), math.radians(deg) * sg)
                # hand position after rotating the upper arm about its head by q (rest frame of the bone)
                B = rig.data.bones[bn]; R = (rig.matrix_world.to_3x3() @ B.matrix_local.to_3x3())
                h = rig.matrix_world @ B.head_local; v = hand0 - h; v2 = R @ (q.to_matrix() @ (R.inverted() @ v)); dx = (h + v2 - hand0)
                score = dx.x * sx - abs(dx.y) * 0.5
                if best is None or score > best[0]: best = (score, q, dx)
        out[bn] = best[1]
    rig.data.pose_position = 'POSE'
    n = 0
    for act in bpy.data.actions:
        if not act.name.startswith(NAME): continue
        for bn, qo in out.items():
            fc = [act.fcurves.find('pose.bones["%s"].rotation_quaternion' % bn, index=i) for i in range(4)]
            if any(f is None for f in fc): continue
            for k in range(len(fc[0].keyframe_points)):
                from mathutils import Quaternion as Q
                q = Q([fc[i].keyframe_points[k].co[1] for i in range(4)]); qn = qo @ q
                for i in range(4): fc[i].keyframe_points[k].co[1] = qn[i]; fc[i].keyframe_points[k].handle_left[1] = qn[i]; fc[i].keyframe_points[k].handle_right[1] = qn[i]
            for f in fc: f.update()
            n += 1
    return 'upper arms abducted %.1f deg in %d bone tracks (hand moves %s cm)' % (deg, n, [round(v.x * 100, 1) for v in [best[2]]])
SKIP_WALK = NAME == 'GirlPinafore'      # v6.2: the Girl's arm offset is for the standing clips only (her walk did not clip)
def arm_apply(bn, q):
    from mathutils import Quaternion as Q
    for act in bpy.data.actions:
        if not act.name.startswith(NAME): continue
        if SKIP_WALK and 'Walk' in act.name: continue
        fc = [act.fcurves.find('pose.bones["%s"].rotation_quaternion' % bn, index=i) for i in range(4)]
        if any(f is None for f in fc): continue
        for k in range(len(fc[0].keyframe_points)):
            qq = Q([fc[i].keyframe_points[k].co[1] for i in range(4)]); qn = q @ qq
            for i in range(4):
                kp = fc[i].keyframe_points[k]; kp.co[1] = qn[i]; kp.handle_left[1] = qn[i]; kp.handle_right[1] = qn[i]
        for f in fc: f.update()
def arm_search(garments, mags=(3.0, 6.0), clips=('Walk', 'Idle')):
    """small per-arm rotation offsets (rest frame of upperarm_l/r) chosen to minimise hands-inside-garment over Walk + Idle"""
    from mathutils import Quaternion
    def score():
        rig.data.pose_position = 'POSE'; bpy.context.view_layer.update()
        r = CP.run(NAME, clips, step=3, pairs=[('HANDS', g, 'out') for g in garments])
        rig.data.pose_position = 'REST'; bpy.context.view_layer.update()
        return sum(v['sum'] for v in r.values())
    base = score(); log = {'base': base}
    for side in ('l', 'r'):
        bn = 'upperarm_' + side; best = (base, None)
        for ax in ((1, 0, 0), (0, 0, 1), (0, 1, 0)):
            for sg in (1, -1):
                for m in mags:
                    q = Quaternion(Vector(ax), math.radians(m) * sg); arm_apply(bn, q); sc_ = score(); arm_apply(bn, q.inverted())
                    if sc_ < best[0] * 0.97: best = (sc_, (ax, sg * m))
        if best[1]:
            ax, d = best[1]; arm_apply(bn, Quaternion(Vector(ax), math.radians(d))); base = best[0]
        log[bn] = dict(offset_axis=best[1][0] if best[1] else None, deg=best[1][1] if best[1] else 0, score=best[0])
    return log
changes = {}
# (0) undo v6's regression: v6 (b2) re-skinned the upper garments from the 4 nearest body vertices; that doubled the stretched
#     'spike' edges in walk/idle/talk on every character (edge-stretch probe, scripts/stretch_probe_v61.py). Restore v5's own
#     skin weights on those garments (same vertex order; v6's geometry changes - flare, 4 mm inflate - are kept).
V5SRC = '/workspace/watcher-grey-harbour/world-expansion-v5-townsfolk/work/src/%s.blend' % NAME
UPPER = [o for o in rig.children if o.type == 'MESH' and any(k in o.name for k in ('Coat', 'Jersey', 'Bodice', 'Collar', 'Shawl', 'Waistcoat'))
         and not any(k in o.name for k in ('CoatSkirt', 'CoatTails'))]
with bpy.data.libraries.load(V5SRC, link=False) as (src, dst):
    dst.meshes = [m for m in src.meshes if any(m == u.data.name or m.startswith(u.name) for u in UPPER)]
v5me = {m.name: m for m in dst.meshes if m}
with bpy.data.libraries.load(V5SRC, link=False) as (src, dst):
    dst.objects = [n for n in src.objects if n in [u.name for u in UPPER]]
for o5 in dst.objects:
    if o5 is None: continue
    o6 = bpy.data.objects[o5.name.split('.')[0]] if o5.name.split('.')[0] in bpy.data.objects else None
    o6 = next((u for u in UPPER if o5.name.startswith(u.name) and u is not o5), None)
    if o6 is None or len(o5.data.vertices) != len(o6.data.vertices): print('SKIP restore', o5.name); continue
    for g in list(o6.vertex_groups): o6.vertex_groups.remove(g)
    names = {g.index: g.name for g in o5.vertex_groups}
    for v in o5.data.vertices:
        for g in v.groups:
            vg = o6.vertex_groups.get(names[g.group]) or o6.vertex_groups.new(name=names[g.group]); vg.add([v.index], g.weight, 'REPLACE')
    changes[o6.name.replace(NAME + '_', '')] = 'v5 skin weights restored (v6 body re-skin reverted)'
    bpy.data.objects.remove(o5, do_unlink=True)
for m in list(bpy.data.meshes):
    if m.users == 0: bpy.data.meshes.remove(m)
if NAME == 'GirlPinafore':
    changes['Apron'] = 'rides Skirt, gap 1.2 cm: moved %d verts' % ride(O('Apron'), O('Skirt'), 0.012, maxd=0.12)
    hem(O('Skirt'), 0.025, 0.10); changes['Skirt'] = 'hem lifted 2.5 cm, bottom band flared 10 %'
    changes['Apron'] += '; re-ride after hem: %d' % ride(O('Apron'), O('Skirt'), 0.012, maxd=0.12)
    changes['arms_v62'] = arm_search(('Apron', 'Skirt'), mags=(5.0, 10.0, 15.0), clips=('Idle', 'Talk'))
elif NAME == 'WomanBonnet':
    hem(O('Skirt'), 0.05, 0.20); changes['Skirt'] = 'hem lifted 5 cm, bottom band flared 20 %'
    changes['Shawl'] = 'v6.2: rides Bodice everywhere within 30 cm (no falloff band), gap 1.6 cm: moved %d verts' % ride(O('Shawl'), O('Bodice'), 0.016, maxd=0.30, falloff=0.02)
    # open front where the clasped hands sit (in front of the body, between the hands' rest height +/- 12 cm)
    # hands are clasped in front in every clip at z 1.00..1.06, y -0.15, x -0.03..0.06 (measured, posed; front = -Y)
    def front_low(c):
        return 0.93 < c.z < 1.13 and c.y < -0.09 and -0.12 < c.x < 0.15
    changes['Shawl'] += '; open front at the hands: %d faces removed' % delete_faces(O('Shawl'), front_low)
    # the bodice under the shawl is never seen; its stretched 'spike' edges were what poked through. Remove the bodice faces whose
    # every corner is covered by the shawl (radial ray from the spine axis hits the shawl within 7 cm), bind pose.
    sh = O('Shawl'); bw = wsnap(sh); bvh = BVHTree.FromPolygons(bw, tris_of(sh)); bo = O('Bodice'); bmw = bo.matrix_world
    sp = rig.matrix_world @ rig.data.bones['spine_02'].head_local
    def covered(p):
        d = Vector((p.x - sp.x, p.y - sp.y, 0.0))
        if d.length < 1e-4: return False
        d.normalize(); h = bvh.ray_cast(p, d, 0.07)
        return h[0] is not None
    cov = [covered(bmw @ v.co) for v in bo.data.vertices]
    bm = bmesh.new(); bm.from_mesh(bo.data); bm.verts.ensure_lookup_table()
    kill = [f for f in bm.faces if all(cov[v.index] for v in f.verts)]
    bmesh.ops.delete(bm, geom=kill, context='FACES'); bm.to_mesh(bo.data); bm.free(); bo.data.update()
    changes['Bodice'] = changes.get('Bodice', '') + '; v6.2: %d bodice faces hidden under the shawl removed' % len(kill)
elif NAME == 'GentlemanTopHat':
    hipz = (rig.matrix_world @ rig.data.bones['thigh_l'].head_local).z
    band = lambda p: max(0.0, min(1.0, (hipz + 0.06 - p.z) / 0.08))     # below the hips only
    # the tails' front panels ran through the trousers with a stair-stepped cut edge: make it a proper cut-away tail coat
    # (keep the back and sides, +/-105 deg from the back, whole vertical columns, so the front edges are clean verticals)
    pel = rig.matrix_world @ rig.data.bones['pelvis'].head_local
    def front(c):
        d = Vector((c.x - pel.x, c.y - pel.y)); return d.length > 1e-4 and math.degrees(d.angle(Vector((0, 1)))) > 105
    changes['CoatTails'] = 'cut-away front: %d front-panel faces removed' % delete_faces(O('CoatTails'), front)
    changes['CoatTails'] += '; rides Trousers where within 12 cm, gap 1.5 cm: moved %d' % ride(O('CoatTails'), O('Trousers'), 0.015, maxd=0.12, falloff=0.06)
    changes['arms'] = arm_search(('CoatTails', 'Coat'))
rig.data.pose_position = 'POSE'; bpy.context.view_layer.update()
after = summary(CP.run(NAME, CLIPS))
print('V61', NAME, json.dumps(dict(changes=changes)))
for k in before: print('  %-34s %5d -> %5d  (max %3d -> %3d, depth %.3f -> %.3f)' % (k, before[k]['sum'], after[k]['sum'], before[k]['max'], after[k]['max'], before[k]['depth'], after[k]['depth']))
if OPT.get('save'):
    bpy.ops.wm.save_as_mainfile(filepath=OPT['save'], compress=False)
if OPT.get('export') == '1':
    ad = rig.animation_data; ad.action = None
    walk = [t for t in ad.nla_tracks if t.name == NAME + '_Walk'][0]
    for t in ad.nla_tracks: t.mute = t is not walk
    for s_ in bpy.context.selected_objects: s_.select_set(False)
    rig.select_set(True)
    for o in rig.children: o.select_set(True)
    bpy.context.view_layer.objects.active = rig
    OUT = os.path.join(ROOT, 'townsfolk', NAME + '.glb')
    bpy.ops.export_scene.gltf(filepath=OUT, export_format='GLB', use_selection=True, export_animations=True, export_animation_mode='NLA_TRACKS',
                              export_force_sampling=True, export_def_bones=False, export_optimize_animation_size=True, export_extras=True, export_yup=True)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(ROOT, 'work', 'src', NAME + '.blend'), compress=True)
    def tc(o): o.data.calc_loop_triangles(); return len(o.data.loop_triangles)
    rep = dict(name=NAME, tris=sum(tc(o) for o in rig.children if o.type == 'MESH'), changes=changes, probe_before=before, probe_after=after)
    json.dump(rep, open(os.path.join(ROOT, 'work', 'src', NAME + '_v61.json'), 'w'), indent=1)
    print('EXPORTED', OUT, rep['tris'])
