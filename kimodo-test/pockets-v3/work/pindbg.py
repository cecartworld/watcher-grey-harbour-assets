import bpy, time
sc = bpy.context.scene; rig = bpy.data.objects['Human.rig']
rig.animation_data.action = bpy.data.actions['Watcher_Kimodo_pockets_J']
sim = bpy.data.objects['CoatSim']; cl = sim.modifiers['ClothSim']
cl.point_cache.frame_end = 30
with bpy.context.temp_override(point_cache=cl.point_cache):
    bpy.ops.ptcache.free_bake(); bpy.ops.ptcache.bake(bake=True)
pg = sim.vertex_groups['ClothPin'].index
gi = {g.index: g.name for g in sim.vertex_groups}
pin = [next(g.weight for g in v.groups if g.group == pg) for v in sim.data.vertices]
def surf(on):
    cl.show_viewport = on
    dg = bpy.context.evaluated_depsgraph_get(); e = sim.evaluated_get(dg); m = e.to_mesh()
    r = [v.co.copy() for v in m.vertices]; e.to_mesh_clear(); return r
for f in (10, 20, 30):
    sc.frame_set(f); sk = surf(False); sm = surf(True)
    sc.frame_set(f - 1); skp = surf(False)
    d = sorted(((sm[i] - sk[i]).length, i) for i in range(len(sk)) if pin[i] > 0.999)[-5:]
    for dd, i in d:
        v = sim.data.vertices[i]
        lag = (sm[i] - skp[i]).length
        print(f, 'vert', i, 'd_mm %.1f' % (dd * 1000), 'vs prev-frame skin mm %.1f' % (lag * 1000), 'rest', tuple(round(x, 3) for x in v.co),
              sorted(((round(g.weight, 2), gi[g.group]) for g in v.groups), reverse=True)[:3])
