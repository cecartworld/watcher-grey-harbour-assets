"""edge-stretch probe: for every garment mesh, the max posed/rest edge-length ratio over Walk/Idle/Talk (step 2) and the number of
edges stretched > 1.6x in the worst frame (spikes). blender -b <char.blend> -P stretch_probe_v61.py -- <Name>"""
import bpy, sys, json
NAME = sys.argv[sys.argv.index('--') + 1]
sc = bpy.context.scene; rig = [o for o in bpy.data.objects if o.type == 'ARMATURE'][0]; ad = rig.animation_data
G = [o for o in rig.children if o.type == 'MESH' and not any(k in o.name for k in ('Eyes', 'Hair', 'Cane', 'Pipe'))]
def snap(o, dg):
    e = o.evaluated_get(dg); me = e.to_mesh(); vs = [v.co.copy() for v in me.vertices]; e.to_mesh_clear(); return vs
rig.data.pose_position = 'REST'; bpy.context.view_layer.update(); dg = bpy.context.evaluated_depsgraph_get()
rest = {o.name: snap(o, dg) for o in G}; edges = {o.name: [tuple(e.vertices) for e in o.data.edges] for o in G}
rig.data.pose_position = 'POSE'
res = {o.name.replace(NAME + '_', ''): dict(max_ratio=0.0, worst_spikes=0) for o in G}
for clip in ('Walk', 'Idle', 'Talk'):
    tr = [t for t in ad.nla_tracks if t.name == f'{NAME}_{clip}']
    if not tr: continue
    act = tr[0].strips[0].action
    for t in ad.nla_tracks: t.mute = True
    ad.action = act
    if hasattr(ad, 'action_slot') and act.slots: ad.action_slot = act.slots[0]
    for f in range(int(act.frame_range[0]), int(act.frame_range[1]), 2):
        sc.frame_set(f); dg = bpy.context.evaluated_depsgraph_get()
        for o in G:
            p = snap(o, dg); r0 = rest[o.name]; mx = 0.0; sp = 0
            for a, b in edges[o.name]:
                L0 = (r0[a] - r0[b]).length
                if L0 < 1e-5: continue
                q = (p[a] - p[b]).length / L0; mx = max(mx, q); sp += q > 1.6
            k = o.name.replace(NAME + '_', ''); res[k]['max_ratio'] = round(max(res[k]['max_ratio'], mx), 2); res[k]['worst_spikes'] = max(res[k]['worst_spikes'], sp)
print('STRETCH', NAME, json.dumps(res))
