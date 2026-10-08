"""Grey Harbour v6: distant humpback whale (run headless in Blender 4.5, factory startup).
~14 m long, faces Blender +Y (= Godot -Z), origin = water surface level at the whale's mid-body.
Clips (24 fps): Surface (back-arch roll, with forward root motion), Blow (spout), FlukeDive, Breach.
The spout is a crossed-card plume skinned to the 'spout' bone (scaled ~0 when not blowing) - a particle system can be
emitted from that bone instead. Outputs: whale/whale_v6.glb, work/whale/whale_v6.blend, work/whale/whale_v6.json"""
import bpy, bmesh, math, json, os
from mathutils import Vector, Matrix, Quaternion, Euler
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
R = math.radians
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
def mat(name, col, rough=0.8, spec=0.25, alpha=1.0):
    m = bpy.data.materials.new(name); m.use_nodes = True
    b = m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = (*col, 1); b.inputs['Roughness'].default_value = rough
    b.inputs['Specular IOR Level'].default_value = spec
    if alpha < 1.0:
        b.inputs['Alpha'].default_value = alpha; m.blend_method = 'BLEND' if hasattr(m, 'blend_method') else None
        try: m.surface_render_method = 'BLENDED'
        except Exception: pass
    m.diffuse_color = (*col, alpha); return m
# palette: references draw the sea creatures as dark slate with near-black ink; pale grey belly / fin undersides
M = dict(back=mat('GH_V6Whale_Back', (0.035, 0.04, 0.05)), belly=mat('GH_V6Whale_Belly', (0.36, 0.37, 0.4)),
         spout=mat('GH_V6Whale_Spout', (0.86, 0.87, 0.89), 1.0, 0.1, 0.6), barn=mat('GH_V6Whale_Barnacle', (0.42, 0.42, 0.42)))
MI = {k: i for i, k in enumerate(M)}
BONES = ['root', 'body', 'head', 'tail1', 'tail2', 'tail3', 'fluke', 'fin.L', 'fin.R', 'spout']
bm = bmesh.new(); dl = bm.verts.layers.deform.verify()
def V(co, w):
    v = bm.verts.new(co)
    for g, x in w.items():
        if x > 0: v[dl][BONES.index(g)] = x
    return v
def F(vs, m):
    f = bm.faces.new(vs); f.material_index = MI[m]; return f
JOINTS = [(2.0, 'head', 'body'), (-1.0, 'body', 'tail1'), (-3.5, 'tail1', 'tail2'), (-5.5, 'tail2', 'tail3')]
def spine_w(y):
    # piecewise along y with smooth blends of +-0.8 m at each joint
    order = [(2.0, 'head'), (-1.0, 'body'), (-3.5, 'tail1'), (-5.5, 'tail2'), (-99, 'tail3')]
    for jy, front, back in JOINTS:
        if abs(y - jy) < 0.8:
            s = (y - jy + 0.8) / 1.6; s = s * s * (3 - 2 * s); return {front: s, back: 1 - s}
    for jy, b in order:
        if y >= jy: return {b: 1.0}
    return {'tail3': 1.0}
# body loft (y, zc, rx, rz)
ST = [(7.0, 0.0, 0.22, 0.14), (6.3, 0.0, 0.62, 0.42), (5.0, -0.05, 1.1, 0.82), (3.5, -0.1, 1.42, 1.18), (2.0, -0.1, 1.58, 1.33),
      (0.5, 0.0, 1.52, 1.28), (-1.0, 0.1, 1.32, 1.12), (-2.5, 0.2, 1.02, 0.92), (-4.0, 0.25, 0.68, 0.68), (-5.3, 0.25, 0.4, 0.5),
      (-6.3, 0.2, 0.22, 0.34), (-7.0, 0.15, 0.13, 0.2)]
