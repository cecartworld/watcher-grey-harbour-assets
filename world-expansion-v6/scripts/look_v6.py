"""v6 aesthetic match (see AESTHETIC_REFERENCE.md). Applied to a blend in place by apply_look_v6.py, and imported by
build_townsfolk_v6.py for the character palettes. No lights and no emissive materials are added.
World: lighter, thinner grey-blue fog; a pale lavender-grey overcast sky with soft cumulus banks (world background only).
Materials: muted colour restored (vertex-colour saturation 0.5 -> 0.72), per-family palette tints sampled from the
references, flatter fills (bump x0.45, specular x0.5), slate sea with pale horizontal ripple strokes, white gulls.
Compositor: bolder ink (thresholds down, 1 px dilate, strength 0.7 -> 0.92, far lines kept faint instead of vanishing),
diagonal hatching in the darks, cross-hatching in the deepest darks, light paper grain."""
import bpy, os
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(HERE)
TEX = os.path.join(ROOT, 'textures')
# palette tints (multiplied into the vertex-colour base). Sampled reference values in AESTHETIC_REFERENCE.md.
WOOD = (0.7, 0.6, 0.64)          # mauve-brown dark planks (#2f292d / #221d20 on screen)
STONE = (0.93, 0.97, 1.06)       # cool blue-grey stone
SAND = (1.04, 0.93, 1.08)        # mauve-grey sand (#584d5b / #525159)
PLASTER = (1.06, 1.04, 1.0)
SLATE = (0.9, 0.95, 1.08)
FOG_K = 0.0065; FOG_MAX = 0.9; SKY_FOG = 0.2; FOG_COL = (0.3, 0.31, 0.36)
FAMILY = {
 'GH_WeatheredWood': WOOD, 'PierWood': WOOD, 'GH_TownTimber': WOOD, 'GH_CrateWood': WOOD, 'GH_V4_Weatherboard': WOOD,
 'GH_Storehouse': WOOD, 'GH_BoatTimber': WOOD, 'GH_V4_DeadBark': WOOD, 'GH_V4_OldPaint': (0.98, 0.95, 1.02),
 'GH_Paving': STONE, 'GH_QuayStone': STONE, 'GH_SeaRock': STONE, 'GH_LandRock': SAND, 'GH_Shingle': SAND,
 'GH_TownPlaster': PLASTER, 'GH_SlateRoof': SLATE, 'GH_Sackcloth': (1.05, 1.0, 0.95), 'GH_Rope': (1.05, 0.98, 0.9),
 'GH_NetTwine': (1.0, 0.97, 0.95), 'GH_MossGrass': (0.95, 1.0, 0.95), 'GH_V4_WetRoot': WOOD, 'GH_Iron': (0.95, 0.97, 1.02),
}
FLAT_DIRECT = {  # principled-only materials: new base colour (linear)
 'GH_BoardWall': (0.06, 0.052, 0.056), 'GH_BoothWood': (0.06, 0.052, 0.056), 'PierPost': (0.04, 0.034, 0.037),
 'GH_GullWhite': (0.66, 0.67, 0.68), 'GH_GullWing': (0.3, 0.315, 0.335), 'GH_GullBeak': (0.75, 0.52, 0.06),
 'GH_GalleonHull': (0.04, 0.034, 0.033), 'GH_GalleonSail': (0.16, 0.155, 0.15),
}
CHAR_PREFIX = ('BoyCap_', 'DockWorker_', 'FishermanKnit_', 'FishermanOilskin_', 'GentlemanTopHat_', 'GirlPinafore_',
               'SailorStriped_', 'WomanBonnet_')
WATCHER = {'CoatWool': (0.15, 0.15, 0.148), 'BeanieKnit': (0.045, 0.046, 0.05), 'InnerKnit': (0.03, 0.03, 0.033), 'CoatButton': (0.02, 0.02, 0.02)}

