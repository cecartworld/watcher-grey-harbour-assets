"""v6.2 Nipper scale fix at the source (Watcher: the 0.85 node scale shrank the baked LunchBreak root walk, so Nipper
stopped short of its seat, 0.158 m from Pinchley instead of >= 0.235).
Bakes the 0.85 into the GLB: mesh + rest skeleton scaled 0.85 (applied), every bone translation key in every clip scaled
0.85 EXCEPT the root bone's keys in BureauCrab_Nipper_LunchBreak, which stay in world metres (Ops' seats, lanes and the
clearance check are in world metres). bureau_of_sand.json: Nipper scale 1.0 (scale_baked 0.85). With scale 1.0 Watcher's
runtime unscale (bureau_of_sand.gd, only when scale != 1) no longer runs, so nothing is compensated twice.
blender -b --factory-startup -t 2 -P nipper_scale_v62.py   (reads work/nipper62/BureauCrab_Nipper_v61.glb)"""
import bpy, os, json, re
HERE = os.path.dirname(os.path.abspath(__file__)); V6 = os.path.dirname(HERE)
SRC = os.path.join(V6, 'work/nipper62/BureauCrab_Nipper_v61.glb'); OUT = os.path.join(V6, 'bureau/crabs/BureauCrab_Nipper.glb')
S = 0.85
for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)   # factory default Cube/Camera/Light
for m in list(bpy.data.meshes): bpy.data.meshes.remove(m)
bpy.ops.import_scene.gltf(filepath=SRC)
arm = next(o for o in bpy.data.objects if o.type == 'ARMATURE'); meshes = [o for o in bpy.data.objects if o.type == 'MESH']
print('ARM', arm.name, 'scale', tuple(arm.scale), 'bones', [b.name for b in arm.data.bones][:6], 'meshes', [m.name for m in meshes])
print('ACTIONS', [a.name for a in bpy.data.actions])
ad = arm.animation_data
print('NLA', [t.name for t in ad.nla_tracks] if ad else None, 'active', ad.action.name if ad and ad.action else None)
root = arm.data.bones[0].name if arm.data.bones[0].parent is None else next(b.name for b in arm.data.bones if b.parent is None)
print('ROOT', root, 'rest head', tuple(arm.data.bones[root].head_local))
print('before: mesh dims', [tuple(round(d, 4) for d in m.dimensions) for m in meshes])
# 1) scale the object tree by 0.85 and apply (mesh vertices + armature rest pose)
top = arm
while top.parent: top = top.parent
for o in bpy.context.selected_objects: o.select_set(False)
top.scale = top.scale * S
bpy.context.view_layer.update()
for o in [arm] + meshes:
    o.select_set(True)
bpy.context.view_layer.objects.active = arm
bpy.ops.object.transform_apply(location=False, rotation=False, scale=True, properties=False)
if top is not arm and top.type == 'EMPTY':
    for o in bpy.context.selected_objects: o.select_set(False)
    top.select_set(True); bpy.context.view_layer.objects.active = top
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True, properties=False)
print('after apply: arm scale', tuple(arm.scale), 'mesh dims', [tuple(round(d, 4) for d in m.dimensions) for m in meshes])
# 2) bone translation keys x0.85, except the LunchBreak root walk
rx = re.compile(r'pose\.bones\["(.+)"\]\.location')
def fcurves_of(act):
    if hasattr(act, 'fcurves') and len(act.fcurves): return list(act.fcurves)
    out = []
    for lay in getattr(act, 'layers', []):
        for st in lay.strips:
            for cb in st.channelbags: out += list(cb.fcurves)
    return out
stats = {}
for act in bpy.data.actions:
    n = 0; kept = 0
    for fc in fcurves_of(act):
        m = rx.match(fc.data_path)
        if not m: continue
        if act.name.endswith('LunchBreak') and m.group(1) == root:
            kept += 1; continue
        for kp in fc.keyframe_points:
            kp.co.y *= S; kp.handle_left.y *= S; kp.handle_right.y *= S
        n += 1
    stats[act.name] = dict(scaled_loc_curves=n, kept_root_curves=kept)
print('KEYS', json.dumps(stats))
# 3) export like crabs_v61.py (NLA tracks = one glTF animation per clip)
for o in bpy.context.selected_objects: o.select_set(False)
for o in bpy.data.objects: o.select_set(True)
if ad:
    ad.action = None
    names = {t.name for t in ad.nla_tracks}
    for act in bpy.data.actions:
        if act.name not in names and not any(s.action == act for t in ad.nla_tracks for s in t.strips):
            tr = ad.nla_tracks.new(); tr.name = act.name; tr.strips.new(act.name, 0, act)
    for t in ad.nla_tracks:
        t.mute = True
        for st in t.strips:   # keep v6.1's 'no closing duplicate key' (frames 0..n-1): strip range = actual key range
            xs = [kp.co.x for fc in fcurves_of(st.action) for kp in fc.keyframe_points]
            a0, a1 = min(xs), max(xs)
            st.action.use_frame_range = True; st.action.frame_start = a0; st.action.frame_end = a1
            st.action_frame_start = a0; st.action_frame_end = a1
            st.frame_start = a0; st.frame_end = a1
            print('STRIP', st.action.name, a0, a1)
bpy.ops.export_scene.gltf(filepath=OUT, export_format='GLB', use_selection=True, export_animations=True, export_animation_mode='NLA_TRACKS',
                          export_force_sampling=True, export_def_bones=False, export_optimize_animation_size=True, export_extras=True, export_yup=True)
B = json.load(open(os.path.join(V6, 'bureau/bureau_of_sand.json')))
c = next(c for c in B['crabs'] if c['name'] == 'BureauCrab_Nipper')
c['scale'] = 1.0; c['scale_baked'] = S
c['scale_note_v62'] = ('v6.2: the 0.85 is baked into the GLB (mesh + skeleton + in-place clip translations); the LunchBreak root walk '
                       'is in world metres. Place the node at scale 1.0; no runtime unscale needed.')
json.dump(B, open(os.path.join(V6, 'bureau/bureau_of_sand.json'), 'w'), indent=1)
print('NIPPER62 exported', OUT)
