import bpy
from mathutils import Vector
sc=bpy.context.scene; M=bpy.data.objects['BUREAU_OF_SAND'].matrix_world
r=sc.render; r.resolution_x,r.resolution_y=480,270
ee=sc.eevee; ee.taa_render_samples=8; ee.volumetric_samples=24; ee.volumetric_tile_size='8'; ee.volumetric_end=160
bg=[n for n in sc.world.node_tree.nodes if n.type=='BACKGROUND'][0]
vol=[n for n in sc.world.node_tree.nodes if n.type=='PRINCIPLED_VOLUME'][0]
def cam(p,t,l,local):
    p,t=Vector(p),Vector(t)
    if local: p,t=M@p,M@t
    cd=bpy.data.cameras.new('t'); cd.lens=l; cd.clip_start=0.02; o=bpy.data.objects.new('t',cd); sc.collection.objects.link(o)
    o.location=p; o.rotation_euler=(t-p).to_track_quat('-Z','Y').to_euler(); sc.camera=o
def hide(names,h):
    for n in names:
        ob=bpy.data.objects[n]
        for x in [ob]+list(ob.children_recursive): x.hide_render=h
J=[('ext_a',(0.3,-1.6,0.55),(0,0,0.42),40,True,[],0.006,1.0,12,4.0),
   ('ext_b',(0.3,-1.6,0.55),(0,0,0.42),40,True,[],0.006,1.5,12,8.0),
   ('cut_a',(0.0,-0.75,0.55),(0,0.0,0.15),30,True,['BUREAU_Roof','BUREAU_FrontWall'],0.006,1.0,12,4.0),
   ('cut_b',(0.0,-0.75,0.55),(0,0.0,0.15),30,True,['BUREAU_Roof','BUREAU_FrontWall'],0.006,1.5,12,8.0),
   ('pier_a',(7.0,-8.0,0.2),(0,-15.2,-1.0),28,False,[],0.02,0.8,132,1.0),
   ('pier_b',(7.0,-8.0,0.2),(0,-15.2,-1.0),28,False,[],0.02,0.8,132,3.0)]
for name,p,t,l,loc,hd,fog,ex,fr,ws in J:
    bg.inputs['Strength'].default_value=ws
    hide(['BUREAU_Roof','BUREAU_FrontWall'],False); hide(hd,True)
    cam(p,t,l,loc); vol.inputs['Density'].default_value=fog; sc.view_settings.exposure=ex; sc.frame_set(fr)
    r.filepath='/workspace/watcher-grey-harbour/world-expansion-v5-townsfolk/work/test/tune_%s.png'%name; bpy.ops.render.render(write_still=True)
