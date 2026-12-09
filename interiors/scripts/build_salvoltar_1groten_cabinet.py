"""INT_ARCADE_Salvoltar_1Groten_Cabinet.glb - Salvoltar's 1 Groten cabinet (Ep52).

Same local-space contract as the alcove cabinet: origin on the floor, front = local +Z,
FigureMount at (0, 1.18, 0), orb at (0, 1.20, 0.24) r 0.11. The crest reads SALVOLTAR
and the coin plate reads 1 GROTEN (Ep52). The alcove machine keeps INSERT GROTEN.

The room GLB is not rebuilt. Instance this GLB at the mount in salvotar_1groten_cabinet_build.json.
That spot sits just east of the alcove Salvoltar and clear of the existing walker legs.

blender -b --factory-startup -P build_salvoltar_1groten_cabinet.py
"""
import json, math, os, subprocess, sys
from mathutils import Vector, Matrix
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(HERE); sys.path.insert(0, HERE)

# Blender's Python has no Pillow. The plaque is painted with the system interpreter.
atlas_path = os.path.join(ROOT, 'glb', 'Salvoltar_1Groten_plaque.png')
rects_path = os.path.join(HERE, 'salvoltar_1groten_plaque_rects.json')
mural_path = os.path.join(ROOT, 'glb', 'Salvoltar_1Groten_murals.png')
mural_rects_path = os.path.join(HERE, 'salvoltar_1groten_mural_rects.json')
subprocess.check_call(['python3', '-c', r'''
import json, os
from PIL import Image, ImageDraw, ImageFont
W, H = 1024, 256
img = Image.new("RGB", (W, H), (30, 26, 28)); d = ImageDraw.Draw(img)
FONT = "/usr/share/fonts/truetype/liberation/LiberationSerif-Bold.ttf"
def font(sz): return ImageFont.truetype(FONT, sz)
def ctext(box, yc, txt, fnt, fill):
    x0, y0, x1, y1 = box; tw = d.textlength(txt, font=fnt)
    bb = d.textbbox((0, 0), txt, font=fnt); th = bb[3] - bb[1]
    d.text(((x0 + x1 - tw) / 2, yc - th / 2 - bb[1]), txt, font=fnt, fill=fill)
CREAM, INK, GILT, GILTD, BRASS = (222, 210, 178), (24, 20, 22), (196, 160, 86), (120, 92, 44), (176, 144, 80)
R = {}
def rect(name, x, y, w, h):
    R[name] = [x / W, y / H, (x + w) / W, (y + h) / H]
    return (x, y, x + w, y + h)
b = rect("salvoltar_plaque", 0, 0, 700, 150)
d.rounded_rectangle(b, 28, fill=CREAM, outline=GILTD, width=8)
d.rounded_rectangle((16, 14, 684, 136), 20, outline=GILT, width=3)
ctext(b, 74, "SALVOLTAR", font(78), INK)
b = rect("one_groten", 0, 160, 420, 90)
d.rounded_rectangle(b, 10, fill=BRASS, outline=GILTD, width=6)
ctext(b, 204, "1 GROTEN", font(48), INK)
b = rect("fortune", 440, 160, 280, 90)
d.ellipse((448, 166, 712, 242), fill=BRASS, outline=GILTD, width=6)
ctext(b, 204, "FORTUNE", font(40), INK)
img.save(%r)
json.dump(R, open(%r, "w"))
print("plaque", list(R))
''' % (atlas_path, rects_path)])
subprocess.check_call(['python3', '-c', r'''
import json
from PIL import Image, ImageDraw
W, H = 1024, 1024
img = Image.new("RGB", (W, H), (214, 118, 72))
d = ImageDraw.Draw(img)
APRICOT, CREAM, INK, GOLD, PLUM, WHITE, IRIS = (214, 118, 72), (236, 214, 176), (48, 22, 28), (212, 168, 72), (92, 28, 78), (244, 236, 228), (120, 36, 160)
R = {}
def rect(name, x, y, w, h):
    R[name] = [x / W, y / H, (x + w) / W, (y + h) / H]
    return (x, y, x + w, y + h)
def eye(cx, cy, s):
    d.ellipse((cx - 46*s, cy - 28*s, cx + 46*s, cy + 28*s), fill=WHITE, outline=INK, width=max(2, int(3*s)))
    d.ellipse((cx - 18*s, cy - 18*s, cx + 18*s, cy + 18*s), fill=IRIS)
    d.ellipse((cx - 8*s, cy - 8*s, cx + 8*s, cy + 8*s), fill=INK)
    d.ellipse((cx - 3*s, cy - 10*s, cx + 4*s, cy - 4*s), fill=CREAM)
    for i in range(-2, 3):
        d.line((cx + i*16*s, cy - 30*s, cx + i*14*s, cy - 46*s), fill=INK, width=max(2, int(3*s)))
def clock(cx, cy, s, drip=True):
    d.ellipse((cx - 40*s, cy - 40*s, cx + 40*s, cy + 40*s), fill=CREAM, outline=GOLD, width=max(3, int(4*s)))
    d.line((cx, cy, cx, cy - 26*s), fill=INK, width=max(2, int(3*s)))
    d.line((cx, cy, cx + 18*s, cy + 8*s), fill=PLUM, width=max(2, int(3*s)))
    d.ellipse((cx - 4*s, cy - 4*s, cx + 4*s, cy + 4*s), fill=GOLD)
    if drip:
        d.polygon([(cx - 18*s, cy + 28*s), (cx + 16*s, cy + 24*s), (cx + 6*s, cy + 78*s), (cx - 8*s, cy + 70*s)], fill=CREAM, outline=GOLD)
        d.ellipse((cx - 14*s, cy + 64*s, cx + 10*s, cy + 86*s), fill=CREAM, outline=GOLD)
rect("mural_back", 0, 0, 1024, 512)
d.rectangle((0, 0, 1024, 512), fill=APRICOT)
for x in range(0, 1024, 48):
    d.arc((x, 40, x + 80, 200), 200, 340, fill=PLUM, width=3)
eye(280, 230, 2.4)
clock(720, 200, 2.2, True)
rect("mural_clocks", 0, 512, 512, 512)
d.rectangle((0, 512, 512, 1024), fill=(186, 78, 64))
clock(150, 700, 1.6, True)
clock(360, 860, 1.3, True)
eye(250, 640, 0.7)
rect("mural_eyes", 512, 512, 512, 512)
d.rectangle((512, 512, 1024, 1024), fill=(168, 64, 92))
eye(640, 700, 1.5)
eye(860, 860, 1.7)
clock(780, 640, 0.8, False)
img.save(%r)
json.dump(R, open(%r, "w"))
print("murals", list(R))
''' % (mural_path, mural_rects_path)])

