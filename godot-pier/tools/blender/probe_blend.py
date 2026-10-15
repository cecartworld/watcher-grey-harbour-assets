import bpy
for a in bpy.data.actions: print("ACTION", a.name, a.frame_range[:], a.users)
for o in bpy.data.objects: print("OBJ", o.type, o.name, o.animation_data.action.name if o.animation_data and o.animation_data.action else '')
