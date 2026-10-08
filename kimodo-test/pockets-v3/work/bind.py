import bpy
sc = bpy.context.scene
sim = bpy.data.objects['CoatSim']; sim.hide_viewport = False; sim.hide_set(False)
ob = bpy.data.objects['Coat']
print('bound before', ob.modifiers['FollowCloth'].is_bound, 'target', ob.modifiers['FollowCloth'].target)
bpy.ops.object.select_all(action='DESELECT')
ob.select_set(True); bpy.context.view_layer.objects.active = ob
bpy.ops.object.mode_set(mode='OBJECT')
r = bpy.ops.object.surfacedeform_bind(modifier='FollowCloth')
print('result', r, 'bound', ob.modifiers['FollowCloth'].is_bound)
# try a fresh modifier
m = ob.modifiers.new('SD2', 'SURFACE_DEFORM'); m.target = sim
bpy.context.view_layer.objects.active = ob
r2 = bpy.ops.object.surfacedeform_bind(modifier='SD2')
print('fresh', r2, 'bound', m.is_bound)