import bpy
import arcade_kit as K
from arcade_kit import MB, g
K.ATL.clear(); K.ATL.update(json.load(open(rects_path)))
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
C = dict(oak=(0.23, 0.18, 0.19), oakd=(0.115, 0.09, 0.10), oakl=(0.30, 0.24, 0.24),
         brass=(0.44, 0.37, 0.22), gilt=(0.50, 0.40, 0.18), purple=(0.22, 0.07, 0.32),
         purpled=(0.12, 0.04, 0.18), paper=(0.62, 0.60, 0.55), void=(0.01, 0.01, 0.012))
LOOK = dict(gain=3.6, bake_saturation=0.6)
M_VC = K.mat_vc('INT_ARCADE_Salvoltar_1Groten_VC')
M_SIGN = K.mat_vc('INT_ARCADE_Salvoltar_1Groten_Signs', atlas_path)
M_GL = K.mat_glass('INT_ARCADE_Salvoltar_1Groten_Glass')
M_PUR = K.mat_glow('INT_ARCADE_Salvoltar_1Groten_Backlight_Glow', (0.95, 0.42, 0.16), 2.4)
M_ORB = K.mat_glow('INT_ARCADE_Salvoltar_1Groten_Orb_Glow', (0.62, 0.05, 1.0), 8.0)
M_MURAL = K.mat_vc('INT_ARCADE_Salvoltar_1Groten_Murals', mural_path)

