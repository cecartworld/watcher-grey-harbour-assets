"""
Export the animated Watcher for game use (GLB + FBX), with two actions:
  Watcher_Walk               - the shot's 150-frame mocap walk with root motion on 'pelvis' (6.25 s @ 24 fps)
  Watcher_WalkCycle_InPlace  - one gait cycle cut from the middle of the walk, forward travel removed,
                               end-to-start offsets distributed so it loops seamlessly
Rest pose = MPFB A-pose rest (forearm straightening / finger curl live in the animation keys).
Run: blender -b work/char_anim.blend -P export_game.py -- <out_dir>
"""
import bpy, sys, os, math
import numpy as np
from mathutils import Quaternion, Vector

OUT = sys.argv[sys.argv.index('--') + 1:][0]
sc = bpy.context.scene
rig = bpy.data.objects['Human.rig']
walk = rig.animation_data.action
NF = int(walk.frame_range[1])

# ---------------------------------------------------------------- build the in-place loop
def foot_z(side):
    zs = []
    for f in range(1, NF + 1):
        sc.frame_set(f); zs.append((rig.matrix_world @ rig.pose.bones['foot_' + side].head).z)
    return np.array(zs)
zl = foot_z('l')
# heel strikes = frames where the left ankle arrives at its low plateau (going down, then flat)
low = zl < zl.min() + 0.006
starts = [i + 1 for i in range(1, NF) if low[i] and not low[i - 1]]
print("EXPORT left heel strikes (frames):", starts)
mid = [s for s in starts if 20 <= s <= NF - 40]
A = mid[0]; B = next(s for s in starts if s > A + 20)
L = B - A
print("EXPORT loop cycle frames %d..%d (%d frames, %.2f s)" % (A, B, L, L / 24))

loop = bpy.data.actions.new('Watcher_WalkCycle_InPlace')
groups = {}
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
        err = q[-1].inverted() @ q[0]      # local offset that takes the cycle's last pose back to its first
        out = []
        for k, qq in enumerate(q):
            t = k / L
            out.append(qq @ Quaternion().slerp(err, t))
        vals = np.array([list(o) for o in out])
    elif prop == 'location':
        drift = vals[-1] - vals[0]
        vals = vals - np.outer(np.arange(len(vals)) / L, drift)   # removes forward travel + closes the loop
    for i in range(n):
        fc = loop.fcurves.new(comps[i].data_path, index=i, action_group=bn)
        fc.keyframe_points.add(len(vals) - 1)   # last frame == first frame of the next loop -> drop it
        for k in range(len(vals) - 1):
            fc.keyframe_points[k].co = (k + 1, vals[k, i]); fc.keyframe_points[k].interpolation = 'LINEAR'
        fc.modifiers.new('CYCLES')
# centre the in-place loop horizontally on the origin
sc.frame_set(1)
rig.animation_data.action = loop
xs = []; ys = []
for f in range(1, L + 1):
    sc.frame_set(f); p = rig.matrix_world @ rig.pose.bones['pelvis'].head; xs.append(p.x); ys.append(p.y)
off = Vector((-np.mean(xs), -np.mean(ys), 0))
# pelvis location is in bone-local space; convert the world offset
pb = rig.pose.bones['pelvis']
Mrest = rig.data.bones['pelvis'].matrix_local
off_local = Mrest.to_3x3().inverted() @ off
for i in range(3):
    fc = loop.fcurves.find('pose.bones["pelvis"].location', index=i)
    for kp in fc.keyframe_points: kp.co.y += off_local[i]
print("EXPORT loop travel removed; horizontal pelvis span x %.3f  y %.3f m" % (np.ptp(xs), np.ptp(ys)))
rig.animation_data.action = walk
loop.use_fake_user = True; walk.use_fake_user = True

# ---------------------------------------------------------------- export copy (same steps as build_watcher.py, but keep the rig live)
def dynamic_import(pkg, key):
    import importlib
    for m in list(sys.modules):
        if m.endswith(pkg) and hasattr(sys.modules[m], key): return getattr(sys.modules[m], key)
    for base in ('bl_ext.user_default.mpfb', 'mpfb'):
        try: return getattr(importlib.import_module(base + pkg.replace('mpfb', '', 1)), key)
        except Exception: pass
    raise ImportError(pkg)
ExportService = dynamic_import("mpfb.services.exportservice", "ExportService")
ObjectService = dynamic_import("mpfb.services.objectservice", "ObjectService")
basemesh = bpy.data.objects['Human']
export_root = ExportService.create_character_copy(basemesh, name_suffix="_export")
export_basemesh = ObjectService.find_object_of_type_amongst_nearest_relatives(export_root, "Basemesh")
ExportService.bake_modifiers_remove_helpers(export_basemesh, bake_masks=True, bake_subdiv=True, remove_helpers=True, also_proxy=True)
kids = [c for c in ObjectService.get_list_of_children(export_root) if c.type == 'MESH']
if export_root.animation_data is None: export_root.animation_data_create()
export_root.animation_data.action = walk
for pb in export_root.pose.bones: pb.rotation_mode = 'QUATERNION'
sc.frame_set(1)
for ob in kids:
    bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active = ob
    if ob.data.shape_keys: bpy.ops.object.shape_key_remove(all=True, apply_mix=True)
    for m in list(ob.modifiers):
        if m.type == 'ARMATURE':
            m.object = export_root; continue
        try: bpy.ops.object.modifier_apply(modifier=m.name)
        except Exception as e: print("could not apply", ob.name, m.name, e); ob.modifiers.remove(m)
    if not any(m.type == 'ARMATURE' for m in ob.modifiers):
        am = ob.modifiers.new('Armature', 'ARMATURE'); am.object = export_root
    ob.parent = export_root
print("EXPORT meshes:", [o.name for o in kids])
# NLA: one strip per action so both exporters see both clips
export_root.animation_data.action = None
for act in (walk, loop):
    tr = export_root.animation_data.nla_tracks.new(); tr.name = act.name
    st = tr.strips.new(act.name, int(act.frame_range[0]), act); tr.mute = False
bpy.ops.object.select_all(action='DESELECT')
export_root.select_set(True)
for ch in kids: ch.select_set(True)
bpy.context.view_layer.objects.active = export_root
sc.frame_start = 1; sc.frame_end = NF
glb = os.path.join(OUT, 'watcher-walk-anim.glb'); fbx = os.path.join(OUT, 'watcher-walk-anim.fbx')
bpy.ops.export_scene.gltf(filepath=glb, export_format='GLB', use_selection=True, export_apply=False,
                          export_animations=True, export_animation_mode='NLA_TRACKS', export_force_sampling=True,
                          export_frame_step=1, export_optimize_animation_size=False, export_skins=True,
                          export_def_bones=False, export_anim_single_armature=True)
print("EXPORTED", glb)
export_root.animation_data.action = walk
bpy.ops.export_scene.fbx(filepath=fbx, use_selection=True, add_leaf_bones=False, bake_anim=True,
                         bake_anim_use_all_actions=False, bake_anim_use_nla_strips=True, bake_anim_force_startend_keying=True,
                         bake_anim_simplify_factor=0.0, bake_anim_step=1.0, path_mode='COPY', embed_textures=True,
                         armature_nodetype='NULL', primary_bone_axis='Y', secondary_bone_axis='X')
print("EXPORTED", fbx)