def char_colour(name, c):
    """Townsfolk: the references show readable mid-tone costumes (light-grey coats, dark caps), not black silhouettes.
    Lift every cloth value x2.1 (darkest x2.6), cap at 0.55, keep hue; skin, eyes and hair stay as they are."""
    low = name.lower()
    if any(k in low for k in ('skin', '_eye', 'hair', 'beard')): return tuple(c[:3])
    m = max(c[:3]); k = 2.6 if m < 0.05 else 2.1
    return tuple(min(0.55, v * k) for v in c[:3])

def _bsdf(m):
    if not m.node_tree: return None
    for n in m.node_tree.nodes:
        if n.type == 'BSDF_PRINCIPLED': return n
    return None

def materials(mats=None, log=print):
    mats = mats if mats is not None else list(bpy.data.materials)
    done = []
    for m in mats:
        b = _bsdf(m)
        if b is None or m.get('gh_v6_look'): continue
        nt = m.node_tree; N, L = nt.nodes, nt.links
        nm = m.name
        if nm == 'HarbourWater': continue
        if 'Glass' in nm:                     # refs: windows read as dark panes, never sky-bright mirrors
            b.inputs['Roughness'].default_value = max(0.55, b.inputs['Roughness'].default_value)
        for n in N:
            if n.type == 'BUMP': n.inputs['Strength'].default_value *= 0.45
            if n.type == 'HUE_SAT' and abs(n.inputs['Saturation'].default_value - 0.5) < 1e-3: n.inputs['Saturation'].default_value = 0.72
        if not b.inputs['Base Color'].is_linked and nm not in ('GH_LanternGlow', 'GH_LighthouseLamp'):
            b.inputs['Specular IOR Level'].default_value *= 0.5
        elif b.inputs['Base Color'].is_linked:
            b.inputs['Specular IOR Level'].default_value *= 0.5
        if nm in FAMILY and b.inputs['Base Color'].is_linked:
            src = b.inputs['Base Color'].links[0].from_socket
            t = N.new('ShaderNodeMix'); t.data_type = 'RGBA'; t.blend_type = 'MULTIPLY'; t.name = 'GH_V6_Tint'
            t.inputs['Factor'].default_value = 1.0; t.inputs[7].default_value = (*FAMILY[nm], 1.0)
            L.new(src, t.inputs[6]); L.new(t.outputs[2], b.inputs['Base Color'])
        elif nm in FLAT_DIRECT:
            b.inputs['Base Color'].default_value = (*FLAT_DIRECT[nm], 1.0)
        elif nm in WATCHER:
            b.inputs['Base Color'].default_value = (*WATCHER[nm], 1.0)
        elif nm.startswith(CHAR_PREFIX) and not b.inputs['Base Color'].is_linked:
            b.inputs['Base Color'].default_value = (*char_colour(nm, b.inputs['Base Color'].default_value), 1.0)
        m['gh_v6_look'] = 1; done.append(nm)
    log('LOOK_MATERIALS', len(done))
    return done

def water():
    m = bpy.data.materials.get('HarbourWater')
    if not m or m.get('gh_v6_look'): return
    nt = m.node_tree; N, L = nt.nodes, nt.links; b = _bsdf(m)
    b.inputs['Roughness'].default_value = 0.32; b.inputs['Specular IOR Level'].default_value = 0.22
    tc = N['Texture Coordinate']
    mp = N.new('ShaderNodeMapping'); mp.inputs['Scale'].default_value = (0.25, 2.6, 1.0)
    L.new(tc.outputs['Object'], mp.inputs['Vector'])
    nz = N.new('ShaderNodeTexNoise'); nz.inputs['Scale'].default_value = 1.4; nz.inputs['Detail'].default_value = 3.0
    L.new(mp.outputs['Vector'], nz.inputs['Vector'])
    rp = N.new('ShaderNodeValToRGB'); r = rp.color_ramp; r.interpolation = 'CONSTANT'
    r.elements[0].position = 0.0; r.elements[0].color = (0.028, 0.042, 0.062, 1)      # slate
    r.elements[1].position = 0.585; r.elements[1].color = (0.15, 0.17, 0.2, 1)        # pale ripple stroke
    e = r.elements.new(0.61); e.color = (0.028, 0.042, 0.062, 1)
    e = r.elements.new(0.30); e.color = (0.03, 0.04, 0.052, 1)
    L.new(nz.outputs['Fac'], rp.inputs['Fac']); L.new(rp.outputs['Color'], b.inputs['Base Color'])
    m['gh_v6_look'] = 1; print('LOOK_WATER ok')