cab_root = bpy.data.objects.new('INT_ARCADE_Salvoltar_1Groten_Cabinet', None)
sc.collection.objects.link(cab_root); cab_root.empty_display_type = 'PLAIN_AXES'
CK = dict(MOUNT=(0.0, 1.18, 0.0), ORB=(0.0, 1.20, 0.24), ORB_R=0.11)
CAB_OBJS = []
cb = MB()
cb.boxg(-0.55, 0.55, 0, 0.1, -0.45, 0.45, C['oakd']); cb.boxg(-0.5, 0.5, 0.1, 0.95, -0.4, 0.4, C['oak'])
for xx in (-0.45, 0.45):
    cb.cylg((xx, 0.1, 0.4), (xx, 0.95, 0.4), 0.05, 0.05, 10, C['oakl'])
    cb.cylg((xx, 0.9, 0.4), (xx, 0.95, 0.4), 0.065, 0.065, 10, C['brass'])
for (xa, xb) in ((-0.36, -0.06), (0.06, 0.36)):
    cb.boxg(xa, xb, 0.18, 0.4, 0.4, 0.415, C['oakl']); cb.boxg(xa + 0.03, xb - 0.03, 0.21, 0.37, 0.415, 0.42, C['oakd'])
for xx in (-0.5, 0.5):
    for (za, zb) in ((-0.32, -0.04), (0.04, 0.32)):
        cb.boxg(xx - (0.012 if xx < 0 else 0.0), xx + (0.0 if xx < 0 else 0.012), 0.2, 0.85, za, zb, C['oakl'])
cb.boxg(-0.54, 0.54, 0.95, 1.0, -0.42, 0.5, C['oakl']); cb.boxg(-0.55, 0.55, 0.93, 0.95, 0.48, 0.52, C['brass'])
cb.cylg((0, 0.6, 0.4), (0, 0.6, 0.425), 0.13, 0.13, 16, C['brass'], caps=False)
cb.cylg((0, 0.6, 0.402), (0, 0.6, 0.404), 0.12, 0.12, 16, C['void'])
for k in range(5):
    cb.boxg(-0.11 + 0.01 * abs(k - 2), 0.11 - 0.01 * abs(k - 2), 0.6 + (k - 2) * 0.04 - 0.008, 0.6 + (k - 2) * 0.04 + 0.008, 0.404, 0.42, C['brass'])
cb.boxg(-0.42, -0.12, 0.76, 0.88, 0.4, 0.408, C['brass'])
cb.boxg(0.17, 0.37, 0.545, 0.57, 0.4, 0.43, C['brass']); cb.boxg(0.19, 0.35, 0.552, 0.563, 0.43, 0.432, C['void'])
cb.boxg(0.22, 0.46, 1.0, 1.16, 0.2, 0.42, C['brass']); cb.cylg((0.24, 1.2, 0.31), (0.44, 1.2, 0.31), 0.05, 0.05, 10, C['paper'])
cb.boxg(0.25, 0.43, 1.16, 1.17, 0.36, 0.43, C['void']); cb.cylg((0.46, 1.08, 0.3), (0.5, 1.08, 0.3), 0.03, 0.03, 8, C['brass'])
for xx, zz in ((-0.5, -0.41), (0.5, -0.41), (-0.5, 0.41), (0.5, 0.41)):
    cb.boxg(xx - 0.035, xx + 0.035, 1.0, 2.36, zz - 0.035, zz + 0.035, C['oakl'])
cb.boxg(-0.48, 0.48, 1.05, 2.34, -0.44, -0.32, (0.55, 0.24, 0.14))   # closed back, warm complement to the teal suit
cb.boxg(-0.55, 0.55, 2.36, 2.46, -0.45, 0.45, C['oakl']); cb.boxg(-0.56, 0.56, 2.46, 2.5, -0.46, 0.46, C['gilt'])
for k in range(10):
    a0 = math.pi * k / 10; a1 = math.pi * (k + 1) / 10
    P = lambda a, r, a0=a0: (0.46 * math.cos(a) * r, 2.5 + 0.28 * math.sin(a) * r, 0.43)
    cb.quadg([P(a0, 0.0), P(a0, 1.0), P(a1, 1.0)][::-1], C['oak']); cb.beamg(P(a0, 1.0), P(a1, 1.0), 0.04, C['gilt'], 0.04)
