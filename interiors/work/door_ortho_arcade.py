import bpy
from mathutils import Vector
V6 = '/workspace/watcher-grey-harbour/world-expansion-v6/harbour-world-v6.blend'
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
with bpy.data.libraries.load(V6, link=False) as (src, dst):
    dst.objects = [n for n in src.objects if n.startswith('V4F_Tavern') or n in ('PF_Tavern_Body',)]
sc = bpy.context.scene
for o in dst.objects: sc.collection.objects.link(o)
cam = bpy.data.objects.new('C', bpy.data.cameras.new('C')); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = 'ORTHO'; cam.data.ortho_scale = 9.6
cam.location = (-15.3, -20.0, 1.4); cam.rotation_euler = (1.5708, 0, 0)   # looking +Y blender = +Z godot... godot z = -blender y; camera at godot z 20 looking +Z godot = -Y blender
cam.rotation_euler = (1.5708, 0, 3.14159); cam.location = (-13.9, -20.0, 1.9)
sc.render.engine = 'BLENDER_WORKBENCH'; sc.display.shading.light = 'STUDIO'; sc.display.shading.color_type = 'MATERIAL'
sc.display.shading.show_cavity = True
sc.render.resolution_x = 960; sc.render.resolution_y = 400
sc.render.filepath = '/workspace/watcher-grey-harbour/interiors/work/arcade_front_ortho.png'; bpy.ops.render.render(write_still=True)
