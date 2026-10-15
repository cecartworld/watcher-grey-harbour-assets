"""Game-ready Watcher: decimate the v2 GLB (240k tris) to ~45k, drop hidden parts' extra detail,
add a looping 'Watcher_Idle' clip (breathing, weight shift, head drift) built on the standing pose.
Run: blender -b --factory-startup -P build_watcher_game.py -- <in.glb> <out.glb>
The source GLB is only read; nothing in ../polyfork-harbour is touched."""
import bpy, sys, math
from mathutils import Quaternion, Vector, Matrix
argv = sys.argv[sys.argv.index('--') + 1:]
SRC, OUT = argv[0], argv[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=SRC)
sc = bpy.context.scene

# ---------------------------------------------------------------- decimation
RATIO = {   # target ratio per mesh (eyes / brows / lashes / buttons untouched)
    'Coat_export': 0.15, 'InnerKnitCollar_export': 0.12, 'Beanie_export': 0.22,
    'Human.male_casualsuit01_export': 0.35, 'Human_export': 0.75, 'Human.teeth_base_export': 0.15,
    'Human.shoes03_export': 0.5, 'Human.short02_export': 0.6, 'Human.tongue01_export': 0.5,
}
for o in list(bpy.data.objects):
    if o.type == 'MESH' and o.name == 'Icosphere':
        bpy.data.objects.remove(o, do_unlink=True)
tot0 = tot1 = 0
for o in bpy.data.objects:
    if o.type != 'MESH':
        continue
    o.data.calc_loop_triangles(); n0 = len(o.data.loop_triangles); tot0 += n0
    r = RATIO.get(o.name)
    if r:
        bpy.context.view_layer.objects.active = o
        for s in bpy.context.selected_objects: s.select_set(False)
        o.select_set(True)
        if o.data.shape_keys:
            bpy.ops.object.shape_key_remove(all=True, apply_mix=True)
        m = o.modifiers.new('Dec', 'DECIMATE'); m.decimate_type = 'COLLAPSE'; m.ratio = r
        m.use_collapse_triangulate = True
        bpy.ops.object.modifier_move_to_index(modifier='Dec', index=0)
        bpy.ops.object.modifier_apply(modifier='Dec')
    o.data.calc_loop_triangles(); n1 = len(o.data.loop_triangles); tot1 += n1
    print("DEC %-34s %7d -> %7d" % (o.name, n0, n1))
print("DEC TOTAL %d -> %d" % (tot0, tot1))

# ---------------------------------------------------------------- idle clip
rig = [o for o in bpy.data.objects if o.type == 'ARMATURE'][0]
walk = bpy.data.actions['Watcher_WalkCycle_InPlace']
if rig.animation_data is None: rig.animation_data_create()
# Blender's glTF importer puts clips on NLA tracks; make sure only our action drives the rig
for t in list(rig.animation_data.nla_tracks): rig.animation_data.nla_tracks.remove(t)
rig.animation_data.action = walk
pbs = rig.pose.bones
# passing frame: feet closest front-to-back
best, bf = 1e9, 1
for f in range(1, 37):
    sc.frame_set(f)
    d = abs((pbs['foot_l'].head - pbs['foot_r'].head).y)
    if d < best: best, bf = d, f
sc.frame_set(bf)
base = {pb.name: pb.matrix_basis.copy() for pb in pbs}
print("IDLE base pose from walk frame", bf, "gap", round(best, 4))
rig.animation_data.action = None
LEGS = ['pelvis', 'thigh_l', 'calf_l', 'foot_l', 'ball_l', 'thigh_r', 'calf_r', 'foot_r', 'ball_r', 'Root']
for n in LEGS: base[n] = Matrix.Identity(4)
# stand up a little straighter than the depressed walk: undo part of the head-down hold
for pb in pbs: pb.matrix_basis = base[pb.name]
bpy.context.view_layer.update()
# armature-space rest axes of each bone, so we can rotate about world-ish axes
def local_axis(name, axis_arm):
    M = pbs[name].matrix.to_3x3().normalized()     # current (base) armature-space orientation
    return (M.inverted() @ Vector(axis_arm)).normalized()
