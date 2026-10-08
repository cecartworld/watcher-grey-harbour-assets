"""Render the v3 preview stills (EEVEE, low samples) from the EXP_PreviewCams cameras. Never saves the .blend.
Run: blender -b harbour-world-v3.blend -t 2 -P scripts/render_previews.py -- <out_prefix> <w> <h> <samples> <Cam1,Cam2,...> [fog_density]
Example: blender -b harbour-world-v3.blend -t 2 -P scripts/render_previews.py -- previews/harbour-world-v3 960 540 6 PreviewCam_Wide,PreviewCam_Street,PreviewCam_Water
The v2 look is reused as-is: world fog volume, ground mist, AgX grade, ink-line compositor (normal + depth Sobel)."""
import bpy, sys, time, os
a = sys.argv[sys.argv.index('--') + 1:]
pre, W, Hh, S, cams = a[0], int(a[1]), int(a[2]), int(a[3]), a[4].split(',')
fog = float(a[5]) if len(a) > 5 else None
sc = bpy.context.scene; sc.frame_set(1)
sc.render.resolution_x, sc.render.resolution_y, sc.render.resolution_percentage = W, Hh, 100
sc.eevee.taa_render_samples = S
sc.eevee.volumetric_end = 160.0
sc.eevee.shadow_pool_size = '64'          # 512 MB default -> 64 MB: keeps peak RAM down on this shared box
import json
from mathutils import Vector
for name, (loc, aim, lens) in json.loads(os.environ.get('GH_CAMSET', '{}')).items():   # test-only camera overrides
    o = bpy.data.objects[name]; o.location = loc; o.data.lens = lens
    o.rotation_euler = (Vector(aim) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
sc.render.image_settings.file_format = 'PNG'; sc.render.image_settings.color_mode = 'RGB'
if fog is not None:
    for n in sc.world.node_tree.nodes:
        if n.bl_idname == 'ShaderNodeVolumePrincipled': print('fog density', n.inputs['Density'].default_value, '->', fog); n.inputs['Density'].default_value = fog
os.makedirs(os.path.dirname(os.path.abspath(pre)), exist_ok=True)
for c in cams:
    cam = bpy.data.objects[c]; sc.camera = cam; cam.data.clip_end = 400
    sc.render.filepath = '%s-%s.png' % (pre, c.replace('PreviewCam_', '').lower())
    t = time.time(); bpy.ops.render.render(write_still=True)
    print('RENDERED', c, sc.render.filepath, round(time.time() - t, 1), 's', flush=True)
