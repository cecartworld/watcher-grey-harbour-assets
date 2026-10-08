import bpy, time
rig = bpy.data.objects['Human.rig']; sc = bpy.context.scene
rig.animation_data.action = bpy.data.actions['Watcher_Kimodo_pockets_J']
coat = bpy.data.objects['Coat']; cl = coat.modifiers['ClothSim']
print('rig mw', rig.matrix_world, 'coat mw', coat.matrix_world, 'parent', coat.parent, coat.parent_type)
pg = coat.vertex_groups['ClothPin'].index
pin = [next((g.weight for g in v.groups if g.group == pg), None) for v in coat.data.vertices]
print('pin None', sum(1 for p in pin if p is None), 'pin1', sum(1 for p in pin if p and p > 0.99))
cl.point_cache.frame_end = 6
def ev():
    dg = bpy.context.evaluated_depsgraph_get(); e = coat.evaluated_get(dg); m = e.to_mesh()
    r = [v.co.copy() for v in m.vertices]; e.to_mesh_clear(); return r
for f in range(1, 7):
    sc.frame_set(f)
    cl.show_viewport = False; sk = ev(); cl.show_viewport = True; sm = ev()
    dp = [ (sm[i]-sk[i]).length for i in range(len(sk)) if pin[i] and pin[i] > 0.99]
    df = [ (sm[i]-sk[i]).length for i in range(len(sk)) if not pin[i] or pin[i] < 0.01]
    print(f, 'pinned max mm %.1f mean %.1f' % (max(dp)*1000, sum(dp)/len(dp)*1000), 'free max %.1f mean %.1f' % (max(df)*1000, sum(df)/len(df)*1000))
