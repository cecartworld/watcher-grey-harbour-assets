import bpy, math
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath='/workspace/watcher-grey-harbour/polyfork-harbour/harbour-set.glb')
sc=bpy.context.scene; sc.render.engine='BLENDER_WORKBENCH'
sc.display.shading.color_type='VERTEX'; sc.display.shading.light='STUDIO'
sc.render.resolution_x=960; sc.render.resolution_y=540
cd=bpy.data.cameras.new('c'); cd.lens=24; c=bpy.data.objects.new('c',cd); sc.collection.objects.link(c); sc.camera=c
c.location=(7,-14,6); c.rotation_euler=(math.radians(72),0,math.radians(28))
sc.render.filepath='/workspace/watcher-grey-harbour/polyfork-harbour/work/test/glb_preview.png'
bpy.ops.render.render(write_still=True)
