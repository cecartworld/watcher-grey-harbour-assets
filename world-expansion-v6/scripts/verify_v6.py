"""Re-import the v5 and v6 GLBs in empty scenes: triangle delta per file (visible vs collider), objects added / removed,
v5 objects that moved, 'no gulls / whale / food in any world GLB', and the separate gull / food / whale / townsfolk GLBs.
Run: blender -b -t 2 --factory-startup -P scripts/verify_v6.py -- <V5 dir> <V6 dir> <out.json>"""
import bpy, sys, json, os
V5, V6, OUT = sys.argv[sys.argv.index('--') + 1:]
def load(f):
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=f)
    d = {}; anims = sorted(a.name for a in bpy.data.actions)
    for o in bpy.data.objects:
        if o.type != 'MESH': continue
        me = o.data; me.calc_loop_triangles(); ws = [o.matrix_world @ v.co for v in me.vertices]
        d[o.name] = dict(t=len(me.loop_triangles), c=[round(sum(w[i] for w in ws) / max(len(ws), 1), 3) for i in range(3)])
    return d, anims
iscol = lambda n: n.endswith(('-colonly', '-convcolonly'))
def stats(d): return dict(visible_tris=sum(r['t'] for n, r in d.items() if not iscol(n)), collider_tris=sum(r['t'] for n, r in d.items() if iscol(n)),
                          objects=len(d), colliders=sum(1 for n in d if iscol(n)))
FAUNA = ('Gull', 'Seagull', 'Whale', 'Food_')
rep = dict(files={}, fauna_in_world=[], moved_v5_objects={})
pairs = [('world', 'harbour-world-v5.glb', 'harbour-world-v6.glb'), ('colliders', 'harbour-world-v5-colliders.glb', 'harbour-world-v6-colliders.glb'),
         ('expansion', 'harbour-world-v5-expansion.glb', 'harbour-world-v6-expansion.glb'), ('pier_kit', 'pier_kit_v5.glb', 'pier_kit_v6.glb'),
         ('bureau', 'bureau/bureau_of_sand.glb', 'bureau/bureau_of_sand.glb')]
for key, f5, f6 in pairs:
    d5, _ = load(os.path.join(V5, f5)); d6, _ = load(os.path.join(V6, f6))
    s5, s6 = stats(d5), stats(d6)
    moved = {n: [d5[n]['c'], d6[n]['c']] for n in d5 if n in d6 and max(abs(a - b) for a, b in zip(d5[n]['c'], d6[n]['c'])) > 0.01}
    rep['files'][key] = dict(v5=s5, v6=s6, delta_visible=s6['visible_tris'] - s5['visible_tris'], delta_colliders=s6['collider_tris'] - s5['collider_tris'],
                             added=sorted(n for n in d6 if n not in d5), removed=sorted(n for n in d5 if n not in d6), moved=moved)
    rep['fauna_in_world'] += [f'{key}:{n}' for n in d6 if n.startswith(FAUNA)]
tf = {}
for n in sorted(os.listdir(os.path.join(V6, 'townsfolk'))):
    if not n.endswith('.glb'): continue
    d5, a5 = load(os.path.join(V5, 'townsfolk', n)); d6, a6 = load(os.path.join(V6, 'townsfolk', n))
    tf[n] = dict(v5=sum(r['t'] for r in d5.values()), v6=sum(r['t'] for r in d6.values()), clips_v6=a6)
rep['townsfolk'] = tf
rep['townsfolk_delta'] = sum(r['v6'] - r['v5'] for r in tf.values())
sep = {}
for f in ('gulls/seagull_v6.glb', 'gulls/gull_food_v6.glb', 'whale/whale_v6.glb'):
    d, a = load(os.path.join(V6, f)); sep[f] = dict(tris=sum(r['t'] for r in d.values()), meshes=sorted(d), clips=a)
rep['separate_glbs'] = sep
json.dump(rep, open(OUT, 'w'), indent=1)
print('VERIFY', json.dumps({k: dict(dv=v['delta_visible'], dc=v['delta_colliders'], add=len(v['added']), rem=len(v['removed']), moved=len(v['moved'])) for k, v in rep['files'].items()}),
      'fauna_in_world', rep['fauna_in_world'][:10], 'tf_delta', rep['townsfolk_delta'], json.dumps({k: (v['tris'], v['clips']) for k, v in sep.items()}))
