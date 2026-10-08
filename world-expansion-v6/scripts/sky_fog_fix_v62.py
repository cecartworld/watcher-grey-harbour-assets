"""v6.2: wire the sky-fog branch in harbour-world-v6.blend (look_v6.py had the Depth -> GREATER_THAN link inside a comment,
so the sky pixels got the geometry fog min(1-exp(-0.0065*400), 0.9) = 0.9 instead of GH_SkyFog 0.2; the game's look_v6.gd
uses fog_sky_affect 0.2, the same intent). Saves the blend in place (backup in work/skyfog62/).
blender -b harbour-world-v6.blend -t 2 -P scripts/sky_fog_fix_v62.py"""
import bpy
sc = bpy.context.scene; N = sc.node_tree.nodes; L = sc.node_tree.links
rl = next(n for n in N if n.type == 'R_LAYERS')
sk = [n for n in N if n.type == 'MATH' and n.operation == 'GREATER_THAN' and abs(n.inputs[1].default_value - 350.0) < 1e-3]
print('SKYFOG candidates', [(n.name, n.inputs[0].is_linked) for n in sk])
for n in sk:
    if not n.inputs[0].is_linked:
        L.new(rl.outputs['Depth'], n.inputs[0]); print('SKYFOG linked', n.name)
sv = N.get('GH_SkyFog'); print('GH_SkyFog', sv.outputs[0].default_value if sv else None)
bpy.ops.wm.save_mainfile()
print('SKYFOG saved')
