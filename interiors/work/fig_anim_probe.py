import bpy, json
sc = bpy.context.scene; ob = bpy.data.objects['Salvoltar_Figure_PLACEHOLDER']
ob.animation_data_create()
print('tracks', [(t.name, [s.action.name for s in t.strips]) for t in ob.animation_data.nla_tracks], 'active', ob.animation_data.action)
for tr in ob.animation_data.nla_tracks: tr.mute = True
out = {}
for an in ('Salvoltar_Idle', 'Salvoltar_Fortune'):
    ob.animation_data.action = bpy.data.actions[an]
    for fr in (0, 30, 60, 120, 160):
        sc.frame_set(fr); pb = ob.pose.bones
        out['%s@%d' % (an, fr)] = dict(hand_L=[round(v, 3) for v in (ob.matrix_world @ pb['hand_L'].head)], jaw=round(pb['jaw'].rotation_quaternion.angle if pb['jaw'].rotation_mode == 'QUATERNION' else pb['jaw'].rotation_euler.x, 3), head=[round(v, 3) for v in (ob.matrix_world @ pb['head'].head)])
print('PROBE', json.dumps(out))
