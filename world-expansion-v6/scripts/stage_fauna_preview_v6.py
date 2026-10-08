"""Render-only staging (v6): opens harbour-world-v6.blend, appends posed seagull_v6 / food / whale_v6 copies from
work/gull/gull_v6.blend and work/whale/whale_v6.blend, and saves a SEPARATE render-only blend under work/render/.
The deliverable world blend is never saved; gulls / food / whale never go into the world GLBs.
args: <mode: pier|flying|whale> <out.blend>"""
import bpy, sys, os, json, math
from mathutils import Vector, Matrix
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
a = sys.argv[sys.argv.index('--') + 1:]; MODE, OUT = a[0], a[1]
sc = bpy.context.scene
col = bpy.data.collections.new('V6_PreviewFauna'); sc.collection.children.link(col)
def append(path, names):
    with bpy.data.libraries.load(path, link=False) as (src, dst):
        dst.objects = [n for n in src.objects if n in names]
        dst.actions = list(src.actions)
    return {o.name: o for o in dst.objects}
def G2B(p): return Vector((p[0], -p[2], p[1]))
GB = os.path.join(ROOT, 'work', 'gull', 'gull_v6.blend'); WB = os.path.join(ROOT, 'work', 'whale', 'whale_v6.blend')
def posed_copy(rig_src, mesh_src, action, frame, loc, yaw_deg, scale=1.0, extra_rot=None):
    rig = rig_src.copy(); me = mesh_src.copy(); col.objects.link(rig); col.objects.link(me)
    rig.hide_render = me.hide_render = False
    me.parent = rig; me.modifiers['Armature'].object = rig
    rig.animation_data_clear(); ad = rig.animation_data_create()
    act = bpy.data.actions[action]; ad.action = act
    if hasattr(ad, 'action_slot') and len(getattr(act, 'slots', [])): ad.action_slot = act.slots[0]
    sc.frame_set(frame)
    bpy.context.view_layer.update()
    basis = {pb.name: pb.matrix_basis.copy() for pb in rig.pose.bones}
    rig.animation_data_clear()
    for pb in rig.pose.bones: pb.matrix_basis = basis[pb.name]
    rig.location = loc; rig.rotation_euler = (0, 0, math.radians(yaw_deg)); rig.scale = (scale,) * 3
    if extra_rot: rig.rotation_euler = extra_rot
    return rig
spots = json.load(open(os.path.join(ROOT, 'gull_spots.json')))
S = {p['id']: p for p in spots['landing_spots']}
F = {f['id']: f for f in spots['food_spots']}
info = {}
if MODE in ('pier', 'flying'):
    g = append(GB, {'SeagullRig', 'Seagull', 'Food_FishBit', 'Food_FishHead', 'Food_BreadCrust', 'Food_BreadCrustSmall'})
    for o in g.values(): o.hide_render = True
    rig0, mesh0 = g['SeagullRig'], g['Seagull']
    for o in (rig0, mesh0): sc.collection.objects.link(o) if o.name not in sc.collection.objects else None
    def food(name, loc, yaw):
        o = g[name].copy(); col.objects.link(o); o.hide_render = False; o.location = loc; o.rotation_euler = (0, 0, math.radians(yaw)); return o
    if MODE == 'pier':
        rails = sorted([p for p in spots['landing_spots'] if p['kind'] == 'rail_post'], key=lambda p: -p['pos'][2])
        # pick rail posts at Blender y ~ 6..20 on both sides, plus the deck between them
        pick = [p for p in rails if 4.0 < -p['pos'][2] < 22.0]
        east = [p for p in pick if p['pos'][0] > 0]; west = [p for p in pick if p['pos'][0] < 0]
        placed = []
        for i, (p, fr, yaw) in enumerate([(east[0], 20, 200), (east[1], 50, 160), (west[1], 75, 30)][:len(east) + len(west)]):
            placed.append(posed_copy(rig0, mesh0, 'IdleLook', fr, G2B(p['pos']), yaw).name)
        ydeck = -east[0]['pos'][2] + 1.6
        fb = food('Food_FishBit', Vector((0.35, ydeck, 0.0)), 35)
        food('Food_BreadCrust', Vector((-0.55, ydeck + 2.2, 0.0)), 70)
        food('Food_FishHead', Vector((-0.2, ydeck + 4.5, 0.0)), 300)
        # pecking gull: beak tip ~0.27 m ahead of its origin, facing the fish bit
        pk = Vector((0.35, ydeck + 0.27, 0))
        placed.append(posed_copy(rig0, mesh0, 'PeckEat', 8, pk, 180).name)        # facing -Y (towards the fish / camera)
        placed.append(posed_copy(rig0, mesh0, 'Hop', 5, Vector((-0.45, ydeck + 3.0, 0)), 150).name)
        info = dict(gulls=placed, deck_y=ydeck, cam=[2.6, ydeck - 4.2, 1.45, -0.2, ydeck + 2.0, 0.55, 30])
    else:
        # flying over the harbour mouth / pier, seen from the quay
        pts = [((-0.6, -1.5, 4.6), 'Glide', 10, 95, -14), ((3.2, 1.5, 6.4), 'Flap', 3, 125, 8), ((-3.4, 4.0, 6.9), 'Flap', 8, 70, 12),
               ((1.8, 7.5, 8.6), 'Glide', 30, 140, -6), ((-1.5, 11.0, 9.8), 'Flap', 11, 100, 4), ((5.0, 14.0, 11.5), 'Glide', 40, 60, 10)]
        placed = []
        for loc, act, fr, yaw, roll in pts:
            r = posed_copy(rig0, mesh0, act, fr, Vector(loc), yaw, 1.0, (math.radians(roll * 0.3), math.radians(roll), math.radians(yaw)))
            placed.append(r.name)
        info = dict(gulls=placed, cam=[1.2, -9.0, 1.65, 0.0, 10.0, 8.0, 30])
