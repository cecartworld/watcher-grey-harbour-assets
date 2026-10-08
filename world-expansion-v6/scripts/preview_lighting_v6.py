"""Preview-only 'close-up' lighting used by render_preview_v5.py (closeup=1). Nothing is saved.
EEVEE's world volume (the harbour fog) also extinguishes the world/ambient light, so a 1-2 m close-up of the
sandcastle renders near-black. For close-ups we therefore: switch the world volume off, raise world/ambient strength,
and put the fog back as a depth-based compositor fog (same fog colour, applied before the grade, after the ink pass).
No lights are added or changed."""
import bpy, math

def apply(sc, world_strength=5.0, fog_k=0.08, fog_scale=0.9, exposure=None):
    nt = sc.world.node_tree
    for n in nt.nodes:
        if n.type == 'BACKGROUND': n.inputs['Strength'].default_value = world_strength
        if n.type == 'PRINCIPLED_VOLUME':
            col = tuple(n.inputs['Color'].default_value)[:3]
            n.inputs['Density'].default_value = 0.0
    c = sc.node_tree; N, L = c.nodes, c.links
    if 'GH_FogK' in N:            # v6 blends already carry depth fog in the compositor: just set its density
        N['GH_FogK'].outputs[0].default_value = fog_k
        if exposure is not None: sc.view_settings.exposure = exposure
        print('CLOSEUP_LIGHTING(v6) world_strength', world_strength, 'fog_k', fog_k); return
    rl = N['Render Layers']; ink = N['Mix.001']; curves = N['GH_PreHatch'] if 'GH_PreHatch' in N else N['RGB Curves']
    m1 = N.new('CompositorNodeMath'); m1.operation = 'MULTIPLY'; m1.inputs[1].default_value = -fog_k
    L.new(rl.outputs['Depth'], m1.inputs[0])
    m2 = N.new('CompositorNodeMath'); m2.operation = 'EXPONENT'; L.new(m1.outputs[0], m2.inputs[0])
    m3 = N.new('CompositorNodeMath'); m3.operation = 'SUBTRACT'; m3.inputs[0].default_value = 1.0; m3.use_clamp = True
    L.new(m2.outputs[0], m3.inputs[1])
    mix = N.new('CompositorNodeMixRGB'); mix.blend_type = 'MIX'
    mix.inputs[2].default_value = (col[0] * fog_scale, col[1] * fog_scale, col[2] * fog_scale, 1.0)
    L.new(m3.outputs[0], mix.inputs[0]); L.new(ink.outputs[0], mix.inputs[1]); L.new(mix.outputs[0], curves.inputs[0])
    if exposure is not None: sc.view_settings.exposure = exposure
    print('CLOSEUP_LIGHTING world_strength', world_strength, 'fog_k', fog_k, 'fog_col', [round(v * fog_scale, 3) for v in col])