def world(sc):
    w = sc.world; nt = w.node_tree; N, L = nt.nodes, nt.links
    if w.get('gh_v6_look'): return
    vol = [n for n in N if n.type == 'PRINCIPLED_VOLUME'][0]
    # EEVEE (4.2+) applies a world volume out to infinity, so any world fog hides the sky completely and also starves
    # the scene of world light. v6 turns the world volume off and draws the fog as depth fog in the compositor
    # (GH_DepthFog nodes, below), which leaves the overcast cloud banks of the references visible through the haze.
    vol.inputs['Density'].default_value = 0.0
    vol.inputs['Color'].default_value = (0.62, 0.655, 0.71, 1)
    vol.inputs['Emission Strength'].default_value = 0.012
    vol.inputs['Emission Color'].default_value = (0.44, 0.46, 0.51, 1)
    rp = N['Color Ramp']; r = rp.color_ramp
    while len(r.elements) > 2: r.elements.remove(r.elements[-1])
    r.elements[0].position = 0.40; r.elements[0].color = (0.085, 0.09, 0.1, 1)
    r.elements[1].position = 0.505; r.elements[1].color = (0.34, 0.35, 0.39, 1)
    e = r.elements.new(0.78); e.color = (0.215, 0.22, 0.26, 1)
    tc = N['Texture Coordinate']; mr = N['Map Range']; bg = N['Background']
    mp = N.new('ShaderNodeMapping'); mp.inputs['Scale'].default_value = (1.0, 1.0, 3.2)
    L.new(tc.outputs['Generated'], mp.inputs['Vector'])
    nz = N.new('ShaderNodeTexNoise'); nz.inputs['Scale'].default_value = 1.7; nz.inputs['Detail'].default_value = 5.0; nz.inputs['Roughness'].default_value = 0.55
    L.new(mp.outputs['Vector'], nz.inputs['Vector'])
    cm = N.new('ShaderNodeValToRGB'); cr = cm.color_ramp
    cr.elements[0].position = 0.5; cr.elements[0].color = (0, 0, 0, 1); cr.elements[1].position = 0.6; cr.elements[1].color = (1, 1, 1, 1)
    L.new(nz.outputs['Fac'], cm.inputs['Fac'])
    hz = N.new('ShaderNodeMapRange'); hz.inputs['From Min'].default_value = 0.505; hz.inputs['From Max'].default_value = 0.56; hz.clamp = True
    L.new(mr.outputs['Result'], hz.inputs['Value'])
    mul = N.new('ShaderNodeMath'); mul.operation = 'MULTIPLY'; L.new(cm.outputs['Color'], mul.inputs[0]); L.new(hz.outputs['Result'], mul.inputs[1])
    nz2 = N.new('ShaderNodeTexNoise'); nz2.inputs['Scale'].default_value = 4.5; nz2.inputs['Detail'].default_value = 2.0
    L.new(mp.outputs['Vector'], nz2.inputs['Vector'])
    sh = N.new('ShaderNodeValToRGB'); s = sh.color_ramp
    s.elements[0].position = 0.35; s.elements[0].color = (0.12, 0.115, 0.152, 1)    # lavender cloud shadow
    s.elements[1].position = 0.65; s.elements[1].color = (0.52, 0.52, 0.54, 1)      # pale cloud top
    L.new(nz2.outputs['Fac'], sh.inputs['Fac'])
    mx = N.new('ShaderNodeMix'); mx.data_type = 'RGBA'
    L.new(mul.outputs[0], mx.inputs['Factor']); L.new(rp.outputs['Color'], mx.inputs[6]); L.new(sh.outputs['Color'], mx.inputs[7])
    L.new(mx.outputs[2], bg.inputs['Color'])
    w['gh_v6_look'] = 1; print('LOOK_WORLD ok')

