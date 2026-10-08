import bpy, sys
sc = bpy.context.scene
cam = bpy.data.objects['PreviewCam_Water']; sc.camera = cam
sc.render.engine = 'BLENDER_WORKBENCH'
sc.display.shading.light = 'FLAT'; sc.display.shading.color_type = 'RANDOM'
sc.render.resolution_x, sc.render.resolution_y = int(sys.argv[-3]), int(sys.argv[-2]); sc.render.resolution_percentage = 100
sc.render.use_freestyle = False
for o in bpy.data.objects:
    if o.name.startswith(('COL_', 'GroundMist')) or o.name == 'Water': o.hide_render = True
sc.render.filepath = sys.argv[-1]
bpy.ops.render.render(write_still=True)
