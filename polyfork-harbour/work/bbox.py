import bpy
from mathutils import Vector
for o in bpy.data.objects:
    if o.type=='MESH' and (o.name.startswith('PF_') or o.name in ('TelephoneBooth',)):
        ws=[o.matrix_world@v.co for v in o.data.vertices]
        mn=[min(w[i] for w in ws) for i in range(3)]; mx=[max(w[i] for w in ws) for i in range(3)]
        print("BB",o.name,[round(x,2) for x in mn],[round(x,2) for x in mx])