# armature space (glTF import): +Z up, character faces -Y? measure forward from the toes
fwd = (pbs['ball_l'].tail - pbs['foot_l'].head); fwd.z = 0; fwd.normalize()
up = Vector((0, 0, 1)); side = fwd.cross(up).normalized()     # character's right
print("IDLE forward", fwd, "right", side)
AX = {}
for n in ['spine_01', 'spine_02', 'spine_03', 'neck_01', 'head', 'clavicle_l', 'clavicle_r', 'upperarm_l', 'upperarm_r',
          'lowerarm_l', 'lowerarm_r', 'hand_l', 'hand_r', 'pelvis', 'thigh_l', 'thigh_r']:
    AX[n] = dict(pitch=local_axis(n, side), roll=local_axis(n, fwd), yaw=local_axis(n, up))
# Posture correction: the walk frame leans forward (depressed walk) but the legs are now straight, so
# solve small pitch corrections that put the neck over the pelvis and lift the head from the mocap's down-hold.
def fwd_lean(a, b):
    v = pbs[b].head - pbs[a].head if b != 'head_tail' else pbs['head'].tail - pbs[a].head
    return math.atan2(v.dot(fwd), v.z)
def solve(bone, meas, target):
    lo, hi = -0.8, 0.8
    B0 = base[bone].copy()
    for _ in range(40):
        mid = (lo + hi) / 2
        loc, r0, _s = B0.decompose()
        pbs[bone].matrix_basis = Matrix.Translation(loc) @ (r0 @ Quaternion(AX[bone]['pitch'], mid)).to_matrix().to_4x4()
        bpy.context.view_layer.update()
        if meas() > target: lo = mid
        else: hi = mid
    # sign of the effect is unknown; check which bracket moved the right way
    return mid
head_fix = {}
for bone, meas, target in (('spine_01', lambda: fwd_lean('pelvis', 'neck_01'), math.radians(4)),
                           ('neck_01', lambda: fwd_lean('neck_01', 'head_tail'), math.radians(8))):
    before = meas()
    a = solve(bone, meas, target)
    if abs(meas() - target) > 0.02:     # wrong monotonic direction: solve the other way
        lo, hi = -0.8, 0.8
        for _ in range(40):
            mid = (lo + hi) / 2
            loc, r0, _s = base[bone].decompose()
            pbs[bone].matrix_basis = Matrix.Translation(loc) @ (r0 @ Quaternion(AX[bone]['pitch'], mid)).to_matrix().to_4x4()
            bpy.context.view_layer.update()
            if meas() < target: lo = mid
            else: hi = mid
        a = mid
    head_fix[bone] = a
    loc, r0, _s = base[bone].decompose()
    base[bone] = Matrix.Translation(loc) @ (r0 @ Quaternion(AX[bone]['pitch'], a)).to_matrix().to_4x4()
    for pb in pbs: pb.matrix_basis = base[pb.name]
    bpy.context.view_layer.update()
    print("IDLE posture %s: lean %.1f -> %.1f deg (corr %.3f rad)" % (bone, math.degrees(before), math.degrees(meas()), a))
