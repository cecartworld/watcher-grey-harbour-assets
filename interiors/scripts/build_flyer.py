"""MeatClown_Flyer_Beach.glb - a water-stained, half-sand-buried flyer for the MEAT Clown Convention at the Grey Harbour Tavern.
Local space (Godot): origin = the sand surface under the flyer's middle, the portrait sheet (0.21 x 0.315 m) lies in the XZ plane, its top
edge (far, -Z) lifted ~8 deg, its bottom third sunk under a sand heap (+Z end); it reads upright for someone standing at +Z. Node FLYER_Interact (empty) sits over the readable half = the pickup.
The same texture (glb/MeatClown_Flyer_inspect.png, 1024x1536) is the inspect close-up.
Spots (Godot, sand surface, clear of townsfolk routes >= 3 m, meeting spots, the Bureau and the beach booth; see NOTES.md):
  FLYER_Spot_A (23.0, -1.56, 20.0)  FLYER_Spot_B (34.0, -1.65, 19.0)  FLYER_Spot_C (46.0, -1.56, 19.0)
Each spot empty is in this GLB at its world position (instance the GLB at the origin, or move the mesh to the chosen spot).
blender -b --factory-startup -P build_flyer.py"""
import os, sys, math, json, random
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(HERE); sys.path.insert(0, HERE)
try:
    import bpy; TEX = False
except ImportError:
    TEX = True        # run with plain python3 first: writes the two textures (PIL); then with Blender: builds the GLB
