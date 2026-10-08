"""v6 preview renderer (v5 renderer + v6 compositor hooks): same args as v4 render_preview.py, plus optional keyword args after them:
  cam_local=px,py,pz,tx,ty,tz,lens  -> create a camera in BUREAU_OF_SAND-local space (metres) and use it
  cam_world=px,py,pz,tx,ty,tz,lens  -> same, in Blender world space
  hide=NameA,NameB                   -> hide these objects (and their children) for the render, e.g. BUREAU_Roof
  closeup=world_strength,fog_k       -> preview-only close-up lighting (scripts/preview_lighting_v6.py): world volume off,
                                        world/ambient strength raised, fog re-applied as depth fog in the compositor. No lights added.
The blend is never saved."""
import bpy, sys, resource
from mathutils import Vector
a = sys.argv[sys.argv.index('--') + 1:]
kw = dict(x.split('=', 1) for x in a if '=' in x); a = [x for x in a if '=' not in x]
cam, out = a[0], a[1]
fog = float(a[2]) if len(a) > 2 and a[2] != '-' else None
rx, ry = (int(a[3]), int(a[4])) if len(a) > 4 else (960, 540)
spp = int(a[5]) if len(a) > 5 else 12
frame = int(a[6]) if len(a) > 6 else 132
sc = bpy.context.scene
if 'cam_local' in kw or 'cam_world' in kw:
    v = [float(t) for t in kw.get('cam_local', kw.get('cam_world')).split(',')]
    from mathutils import Matrix
    M = bpy.data.objects['BUREAU_OF_SAND'].matrix_world if 'cam_local' in kw else Matrix.Identity(4)
    p, t = M @ Vector(v[0:3]), M @ Vector(v[3:6])
    cd = bpy.data.cameras.new(cam); cd.lens = v[6] if len(v) > 6 else 35; cd.clip_start = 0.02
    o = bpy.data.objects.new(cam, cd); sc.collection.objects.link(o)
    o.location = p; o.rotation_euler = (t - p).to_track_quat('-Z', 'Y').to_euler()
    print('CAM_WORLD', tuple(round(c, 3) for c in p), '->', tuple(round(c, 3) for c in t))
sc.camera = bpy.data.objects[cam]
for n in [s for s in kw.get('hide', '').split(',') if s]:
    ob = bpy.data.objects[n]
    for x in [ob] + list(ob.children_recursive): x.hide_render = True
sc.frame_set(frame)
r = sc.render; r.resolution_x, r.resolution_y, r.resolution_percentage = rx, ry, 100
r.filepath = out; r.image_settings.file_format = 'PNG'
ee = sc.eevee; ee.taa_render_samples = spp; ee.volumetric_samples = 24; ee.volumetric_tile_size = '8'; ee.volumetric_end = 160
if fog is not None:
    for n in sc.world.node_tree.nodes:
        if n.type == 'PRINCIPLED_VOLUME': n.inputs['Density'].default_value = fog
for n in sc.node_tree.nodes:
    if n.type == 'MAP_RANGE' and abs(n.inputs['From Max'].default_value - 40) < 1e-3:
        n.inputs['From Max'].default_value = float(a[7]) if len(a) > 7 else 40.0
if len(a) > 8: sc.view_settings.exposure = float(a[8])
if 'closeup' in kw:
    import os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import preview_lighting_v6 as PL
    ws, fk = [float(t) for t in kw['closeup'].split(',')]
    PL.apply(sc, ws, fk)
bpy.ops.render.render(write_still=True)
print('RENDERED', cam, out, 'fog', fog, 'maxrss_mb', resource.getrusage(resource.RUSAGE_SELF).ru_maxrss // 1024)