elif MODE == 'whale':
    w = append(WB, {'WhaleRig', 'Whale'})
    for o in w.values(): o.hide_render = True
    band = json.load(open(os.path.join(ROOT, 'whale_band.json')))
    seg = band['segments'][1]                        # straight out from the pier end (x -8..11)
    loc = G2B([4.0, band['water_y'], seg['z'][1] - 6.0])
    r1 = posed_copy(w['WhaleRig'], w['Whale'], 'Blow', 1 + round(1.9 * 24), loc, 100)
    # its companion further out, fluking up (same band segment)
    loc2 = G2B([-4.5, band['water_y'], seg['z'][1] - 26.0])
    r2 = posed_copy(w['WhaleRig'], w['Whale'], 'FlukeDive', 1 + round(3.3 * 24), loc2, 60)
    # render-only: let the overcast backlight through the spout card (Translucent mix; not emissive, not exported -
    # in Godot give the spout an unshaded / back-lit material or emit particles from the 'spout' bone instead)
    for m in bpy.data.materials:
        if m.name.startswith('GH_V6Whale_Spout') and m.use_nodes:
            nt = m.node_tree; pr = nt.nodes['Principled BSDF']; outn = nt.nodes['Material Output']
            tr = nt.nodes.new('ShaderNodeBsdfTranslucent'); tr.inputs['Color'].default_value = (0.9, 0.91, 0.93, 1)
            mx = nt.nodes.new('ShaderNodeMixShader'); mx.inputs['Fac'].default_value = 0.65
            tp = nt.nodes.new('ShaderNodeBsdfTransparent'); mx2 = nt.nodes.new('ShaderNodeMixShader'); mx2.inputs['Fac'].default_value = 0.6
            nt.links.new(pr.outputs['BSDF'], mx.inputs[1]); nt.links.new(tr.outputs['BSDF'], mx.inputs[2])
            nt.links.new(tp.outputs['BSDF'], mx2.inputs[1]); nt.links.new(mx.outputs['Shader'], mx2.inputs[2])
            nt.links.new(mx2.outputs['Shader'], outn.inputs['Surface'])
            m.surface_render_method = 'DITHERED'      # writes depth, so the compositor depth fog reaches the plume too
    info = dict(whales=[r1.name, r2.name], at=[list(loc), list(loc2)], cam=[0.0, 44.0, 2.4, 0.0, 185.0, 0.6, 110])
bpy.ops.wm.save_as_mainfile(filepath=OUT, compress=True)
print('STAGED', json.dumps(info, default=list))
