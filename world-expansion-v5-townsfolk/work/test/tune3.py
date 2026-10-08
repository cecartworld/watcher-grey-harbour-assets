import bpy
from mathutils import Vector
sc=bpy.context.scene; M=bpy.data.objects['BUREAU_OF_SAND'].matrix_world
r=sc.render; r.resolution_x,r.resolution_y=480,270
ee=sc.eevee; ee.taa_render_samples=8; ee.volumetric_samples=24; ee.volumetric_tile_size='8'; ee.volumetric_end=160
nt=sc.world.node_tree; bg=[n for n in nt.nodes if n.type=='BACKGROUND'][0]; vol=[n for n in nt.nodes if n.type=='PRINCIPLED_VOLUME'][0]
p,t=M@Vector((0.3,-1.6,0.55)),M@Vector((0,0,0.42))
cd=bpy.data.cameras.new('t'); cd.lens=40; cd.clip_start=0.02; o=bpy.data.objects.new('t',cd); sc.collection.objects.link(o)
o.location=p; o.rotation_euler=(t-p).to_track_quat('-Z','Y').to_euler(); sc.camera=o; sc.frame_set(12)
print('WORLDPROBE', getattr(sc.world,'probe_resolution',None), 'shadow', getattr(ee,'use_shadows',None), 'fast_gi', getattr(ee,'use_fast_gi',None))
J=[('f1',6,0.001,0.6,'AgX'),('f2',6,0.002,0.8,'AgX'),('f3',8,0.0035,1.0,'AgX'),('cut',6,0.002,0.8,'AgX')]
for name,ws,fog,ex,vt in J:
    if name=='cut':
        for nm in ['BUREAU_Roof','BUREAU_FrontWall']:
            ob=bpy.data.objects[nm]
            for x in [ob]+list(ob.children_recursive): x.hide_render=True
        p,t=M@Vector((0.0,-0.75,0.55)),M@Vector((0,0,0.15)); o.location=p; o.rotation_euler=(t-p).to_track_quat('-Z','Y').to_euler(); cd.lens=30
    bg.inputs['Strength'].default_value=ws; vol.inputs['Density'].default_value=fog
    sc.view_settings.view_transform=vt
    if vt=='AgX': sc.view_settings.look='AgX - Medium High Contrast'
    sc.view_settings.exposure=ex
    r.filepath='/workspace/watcher-grey-harbour/world-expansion-v5-townsfolk/work/test/t3_%s.png'%name; bpy.ops.render.render(write_still=True)