for xx in (-0.5, 0.5): cb.sphereg((xx, 2.56, 0.41), (0.04, 0.05, 0.04), C['gilt'], 8, 5)
cb.cylg((0, 1.0, 0.0), (0, 1.04, 0.0), 0.4, 0.4, 20, C['brass'])
cb.boxg(-0.2, 0.2, 1.04, 1.06, -0.18, 0.13, C['purple'])
cb.cylg((0, 1.04, 0.24), (0, 1.075, 0.24), 0.05, 0.075, 12, C['brass'])
cb.cylg((0, 1.075, 0.24), (0, 1.1, 0.24), 0.075, 0.08, 12, C['brass'], caps=False)
cb.cylg((0, 2.23, 0.0), (0, 2.27, 0.0), 0.05, 0.03, 10, C['brass'])
cb.sphereg((0, 2.3, 0.0), (0.035, 0.035, 0.035), C['brass'], 8, 5)
cb.cylg((0, 1.04, 0.0), (0, 1.08, 0.0), 0.385, 0.385, 20, C['brass'], caps=False)
body = cb.tomesh('INT_ARCADE_Salvoltar_1Groten_Cabinet_Body', [M_VC], parent=cab_root); CAB_OBJS.append(body)
cs = MB(uv=True)
cs.sign('salvoltar_plaque', (0, 2.6, 0.436), 0.62, 0.16, (0, 0, 1))
cs.sign('one_groten', (-0.27, 0.82, 0.409), 0.28, 0.08, (0, 0, 1))
cs.sign('fortune', (0.27, 0.45, 0.401), 0.2, 0.086, (0, 0, 1))
signs = cs.tomesh('INT_ARCADE_Salvoltar_1Groten_Cabinet_Signs', [M_SIGN], parent=cab_root); CAB_OBJS.append(signs)
K.ATL.clear(); K.ATL.update(json.load(open(mural_rects_path)))
mu = MB(uv=True)
mu.sign('mural_back', (0, 1.72, -0.305), 0.86, 1.05, (0, 0, 1))
mu.sign('mural_clocks', (-0.40, 1.68, -0.02), 0.40, 0.95, (1, 0, 0))
mu.sign('mural_eyes', (0.40, 1.68, -0.02), 0.40, 0.95, (-1, 0, 0))
murals = mu.tomesh('INT_ARCADE_Salvoltar_1Groten_Murals', [M_MURAL], parent=cab_root); CAB_OBJS.append(murals)
cg = MB()
cg.quadg([(-0.465, 1.0, 0.415), (0.465, 1.0, 0.415), (0.465, 2.36, 0.415), (-0.465, 2.36, 0.415)], (1, 1, 1))
for xx in (-0.505, 0.505):
    cg.quadg([(xx, 1.0, -0.375), (xx, 1.0, 0.375), (xx, 2.36, 0.375), (xx, 2.36, -0.375)][::(1 if xx > 0 else -1)], (1, 1, 1))
cg.cylg((0, 1.04, 0.0), (0, 1.85, 0.0), 0.38, 0.38, 20, (1, 1, 1), caps=False)
cg.sphereg((0, 1.85, 0.0), (0.38, 0.38, 0.38), (1, 1, 1), 20, 10, keep=lambda p: p.y > 0.02)
glass = cg.tomesh('INT_ARCADE_Salvoltar_1Groten_Cabinet_Glass', [M_GL], parent=cab_root); CAB_OBJS.append(glass)
cp = MB(); cp.quadg([(-0.42, 1.15, -0.318), (0.42, 1.15, -0.318), (0.42, 2.25, -0.318), (-0.42, 2.25, -0.318)], (1, 1, 1))
back = cp.tomesh('INT_ARCADE_Salvoltar_1Groten_Backlight_Glow', [M_PUR], parent=cab_root); CAB_OBJS.append(back)
co = MB(); co.sphereg(CK['ORB'], (CK['ORB_R'],) * 3, (1, 1, 1), 16, 10)
orb = co.tomesh('INT_ARCADE_Salvoltar_1Groten_Orb_Glow', [M_ORB], origin_g=CK['ORB'], parent=cab_root); CAB_OBJS.append(orb)
fm = bpy.data.objects.new('INT_ARCADE_Salvoltar_1Groten_FigureMount', None); sc.collection.objects.link(fm)
fm.parent = cab_root; fm.location = g(*CK['MOUNT']); fm.empty_display_size = 0.2; CAB_OBJS.append(fm)
lo = bpy.data.objects.new('INT_ARCADE_Salvoltar_1Groten_Light_Orb', None); sc.collection.objects.link(lo)
lo.parent = cab_root; lo.location = g(*CK['ORB']); lo.empty_display_size = 0.1; CAB_OBJS.append(lo)
sp = bpy.data.objects.new('INT_ARCADE_Salvoltar_1Groten_Speaker', None); sc.collection.objects.link(sp)
sp.parent = cab_root; sp.location = g(0.0, 0.60, 0.43); sp.empty_display_size = 0.08; CAB_OBJS.append(sp)
ts = bpy.data.objects.new('INT_ARCADE_Salvoltar_1Groten_TicketSlot', None); sc.collection.objects.link(ts)
ts.parent = cab_root; ts.location = g(0.27, 0.56, 0.44); ts.empty_display_size = 0.06; CAB_OBJS.append(ts)
cs_ = bpy.data.objects.new('INT_ARCADE_Salvoltar_1Groten_CoinSlot', None); sc.collection.objects.link(cs_)
cs_.parent = cab_root; cs_.location = g(-0.27, 0.82, 0.42); cs_.empty_display_size = 0.06; CAB_OBJS.append(cs_)

