"""v6.1 Bureau crabs (Watcher fixes 2 + 3), run on harbour-world-v6.blend (saved in place):
 (3) every crab clip is re-baked WITHOUT the closing duplicate key and starting at t = 0: keys at frames 0..n-1, so a clip
     imports with length (n-1)/24 and no 1/24 lead-in (v5/v6 had keys at 1/24 .. (n+1)/24). For a seamless loop set the
     Godot Animation length to frames/24 (bureau_of_sand.json clips[].seconds) and leave loop_wrap on: Godot then
     interpolates the last key back to the first. (godot-pier's `length -= 1/24` trim must be dropped.)
 (2) lunch break re-planned: separate lanes, single file through the door, nobody passes anybody.
     Nipper (leaves first) takes the FAR seat by a southern arc; Pinchley (leaves 4 s later) the NEAR seat by the inner lane;
     Pinchley eats less and goes home first, so the corridor order is N,P out and P,N back.
 Writes bureau/crabs/*.glb, bureau/crab_lunch_route.json, updates bureau/bureau_of_sand.json crab clip data.
 blender -b harbour-world-v6.blend -t 2 -P scripts/crabs_v61.py"""
import bpy, sys, os, json, math
from mathutils import Vector, Matrix, Euler
HERE = os.path.dirname(os.path.abspath(__file__)); ROOTD = os.path.dirname(HERE); OUTD = os.path.join(ROOTD, 'bureau')
sys.path.insert(0, HERE)
SRC = open(os.path.join(HERE, 'build_bureau_v5.py')).read()
def seg(a, b): i = SRC.index(a); j = SRC.index(b, i); return SRC[i:j]
ROOT = bpy.data.objects['BUREAU_OF_SAND']; YAW = ROOT.rotation_euler.z
LAND = bpy.data.objects['EXP_Land']; inv = LAND.matrix_world.inverted()
def land_z(x, y):
    hit, loc, nrm, idx = LAND.ray_cast(inv @ Vector((x, y, 60.0)), (inv.to_3x3() @ Vector((0, 0, -1))).normalized())
    return (LAND.matrix_world @ loc).z if hit else None
HX, HY, WT, ZF, ZT = 0.42, 0.30, 0.045, 0.10, 0.56; FZ = ZF + 0.008; FPS = 24
exec(seg('def gz_local', 'mb.prism([(-RAMP_HW'))
exec(seg('def rest_rot', 'def bake_clip'))
exec(seg('def path_z', 'LUNCH_DATA = {}'))
DOOR_W, DOOR_H = 0.14, 0.13; DR = DOOR_W / 2; DOOR_TOP = ZF + DOOR_H + DR; LINTEL_Z = ZF + DOOR_H + 0.03
CRAB_SPECS = [
    dict(name='BureauCrab_Pinchley', role='typist', clip='Type', place=(-0.25, -0.075, 0.0)),
    dict(name='BureauCrab_Scuttle', role='telephonist', clip='Phone', place=(0.25, -0.075, 0.0)),
    dict(name='BureauCrab_Carapace', role='senior clerk (types in triplicate)', clip='Type', place=(-0.12, 0.135, 0.0)),
    dict(name='BureauCrab_Nipper', role='junior filing clerk', clip='Shuffle', place=(0.15, 0.135, 0.0)),
    dict(name='BureauCrab_Hermitage', role='archivist at the cabinets', clip='Shuffle', place=(-0.255, 0.15, math.pi)),
]
# ---------------------------------------------------------------- lunch plan v6.1
LUNCH = (0.80, -0.90)
SEATS = {'BureauCrab_Nipper': (0.915, -0.925), 'BureauCrab_Pinchley': (0.685, -0.875)}       # v6.1: swapped (Nipper far, Pinchley near)
LUNCH_T = 56.0; LUNCH_FRAMES = int(LUNCH_T * FPS); WALK_V = 0.15; STRIDE = WALK_V * CLIP_LEN['Walk'] / FPS
DOOR_PATH = [(0.0, -0.24), (0.0, -0.36), (0.0, RAMP_Y0), (0.0, -0.90)]
LUNCH_SPECS = {
    'BureauCrab_Nipper':   dict(leave=3.0, back=38.0, desk_path=[(0.15, 0.135), (0.06, 0.10), (0.02, -0.02)], out_path=[(0.35, -1.06), (0.75, -1.06)]),
    'BureauCrab_Pinchley': dict(leave=7.0, back=30.0, desk_path=[(-0.25, -0.075), (-0.10, -0.07)], out_path=[(0.40, -0.89)]),
}
def bake_clip(rig, nm, clip):
    act = bpy.data.actions.new(f'{nm}_{clip}'); rig.animation_data_create(); rig.animation_data.action = act
    if hasattr(rig.animation_data, 'action_slot') and act.slots: rig.animation_data.action_slot = act.slots[0]
    n = CLIP_LEN[clip]
    for f in range(n):                                   # v6.1: no closing duplicate key; frame 0 -> t = 0
        for pb in rig.pose.bones: pb.rotation_mode = 'QUATERNION'; pb.rotation_quaternion = (1, 0, 0, 0); pb.location = (0, 0, 0)
        for bn, (e, l) in pose_fn(clip, f / n).items():
            set_rot(rig, bn, e)
            if l is not None: set_loc(rig, bn, l)
        for pb in rig.pose.bones:
            pb.keyframe_insert('rotation_quaternion', frame=f); pb.keyframe_insert('location', frame=f)
    rig.animation_data.action = None
    return act