N = 10
rings = []
for y, zc, rx, rz in ST:
    r = []
    for k in range(N):
        a = 2 * math.pi * k / N - math.pi / 2          # k=0 at the bottom
        x, z = rx * math.cos(a), zc + rz * math.sin(a)
        if math.sin(a) < -0.3: x *= 1.06               # slightly flat, broad belly
        r.append(V((x, y, z), spine_w(y)))
    rings.append(r)
for i in range(len(rings) - 1):
    a, b = rings[i], rings[i + 1]
    for k in range(N):
        kk = (k + 1) % N; zavg = (a[k].co.z + a[kk].co.z) / 2 - ST[i][1]
        F([a[k], b[k], b[kk], a[kk]], 'belly' if zavg < -0.45 * ST[i][2] and ST[i][0] > -4.5 else 'back')
tip = V((0, 7.25, 0.0), {'head': 1}); F([rings[0][(k + 1) % N] for k in range(N)][::-1][:0] or [rings[0][k] for k in range(N)][::-1], 'back') if False else None
for k in range(N): F([rings[0][(k + 1) % N], rings[0][k], tip], 'back')
end = V((0, -7.15, 0.15), {'tail3': 1})
for k in range(N): F([rings[-1][k], rings[-1][(k + 1) % N], end], 'back')
# head knobs (tubercles) as tiny pyramids along the rostrum top
for y, x in ((6.0, 0.2), (5.5, -0.3), (5.1, 0.35), (4.6, -0.15), (6.4, -0.1), (4.9, 0.0)):
    zc = 0.42 + (6.3 - y) * 0.35
    c = Vector((x, y, min(zc, 1.05)))
    b4 = [V(c + Vector(d) * 0.09, {'head': 1}) for d in ((1, 0, 0), (0, 1, 0), (-1, 0, 0), (0, -1, 0))]
    t = V(c + Vector((0, 0, 0.1)), {'head': 1})
    for k in range(4): F([b4[k], b4[(k + 1) % 4], t], 'barn')
# small dorsal hump + fin
dv = [V(p, {'tail1': 1}) for p in [(0.0, -2.2, 1.08), (0.0, -3.4, 0.98), (0.0, -3.1, 1.45), (0.12, -2.8, 1.04), (-0.12, -2.8, 1.04)]]
F([dv[0], dv[3], dv[2]], 'back'); F([dv[3], dv[1], dv[2]], 'back'); F([dv[4], dv[0], dv[2]], 'back'); F([dv[1], dv[4], dv[2]], 'back')
# pectoral fins: long (~4.6 m), swept back, dark top / pale under, scalloped leading edge implied by 3 stations
for s, side in ((1, 'fin.R'), (-1, 'fin.L')):
    pts = [(1.15, 3.3, -0.55, 0.95, 0.12), (2.6, 2.4, -0.85, 0.75, 0.1), (3.9, 1.3, -1.05, 0.55, 0.08), (5.0, 0.3, -1.2, 0.3, 0.05)]
    prev = None
    for x, y, z, ch, t in pts:
        cur = [V((s * x, y + ch * 0.5, z), {side: 1}), V((s * x, y, z + t), {side: 1}), V((s * x, y - ch * 0.5, z), {side: 1}), V((s * x, y, z - t), {side: 1})]
        if prev:
            for k in range(4):
                q = [prev[k], prev[(k + 1) % 4], cur[(k + 1) % 4], cur[k]]
                F(q if s < 0 else q[::-1], 'back' if k in (0, 1) else 'belly')
        prev = cur
    tipv = V((s * 5.35, -0.05, -1.25), {side: 1})
    for k in range(4):
        q = [prev[k], prev[(k + 1) % 4], tipv]; F(q if s < 0 else q[::-1], 'back' if k in (0, 1) else 'belly')
