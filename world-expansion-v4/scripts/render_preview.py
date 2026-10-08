"""(v4 copy of v3's render_preview.py; adds optional [ink_far] [exposure] args)
Small EEVEE preview of harbour-world-v3.blend from one of the EXP_PreviewCams (the blend itself is not saved).
Run: blender -b harbour-world-v3.blend -t 2 -P scripts/render_preview.py -- <camera> <out.png> [fog_density] [res_x] [res_y] [samples] [frame]
fog_density defaults to the v2/v3 scene value (0.034); the wide establishing shot uses a thinner value so the town reads at ~60-90 m."""
import bpy, sys, resource
a = sys.argv[sys.argv.index('--') + 1:]
cam, out = a[0], a[1]
fog = float(a[2]) if len(a) > 2 else None
rx, ry = (int(a[3]), int(a[4])) if len(a) > 4 else (960, 540)
spp = int(a[5]) if len(a) > 5 else 12
frame = int(a[6]) if len(a) > 6 else 132
sc = bpy.context.scene
sc.camera = bpy.data.objects[cam]
sc.frame_set(frame)
r = sc.render; r.resolution_x, r.resolution_y, r.resolution_percentage = rx, ry, 100
r.filepath = out; r.image_settings.file_format = 'PNG'
ee = sc.eevee; ee.taa_render_samples = spp; ee.volumetric_samples = 24; ee.volumetric_tile_size = '8'; ee.volumetric_end = 160
if fog is not None:
    for n in sc.world.node_tree.nodes:
        if n.type == 'PRINCIPLED_VOLUME': n.inputs['Density'].default_value = fog
# the v2 ink pass fades lines out by ~36 m (depth map range 0..40); stretch it for the long previews so the town keeps its ink
for n in sc.node_tree.nodes:
    if n.type == 'MAP_RANGE' and abs(n.inputs['From Max'].default_value - 40) < 1e-3:
        n.inputs['From Max'].default_value = float(a[7]) if len(a) > 7 else 40.0
if len(a) > 8: sc.view_settings.exposure = float(a[8])
bpy.ops.render.render(write_still=True)
print('RENDERED', cam, out, 'fog', fog, 'maxrss_mb', resource.getrusage(resource.RUSAGE_SELF).ru_maxrss // 1024)
