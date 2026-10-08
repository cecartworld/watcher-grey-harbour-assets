"""Workbench previews for the pockets-v2 clips (same look as kimodo-test/scripts/preview_workbench.py).
Run: blender -b <retarget.blend> -P preview_pockets.py -- <out_dir> <mode: full|close|closeR> [action_substring ...]
full  : 480x640, 3/4-front camera following the pelvis (identical framing to the earlier Kimodo previews)
close : 640x640, 3/4-front close-up on the wearer's left hip/hand (camera follows the pelvis)
closeR: same, wearer's right side
Coat subdivision is kept at level 1 (the earlier previews used 0) so the slit openings read correctly."""
import bpy, sys, os
argv = sys.argv[sys.argv.index('--') + 1:]
OUT, MODE = argv[0], argv[1]; FILT = argv[2:]
os.makedirs(OUT, exist_ok=True)
sc = bpy.context.scene
rig = bpy.data.objects['Human.rig']
bpy.ops.mesh.primitive_plane_add(size=40, location=(0, 0, 0)); bpy.context.object.name = 'PreviewGround'
fol = bpy.data.objects.new('PreviewFollow', None); sc.collection.objects.link(fol)
c = fol.constraints.new('COPY_LOCATION'); c.target = rig; c.subtarget = 'pelvis'; c.use_z = False
aim = bpy.data.objects.new('PreviewAim', None); sc.collection.objects.link(aim); aim.parent = fol
cam_d = bpy.data.cameras.new('PreviewCam')
cam = bpy.data.objects.new('PreviewCam', cam_d); sc.collection.objects.link(cam); cam.parent = fol
if MODE == 'full':
    cam_d.lens = 35; aim.location = (0, 0, 1.0); cam.location = (1.7, -3.0, 1.35); RX, RY = 480, 640
else:
    sg = 1 if MODE == 'close' else -1
    cam_d.lens = 50; aim.location = (sg * 0.12, -0.08, 1.0); cam.location = (sg * 0.95, -1.05, 1.25); RX, RY = 640, 640
t = cam.constraints.new('TRACK_TO'); t.target = aim; t.track_axis = 'TRACK_NEGATIVE_Z'; t.up_axis = 'UP_Y'
sc.camera = cam
for o in bpy.data.objects:
    for m in getattr(o, 'modifiers', []):
        if m.type == 'SUBSURF': m.render_levels = 1 if o.name in ('Coat', 'CoatPocketBags') else 0
for n in ('Cyclorama', 'KeyLight'):
    o = bpy.data.objects.get(n)
    if o: o.hide_render = True
sc.render.engine = 'BLENDER_WORKBENCH'
sh = sc.display.shading
sh.light = 'STUDIO'; sh.color_type = 'MATERIAL'; sh.show_shadows = False; sh.show_cavity = False
sc.render.resolution_x = RX; sc.render.resolution_y = RY; sc.render.resolution_percentage = 100
sc.render.fps = 24
sc.render.image_settings.file_format = 'FFMPEG'
sc.render.ffmpeg.format = 'MPEG4'; sc.render.ffmpeg.codec = 'H264'; sc.render.ffmpeg.constant_rate_factor = 'MEDIUM'
sc.render.use_stamp = True; sc.render.use_stamp_note = True
for k in ('use_stamp_date', 'use_stamp_time', 'use_stamp_render_time', 'use_stamp_camera', 'use_stamp_lens',
          'use_stamp_scene', 'use_stamp_filename', 'use_stamp_memory', 'use_stamp_hostname'):
    if hasattr(sc.render, k): setattr(sc.render, k, False)
sc.render.use_stamp_frame = True; sc.render.stamp_font_size = 14
acts = sorted([a for a in bpy.data.actions if a.name.startswith('Watcher_Kimodo_') and (not FILT or any(f in a.name for f in FILT))], key=lambda a: a.name)
for a in acts:
    rig.animation_data.action = a
    f0, f1 = a.frame_range; sc.frame_start = int(f0); sc.frame_end = int(f1)
    name = a.name[len('Watcher_Kimodo_'):]
    sc.render.stamp_note_text = 'Kimodo ' + name + '  pockets-v2 (%s, Workbench, retargeted + pocket IK, 24 fps)' % MODE
    sc.render.filepath = os.path.join(OUT, '%s_%s.mp4' % (name, MODE))
    bpy.ops.render.render(animation=True)
    print('PREVIEW wrote', sc.render.filepath, int(f1 - f0 + 1), 'frames')
