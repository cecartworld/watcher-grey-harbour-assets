"""Pre-step for rig-walk/scripts/export_game.py: swap in the v2 ashen skin + grey brows before the game export.
Run: blender -b ../rig-walk/work/char_anim.blend -P scripts/glb_v2_skin.py -P ../rig-walk/scripts/export_game.py -- <out_dir>"""
import bpy, os
ROOT = '/workspace/watcher-grey-harbour/polyfork-harbour'
m = bpy.data.materials['Human.body']; n = m.node_tree.nodes['DiffuseTexture']
n.image = bpy.data.images.load(os.path.join(ROOT, 'textures/watcher_skin_ashen.png'), check_existing=True); print('GLBV2 skin', n.image.name)
for n in bpy.data.materials['Human.eyebrow009'].node_tree.nodes:
    if n.type == 'TEX_IMAGE' and n.image and 'brow' in n.image.name.lower():
        n.image = bpy.data.images.load(os.path.join(ROOT, 'textures/watcher_brows_grey.png'), check_existing=True); print('GLBV2 brows')
print('GLBV2 eyes material:', [s.material.name for s in bpy.data.objects['Human.high-poly'].material_slots if s.material])
