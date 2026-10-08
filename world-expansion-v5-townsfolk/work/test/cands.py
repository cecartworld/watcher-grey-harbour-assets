import bpy
from mathutils import Vector
sc=bpy.context.scene
sc.render.engine='BLENDER_WORKBENCH'; sc.display.shading.light='STUDIO'; sc.display.shading.color_type='MATERIAL'
sc.render.resolution_x,sc.render.resolution_y=480,270; sc.render.use_compositing=False
for o in bpy.data.objects:
    if o.name.startswith(('COL_','GroundMist')): o.hide_render=True
sc.frame_set(12)
C=[((34.0,-37.5,1.1),(39.5,-28.5,-0.4),32),((45.5,-36.5,1.0),(38.5,-28.0,-0.4),30),((38.0,-35.0,0.8),(39.0,-27.5,-0.3),26)]
for i,(p,t,l) in enumerate(C):
    cd=bpy.data.cameras.new('c%d'%i); cd.lens=l; o=bpy.data.objects.new('c%d'%i,cd); sc.collection.objects.link(o)
    o.location=p; o.rotation_euler=(Vector(t)-Vector(p)).to_track_quat('-Z','Y').to_euler()
    sc.camera=o; sc.render.filepath='/workspace/watcher-grey-harbour/world-expansion-v5-townsfolk/work/test/cand%d.png'%i; bpy.ops.render.render(write_still=True)
