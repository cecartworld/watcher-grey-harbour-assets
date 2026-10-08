import bpy, sys, math
from mathutils import Vector
argv=sys.argv[sys.argv.index('--')+1:]
outp=argv[0]; frames=[int(x) for x in argv[1].split(',')]; view=argv[2] if len(argv)>2 else 'side'
sc=bpy.context.scene
sc.render.engine='BLENDER_WORKBENCH'
sc.display.shading.light='STUDIO'; sc.display.shading.color_type='MATERIAL'
sc.render.resolution_x=420; sc.render.resolution_y=640; sc.render.resolution_percentage=100
bpy.ops.mesh.primitive_plane_add(size=40, location=(0,0,0))
bpy.ops.mesh.primitive_grid_add(x_subdivisions=80,y_subdivisions=80,size=40, location=(0,0,0.001))
cam_d=bpy.data.cameras.new('c'); cam_d.type='ORTHO'; cam_d.ortho_scale=2.3
cam=bpy.data.objects.new('c',cam_d); sc.collection.objects.link(cam); sc.camera=cam
rig=bpy.data.objects['Human.rig']
for f in frames:
    sc.frame_set(f)
    p=rig.matrix_world@rig.pose.bones['pelvis'].head
    if view=='side': cam.location=(p.x+6,p.y,0.95); cam.rotation_euler=(math.radians(90),0,math.radians(90))
    elif view=='front': cam.location=(p.x,p.y-6,0.95); cam.rotation_euler=(math.radians(90),0,0)
    else: cam.location=(p.x+4,p.y-4,0.3); cam.rotation_euler=(math.radians(88),0,math.radians(45))
    sc.render.filepath=f'{outp}_{f:03d}.png'; bpy.ops.render.render(write_still=True)
