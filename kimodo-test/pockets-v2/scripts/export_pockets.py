"""pockets-v2 variant of kimodo-test/scripts/export_kimodo.py (Watcher-with-pockets model; CoatPocketBags included).
Also writes <model_glb> (optional 2nd arg): the pocket model alone in rest pose, no animation.
Export each retargeted Kimodo action on the Watcher:
  <out>/glb/watcher_kimodo_<name>.glb  - full character (meshes + textures + rig) with that one clip
  <out>/fbx/watcher_kimodo_<name>_anim.fbx - rig + that one clip only (no meshes; import onto the Watcher's existing
                                           MPFB game_engine skeleton in Unity/Unreal/Godot/Blender)
Clips are 24 fps with root motion on 'pelvis' (same convention as rig-walk/watcher-walk-anim.*).
Run: blender -b kimodo-test/retarget/watcher_kimodo.blend -P export_kimodo.py -- <out_dir>"""
import bpy, sys, os
OUT = sys.argv[sys.argv.index('--') + 1:][0]
MODEL_GLB = sys.argv[sys.argv.index('--') + 1:][1]
os.makedirs(os.path.join(OUT, 'glb'), exist_ok=True); os.makedirs(os.path.join(OUT, 'fbx'), exist_ok=True)
sc = bpy.context.scene
rig = bpy.data.objects['Human.rig']
FILT = sys.argv[sys.argv.index('--') + 1:][2:]
acts = sorted([a for a in bpy.data.actions if a.name.startswith('Watcher_Kimodo_') and (not FILT or any(a.name.endswith(f) for f in FILT))], key=lambda a: a.name)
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
rig.animation_data.action = None
for pb in rig.pose.bones:
    pb.location = (0, 0, 0)
basemesh = bpy.data.objects['Human']
export_root = ExportService.create_character_copy(basemesh, name_suffix="_export")
export_basemesh = ObjectService.find_object_of_type_amongst_nearest_relatives(export_root, "Basemesh")
ExportService.bake_modifiers_remove_helpers(export_basemesh, bake_masks=True, bake_subdiv=True, remove_helpers=True, also_proxy=True)
kids = [c for c in ObjectService.get_list_of_children(export_root) if c.type == 'MESH']
if export_root.animation_data is None: export_root.animation_data_create()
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
sc.render.fps = 24
print("EXPORT meshes", sorted(k.name for k in kids))
assert any(k.name.startswith('CoatPocketBags') for k in kids), "pocket bags missing from the export copy"
if MODEL_GLB and MODEL_GLB != '-':
    export_root.animation_data.action = None
    for pb in export_root.pose.bones: pb.rotation_quaternion = (1, 0, 0, 0); pb.location = (0, 0, 0)
    bpy.ops.object.select_all(action='DESELECT'); export_root.select_set(True)
    for ch in kids: ch.select_set(True)
    bpy.context.view_layer.objects.active = export_root
    bpy.ops.export_scene.gltf(filepath=MODEL_GLB, export_format='GLB', use_selection=True, export_apply=False,
                              export_animations=False, export_skins=True, export_def_bones=False)
    print("EXPORTED", MODEL_GLB)
for act in acts:
    name = act.name[len('Watcher_Kimodo_'):]
    ad = export_root.animation_data
    for tr in list(ad.nla_tracks): ad.nla_tracks.remove(tr)
    ad.action = None
    tr = ad.nla_tracks.new(); tr.name = act.name; tr.strips.new(act.name, int(act.frame_range[0]), act)
    sc.frame_start = int(act.frame_range[0]); sc.frame_end = int(act.frame_range[1])
    bpy.ops.object.select_all(action='DESELECT'); export_root.select_set(True)
    for ch in kids: ch.select_set(True)
    bpy.context.view_layer.objects.active = export_root
    glb = os.path.join(OUT, 'glb', 'watcher_pockets_%s.glb' % name)
    bpy.ops.export_scene.gltf(filepath=glb, export_format='GLB', use_selection=True, export_apply=False,
                              export_animations=True, export_animation_mode='NLA_TRACKS', export_force_sampling=True,
                              export_frame_step=1, export_optimize_animation_size=False, export_skins=True,
                              export_def_bones=False, export_anim_single_armature=True)
    print("EXPORTED", glb)
    ad.action = act
    bpy.ops.object.select_all(action='DESELECT'); export_root.select_set(True); bpy.context.view_layer.objects.active = export_root
    fbx = os.path.join(OUT, 'fbx', 'watcher_pockets_%s_anim.fbx' % name)
    bpy.ops.export_scene.fbx(filepath=fbx, use_selection=True, object_types={'ARMATURE'}, add_leaf_bones=False, bake_anim=True,
                             bake_anim_use_all_actions=False, bake_anim_use_nla_strips=False, bake_anim_force_startend_keying=True,
                             bake_anim_simplify_factor=0.0, bake_anim_step=1.0, armature_nodetype='NULL',
                             primary_bone_axis='Y', secondary_bone_axis='X')
    print("EXPORTED", fbx)
    ad.action = None
