"""The v6 graphic-novel compositor (world-expansion-v6/scripts/look_v6.py compositor() on top of the v4/v5 ink graph), rebuilt
node-for-node from the graph dumped out of harbour-world-v6.blend (scripts/v6_compositor.json), so interior previews get the same
ink / depth fog / hatch / cross-hatch / paper grain as the v6 exterior previews.
setup(scene, fog_k=..., tex_dir=...): call before rendering. Render at 960x540 (the hatch / grain images are 960x540).
Differences from the exterior graph, on purpose: GH_FogK defaults to an interior value (0.03 per m instead of 0.0065), and the
sky-fog branch is left out (no sky indoors; in the v6 blend that branch is unconnected anyway)."""
import bpy, os
V6 = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), 'world-expansion-v6')
def setup(sc, fog_k=0.03, fog_col=(0.30, 0.31, 0.36), depth_far=40.0, tex_dir=os.path.join(V6, 'textures'), exposure=0.3):
    sc.view_settings.view_transform = 'AgX'; sc.view_settings.look = 'AgX - High Contrast'; sc.view_settings.exposure = exposure
    vl = sc.view_layers[0]; vl.use_pass_z = True; vl.use_pass_normal = True
    sc.use_nodes = True; T = sc.node_tree; N = T.nodes; L = T.links
    for n in list(N): N.remove(n)
    def nd(t, **kw):
        n = N.new(t)
        for k, v in kw.items(): setattr(n, k, v)
        return n
    def mr(a, b, c, d, clamp=True):
        n = nd('CompositorNodeMapRange'); n.use_clamp = clamp
        for i, v in zip((1, 2, 3, 4), (a, b, c, d)): n.inputs[i].default_value = v
        return n
    def math(op, b=None, clamp=False):
        n = nd('CompositorNodeMath', operation=op, use_clamp=clamp)
        if b is not None: n.inputs[1].default_value = b
        return n
    def mix(bt, fac=1.0):
        n = nd('CompositorNodeMixRGB', blend_type=bt); n.inputs[0].default_value = fac; return n
    rl = nd('CompositorNodeRLayers')
    # base: glare (fog glow, mix -0.4) x vignette
    gl = nd('CompositorNodeGlare', glare_type='FOG_GLOW', quality='MEDIUM', mix=-0.4, threshold=0.0, size=8)
    L.new(rl.outputs['Image'], gl.inputs[0])
    el = nd('CompositorNodeEllipseMask', x=0.5, y=0.5, mask_width=0.2, mask_height=0.1); el.inputs['Value'].default_value = 1.0
    bl = nd('CompositorNodeBlur', size_x=200, size_y=200); L.new(el.outputs[0], bl.inputs[0])
    vg = mr(0.0, 1.0, 0.72, 1.0, clamp=False); L.new(bl.outputs[0], vg.inputs[0])
    base = mix('MULTIPLY'); L.new(gl.outputs[0], base.inputs[1]); L.new(vg.outputs[0], base.inputs[2])
    # ink: Sobel(normal) and Sobel(1/depth), max, x depth-fade ramp, dilate 1 px, blur 1, x 0.92
    f1 = nd('CompositorNodeFilter', filter_type='SOBEL'); L.new(rl.outputs['Normal'], f1.inputs[1])
    b1 = nd('CompositorNodeRGBToBW'); L.new(f1.outputs[0], b1.inputs[0]); m1 = mr(0.7, 1.8, 0.0, 1.0); L.new(b1.outputs[0], m1.inputs[0])
    inv = math('DIVIDE'); inv.inputs[0].default_value = 1.0; L.new(rl.outputs['Depth'], inv.inputs[1])
    f2 = nd('CompositorNodeFilter', filter_type='SOBEL'); L.new(inv.outputs[0], f2.inputs[1])
    b2 = nd('CompositorNodeRGBToBW'); L.new(f2.outputs[0], b2.inputs[0]); m2 = mr(0.009, 0.03, 0.0, 1.0); L.new(b2.outputs[0], m2.inputs[0])
    mx = math('MAXIMUM'); L.new(m1.outputs[0], mx.inputs[0]); L.new(m2.outputs[0], mx.inputs[1])
    dr = mr(0.0, depth_far, 0.0, 1.0); L.new(rl.outputs['Depth'], dr.inputs[0])
    ramp = nd('CompositorNodeValToRGB'); E = ramp.color_ramp.elements
    E[0].position = 0.0; E[0].color = (0, 0, 0, 1); E[1].position = 0.08; E[1].color = (1, 1, 1, 1)
    e = E.new(0.4); e.color = (0.8, 0.8, 0.8, 1); e = E.new(1.0); e.color = (0.35, 0.35, 0.35, 1)
    L.new(dr.outputs[0], ramp.inputs[0]); rb = nd('CompositorNodeRGBToBW'); L.new(ramp.outputs[0], rb.inputs[0])
    fade = math('MULTIPLY'); L.new(mx.outputs[0], fade.inputs[0]); L.new(rb.outputs[0], fade.inputs[1])
    dil = nd('CompositorNodeDilateErode', mode='FEATHER', distance=1, falloff='SMOOTH'); dil.name = 'GH_InkDilate'; L.new(fade.outputs[0], dil.inputs[0])
    b3 = nd('CompositorNodeBlur', size_x=1, size_y=1); L.new(dil.outputs[0], b3.inputs[0])
    st = math('MULTIPLY', 0.92, clamp=True); L.new(b3.outputs[0], st.inputs[0])
    one = math('SUBTRACT'); one.inputs[0].default_value = 1.0; L.new(st.outputs[0], one.inputs[1])
    ink = mix('MULTIPLY'); L.new(base.outputs[0], ink.inputs[1]); L.new(one.outputs[0], ink.inputs[2])
    # depth fog f = min(1 - exp(-k d), 0.9)
    fk = nd('CompositorNodeValue'); fk.name = 'GH_FogK'; fk.outputs[0].default_value = fog_k
    a = math('MULTIPLY'); L.new(rl.outputs['Depth'], a.inputs[0]); L.new(fk.outputs[0], a.inputs[1])
    ng = math('MULTIPLY', -1.0); L.new(a.outputs[0], ng.inputs[0]); ex = math('EXPONENT'); L.new(ng.outputs[0], ex.inputs[0])
    om = math('SUBTRACT', clamp=True); om.inputs[0].default_value = 1.0; L.new(ex.outputs[0], om.inputs[1])
    mn = math('MINIMUM', 0.9); L.new(om.outputs[0], mn.inputs[0])
    fog = mix('MIX'); fog.name = 'GH_DepthFog'; fog.inputs[2].default_value = (*fog_col, 1); L.new(mn.outputs[0], fog.inputs[0]); L.new(ink.outputs[0], fog.inputs[1])
    # hatch / cross-hatch (luminance masks) + paper grain overlay
    lum = nd('CompositorNodeRGBToBW'); L.new(fog.outputs[0], lum.inputs[0])
    hm = mr(0.075, 0.02, 0.0, 0.55); hm.name = 'GH_HatchMask'; L.new(lum.outputs[0], hm.inputs[0])
    cm = mr(0.026, 0.006, 0.0, 0.5); cm.name = 'GH_CrossMask'; L.new(lum.outputs[0], cm.inputs[0])
    def img(fn):
        n = nd('CompositorNodeImage'); n.image = bpy.data.images.load(os.path.join(tex_dir, fn), check_existing=True); return n
    h = mix('MULTIPLY'); h.name = 'GH_Hatch'; L.new(hm.outputs[0], h.inputs[0]); L.new(fog.outputs[0], h.inputs[1]); L.new(img('gh_hatch_960x540.png').outputs[0], h.inputs[2])
    c = mix('MULTIPLY'); c.name = 'GH_CrossHatch'; L.new(cm.outputs[0], c.inputs[0]); L.new(h.outputs[0], c.inputs[1]); L.new(img('gh_crosshatch_960x540.png').outputs[0], c.inputs[2])
    gr = mix('OVERLAY', 0.35); gr.name = 'GH_Grain'; L.new(c.outputs[0], gr.inputs[1]); L.new(img('gh_paper_grain_960x540.png').outputs[0], gr.inputs[2])
    cv = nd('CompositorNodeCurveRGB'); cu = cv.mapping.curves
    cu[2].points.new(0.5, 0.49)
    cu[3].points.new(0.25, 0.2); cu[3].points.new(0.7, 0.76); cv.mapping.update()
    L.new(gr.outputs[0], cv.inputs[1])
    hs = nd('CompositorNodeHueSat'); L.new(cv.outputs[0], hs.inputs[0])
    out = nd('CompositorNodeComposite'); L.new(hs.outputs[0], out.inputs[0])
    return T