# Vertex-colour bake so the oak reads in the same ink range as the room, without rebuilding INT_ARCADE.
AMB = Vector((0.25, 0.245, 0.27)) * 3.4
LIGHTS = [(g(0.4, 1.6, 2.2), Vector((1.0, 0.72, 0.45)), 2.4),
          (g(*CK['ORB']), Vector((0.62, 0.28, 0.95)), 0.7),
          (g(0.0, 1.7, -0.5), Vector((0.55, 0.25, 0.85)), 0.8)]
for o in (body, signs):
    me = o.data; mw = o.matrix_world; ca = me.color_attributes['Col']
    nm3 = mw.to_3x3()
    for p in me.polygons:
        n = (nm3 @ p.normal).normalized()
        for li in p.loop_indices:
            P = mw @ me.vertices[me.loops[li].vertex_index].co
            P = P + ((mw @ p.center) - P) * 0.04 + n * 0.004
            L = AMB.copy()
            for lp, lc, k_ in LIGHTS:
                dv = lp - P; dist = dv.length
                if dist < 1e-4: continue
                nd = n.dot(dv / dist)
                if nd > 0: L = L + lc * (k_ * nd / (1.0 + (dist / 0.9) ** 2))
            alb = Vector(ca.data[li].color[:3]); lit = K.tone(alb, L, LOOK)
            ca.data[li].color = (lit.x, lit.y, lit.z, 1.0)

# East of Salvoltar (cabinet x ends -14.655), west of the prize counter (x -13.6),
# in front of the east alcove pilaster (z 34.15). Front faces -Z, toward the aisle.
MOUNT = dict(name='INT_ARCADE_Salvoltar_1Groten_CabinetMount', godot=[-14.10, 0.0, 33.60], yaw_deg=180,
             note='instance INT_ARCADE_Salvoltar_1Groten_Cabinet.glb here with identity after a 180 degree yaw: local +Z then faces world -Z',
             ia=dict(name='INT_ARCADE_IA_Salvoltar_1Groten', godot=[-14.10, 0.0, 32.55], facing='+Z toward the machine'),
             collider='COL_INT_ARCADE_Salvoltar_1Groten-convcolonly box x -14.66..-13.54, y 0..2.6, z 33.14..34.06. Not baked into INT_ARCADE.glb, so the existing 26/26 walker is unchanged.',
             clear_of='Salvoltar collider ends x -14.655; prize counter starts x -13.6; pilaster front is z 34.15; prize-to-Salvoltar walk leg is around z 33.0')

for o in bpy.context.selected_objects: o.select_set(False)
for o in [cab_root] + CAB_OBJS: o.select_set(True)
bpy.context.view_layer.objects.active = cab_root
os.makedirs(os.path.join(ROOT, 'blend'), exist_ok=True)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(ROOT, 'blend', 'INT_ARCADE_Salvoltar_1Groten_Cabinet.blend'))
bpy.ops.export_scene.gltf(filepath=os.path.join(ROOT, 'glb', 'INT_ARCADE_Salvoltar_1Groten_Cabinet.glb'), export_format='GLB', use_selection=True, export_yup=True, export_apply=True,
                          export_vertex_color='MATERIAL', export_lights=False, export_cameras=False, export_animations=False, export_extras=False)