# flukes: wide (~4.6 m), notched, swept; dark top / pale under
FP = [(0.0, -6.75), (1.1, -7.25), (2.35, -8.15), (1.3, -7.95), (0.0, -7.6)]
top = []; bot = []
for s in (1, -1):
    for x, y in (FP if s > 0 else FP[1:4][::-1]):
        if s < 0: x = -x
        top.append(V((x, y, 0.2 + 0.05), {'fluke': 1})); bot.append(V((x, y, 0.2 - 0.05), {'fluke': 1}))
F(top, 'back'); F(bot[::-1], 'belly')
n = len(top)
for k in range(n): F([bot[k], bot[(k + 1) % n], top[(k + 1) % n], top[k]], 'back')
# spout: crossed cut-out plume cards (bushy V of a humpback blow), rest height 4.2 m above the blowhole
BH = Vector((0, 4.1, 1.18))
outline = [(0.0, 0.0), (0.3, 0.35), (0.55, 1.1), (0.78, 1.9), (1.0, 2.7), (1.1, 3.3), (0.85, 3.85), (0.45, 4.15), (0.0, 4.25), (-0.5, 4.1),
           (-0.9, 3.75), (-1.1, 3.2), (-0.95, 2.6), (-0.75, 1.85), (-0.5, 1.05), (-0.28, 0.35)]
for rot in (0.0, math.pi / 2):
    vs = [V(BH + Vector((u * math.cos(rot), u * math.sin(rot), h)), {'spout': 1}) for u, h in outline]
    c = V(BH + Vector((0, 0, 2.4)), {'spout': 1})
    for k in range(len(vs)):
        F([vs[k], vs[(k + 1) % len(vs)], c], 'spout')
    vs2 = [V(BH + Vector((u * math.cos(rot), u * math.sin(rot), h)) + Vector((0.004, 0.004, 0)), {'spout': 1}) for u, h in outline]
    c2 = V(BH + Vector((0.004, 0.004, 2.4)), {'spout': 1})
    for k in range(len(vs2)):
        F([vs2[(k + 1) % len(vs2)], vs2[k], c2], 'spout')
me = bpy.data.meshes.new('Whale'); bm.normal_update(); bm.to_mesh(me); bm.free()
for m in M.values(): me.materials.append(m)
for p in me.polygons: p.use_smooth = p.material_index in (MI['back'], MI['belly'])
whale = bpy.data.objects.new('Whale', me); bpy.context.scene.collection.objects.link(whale)
for g in BONES: whale.vertex_groups.new(name=g)
arm = bpy.data.armatures.new('WhaleRig'); rig = bpy.data.objects.new('WhaleRig', arm)
bpy.context.scene.collection.objects.link(rig); bpy.context.view_layer.objects.active = rig
bpy.ops.object.mode_set(mode='EDIT')
def eb(n, h, t, p=None):
    b = arm.edit_bones.new(n); b.head = h; b.tail = t; b.roll = 0
    if p: b.parent = arm.edit_bones[p]
    return b
eb('root', (0, 0, 0), (0, 1.0, 0))
eb('body', (0, -1.0, 0.0), (0, 2.0, 0.0), 'root')
eb('head', (0, 2.0, 0.0), (0, 7.0, 0.0), 'body')
eb('tail1', (0, -1.0, 0.05), (0, -3.5, 0.2), 'body')
eb('tail2', (0, -3.5, 0.2), (0, -5.5, 0.25), 'tail1')
eb('tail3', (0, -5.5, 0.25), (0, -7.0, 0.2), 'tail2')
eb('fluke', (0, -7.0, 0.2), (0, -8.2, 0.2), 'tail3')
eb('fin.R', (1.15, 3.3, -0.55), (5.0, 0.3, -1.2), 'body')
eb('fin.L', (-1.15, 3.3, -0.55), (-5.0, 0.3, -1.2), 'body')
eb('spout', tuple(BH), tuple(BH + Vector((0, 0, 1.0))), 'head')
bpy.ops.object.mode_set(mode='OBJECT')
for b in rig.pose.bones: b.rotation_mode = 'XYZ'
rig.pose.bones['root'].rotation_mode = 'YXZ'   # roll about the body axis first, then pitch, then heading
whale.parent = rig; whale.modifiers.new('Armature', 'ARMATURE').object = rig
# ---------------------------------------------------------------- clips (keyed with Euler XYZ in bone-local space)
# all spine bones point along +-Y with roll 0, so local X is the side axis: +X rotation pitches the bone's tip up
FPS = 24
def keyset(act, bone, prop, frame, vals):
    for i, v in enumerate(vals):
        dp = 'pose.bones["%s"].%s' % (bone, prop)
        fc = act.fcurves.find(dp, index=i) or act.fcurves.new(dp, index=i, action_group=bone)
        kp = fc.keyframe_points.insert(frame, v); kp.interpolation = 'BEZIER'
