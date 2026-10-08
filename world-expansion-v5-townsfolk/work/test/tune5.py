import bpy
from mathutils import Vector
sc=bpy.context.scene; M=bpy.data.objects['BUREAU_OF_SAND'].matrix_world
r=sc.render; r.resolution_x,r.resolution_y=480,270; sc.eevee.taa_render_samples=4
c=sc.node_tree; comp=c.nodes['Composite']
cd=bpy.data.cameras.new('t'); cd.clip_start=0.02; cd.lens=40; o=bpy.data.objects.new('t',cd); sc.collection.objects.link(o); sc.camera=o; sc.frame_set(12)
p,t=M@Vector((0.3,-1.6,0.55)),M@Vector((0,0,0.42)); o.location=p; o.rotation_euler=(t-p).to_track_quat('-Z','Y').to_euler()
vol=[n for n in sc.world.node_tree.nodes if n.type=='PRINCIPLED_VOLUME'][0]
r2=c.nodes['Color Ramp']; print('INKRAMP',[(round(e.position,2),round(e.color[0],2)) for e in r2.color_ramp.elements])
for nm in ['Math','Math.003','Math.004']:
    n=c.nodes[nm]; print(nm,[ (i.is_linked, i.default_value) for i in n.inputs])
for dens,tag in [(0.006,'fog'),(0.0,'nofog')]:
    vol.inputs['Density'].default_value=dens
    for src,nm in [('Math.004','ink'),('Map Range.001','nrm'),('Map Range.002','dep')]:
        c.links.new(c.nodes[src].outputs[0], comp.inputs[0])
        r.filepath='/workspace/watcher-grey-harbour/world-expansion-v5-townsfolk/work/test/t5_%s_%s.png'%(tag,nm); bpy.ops.render.render(write_still=True)