# Preview: parent the figure on the mount and shoot the front.
pre = set(bpy.data.objects)
fig_path = os.path.join(ROOT, 'glb', 'Salvoltar_1Groten_Figure_PLACEHOLDER.glb')
if os.path.exists(fig_path):
    bpy.ops.import_scene.gltf(filepath=fig_path)
    FIG = [o for o in bpy.data.objects if o not in pre]
    farm = next(o for o in FIG if o.type == 'ARMATURE'); ftop = farm
    while ftop.parent and ftop.parent in FIG: ftop = ftop.parent
    ftop.parent = fm; ftop.matrix_parent_inverse = Matrix.Identity(4)
    ftop.location = (0, 0, 0); ftop.rotation_euler = (0, 0, 0)
    if FIG:
        act = next((a for a in bpy.data.actions if a.name == 'Salvoltar_Speak'), None)
        if act and farm.animation_data:
            farm.animation_data.action = act
            sc.frame_set(24)
cam_d = bpy.data.cameras.new('Cam'); cam = bpy.data.objects.new('Cam', cam_d); sc.collection.objects.link(cam)
cam.location = (0.55, -2.55, 1.55)
cam.rotation_euler = (Vector((0.0, 0.15, 1.45)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
sc.camera = cam; cam_d.lens = 42
# EEVEE reads the vertex-colour materials. Workbench flattened this mesh to grey or black.
try:
    sc.render.engine = 'BLENDER_EEVEE_NEXT'
except Exception:
    sc.render.engine = 'BLENDER_EEVEE'
world = bpy.data.worlds.new('PreviewWorld'); sc.world = world; world.use_nodes = True
bg = world.node_tree.nodes['Background']
bg.inputs[0].default_value = (0.45, 0.48, 0.52, 1); bg.inputs[1].default_value = 0.55
def aim(obj, target):
    obj.rotation_euler = (Vector(target) - obj.location).to_track_quat('-Z', 'Y').to_euler()
key = bpy.data.lights.new('Key', 'AREA'); key.energy = 250; key.size = 2.4
ko = bpy.data.objects.new('Key', key); sc.collection.objects.link(ko); ko.location = (1.2, -2.6, 2.2); aim(ko, (0.0, 0.1, 1.35))
fill = bpy.data.lights.new('Fill', 'AREA'); fill.energy = 80; fill.color = (0.75, 0.6, 0.95); fill.size = 2.0
fo = bpy.data.objects.new('Fill', fill); sc.collection.objects.link(fo); fo.location = (-1.3, -2.0, 1.1); aim(fo, (0.0, 0.15, 1.2))
rim = bpy.data.lights.new('Rim', 'AREA'); rim.energy = 60; rim.size = 1.2
ro = bpy.data.objects.new('Rim', rim); sc.collection.objects.link(ro); ro.location = (0.0, 1.4, 2.4); aim(ro, (0.0, 0.0, 1.4))
try:
    sc.eevee.taa_render_samples = 16
except Exception:
    pass
sc.render.resolution_x = 800; sc.render.resolution_y = 1100
sc.render.filepath = os.path.join(ROOT, 'glb', 'Salvoltar_1Groten_preview.png')
bpy.ops.render.render(write_still=True)

def tri(o): return sum(len(p.vertices) - 2 for p in o.data.polygons) if o.type == 'MESH' else 0
report = dict(tris={o.name: tri(o) for o in CAB_OBJS if o.type == 'MESH'}, total=sum(tri(o) for o in CAB_OBJS),
              mount_local=list(CK['MOUNT']), orb_local=list(CK['ORB']), orb_radius=CK['ORB_R'], placement=MOUNT,
              nodes=[o.name for o in [cab_root] + CAB_OBJS])
json.dump(report, open(os.path.join(HERE, 'salvoltar_1groten_cabinet_build.json'), 'w'), indent=1)
print('CABINET tris', report['total'], 'nodes', len(report['nodes']))
