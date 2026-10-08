"""Re-aim the preview cameras in an existing harbour-world-v3.blend (same values as build_world_v3.py) and save in place."""
import bpy
from mathutils import Vector
CAMS = {'PreviewCam_Wide': ((32.0, 26.0, 20.0), (-6.0, -24.0, 2.0), 22),
        'PreviewCam_Street': ((5.5, -19.2, 1.65), (-13.0, -36.0, 4.2), 24),
        'PreviewCam_Water': ((38.0, -2.0, 1.9), (2.0, -27.0, 4.0), 26)}
for n, (loc, aim, lens) in CAMS.items():
    o = bpy.data.objects[n]; o.location = loc; o.data.lens = lens
    o.rotation_euler = (Vector(aim) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
bpy.ops.wm.save_mainfile(compress=True); print('CAMS SET', bpy.data.filepath)
