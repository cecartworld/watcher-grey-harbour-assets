import bpy, math, sys
from mathutils import Vector
sc=bpy.context.scene
sc.frame_set(100)
cd=bpy.data.cameras.new('PTC'); cd.lens=40; c=bpy.data.objects.new('PTC',cd); sc.collection.objects.link(c)
tgt=Vector((1.2,22.0,2.6))
for name,pos in (('front',(0.3,15.0,2.4)),('side',(5.5,20.0,2.6))):
    c.location=pos; d=tgt-Vector(pos); c.rotation_euler=d.to_track_quat('-Z','Y').to_euler()
    sc.camera=c; sc.render.resolution_percentage=40; sc.render.filepath='//work/test/pt_close_%s.png'%name
    bpy.ops.render.render(write_still=True)