LUNCH_DATA = {}
def bake_lunch(rig, spec):
    nm = spec['name']; ls = LUNCH_SPECS[nm]; pr = spec['place'][2]
    tl, P_out, sched = lunch_timeline(nm, ls, pr)
    act = bpy.data.actions.new(f'{nm}_LunchBreak'); rig.animation_data_create(); rig.animation_data.action = act
    if hasattr(rig.animation_data, 'action_slot') and act.slots: rig.animation_data.action_slot = act.slots[0]
    desk = Vector(P_out[0]); Rinv = Matrix.Rotation(-pr, 3, 'Z'); XF = 6; states = [x[3] for x in tl]
    def pose_for(i):
        st = states[i]; t = i / FPS
        if st == 'work': return pose_fn(spec['clip'], (t * FPS % CLIP_LEN[spec['clip']]) / CLIP_LEN[spec['clip']])
        if st == 'eat': return pose_fn('Eat', (t * FPS % CLIP_LEN['Eat']) / CLIP_LEN['Eat'])
        return pose_fn('Walk', (tl[i][4] / STRIDE) % 1.0)
    for f in range(LUNCH_FRAMES):                        # v6.1: no closing key
        P = pose_for(f)
        j = next((k for k in range(1, XF + 1) if f - k >= 0 and states[f - k] != states[f]), None)
        if j is not None: P = blend_pose(pose_for(f - j), P, min(1.0, j / XF))
        for pb in rig.pose.bones: pb.rotation_mode = 'QUATERNION'; pb.rotation_quaternion = (1, 0, 0, 0); pb.location = (0, 0, 0)
        for bn, (e, l) in P.items():
            set_rot(rig, bn, e)
            if l is not None: set_loc(rig, bn, l)
        pos, z, h, st, _ = tl[f]
        d = Rinv @ Vector((pos.x - desk.x, pos.y - desk.y, z - FZ))
        set_loc(rig, 'root', tuple(d)); set_rot(rig, 'root', (0, 0, h - pr))
        for pb in rig.pose.bones:
            pb.keyframe_insert('rotation_quaternion', frame=f); pb.keyframe_insert('location', frame=f)
    rig.animation_data.action = None
    LUNCH_DATA[nm] = dict(timeline=tl, path=P_out, schedule=sched)
    return act
# ---------------------------------------------------------------- re-bake + export
B = json.load(open(os.path.join(OUTD, 'bureau_of_sand.json')))
for a_ in [a_ for a_ in bpy.data.actions if a_.name.startswith('BureauCrab_')]: bpy.data.actions.remove(a_)
sc = bpy.context.scene; sc.frame_set(0)
report = {}
for spec in CRAB_SPECS:
    nm = spec['name']; rig = bpy.data.objects[nm + '.rig']; body = bpy.data.objects[nm + '_Body']
    par, loc, rot = rig.parent, rig.location.copy(), rig.rotation_euler.copy()
    rig.parent = None; rig.matrix_world = Matrix.Identity(4); bpy.context.view_layer.update()
    acts = [bake_clip(rig, nm, c) for c in CLIPS]
    if nm in LUNCH_SPECS: acts.append(bake_lunch(rig, spec))
    for tr in list(rig.animation_data.nla_tracks): rig.animation_data.nla_tracks.remove(tr)
    for act in acts:
        tr = rig.animation_data.nla_tracks.new(); tr.name = act.name; tr.strips.new(act.name, 0, act); tr.mute = True
    for o in bpy.context.selected_objects: o.select_set(False)
    rig.select_set(True); body.select_set(True); bpy.context.view_layer.objects.active = rig
    glb = os.path.join(OUTD, 'crabs', nm + '.glb')
    bpy.ops.export_scene.gltf(filepath=glb, export_format='GLB', use_selection=True, export_animations=True, export_animation_mode='NLA_TRACKS',
                              export_force_sampling=True, export_def_bones=False, export_optimize_animation_size=True, export_extras=True, export_yup=True)
    rig.parent = par; rig.matrix_parent_inverse = Matrix.Identity(4); rig.location = loc; rig.rotation_euler = rot
    rig.animation_data.action = bpy.data.actions[f'{nm}_LunchBreak' if nm in LUNCH_SPECS else f'{nm}_{spec["clip"]}']
    if hasattr(rig.animation_data, 'action_slot') and rig.animation_data.action.slots: rig.animation_data.action_slot = rig.animation_data.action.slots[0]
    for tr in rig.animation_data.nla_tracks: tr.mute = True
    cm = next(c for c in B['crabs'] if c['name'] == nm)
    cm['clips'] = {**{f'{nm}_{c}': dict(frames=CLIP_LEN[c], keys=CLIP_LEN[c], seconds=round(CLIP_LEN[c] / FPS, 4), last_key_s=round((CLIP_LEN[c] - 1) / FPS, 4), loop=True, root_motion=False) for c in CLIPS},
                   **({f'{nm}_LunchBreak': dict(frames=LUNCH_FRAMES, keys=LUNCH_FRAMES, seconds=LUNCH_T, last_key_s=round((LUNCH_FRAMES - 1) / FPS, 4), loop=True, root_motion=True)} if nm in LUNCH_SPECS else {})}
    report[nm] = glb