def _img(path):
    im = bpy.data.images.load(path, check_existing=True); im.colorspace_settings.name = 'Non-Color'
    try: im.pack()
    except Exception as e: print('pack failed', e)
    return im

def compositor(sc):
    c = sc.node_tree; N, L = c.nodes, c.links
    if 'GH_PreHatch' in N: return
    N['Map Range.001'].inputs['From Min'].default_value = 0.7; N['Map Range.001'].inputs['From Max'].default_value = 1.8
    N['Map Range.002'].inputs['From Min'].default_value = 0.009; N['Map Range.002'].inputs['From Max'].default_value = 0.03
    N['Math.003'].inputs[1].default_value = 0.92
    r = N['Color Ramp'].color_ramp
    for e, (p, v) in zip(r.elements, ((0.0, 0.0), (0.08, 1.0), (0.4, 0.8), (1.0, 0.35))):
        e.position = p; e.color = (v, v, v, 1)
    de = N.new('CompositorNodeDilateErode'); de.mode = 'FEATHER'; de.distance = 1; de.name = 'GH_InkDilate'
    m2, bl = N['Math.002'], N['Blur.001']
    for l in list(L):
        if l.from_node == m2 and l.to_node == bl: L.remove(l)
    L.new(m2.outputs[0], de.inputs[0]); L.new(de.outputs[0], bl.inputs[0])
    ink = N['Mix.001']; cur = N['RGB Curves']
    for l in list(L):
        if l.from_node == ink and l.to_node == cur: L.remove(l)
    # depth fog: f = 1 - exp(-k * depth) on geometry, a fixed SKY_FOG on the sky (depth > 350 m)
    rl = N['Render Layers']
    fk = N.new('CompositorNodeValue'); fk.name = 'GH_FogK'; fk.outputs[0].default_value = FOG_K
    m1 = N.new('CompositorNodeMath'); m1.operation = 'MULTIPLY'; L.new(rl.outputs['Depth'], m1.inputs[0]); L.new(fk.outputs[0], m1.inputs[1])
    m1b = N.new('CompositorNodeMath'); m1b.operation = 'MULTIPLY'; m1b.inputs[1].default_value = -1.0; L.new(m1.outputs[0], m1b.inputs[0])
    m2 = N.new('CompositorNodeMath'); m2.operation = 'EXPONENT'; L.new(m1b.outputs[0], m2.inputs[0])
    m3 = N.new('CompositorNodeMath'); m3.operation = 'SUBTRACT'; m3.inputs[0].default_value = 1.0; m3.use_clamp = True; L.new(m2.outputs[0], m3.inputs[1])
    m3c = N.new('CompositorNodeMath'); m3c.operation = 'MINIMUM'; m3c.inputs[1].default_value = FOG_MAX; L.new(m3.outputs[0], m3c.inputs[0])
    sk = N.new('CompositorNodeMath'); sk.operation = 'GREATER_THAN'; sk.inputs[1].default_value = 350.0   # EEVEE writes the camera clip end (400 m) as the sky depth
    L.new(rl.outputs['Depth'], sk.inputs[0])     # v6.2: this link sat inside the comment above, so GH_SkyFog never applied (the sky got the 0.9 geometry fog)
    sv = N.new('CompositorNodeValue'); sv.name = 'GH_SkyFog'; sv.outputs[0].default_value = SKY_FOG
    fm = N.new('CompositorNodeMixRGB'); fm.blend_type = 'MIX'; L.new(sk.outputs[0], fm.inputs[0]); L.new(m3c.outputs[0], fm.inputs[1]); L.new(sv.outputs[0], fm.inputs[2])
    fog = N.new('CompositorNodeMixRGB'); fog.blend_type = 'MIX'; fog.name = 'GH_DepthFog'; fog.inputs[2].default_value = (*FOG_COL, 1)
    L.new(fm.outputs[0], fog.inputs[0]); L.new(ink.outputs[0], fog.inputs[1])
    pre = N.new('NodeReroute'); pre.name = 'GH_PreHatch'; L.new(fog.outputs[0], pre.inputs[0])
    bw = N.new('CompositorNodeRGBToBW'); L.new(pre.outputs[0], bw.inputs[0])
    def mask(lo, hi, k, nm):
        mr = N.new('CompositorNodeMapRange'); mr.name = nm
        mr.inputs['From Min'].default_value = hi; mr.inputs['From Max'].default_value = lo
        mr.inputs['To Min'].default_value = 0.0; mr.inputs['To Max'].default_value = k; mr.use_clamp = True
        L.new(bw.outputs[0], mr.inputs['Value']); return mr
    m_h = mask(0.02, 0.075, 0.55, 'GH_HatchMask'); m_x = mask(0.006, 0.026, 0.5, 'GH_CrossMask')
    ih = N.new('CompositorNodeImage'); ih.image = _img(os.path.join(TEX, 'gh_hatch_960x540.png'))
    ix = N.new('CompositorNodeImage'); ix.image = _img(os.path.join(TEX, 'gh_crosshatch_960x540.png'))
    ig = N.new('CompositorNodeImage'); ig.image = _img(os.path.join(TEX, 'gh_paper_grain_960x540.png'))
    h1 = N.new('CompositorNodeMixRGB'); h1.blend_type = 'MULTIPLY'; h1.name = 'GH_Hatch'
    L.new(m_h.outputs[0], h1.inputs[0]); L.new(pre.outputs[0], h1.inputs[1]); L.new(ih.outputs[0], h1.inputs[2])
    h2 = N.new('CompositorNodeMixRGB'); h2.blend_type = 'MULTIPLY'; h2.name = 'GH_CrossHatch'
    L.new(m_x.outputs[0], h2.inputs[0]); L.new(h1.outputs[0], h2.inputs[1]); L.new(ix.outputs[0], h2.inputs[2])
    g = N.new('CompositorNodeMixRGB'); g.blend_type = 'OVERLAY'; g.name = 'GH_Grain'; g.inputs[0].default_value = 0.35
    L.new(h2.outputs[0], g.inputs[1]); L.new(ig.outputs[0], g.inputs[2])
    L.new(g.outputs[0], cur.inputs['Image'])
    N['Hue/Saturation/Value'].inputs['Saturation'].default_value = 1.0
    sc.view_settings.look = 'AgX - High Contrast'
    print('LOOK_COMPOSITOR ok')

