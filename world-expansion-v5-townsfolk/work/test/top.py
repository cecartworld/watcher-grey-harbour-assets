import bpy
from mathutils import Vector
sc=bpy.context.scene
cam=bpy.data.cameras.new('T'); cam.type='ORTHO'; cam.ortho_scale=34
o=bpy.data.objects.new('TopCam',cam); sc.collection.objects.link(o); o.location=(35,-29,40); sc.camera=o
sc.render.engine='BLENDER_WORKBENCH'; sc.display.shading.light='FLAT'; sc.display.shading.color_type='RANDOM'
sc.render.resolution_x,sc.render.resolution_y=680,480
for ob in bpy.data.objects:
    if ob.name.startswith(('COL_','GroundMist','Fog','Sky')) or 'Roof' in ob.name: ob.hide_render=True
sc.frame_set(12)
for ob in bpy.data.objects:
    if ob.name.startswith('TF_') and ob.type=='ARMATURE': print('TF', ob.name, tuple(round(v,2) for v in ob.matrix_world.translation))
sc.render.filepath='/workspace/watcher-grey-harbour/world-expansion-v5-townsfolk/work/test/top_beach.png'; bpy.ops.render.render(write_still=True)