def make(name, keys):
    """keys: {bone: {prop: [(sec, (x,y,z)) ...]}}"""
    act = bpy.data.actions.new(name); act.use_fake_user = True
    for bone, props in keys.items():
        for prop, ks in props.items():
            for sec, v in ks:
                vv = [R(x) for x in v] if prop == 'rotation_euler' else list(v)
                keyset(act, bone, prop, 1 + round(sec * FPS), vv)
    return act
Z0 = (0, 0, 0); ONE = (1, 1, 1); HIDE = (0.001, 0.001, 0.001)
# root: location (x, y=forward, z=up) in armature space (the root bone points +Y with roll 0 -> local axes = armature axes
# except local Y/Z swap: a +Y-pointing bone has local Y = +Y, local Z = +Z, so location is (x, y, z) as is)
acts = {}
acts['Surface'] = make('Surface', {
    'root': {'location': [(0, (0, 0, -3.6)), (1.4, (0, 2.6, -1.0)), (2.6, (0, 5.2, -0.3)), (4.4, (0, 8.8, -0.45)), (6.2, (0, 12.0, -1.6)), (8.0, (0, 14.5, -4.0))],
             'rotation_euler': [(0, (14, 0, 0)), (1.4, (9, 0, 0)), (2.6, (1, 0, 0)), (4.4, (-6, 0, 0)), (6.2, (-14, 0, 0)), (8.0, (-20, 0, 0))]},
    'head': {'rotation_euler': [(0, (2, 0, 0)), (2.6, (0, 0, 0)), (4.4, (-4, 0, 0)), (8.0, (-6, 0, 0))]},
    'tail1': {'rotation_euler': [(0, (-4, 0, 0)), (2.6, (0, 0, 0)), (4.4, (5, 0, 0)), (6.2, (9, 0, 0)), (8.0, (4, 0, 0))]},   # back arches as it rolls
    'tail2': {'rotation_euler': [(0, (-3, 0, 0)), (2.6, (2, 0, 0)), (4.4, (6, 0, 0)), (6.2, (8, 0, 0)), (8.0, (2, 0, 0))]},
    'tail3': {'rotation_euler': [(0, (-2, 0, 0)), (4.4, (4, 0, 0)), (8.0, (-4, 0, 0))]},
    'fluke': {'rotation_euler': [(0, (0, 0, 0)), (4.4, (6, 0, 0)), (8.0, (-8, 0, 0))]},
    'fin.R': {'rotation_euler': [(0, (0, 0, 0)), (4.0, (0, 0, 0)), (8.0, (0, 0, 0))]},
    'fin.L': {'rotation_euler': [(0, (0, 0, 0)), (8.0, (0, 0, 0))]},
    'spout': {'scale': [(0, HIDE), (8.0, HIDE)]}})