def bake_props(log=print):
    """Keep the GLB colour bake (export_v6.py reads mat['bake'] = [sat, val, tint r, g, b, hue] or mat['bake_flat'])
    in step with the shader changes above, so Godot gets the same palette as the Blender previews."""
    n_ = 0
    for m in bpy.data.materials:
        if m.get('gh_v6_bake') or not m.get('gh_v6_look'): continue
        if 'bake' in m:
            b = list(m['bake'])
            hs = [x for x in m.node_tree.nodes if x.type == 'HUE_SAT'] if m.node_tree else []
            if hs: b[0] = hs[0].inputs['Saturation'].default_value
            if m.name in FAMILY: b[2:5] = [b[2 + i] * FAMILY[m.name][i] for i in range(3)]
            m['bake'] = b
        elif m.name in FLAT_DIRECT or m.name in WATCHER or m.name.startswith(CHAR_PREFIX):
            bs = _bsdf(m)
            if bs is not None and 'bake_flat' in m: m['bake_flat'] = list(bs.inputs['Base Color'].default_value[:3])
        if m.name in FAMILY: m['v6_tint'] = list(FAMILY[m.name])
        m['gh_v6_bake'] = 1; n_ += 1
    log('LOOK_BAKE_PROPS', n_)

def apply_all(sc):
    world(sc); water(); materials(); compositor(sc); bake_props()
