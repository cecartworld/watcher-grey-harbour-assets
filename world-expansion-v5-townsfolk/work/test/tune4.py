import bpy, sys
sys.path.insert(0,'/workspace/watcher-grey-harbour/world-expansion-v5-townsfolk/scripts')
import preview_lighting_v5 as PL
from mathutils import Vector
sc=bpy.context.scene; M=bpy.data.objects['BUREAU_OF_SAND'].matrix_world
r=sc.render; r.resolution_x,r.resolution_y=480,270
ee=sc.eevee; ee.taa_render_samples=8
PL.apply(sc, 4.0, 0.08, 0.9)
bg=[n for n in sc.world.node_tree.nodes if n.type=='BACKGROUND'][0]
cd=bpy.data.cameras.new('t'); cd.clip_start=0.02; o=bpy.data.objects.new('t',cd); sc.collection.objects.link(o); sc.camera=o; sc.frame_set(12)
def cam(p,t,l):
    p,t=M@Vector(p),M@Vector(t); o.location=p; o.rotation_euler=(t-p).to_track_quat('-Z','Y').to_euler(); cd.lens=l
for name,ws,ex,cut in [('e4',4,0.3,0),('e7',7,0.0,0),('c4',4,0.6,1),('c7',7,0.6,1)]:
    bg.inputs['Strength'].default_value=ws; sc.view_settings.exposure=ex
    for nm in ['BUREAU_Roof','BUREAU_FrontWall']:
        ob=bpy.data.objects[nm]
        for x in [ob]+list(ob.children_recursive): x.hide_render=bool(cut)
    if cut: cam((0.0,-0.75,0.55),(0,0,0.15),30)
    else: cam((0.3,-1.6,0.55),(0,0,0.42),40)
    r.filepath='/workspace/watcher-grey-harbour/world-expansion-v5-townsfolk/work/test/t4_%s.png'%name; bpy.ops.render.render(write_still=True)
