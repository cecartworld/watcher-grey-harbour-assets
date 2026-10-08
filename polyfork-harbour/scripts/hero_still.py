"""Hero still: one frame of the shot re-rendered at full res with more TAA samples.
Run: blender -b harbour-set.blend -P scripts/hero_still.py -- <frame> <samples> <out.png>"""
import bpy, sys
a = sys.argv[sys.argv.index('--') + 1:]
sc = bpy.context.scene; sc.frame_set(int(a[0])); sc.eevee.taa_render_samples = int(a[1])
sc.render.resolution_percentage = 100; sc.render.filepath = a[2]
bpy.ops.render.render(write_still=True); print('HERO', a)