head_fix = {}   # folded into base
FPS = 24; LOOP = 8.0; NF = int(FPS * LOOP)
act = bpy.data.actions.new('Watcher_Idle')
rig.animation_data.action = act
TAU = 2 * math.pi
def q(n, kind, ang): return Quaternion(AX[n][kind], ang)
for f in range(NF + 1):
    t = f / FPS
    br = math.sin(TAU * t / 4.0)              # breath, 4 s (inhale = +)
    br2 = math.sin(TAU * t / 4.0 - 0.6)       # shoulders lag the chest a touch
    sway = math.sin(TAU * t / 8.0)            # weight shift, 8 s
    drift = math.sin(TAU * t / 8.0 + 1.3)
    rot = {n: Quaternion() for n in AX}
    for n, a in head_fix.items(): rot[n] = q(n, 'pitch', a)
    # chest rises and opens on the inhale (negative pitch = extend back)
    rot['spine_01'] = rot['spine_01'] @ q('spine_01', 'pitch', -0.006 * br) @ q('spine_01', 'roll', -0.010 * sway)
    rot['spine_02'] = rot['spine_02'] @ q('spine_02', 'pitch', -0.010 * br)
    rot['spine_03'] = rot['spine_03'] @ q('spine_03', 'pitch', -0.014 * br) @ q('spine_03', 'roll', -0.006 * sway)
    for s, sg in (('l', 1), ('r', -1)):
        rot['clavicle_' + s] = q('clavicle_' + s, 'roll', sg * 0.018 * br2)          # shoulders lift
        rot['upperarm_' + s] = q('upperarm_' + s, 'roll', -sg * 0.016 * br2) @ q('upperarm_' + s, 'pitch', 0.012 * math.sin(TAU * t / 8.0 + (0.4 if s == 'l' else 1.9)))
        rot['lowerarm_' + s] = q('lowerarm_' + s, 'pitch', 0.010 * math.sin(TAU * t / 4.0 + 0.9))
        rot['hand_' + s] = q('hand_' + s, 'pitch', 0.02 * math.sin(TAU * t / 8.0 + (2.0 if s == 'l' else 0.3)))
    # weight shift: pelvis rolls, thighs counter-roll so the feet stay planted
    rot['pelvis'] = q('pelvis', 'roll', 0.012 * sway)
    rot['thigh_l'] = q('thigh_l', 'roll', -0.012 * sway)
    rot['thigh_r'] = q('thigh_r', 'roll', -0.012 * sway)
    # slow gaze drift out to sea (Godot adds the look-at on top)
    rot['neck_01'] = rot['neck_01'] @ q('neck_01', 'yaw', 0.035 * drift) @ q('neck_01', 'pitch', 0.008 * br)
    rot['head'] = rot['head'] @ q('head', 'yaw', 0.05 * drift) @ q('head', 'roll', 0.015 * math.sin(TAU * t / 8.0 + 2.4))
    for pb in pbs:
        B = base[pb.name]
        loc, r0, _ = B.decompose()
        r = r0 @ rot[pb.name] if pb.name in rot else r0
        pb.rotation_mode = 'QUATERNION'
        pb.rotation_quaternion = r; pb.location = loc
        pb.keyframe_insert('rotation_quaternion', frame=f + 1, group=pb.name)
        if pb.name == 'pelvis':
            pb.location = loc + Vector((0, 0, 0))
            pb.keyframe_insert('location', frame=f + 1, group=pb.name)
for fc in act.fcurves:
    for kp in fc.keyframe_points: kp.interpolation = 'LINEAR'
act.use_fake_user = True
print("IDLE frames", NF + 1)
# keep only the in-place walk and the idle (the 150 f root-motion walk is not used in the game)
if 'Watcher_Walk' in bpy.data.actions:
    bpy.data.actions.remove(bpy.data.actions['Watcher_Walk'])
# put each clip on its own NLA track so the exporter writes both
rig.animation_data.action = None
for a in (walk, act):
    tr = rig.animation_data.nla_tracks.new(); tr.name = a.name
    tr.strips.new(a.name, 1, a)
# lighter textures for hidden or tiny parts (suit under the coat, teeth, tongue, hair under the beanie)
for img in bpy.data.images:
    nm = img.name.lower()
    if any(k in nm for k in ('casualsuit', 'teeth', 'tongue', 'short02')) and img.size[0] > 512:
        img.scale(512, 512); print("TEX downscale", img.name)
    elif 'normal' in nm and img.size[0] > 1024:
        img.scale(1024, 1024); print("TEX downscale", img.name)
bpy.ops.export_scene.gltf(filepath=OUT, export_format='GLB', export_animations=True, export_animation_mode='NLA_TRACKS',
                          export_force_sampling=True, export_frame_range=False, export_image_format='AUTO',
                          export_def_bones=False, export_optimize_animation_size=True)
print("EXPORTED", OUT)
