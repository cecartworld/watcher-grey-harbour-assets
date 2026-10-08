"""quick Workbench check shot of a blend (vertex colours): -- out.png cx cy cz tx ty tz ortho_scale [W H] [ACTION:frame]   (Godot coords)"""
import bpy, sys, math
from mathutils import Vector
a = sys.argv[sys.argv.index('--') + 1:]; out = a[0]; c = [float(v) for v in a[1:4]]; t = [float(v) for v in a[4:7]]; osc = float(a[7])
W, H = (int(a[8]), int(a[9])) if len(a) > 9 else (800, 800)
sc = bpy.context.scene
if len(a) > 10:
    an, fr = a[10].split(':')
    for o in sc.objects:
        if o.type == 'ARMATURE':
            o.animation_data_create(); o.animation_data.action = bpy.data.actions[an]
            for tr in o.animation_data.nla_tracks: tr.mute = True
    sc.frame_set(int(fr))
for o in sc.objects:
    if o.type == 'MESH':
        if o.name.startswith('COL_'): o.hide_render = True
        ca = o.data.color_attributes
        if len(ca): ca.active_color = ca[0]
g = lambda p: Vector((p[0], -p[2], p[1]))
cd = bpy.data.cameras.new('C'); cd.type = 'ORTHO' if osc > 0 else 'PERSP'; cd.ortho_scale = abs(osc); cd.lens = 50
cam = bpy.data.objects.new('C', cd); sc.collection.objects.link(cam); sc.camera = cam
cam.location = g(c); cam.rotation_euler = (g(t) - g(c)).to_track_quat('-Z', 'Y').to_euler()
r = sc.render; r.engine = 'BLENDER_WORKBENCH'; r.resolution_x = W; r.resolution_y = H; r.filepath = out
s = sc.display.shading; s.light = 'FLAT'; s.color_type = 'VERTEX'
sc.world = sc.world or bpy.data.worlds.new('W'); sc.world.color = (0.25, 0.22, 0.3); sc.view_settings.view_transform = 'Standard'
bpy.ops.render.render(write_still=True); print('SHOT', out)
