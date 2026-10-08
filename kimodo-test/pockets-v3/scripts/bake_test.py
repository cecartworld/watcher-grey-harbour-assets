"""Short stability bake. blender -b watcher_v3_cloth.blend -P bake_test.py -- <action> <frame_end>"""
import bpy, sys, time
from mathutils import Vector
ACT, FEND = sys.argv[sys.argv.index('--') + 1:]
FEND = int(FEND)
rig = bpy.data.objects['Human.rig']; sc = bpy.context.scene
rig.animation_data.action = bpy.data.actions[ACT]
sc.frame_start = 1; sc.frame_end = FEND; sc.frame_set(1)
coat = bpy.data.objects['Coat']
cl = coat.modifiers['ClothSim']
S = cl.settings
S.goal_min = 0.0; S.goal_max = 1.0; S.goal_default = 0.0; S.pin_stiffness = 2.0
print('GOAL', S.goal_min, S.goal_max, S.goal_default, 'pin', S.vertex_group_mass)
cl.point_cache.frame_start = 1; cl.point_cache.frame_end = FEND
bpy.context.view_layer.objects.active = coat
t0 = time.time()
with bpy.context.temp_override(point_cache=cl.point_cache):
    bpy.ops.ptcache.free_bake()
    bpy.ops.ptcache.bake(bake=True)
print('BAKE_S', round(time.time() - t0, 1))
# compare simulated surface to the armature-only surface at a few frames
base = {v.index: v.co.copy() for v in coat.data.vertices}
# disable cloth to read skinned positions
cl.show_viewport = False
import numpy as np
for f in (1, FEND // 2, FEND):
    sc.frame_set(f); dg = bpy.context.evaluated_depsgraph_get()
    ev = coat.evaluated_get(dg); me = ev.to_mesh()
    skin = {i: (ev.matrix_world @ me.vertices[i].co).copy() for i in range(len(me.vertices))}
    ev.to_mesh_clear()
    cl.show_viewport = True
    sc.frame_set(f); dg = bpy.context.evaluated_depsgraph_get()
    ev = coat.evaluated_get(dg); me = ev.to_mesh()
    sim = [ev.matrix_world @ v.co for v in me.vertices]
    ev.to_mesh_clear(); cl.show_viewport = False
    d = [(sim[i] - skin[i]).length for i in range(len(sim))]
    hem = [d[i] for i, c in base.items() if c.z < 0.62]
    print('FRAME', f, 'max_mm', round(max(d) * 1000, 1), 'hem_mean_mm', round(sum(hem) / len(hem) * 1000, 1),
          'moved>2cm', sum(1 for x in d if x > 0.02))
cl.show_viewport = True