OUT = os.path.join(ROOT, 'glb'); os.makedirs(OUT, exist_ok=True)
if TEX:
    from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageEnhance
    # ---- texture: readable flyer + the same art water-stained for the world mesh
    W, H = 1024, 1536
    img = Image.new('RGB', (W, H), (214, 202, 176)); d = ImageDraw.Draw(img); rnd = random.Random(11)
    for i in range(9000):
        x, y = rnd.randint(0, W - 1), rnd.randint(0, H - 1); k = rnd.randint(-16, 10)
        d.point((x, y), tuple(max(0, min(255, 214 + k)) for _ in (0, 1, 2)))
    FD = '/usr/share/fonts/truetype/sand-box/google/'
    AF = lambda s: ImageFont.truetype(FD + 'Abril Fatface/AbrilFatface-Regular.ttf', s)
    F = lambda s, w='Bold': ImageFont.truetype(FD + 'Crimson Text/CrimsonText-%s.ttf' % w, s)
    FS = lambda s: ImageFont.truetype(FD + 'IM Fell English SC/IMFellEnglishSC-Regular.ttf', s)
    def ctext(y, txt, font, fill, box=(80, 0, W - 80, 0)):
        tw = d.textlength(txt, font=font)
        if tw > (box[2] - box[0]) * 0.96:
            font = ImageFont.truetype(font.path, int(font.size * (box[2] - box[0]) * 0.96 / tw)); tw = d.textlength(txt, font=font)
        d.text(((box[0] + box[2] - tw) / 2, y), txt, font=font, fill=fill); return font
    for i in range(0, W, 42): d.polygon([(i, 30), (i + 42, 30), (i + 21, 62)], fill=(150, 30, 26) if (i // 42) % 2 else (176, 146, 80))
    mw = d.textlength('MEAT ', font=AF(150)); cw = d.textlength('Clown', font=F(108)); x0 = (W - mw - cw) / 2
    d.text((x0, 110), 'MEAT ', font=AF(150), fill=(150, 30, 26)); d.text((x0 + mw, 150), 'Clown', font=F(108, 'Italic'), fill=(150, 30, 26))
    ctext(300, 'Convention', F(92, 'SemiBold'), (150, 30, 26))
    ctext(440, 'comes to the', F(60, 'Italic'), (60, 44, 34))
    ctext(530, 'Grey Harbour Tavern', FS(78), (40, 30, 26))
    d.line((160, 660, W - 160, 660), fill=(150, 30, 26), width=4)
    ctext(720, 'now and then  \u2013  after dark', F(58, 'Italic'), (60, 44, 34))
    ctext(840, 'Delegates sign in by the bar.', F(50), (40, 30, 26))
    ctext(920, 'Noses will be provided.', F(50, 'Italic'), (40, 30, 26))
    ctext(1040, 'Bring your own cutlets.', F(46), (90, 30, 26))
    ctext(1160, 'A MEAT Clown Industries evening', F(40, 'Italic'), (90, 70, 50))
    for cx in (150, W - 150):
        d.ellipse((cx - 70, 300, cx + 70, 440), outline=(150, 30, 26), width=10); d.ellipse((cx - 22, 348, cx + 22, 392), fill=(150, 30, 26))
        d.arc((cx - 46, 360, cx + 46, 430), 20, 160, fill=(150, 30, 26), width=8)
    img = img.filter(ImageFilter.GaussianBlur(0.4))
    img.save(os.path.join(OUT, 'MeatClown_Flyer_inspect.png'))
    # world version: tide stains, a torn corner, sand across the bottom third
    st = img.copy(); sd = ImageDraw.Draw(st)
    for i in range(14):
        y = rnd.randint(200, 1300); sd.line((0, y, W, y + rnd.randint(-30, 30)), fill=(150, 150, 160, ), width=rnd.randint(2, 6))
    st = ImageEnhance.Color(st).enhance(0.75)
    px = st.load()
    for y in range(H):
        for x in range(W):
            t = max(0.0, (y - 980) / 556.0)
            if t > 0:
                r, g, b = px[x, y]; s_ = 0.62 + 0.2 * math.sin(x * 0.05) * math.sin(y * 0.03)
                px[x, y] = (int(r * (1 - t) + (176 * s_) * t), int(g * (1 - t) + (156 * s_) * t), int(b * (1 - t) + (112 * s_) * t))
    mask = Image.new('L', (W, H), 255); md = ImageDraw.Draw(mask)
    md.polygon([(W - 2, 2), (W - 150, 2), (W - 2, 190)], fill=0)          # torn corner
    st.save(os.path.join(OUT, 'MeatClown_Flyer_world.png'))
    mask.save(os.path.join(HERE, 'flyer_mask.png'))

    print('FLYER textures'); sys.exit(0)
from mathutils import Vector, Matrix
import arcade_kit as K
from arcade_kit import MB, g
# ---- mesh
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
im = bpy.data.images.load(os.path.join(OUT, 'MeatClown_Flyer_world.png'))
mk = bpy.data.images.load(os.path.join(HERE, 'flyer_mask.png'))
def mat(name):
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; b = nt.nodes['Principled BSDF']
    t = nt.nodes.new('ShaderNodeTexImage'); t.image = im; a = nt.nodes.new('ShaderNodeTexImage'); a.image = mk
    nt.links.new(t.outputs['Color'], b.inputs['Base Color']); nt.links.new(a.outputs['Color'], b.inputs['Alpha'])
    b.inputs['Roughness'].default_value = 0.9; m.blend_method = 'CLIP' if hasattr(m, 'blend_method') else 'CLIP'
    try: m.surface_render_method = 'DITHERED'
    except Exception: pass
    return m
M = mat('MeatClown_Flyer_Paper')
m = MB(uv=True)
# sheet 0.42 x 0.30, tilted 8 deg about X, bottom third sunk 2 cm into the sand, a gentle curl
NX, NY = 8, 10
for j in range(NY):
    for i in range(NX):
        pass
def P(i, j):        # portrait sheet 0.21 x 0.315: u along +X, image top at -Z (far), bottom (sand end) at +Z (near the reader)
    u, v = i / NX, j / NY
    x = -0.105 + 0.21 * u; z = 0.1575 - 0.315 * v
    y = 0.315 * v * math.tan(math.radians(8)) - 0.022 * max(0.0, (0.34 - v) / 0.34) + 0.005 * math.sin(u * math.pi) * (1 - v) - 0.008
    return (x, y, z)
for j in range(NY):
    for i in range(NX):
        a_, b_, c_, d_ = P(i, j), P(i + 1, j), P(i + 1, j + 1), P(i, j + 1)
        uv = lambda i, j: (i / NX, j / NY)
        m.quadg([a_, b_, c_, d_], (1, 1, 1), [uv(i, j), uv(i + 1, j), uv(i + 1, j + 1), uv(i, j + 1)])
        m.quadg([d_, c_, b_, a_], (0.55, 0.5, 0.4), [uv(i, j + 1), uv(i + 1, j + 1), uv(i + 1, j), uv(i, j)])
o = m.tomesh('MeatClown_Flyer_Beach', [M])
for p in o.data.polygons: p.use_smooth = True
# sand heap over the buried end
S = MB(); S.sphereg((0.01, -0.025, 0.125), (0.17, 0.045, 0.085), (0.62, 0.55, 0.40), 12, 6, keep=lambda p: p.y > -0.2)
S.sphereg((-0.09, -0.02, 0.06), (0.06, 0.03, 0.05), (0.58, 0.52, 0.38), 8, 5, keep=lambda p: p.y > -0.2)
so = S.tomesh('MeatClown_Flyer_Sand', [K.mat_vc('FlyerSand')])
# spots + interact
SPOTS = dict(FLYER_Spot_A=(23.0, -1.56, 20.0), FLYER_Spot_B=(34.0, -1.65, 19.0), FLYER_Spot_C=(46.0, -1.56, 19.0))
def empty(name, p, size=0.3):
    e = bpy.data.objects.new(name, None); sc.collection.objects.link(e); e.empty_display_type = 'PLAIN_AXES'; e.empty_display_size = size; e.location = g(*p); return e
empty('FLYER_Interact', (0.0, 0.04, -0.04), 0.15)
for n, p in SPOTS.items(): empty(n, p, 0.4)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(ROOT, 'blend', 'MeatClown_Flyer_Beach.blend'))
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, 'MeatClown_Flyer_Beach.glb'), export_format='GLB', export_yup=True, export_apply=True,
                          export_lights=False, export_cameras=False)
tris = sum(len(p.vertices) - 2 for p in o.data.polygons)
json.dump(dict(tris=tris, spots_godot={k: list(v) for k, v in SPOTS.items()}, interact='FLYER_Interact',
               inspect_texture='glb/MeatClown_Flyer_inspect.png', world_texture='glb/MeatClown_Flyer_world.png',
               note='instance at the origin (the spot empties carry the world positions) or parent the mesh under one FLYER_Spot_*'),
          open(os.path.join(HERE, 'flyer_build.json'), 'w'), indent=1)
print('FLYER', tris)
