"""Workbench pose check: for every NLA clip of a v5 townsperson blend, render a few frames (side + 3/4 front) into one sheet.
blender -b work/src/<Name>.blend -t 2 --factory-startup -P check_clips.py -- out.png [clip_substring] [nframes]"""
import bpy, sys, math, os
from mathutils import Vector
a = sys.argv[sys.argv.index('--') + 1:]; OUT = a[0]; FILT = a[1] if len(a) > 1 else ''; NFR = int(a[2]) if len(a) > 2 else 6
sc = bpy.context.scene
rig = [o for o in sc.objects if o.type == 'ARMATURE'][0]; ad = rig.animation_data
sc.render.engine = 'BLENDER_WORKBENCH'; sc.display.shading.light = 'STUDIO'; sc.display.shading.color_type = 'MATERIAL'
sc.display.shading.show_shadows = False
sc.render.resolution_x, sc.render.resolution_y = 200, 300; sc.render.film_transparent = False
w = bpy.data.worlds.new('W'); sc.world = w; w.color = (0.55, 0.58, 0.62)
cam = bpy.data.objects.new('Cam', bpy.data.cameras.new('Cam')); sc.collection.objects.link(cam); sc.camera = cam; cam.data.lens = 50
# ground plane
me = bpy.data.meshes.new('G'); me.from_pydata([(-3, -3, 0), (3, -3, 0), (3, 3, 0), (-3, 3, 0)], [], [(0, 1, 2, 3)])
g = bpy.data.objects.new('G', me); sc.collection.objects.link(g)
h = 1.0 if 'Girl' in rig.name or 'Boy' in rig.name else 1.0
tracks = [t for t in ad.nla_tracks if FILT in t.name]
tiles = []
for t in tracks:
    for t2 in ad.nla_tracks: t2.mute = (t2 != t)
    st = t.strips[0]; f0, f1 = int(st.frame_start), int(st.frame_end)
    row = []
    for view in (90, -30):
        for k in range(NFR):
            f = f0 + int((f1 - f0) * k / NFR)
            sc.frame_set(f)
            ang = math.radians(view - 90)
            hh = 0.85 if rig.dimensions.z > 1.4 else 0.6
            dist = 3.6 if hh > 0.7 else 2.6
            cam.location = Vector((math.cos(ang) * dist, math.sin(ang) * dist, hh + 0.1))
            d = Vector((0, 0, hh)) - cam.location; cam.rotation_euler = d.to_track_quat('-Z', 'Y').to_euler()
            p = '/tmp/cc_%s_%d_%d.png' % (t.name, view, k); sc.render.filepath = p; bpy.ops.render.render(write_still=True); row.append(p)
    tiles.append((t.name, row))
import json
json.dump(dict(out=OUT, nfr=NFR, tiles=tiles), open(OUT + '.json', 'w'))
print('TILES', OUT + '.json')
