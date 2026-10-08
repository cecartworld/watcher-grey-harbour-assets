"""Quick, low-cost Workbench previews of the retargeted UniMate actions on the Watcher (no EEVEE).
Run: blender -b <retarget.blend> -P preview_workbench.py -- <out_dir> [res_x res_y] [action_substring ...]
Writes <out_dir>/<action>.mp4 (24 fps, H.264), 3/4-front camera following the pelvis on the ground plane."""
import bpy, sys, os
argv = sys.argv[sys.argv.index('--') + 1:]
OUT = argv[0]; RX = int(argv[1]) if len(argv) > 1 else 480; RY = int(argv[2]) if len(argv) > 2 else 640
FILT = argv[3:]
os.makedirs(OUT, exist_ok=True)
sc = bpy.context.scene
rig = bpy.data.objects['Human.rig']
# ground
bpy.ops.mesh.primitive_plane_add(size=40, location=(0, 0, 0)); ground = bpy.context.object; ground.name = 'PreviewGround'
# follow empty (pelvis XY), aim empty, camera
fol = bpy.data.objects.new('PreviewFollow', None); sc.collection.objects.link(fol)
c = fol.constraints.new('COPY_LOCATION'); c.target = rig; c.subtarget = 'pelvis'; c.use_z = False
aim = bpy.data.objects.new('PreviewAim', None); sc.collection.objects.link(aim); aim.parent = fol; aim.location = (0, 0, 1.0)
cam_d = bpy.data.cameras.new('PreviewCam'); cam_d.lens = 35
cam = bpy.data.objects.new('PreviewCam', cam_d); sc.collection.objects.link(cam); cam.parent = fol
cam.location = (1.7, -3.0, 1.35)
t = cam.constraints.new('TRACK_TO'); t.target = aim; t.track_axis = 'TRACK_NEGATIVE_Z'; t.up_axis = 'UP_Y'
sc.camera = cam
# preview speed: drop render-time subdivision
for o in bpy.data.objects:
    for m in getattr(o, 'modifiers', []):
        if m.type == 'SUBSURF': m.render_levels = 0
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
sc.render.use_stamp_frame = True
sc.render.stamp_font_size = 14
acts = [a for a in bpy.data.actions if a.name.startswith('Watcher_UniMate_') and (not FILT or any(f in a.name for f in FILT))]
acts.sort(key=lambda a: a.name)
for a in acts:
    rig.animation_data.action = a
    f0, f1 = a.frame_range
    sc.frame_start = int(f0); sc.frame_end = int(f1)
    name = a.name[len('Watcher_UniMate_'):]
    sc.render.stamp_note_text = 'UniMate ' + name + '  (Workbench preview, retargeted, 24 fps)'
    sc.render.filepath = os.path.join(OUT, name + '.mp4')
    bpy.ops.render.render(animation=True)
    print('PREVIEW wrote', sc.render.filepath, int(f1 - f0 + 1), 'frames')
