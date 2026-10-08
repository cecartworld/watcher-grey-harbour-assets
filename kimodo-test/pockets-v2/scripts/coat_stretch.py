"""Coat stretch around the pockets: blender -b <retarget.blend> -P coat_stretch.py -- <out.json> <action> [...]
Edge-length ratio (posed / rest) of Coat base-mesh edges within 15 cm of either slit, armature only (check-only)."""
import bpy, sys, json
import numpy as np
from mathutils import Vector
a = sys.argv[sys.argv.index('--') + 1:]
OUT, ACTS = a[0], a[1:]
rig = bpy.data.objects['Human.rig']; sc = bpy.context.scene; coat = bpy.data.objects['Coat']
for m in coat.modifiers:
    if m.type != 'ARMATURE': m.show_viewport = False
P = json.load(open(bpy.path.abspath('//../model/pocket_frames.json')))
C = [Vector(P[s]['c']) for s in 'lr']
me = coat.data
E = [(e.vertices[0], e.vertices[1]) for e in me.edges if min((me.vertices[e.vertices[0]].co - c).length for c in C) < 0.15
     and (me.vertices[e.vertices[0]].co - me.vertices[e.vertices[1]].co).length >= 0.004]   # skip bisect slivers < 4 mm
rest = np.array([(me.vertices[i].co - me.vertices[j].co).length for i, j in E])
near = np.array([min((me.vertices[i].co - c).length for c in C) < 0.05 for i, j in E])
res = {}
for act in ACTS:
    rig.animation_data.action = bpy.data.actions[act]; f0, f1 = map(int, bpy.data.actions[act].frame_range)
    worst = []
    for f in range(f0, f1 + 1):
        sc.frame_set(f); dg = bpy.context.evaluated_depsgraph_get(); ev = coat.evaluated_get(dg); m2 = ev.to_mesh()
        L = np.array([(m2.vertices[i].co - m2.vertices[j].co).length for i, j in E]) / np.maximum(rest, 1e-6)
        worst.append((float(L.max()), float(L.min()), float(np.percentile(L, 99)), float(np.percentile(L, 1)), float(L[near].max()), float(L[near].min())))
        ev.to_mesh_clear()
    w = np.array(worst)
    res[act] = dict(edges=len(E), max_stretch=round(float(w[:, 0].max()), 3), max_compress=round(float(w[:, 1].min()), 3),
                    p99_stretch=round(float(w[:, 2].max()), 3), p1_compress=round(float(w[:, 3].min()), 3),
                    slit_edges_5cm=int(near.sum()), slit_max_stretch=round(float(w[:, 4].max()), 3), slit_max_compress=round(float(w[:, 5].min()), 3))
    print("STRETCH", act, res[act])
json.dump(res, open(OUT, 'w'), indent=1)
