"""Render-only staging: opens harbour-world-v6.blend, appends the PSY-CORP rig at its placement, saves work/render/psycorp61.blend.
The world blend is never saved; the rig is NOT part of any world GLB (own file psycorp/psycorp_rig_v6.glb)."""
import bpy, os
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
with bpy.data.libraries.load(os.path.join(ROOT, 'psycorp', 'psycorp_rig_v6.blend'), link=False) as (src, dst):
    dst.objects = [n for n in src.objects if n.startswith('PSYCORP_')]
col = bpy.data.collections.new('PREVIEW_PsyCorp'); bpy.context.scene.collection.children.link(col)
for o in dst.objects: col.objects.link(o)
r = bpy.data.objects['PSYCORP_RigRoot']; print('ROOT', tuple(r.location))
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(ROOT, 'work', 'render', 'psycorp61.blend'))
