import bpy, sys
a = sys.argv[sys.argv.index('--') + 1:]
sc = bpy.context.scene; sc.camera = bpy.data.objects[a[0]]
sc.render.engine = 'BLENDER_WORKBENCH'; sc.display.shading.light = 'FLAT'; sc.display.shading.color_type = 'RANDOM'
sc.render.resolution_x, sc.render.resolution_y = 480, 270; sc.render.use_compositing = False
for o in bpy.data.objects:
    if o.name.startswith(('COL_', 'GroundMist')): o.hide_render = True
sc.frame_set(int(a[2]) if len(a) > 2 else 12); sc.render.filepath = a[1]; bpy.ops.render.render(write_still=True)