acts['Blow'] = make('Blow', {   # rises from just under the surface, blows, ends lying at the surface (chains into FlukeDive)
    'root': {'location': [(0, (0, 0, -2.6)), (0.7, (0, 0.7, -0.75)), (2.2, (0, 1.9, -0.6)), (3.6, (0, 2.9, -0.8))],
             'rotation_euler': [(0, (8, 0, 0)), (0.7, (2, 0, 0)), (2.2, (1, 0, 0)), (3.6, (0, 0, 0))]},
    'tail1': {'rotation_euler': [(0, (0, 0, 0)), (3.6, (0, 0, 0))]},
    'spout': {'scale': [(0, HIDE), (0.7, HIDE), (0.82, (0.25, 0.25, 0.35)), (1.15, (0.75, 0.75, 0.95)), (1.6, (1.0, 1.0, 1.1)), (2.4, (1.35, 1.35, 1.2)),
                        (3.1, (1.6, 1.6, 1.0)), (3.4, (1.2, 1.2, 0.5)), (3.6, HIDE)],
              'location': [(0, Z0), (0.7, Z0), (2.4, (0, 0, 0.25)), (3.4, (0, 0, 0.6)), (3.6, (0, 0, 0.6))]}})
acts['FlukeDive'] = make('FlukeDive', {
    'root': {'location': [(0, (0, 0, -0.9)), (1.2, (0, 1.6, -1.3)), (2.4, (0, 3.0, -2.6)), (3.4, (0, 3.6, -3.6)), (4.6, (0, 3.8, -6.0)), (6.0, (0, 3.8, -11.0))],
             'rotation_euler': [(0, (-4, 0, 0)), (1.2, (-18, 0, 0)), (2.4, (-42, 0, 0)), (3.4, (-62, 0, 0)), (4.6, (-78, 0, 0)), (6.0, (-84, 0, 0))]},
    'head': {'rotation_euler': [(0, (-2, 0, 0)), (2.4, (-8, 0, 0)), (6.0, (-4, 0, 0))]},
    'tail1': {'rotation_euler': [(0, (2, 0, 0)), (1.2, (10, 0, 0)), (2.4, (14, 0, 0)), (3.4, (6, 0, 0)), (6.0, (0, 0, 0))]},
    'tail2': {'rotation_euler': [(0, (2, 0, 0)), (1.2, (8, 0, 0)), (2.4, (6, 0, 0)), (3.4, (-4, 0, 0)), (4.6, (-6, 0, 0)), (6.0, (0, 0, 0))]},
    'tail3': {'rotation_euler': [(0, (0, 0, 0)), (2.4, (-6, 0, 0)), (3.4, (-12, 0, 0)), (4.6, (-8, 0, 0)), (6.0, (0, 0, 0))]},
    'fluke': {'rotation_euler': [(0, (0, 0, 0)), (2.4, (-10, 0, 0)), (3.4, (-22, 0, 0)), (4.0, (-14, 0, 0)), (4.6, (-4, 0, 0)), (6.0, (0, 0, 0))]},
    'spout': {'scale': [(0, HIDE), (6.0, HIDE)]}})
acts['Breach'] = make('Breach', {
    'root': {'location': [(0, (0, -2.0, -13.0)), (1.6, (0, 0.0, -6.5)), (2.6, (0, 1.0, 1.2)), (3.3, (0, 1.6, 3.2)), (4.0, (0, 2.6, 2.4)),
                          (4.7, (0, 4.2, -0.6)), (5.6, (0, 5.6, -3.4)), (7.0, (0, 7.0, -7.0))],
             'rotation_euler': [(0, (78, 0, 0)), (1.6, (78, 0, 0)), (2.6, (74, 0, -10)), (3.3, (62, 70, -20)), (4.0, (40, 95, -25)), (4.7, (14, 100, -25)),
                                (5.6, (-6, 95, -20)), (7.0, (-20, 80, -10))]},
    'fin.R': {'rotation_euler': [(0, (0, 0, 0)), (2.6, (0, 0, 0)), (3.3, (0, 25, 0)), (4.0, (0, 35, 0)), (5.0, (0, 10, 0)), (7.0, (0, 0, 0))]},
    'fin.L': {'rotation_euler': [(0, (0, 0, 0)), (2.6, (0, 0, 0)), (3.3, (0, -25, 0)), (4.0, (0, -35, 0)), (5.0, (0, -10, 0)), (7.0, (0, 0, 0))]},
    'tail1': {'rotation_euler': [(0, (-4, 0, 0)), (1.6, (4, 0, 0)), (3.3, (-6, 0, 0)), (4.7, (8, 0, 0)), (7.0, (0, 0, 0))]},
    'tail2': {'rotation_euler': [(0, (6, 0, 0)), (1.6, (-6, 0, 0)), (3.3, (-4, 0, 0)), (4.7, (6, 0, 0)), (7.0, (0, 0, 0))]},
    'fluke': {'rotation_euler': [(0, (-10, 0, 0)), (1.6, (10, 0, 0)), (3.3, (0, 0, 0)), (7.0, (0, 0, 0))]},
    'spout': {'scale': [(0, HIDE), (7.0, HIDE)]}})
