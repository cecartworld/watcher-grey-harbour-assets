import bpy
from mathutils import Vector
sc=bpy.context.scene; M=bpy.data.objects['BUREAU_OF_SAND'].matrix_world
sc.render.engine='BLENDER_WORKBENCH'; sc.display.shading.light='STUDIO'; sc.display.shading.color_type='MATERIAL'
sc.render.resolution_x,sc.render.resolution_y=480,270; sc.render.use_compositing=False
for o in bpy.data.objects:
    if o.name.startswith(('COL_','GroundMist')): o.hide_render=True
cd=bpy.data.cameras.new('t'); cd.clip_start=0.01; o=bpy.data.objects.new('t',cd); sc.collection.objects.link(o); sc.camera=o
J=[('door',(0.2,-1.25,0.3),(-0.04,0,0.17),40,121),('lunch',(1.3,-1.9,0.45),(0.45,-0.75,0.1),35,313),('top',(0.4,-0.5,2.2),(0.4,-0.5,0),30,313)]
for n,p,t,l,f in J:
    sc.frame_set(f); p,t=M@Vector(p),M@Vector(t); o.location=p; o.rotation_euler=(t-p).to_track_quat('-Z','Y').to_euler(); cd.lens=l
    sc.render.filepath='/workspace/watcher-grey-harbour/world-expansion-v5-townsfolk/work/test/wb_%s.png'%n; bpy.ops.render.render(write_still=True)
