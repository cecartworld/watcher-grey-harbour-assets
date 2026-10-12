"""Groten coins and Salvoltar fortune slips the player can find around Grey Harbour.

Groten_Coin.glb is one brass coin (local origin on the ground, face up).
Salvoltar_Fortune_Slip.glb holds four paper slips, one mesh each, so the game shows a single clue.

Placements are in glb/Groten_and_fortunes.json. Interior spots are room coordinates
(the game adds POCKET). Beach and pier spots are world coordinates.

blender -b --factory-startup -P build_groten_and_fortunes.py
"""
import json, os, subprocess, sys
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(HERE); sys.path.insert(0, HERE)
slip_path = os.path.join(ROOT, 'glb', 'Salvoltar_Fortune_Slips.png')
rects_path = os.path.join(HERE, 'salvoltar_fortune_slip_rects.json')
subprocess.check_call(['python3', '-c', r'''
import json
from PIL import Image, ImageDraw, ImageFont
W, H = 1024, 256
img = Image.new("RGB", (W, H), (236, 224, 196))
d = ImageDraw.Draw(img)
font = ImageFont.truetype("/usr/share/fonts/truetype/liberation/LiberationSerif-Bold.ttf", 36)
small = ImageFont.truetype("/usr/share/fonts/truetype/liberation/LiberationSerif-Bold.ttf", 22)
INK, RULE = (36, 24, 28), (120, 84, 48)
lines = [
    ("slip_cove", "THE HIDDEN COVE"),
    ("slip_silver", "HEAVY WITH SILVER"),
    ("slip_tide", "THE TIDE TURNS AT MIDNIGHT"),
    ("slip_watch", "KEEP WATCH"),
]
R = {}
for i, (name, text) in enumerate(lines):
    x, y, w, h = i * 256, 0, 256, 256
    R[name] = [x / W, y / H, (x + w) / W, (y + h) / H]
    d.rectangle((x + 8, 8, x + w - 8, h - 8), outline=RULE, width=4)
    d.text((x + 18, 28), "SALVOLTAR", font=small, fill=RULE)
    # wrap long lines
    words, row, buf = text.split(), [], ""
    for word in words:
        trial = (buf + " " + word).strip()
        if d.textlength(trial, font=font) > 210 and buf:
            row.append(buf); buf = word
        else:
            buf = trial
    if buf: row.append(buf)
    for k, line in enumerate(row):
        d.text((x + 18, 90 + k * 42), line, font=font, fill=INK)
img.save(%r)
json.dump(R, open(%r, "w"))
print("slips", list(R))
''' % (slip_path, rects_path)])

import bpy
from mathutils import Vector
import arcade_kit as K
from arcade_kit import MB, g
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene

# ---- coin ----
M = K.mat_vc('Groten_Coin_VC')
c = MB()
c.cylg((0, 0.004, 0), (0, 0.012, 0), 0.045, 0.045, 20, (0.62, 0.48, 0.18))
c.cylg((0, 0.012, 0), (0, 0.016, 0), 0.038, 0.038, 16, (0.78, 0.62, 0.28))
c.boxg(-0.008, 0.008, 0.016, 0.022, -0.02, 0.02, (0.35, 0.22, 0.08))  # stamped bar, reads as a coin mark
coin = c.tomesh('Groten_Coin', [M])
for o in bpy.context.selected_objects: o.select_set(False)
coin.select_set(True); bpy.context.view_layer.objects.active = coin
bpy.ops.export_scene.gltf(filepath=os.path.join(ROOT, 'glb', 'Groten_Coin.glb'), export_format='GLB', use_selection=True, export_yup=True, export_apply=True,
                          export_vertex_color='MATERIAL', export_lights=False, export_cameras=False, export_animations=False)

# ---- four fortune slips, one mesh each, shared atlas ----
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
K.ATL.clear(); K.ATL.update(json.load(open(rects_path)))
MS = K.mat_vc('Salvoltar_Fortune_Slip_VC', slip_path)
root = bpy.data.objects.new('Salvoltar_Fortune_Slips', None); sc.collection.objects.link(root)
names = ['slip_cove', 'slip_silver', 'slip_tide', 'slip_watch']
meshes = []
for i, key in enumerate(names):
    m = MB(uv=True)
    m.sign(key, (i * 0.12, 0.055, 0), 0.07, 0.11, (0, 1, 0))
    meshes.append(m.tomesh('Salvoltar_Fortune_' + key, [MS], parent=root))
for o in bpy.context.selected_objects: o.select_set(False)
root.select_set(True)
for o in meshes: o.select_set(True)
bpy.context.view_layer.objects.active = root
bpy.ops.export_scene.gltf(filepath=os.path.join(ROOT, 'glb', 'Salvoltar_Fortune_Slip.glb'), export_format='GLB', use_selection=True, export_yup=True, export_apply=True,
                          export_vertex_color='MATERIAL', export_lights=False, export_cameras=False, export_animations=False)

