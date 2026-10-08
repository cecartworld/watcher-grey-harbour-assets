import bpy, sys, math
from mathutils import Vector, Matrix
a = sys.argv[sys.argv.index('--') + 1:]
out = a[0]; sc = bpy.context.scene
sc.render.engine = 'BLENDER_WORKBENCH'; sc.display.shading.light = 'STUDIO'; sc.display.shading.color_type = 'VERTEX'
sc.render.resolution_x, sc.render.resolution_y = 640, 360; sc.render.film_transparent = False
sc.display.shading.show_cavity = True
R = bpy.data.objects['BUREAU_OF_SAND']
cam_d = bpy.data.cameras.new('chk'); cam_d.lens = 35; cam_d.clip_start = 0.01; cam = bpy.data.objects.new('chk', cam_d); sc.collection.objects.link(cam); sc.camera = cam
def look(loc_local, tgt_local, name, frame=12, hide=()):
    for n in hide: bpy.data.objects[n].hide_render = True
    sc.frame_set(frame)
    p = R.matrix_world @ Vector(loc_local); t = R.matrix_world @ Vector(tgt_local)
    cam.location = p; cam.rotation_euler = (t - p).to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = out + name; bpy.ops.render.render(write_still=True)
    for n in hide: bpy.data.objects[n].hide_render = False
look((0.35, -1.9, 0.75), (0, 0, 0.42), '_ext.png')
look((0.0, -0.9, 1.25), (0, 0.02, 0.15), '_cut.png', hide=('BUREAU_Roof', 'BUREAU_FrontWall', 'BUREAU_Sign'))
look((0.36, -0.21, 0.30), (0.25, -0.075, 0.15), '_crab.png', frame=20, hide=('BUREAU_Roof', 'BUREAU_FrontWall', 'BUREAU_Sign'))
look((0.0, -0.75, 0.46), (0, -0.3, 0.45), '_sign.png')
