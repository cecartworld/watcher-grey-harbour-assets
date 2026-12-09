"""Close the alcove Salvoltar cabinet and paint the jar interior.

Imports glb/INT_ARCADE_Salvoltar_Cabinet.glb (does not rebuild INT_ARCADE.glb),
adds a warm back wall, melting-clock and eyeball murals, a neon-purple orb,
and Speaker / TicketSlot / CoinSlot empties. Safe to re-run: it removes the
previous dress nodes first.

blender -b --factory-startup -P dress_salvoltar_cabinet.py
"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(HERE); sys.path.insert(0, HERE)
import bpy
from mathutils import Vector
import arcade_kit as K
from arcade_kit import MB, g
bpy.ops.wm.read_factory_settings(use_empty=True)
cab_path = os.path.join(ROOT, 'glb', 'INT_ARCADE_Salvoltar_Cabinet.glb')
mural_path = os.path.join(ROOT, 'glb', 'Salvoltar_1Groten_murals.png')
rects = os.path.join(HERE, 'salvoltar_1groten_mural_rects.json')
bpy.ops.import_scene.gltf(filepath=cab_path)
root = next(o for o in bpy.data.objects if o.type == 'EMPTY' and 'Salvoltar_Cabinet' in o.name and o.parent is None)
# drop a previous dress so a second run does not stack walls
for o in list(bpy.data.objects):
    if o.name.startswith('INT_ARCADE_Salvoltar_Jar') or o.name in (
            'INT_ARCADE_Salvoltar_Speaker', 'INT_ARCADE_Salvoltar_TicketSlot', 'INT_ARCADE_Salvoltar_CoinSlot'):
        bpy.data.objects.remove(o, do_unlink=True)
for mat in bpy.data.materials:
    if 'Orb' in mat.name and mat.use_nodes:
        b = mat.node_tree.nodes.get('Principled BSDF')
        if b:
            b.inputs['Emission Color'].default_value = (0.62, 0.05, 1.0, 1)
            b.inputs['Emission Strength'].default_value = 8.0
            b.inputs['Base Color'].default_value = (0.62, 0.05, 1.0, 1)
K.ATL.clear(); K.ATL.update(__import__('json').load(open(rects)))
M_WALL = K.mat_vc('INT_ARCADE_Salvoltar_JarWall_VC')
M_MURAL = K.mat_vc('INT_ARCADE_Salvoltar_JarMurals', mural_path)
wall = MB(); wall.boxg(-0.46, 0.46, 1.08, 2.30, -0.42, -0.33, (0.72, 0.34, 0.16))
wo = wall.tomesh('INT_ARCADE_Salvoltar_JarBack', [M_WALL], parent=root)
mu = MB(uv=True)
mu.sign('mural_back', (0, 1.72, -0.318), 0.82, 1.0, (0, 0, 1))
mu.sign('mural_clocks', (-0.40, 1.68, -0.02), 0.40, 0.95, (1, 0, 0))
mu.sign('mural_eyes', (0.40, 1.68, -0.02), 0.40, 0.95, (-1, 0, 0))
mo = mu.tomesh('INT_ARCADE_Salvoltar_JarMurals', [M_MURAL], parent=root)
def empty(name, x, y, z):
    e = bpy.data.objects.new(name, None); bpy.context.scene.collection.objects.link(e)
    e.parent = root; e.location = g(x, y, z); e.empty_display_size = 0.06
    return e
empty('INT_ARCADE_Salvoltar_Speaker', 0.0, 0.60, 0.43)
empty('INT_ARCADE_Salvoltar_TicketSlot', 0.27, 0.56, 0.44)
empty('INT_ARCADE_Salvoltar_CoinSlot', -0.27, 0.82, 0.42)
for o in bpy.context.selected_objects: o.select_set(False)
for o in bpy.data.objects:
    if o.type in ('MESH', 'EMPTY'): o.select_set(True)
bpy.context.view_layer.objects.active = root
bpy.ops.export_scene.gltf(filepath=cab_path, export_format='GLB', use_selection=True, export_yup=True, export_apply=True,
                          export_vertex_color='MATERIAL', export_lights=False, export_cameras=False, export_animations=False)
print('DRESSED alcove cabinet', root.name)