LENS = {'Surface': 8.0, 'Blow': 3.6, 'FlukeDive': 6.0, 'Breach': 7.0}
ad = rig.animation_data_create()
for nme, act in acts.items():
    # every clip keys every bone so clips do not inherit each other's channels in Godot
    for b in BONES:
        for prop, n, dv in (('location', 3, 0.0), ('rotation_euler', 3, 0.0), ('scale', 3, 1.0)):
            dp = 'pose.bones["%s"].%s' % (b, prop)
            if not any(fc.data_path == dp for fc in act.fcurves):
                v = (0.001,) * 3 if (b == 'spout' and prop == 'scale') else (dv,) * 3
                keyset(act, b, prop, 1, v); keyset(act, b, prop, 1 + round(LENS[nme] * FPS), v)
    tr = ad.nla_tracks.new(); tr.name = nme; tr.strips.new(nme, 1, act)
ad.action = None
me.calc_loop_triangles(); TRIS = len(me.loop_triangles)
for o in bpy.context.view_layer.objects: o.select_set(False)
rig.select_set(True); whale.select_set(True); bpy.context.view_layer.objects.active = rig
os.makedirs(os.path.join(ROOT, 'whale'), exist_ok=True)
bpy.ops.export_scene.gltf(filepath=os.path.join(ROOT, 'whale', 'whale_v6.glb'), export_format='GLB', use_selection=True, export_animations=True,
                          export_animation_mode='NLA_TRACKS', export_force_sampling=True, export_def_bones=False,
                          export_optimize_animation_size=True, export_extras=True, export_yup=True)
os.makedirs(os.path.join(ROOT, 'work', 'whale'), exist_ok=True)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(ROOT, 'work', 'whale', 'whale_v6.blend'), compress=True)
rep = dict(chaining=dict(Surface='hidden -> hidden', Blow='hidden (rises) -> at surface', FlukeDive='at surface -> hidden', Breach='hidden -> hidden',
                         root_end_forward_m=dict(Surface=14.5, Blow=2.9, FlukeDive=3.8, Breach=7.0)), tris=TRIS, length_m=14.4, fluke_span_m=4.7, fin_length_m=4.6, clips={k: dict(seconds=v, frames=round(v * FPS) + 1) for k, v in LENS.items()},
           bones=BONES, forward='Blender +Y = Godot -Z', origin='water surface at mid-body', spout='crossed cut-out cards on bone "spout" (blowhole), scale ~0 outside Blow',
           root_motion=dict(Surface='~14.5 m forward', Blow='2.9 m', FlukeDive='3.8 m then down 11 m', Breach='9 m; rises to +3.2 m, rolls ~100 deg onto its side'))
json.dump(rep, open(os.path.join(ROOT, 'work', 'whale', 'whale_v6.json'), 'w'), indent=1)
print('WHALE', json.dumps(rep))
