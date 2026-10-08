"""Quick look-dev render from an ad-hoc camera (the blend is NOT saved).
Run: blender -b harbour-world-v4.blend -t 2 -P scripts/render_test.py -- out.png cx,cy,cz ax,ay,az lens [w h samples fog ink_far frame]"""
import bpy, sys, resource
from mathutils import Vector
a = sys.argv[sys.argv.index('--') + 1:]
out = a[0]; loc = Vector(map(float, a[1].split(','))); aim = Vector(map(float, a[2].split(','))); lens = float(a[3])
w, h, spp = (int(a[4]), int(a[5]), int(a[6])) if len(a) > 6 else (480, 270, 6)
fog = float(a[7]) if len(a) > 7 else None; ink_far = float(a[8]) if len(a) > 8 else 40.0; frame = int(a[9]) if len(a) > 9 else 132
sc = bpy.context.scene
cd = bpy.data.cameras.new('TmpCam'); cd.lens = lens; cd.clip_end = 400
cam = bpy.data.objects.new('TmpCam', cd); sc.collection.objects.link(cam); cam.location = loc
cam.rotation_euler = (aim - loc).to_track_quat('-Z', 'Y').to_euler()
sc.camera = cam; sc.frame_set(frame)
r = sc.render; r.resolution_x, r.resolution_y, r.resolution_percentage = w, h, 100; r.filepath = out; r.image_settings.file_format = 'PNG'
ee = sc.eevee; ee.taa_render_samples = spp; ee.volumetric_samples = 24; ee.volumetric_tile_size = '8'; ee.volumetric_end = 160
if fog is not None:
    for n in sc.world.node_tree.nodes:
        if n.type == 'PRINCIPLED_VOLUME': n.inputs['Density'].default_value = fog
for n in sc.node_tree.nodes:
    if n.type == 'MAP_RANGE' and abs(n.inputs['From Max'].default_value - 40) < 1e-3: n.inputs['From Max'].default_value = ink_far
bpy.ops.render.render(write_still=True)
print('RENDERED', out, 'maxrss_mb', resource.getrusage(resource.RUSAGE_SELF).ru_maxrss // 1024)
