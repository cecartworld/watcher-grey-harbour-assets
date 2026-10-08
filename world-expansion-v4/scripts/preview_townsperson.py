"""Turntable-ish check render of one townsperson .blend (work/townsfolk_src/<Name>.blend): 3 views (front 3/4, side, back)
at a walk frame + idle.  blender -b <Name>.blend -t 2 -P preview_townsperson.py -- out.png [frame]"""
import bpy, sys, math
from mathutils import Vector
argv = sys.argv[sys.argv.index('--') + 1:]; OUT = argv[0]; FR = int(argv[1]) if len(argv) > 1 else 8
sc = bpy.context.scene
rig = [o for o in sc.objects if o.type == 'ARMATURE'][0]
ad = rig.animation_data
walk = [t for t in ad.nla_tracks if t.name.endswith('_Walk')][0]
for t in ad.nla_tracks: t.mute = (t != walk)
sc.frame_set(FR)
sc.render.engine = 'BLENDER_EEVEE_NEXT' if 'BLENDER_EEVEE_NEXT' in [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties['engine'].enum_items] else 'BLENDER_EEVEE'
sc.render.resolution_x, sc.render.resolution_y = 360, 540; sc.render.film_transparent = False
sc.eevee.taa_render_samples = 8
w = bpy.data.worlds.new('W'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (0.35, 0.38, 0.42, 1)
sun = bpy.data.objects.new('Sun', bpy.data.lights.new('Sun', 'SUN')); sc.collection.objects.link(sun); sun.rotation_euler = (0.9, 0.2, 0.6); sun.data.energy = 3
cam = bpy.data.objects.new('Cam', bpy.data.cameras.new('Cam')); sc.collection.objects.link(cam); sc.camera = cam; cam.data.lens = 50
h = rig.get('height', 1.7)
import os
paths = []
for k, ang in enumerate((-35, 90, 180)):
    a = math.radians(ang - 90)
    cam.location = Vector((math.cos(a) * 3.6, math.sin(a) * 3.6, 1.0))
    d = Vector((0, 0, 0.85)) - cam.location; cam.rotation_euler = d.to_track_quat('-Z', 'Y').to_euler()
    p = OUT.replace('.png', '_%d.png' % k); sc.render.filepath = p; bpy.ops.render.render(write_still=True); paths.append(p)
print("VIEWS", paths)
