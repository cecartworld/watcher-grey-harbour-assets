import bpy
sc = bpy.context.scene; ob = [o for o in bpy.data.objects if o.type == 'ARMATURE'][0]
for tr in ob.animation_data.nla_tracks: tr.mute = True
ob.animation_data.action = bpy.data.actions['Salvoltar_Fortune']
for fr in (144, 162, 175):
    sc.frame_set(fr); h = ob.matrix_world @ ob.pose.bones['hand_L'].tail; print('HAND', fr, [round(v, 3) for v in h])
