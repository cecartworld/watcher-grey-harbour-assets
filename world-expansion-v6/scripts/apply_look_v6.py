"""blender -b harbour-world-v6.blend -t 2 -P scripts/apply_look_v6.py  -> applies look_v6 and saves the blend in place."""
import bpy, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import look_v6 as LK
LK.apply_all(bpy.context.scene)
bpy.ops.wm.save_as_mainfile(filepath=bpy.data.filepath, compress=True); print('SAVED', bpy.data.filepath)
