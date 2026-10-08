"""Grey Harbour v4, step 5: preview cameras for the four v4 previews (saved in EXP_PreviewCams).
Run: blender -b harbour-world-v4.blend -t 2 -P scripts/v4_step5_cams.py"""
import bpy
from mathutils import Vector
CAMS = {  # name: (location, aim point, lens)
    'PreviewCam_BeachBooth': ((43.3, -21.0, 0.45), (39.6, -25.4, 0.75), 22),
    'PreviewCam_Townsfolk': ((38.6, -18.9, 0.15), (29.5, -26.4, -0.25), 24),
    'PreviewCam_Fronts': ((-6.0, -19.4, 1.65), (-17.5, -26.5, 2.6), 24),
}
coll = bpy.data.collections.get('EXP_PreviewCams') or bpy.context.scene.collection
for n, (loc, aim, lens) in CAMS.items():
    cam = bpy.data.objects.get(n)
    if cam is None:
        cam = bpy.data.objects.new(n, bpy.data.cameras.new(n)); coll.objects.link(cam)
    if cam.type != 'CAMERA': continue
    cam.location = loc; cam.rotation_euler = (Vector(aim) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
    cam.data.lens = lens; cam.data.clip_end = 400
    print('CAM', n, loc, aim, lens)
bpy.ops.wm.save_as_mainfile(filepath=bpy.data.filepath, compress=True)
print('SAVED', bpy.data.filepath)