placements = {
    "coin_glb": "glb/Groten_Coin.glb",
    "slip_glb": "glb/Salvoltar_Fortune_Slip.glb",
    "how": "Instance one coin or one slip mesh with identity. Interior coordinates are room space (add POCKET). Beach and pier coordinates are world space. The coin slot on the machine is INT_ARCADE_Salvoltar_1Groten_CoinSlot and the alcove INSERT GROTEN plate. Paying plays Salvoltar_Wake, Gaze, Speak (audio from the Speaker empty), then Dispense, and shows the slip from the TicketSlot.",
    "coins": [
        {"name": "GROTEN_BeachSand", "space": "world", "godot": [20.5, -1.52, 18.4], "note": "on the beach sand near the flyer spots"},
        {"name": "GROTEN_PierMain", "space": "world", "godot": [0.35, 0.02, 2.0], "note": "on PierMain deck (root 0,0,16 end 0,0,-46)"},
        {"name": "GROTEN_TelephoneBooth", "space": "parent TelephoneBooth", "godot_local": [0.7, 0.02, 0.9], "note": "on the ground beside the booth; parent to the TelephoneBooth empty"},
        {"name": "GROTEN_ArcadeAisle", "space": "INT_ARCADE", "godot": [-16.2, 0.02, 29.4], "note": "checker aisle, clear of the queue ropes"},
        {"name": "GROTEN_ArcadeEast", "space": "INT_ARCADE", "godot": [-12.2, 0.02, 30.6], "note": "floor by the pinballs"},
        {"name": "GROTEN_ArcadeAlcove", "space": "INT_ARCADE", "godot": [-14.4, 0.02, 32.2], "note": "in front of the 1 Groten cabinet, not inside its collider"},
        {"name": "GROTEN_TavernFloor", "space": "INT_TAVERN", "godot": [1.4, 0.02, 38.2], "note": "open floor inside the tavern"}
    ],
    "fortunes": [
        {"name": "FORTUNE_Beach_HiddenCove", "mesh": "Salvoltar_Fortune_slip_cove", "space": "world", "godot": [28.0, -1.50, 16.5], "clue": "THE HIDDEN COVE"},
        {"name": "FORTUNE_Pier_Silver", "mesh": "Salvoltar_Fortune_slip_silver", "space": "world", "godot": [-0.4, 0.02, -6.0], "clue": "HEAVY WITH SILVER"},
        {"name": "FORTUNE_Arcade_Tide", "mesh": "Salvoltar_Fortune_slip_tide", "space": "INT_ARCADE", "godot": [-11.2, 0.85, 28.6], "clue": "THE TIDE TURNS AT MIDNIGHT", "note": "on the prize-counter ledge height, not the walkway"},
        {"name": "FORTUNE_Tavern_Watch", "mesh": "Salvoltar_Fortune_slip_watch", "space": "INT_TAVERN", "godot": [-2.2, 0.02, 39.4], "clue": "KEEP WATCH"}
    ]
}
json.dump(placements, open(os.path.join(ROOT, 'glb', 'Groten_and_fortunes.json'), 'w'), indent=1)
# Re-import both and shoot them so the slip text can be checked.
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
bpy.ops.import_scene.gltf(filepath=os.path.join(ROOT, 'glb', 'Groten_Coin.glb'))
bpy.ops.import_scene.gltf(filepath=os.path.join(ROOT, 'glb', 'Salvoltar_Fortune_Slip.glb'))
try:
    sc.render.engine = 'BLENDER_EEVEE_NEXT'
except Exception:
    sc.render.engine = 'BLENDER_EEVEE'
world = bpy.data.worlds.new('W'); sc.world = world; world.use_nodes = True
bg = world.node_tree.nodes['Background']; bg.inputs[0].default_value = (0.35, 0.38, 0.42, 1); bg.inputs[1].default_value = 0.6
key = bpy.data.lights.new('Key', 'AREA'); key.energy = 80; key.size = 1.5
ko = bpy.data.objects.new('Key', key); sc.collection.objects.link(ko); ko.location = (0.4, -0.6, 0.8)
ko.rotation_euler = (Vector((0.15, 0, 0.05)) - ko.location).to_track_quat('-Z', 'Y').to_euler()
cam_d = bpy.data.cameras.new('Cam'); cam = bpy.data.objects.new('Cam', cam_d); sc.collection.objects.link(cam)
cam.location = (0.35, -0.55, 0.28)
cam.rotation_euler = (Vector((0.12, 0.0, 0.04)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
sc.camera = cam; cam_d.lens = 50
try: sc.eevee.taa_render_samples = 8
except Exception: pass
sc.render.resolution_x = 900; sc.render.resolution_y = 500
sc.render.filepath = os.path.join(ROOT, 'glb', 'Groten_and_fortunes_preview.png')
bpy.ops.render.render(write_still=True)
print('PICKUPS coin + 4 slips')