B['clip_note_v61'] = ('v6.1: clips have no closing duplicate key and start at t = 0 (keys at frames 0..n-1). Imported length = last_key_s; '
                      'for a seamless loop set Animation.length = seconds (= frames / 24) with loop_wrap on (Godot interpolates last key -> first). '
                      'Drop any "length -= 1/24" trim.')
# ---------------------------------------------------------------- lunch json
RW = ROOT.matrix_world
def G(lx, ly, lz): w = RW @ Vector((lx, ly, lz)); return [round(w.x, 4), round(w.z, 4), round(-w.y, 4)]
def yaw_g(h): return round(math.degrees(ang_wrap(YAW + h)), 2)
gL = gz_local(*LUNCH); HYd = HY
L = json.load(open(os.path.join(OUTD, 'crab_lunch_route.json')))
L.update(dict(version='v6.1', loop_seconds=LUNCH_T, fps=FPS, walk_speed_m_s=WALK_V, walk_clip_stride_m=round(STRIDE, 4),
              lunch_spot=dict(node='BUREAU_LunchSpot', local=[LUNCH[0], LUNCH[1], round(gL, 4)], godot=G(LUNCH[0], LUNCH[1], gL),
                              seats={k: dict(local=[v[0], v[1], round(gz_local(*v), 4)], godot=G(v[0], v[1], gz_local(*v))) for k, v in SEATS.items()}),
              plan_v61=('Separate lanes: Nipper (out first) takes the far seat by a southern arc (local y -1.06); Pinchley (4 s later) the near seat by '
                        'the inner lane (y -0.89). Door and ramp are single file; out order Nipper, Pinchley; Pinchley eats 11.7 s and goes home first, '
                        'so back order Pinchley, Nipper. Nobody passes anybody.')))
L['how_to_drive'] = dict(
    option_A=('Simplest: keep each crab node at its desk transform (bureau_of_sand.json crabs[].position_godot / yaw_deg_godot) and play '
              '<Name>_LunchBreak for BOTH crabs at the SAME moment (no delay: the 4 s stagger is baked in), once or looped, then back to the work clip. '
              'Set the clip length to loop_seconds for a seamless loop. The root bone carries the crab out and back; the node never moves.'),
    option_B=L['how_to_drive'].get('option_B', ''),
    timer_example='every 90-180 s (random) start Nipper and Pinchley together (delay 0). Tested safe for a Pinchley start delay of 0 .. 3.5 s (see clearance_v61).')
L['crabs'] = {}
for nm, Dd in LUNCH_DATA.items():
    tl = Dd['timeline']
    L['crabs'][nm] = dict(clips=dict(lunch=f'{nm}_LunchBreak', walk=f'{nm}_Walk', eat=f'{nm}_Eat', work=f'{nm}_' + next(c['clip'] for c in CRAB_SPECS if c['name'] == nm)),
        schedule_s=Dd['schedule'], waypoints_local=[[round(x, 4), round(y, 4), round(path_z(x, y), 4)] for x, y in Dd['path']],
        waypoints_godot=[G(x, y, path_z(x, y)) for x, y in Dd['path']],
        samples=[dict(t=round(i / FPS, 3), godot=G(tl[i][0].x, tl[i][0].y, tl[i][1]), yaw_deg_godot=yaw_g(tl[i][2]), state=tl[i][3]) for i in range(0, LUNCH_FRAMES, FPS // 4)])
# full-rate local timelines for the clearance check
json.dump({nm: [[round(p.x, 4), round(p.y, 4), st] for p, z, h, st, w in Dd['timeline']] for nm, Dd in LUNCH_DATA.items()} | {'desks': {c['name']: list(c['place'][:2]) for c in CRAB_SPECS}},
          open(os.path.join(ROOTD, 'work/crab_timelines_v61.json'), 'w'))
B['lunch_break']['loop_seconds'] = LUNCH_T; B['lunch_break']['plan_v61'] = L['plan_v61']
json.dump(L, open(os.path.join(OUTD, 'crab_lunch_route.json'), 'w'), indent=1); json.dump(B, open(os.path.join(OUTD, 'bureau_of_sand.json'), 'w'), indent=1)
sc.frame_set(1)
bpy.ops.wm.save_mainfile()
print('CRABS61', json.dumps({k: v['schedule'] for k, v in LUNCH_DATA.items()}))
