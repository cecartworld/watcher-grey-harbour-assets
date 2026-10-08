import bpy
from mathutils import Vector
def bb(o):
    cs=[o.matrix_world@Vector(c) for c in o.bound_box]; return [round(min(c[i] for c in cs),2) for i in range(3)],[round(max(c[i] for c in cs),2) for i in range(3)]
for o in bpy.data.objects:
    n=o.name
    if any(k in n for k in ('SignText_Tavern','TavernCanopy','StairTopLip','StairTopApron','TelephonePole','BERTH_Main_E2','BERTH_SlotE1_W','LANE_East','Tavern_Front','Tavern_Sign','TavernSign')) :
        print(n,o.type,[c.name for c in o.users_collection],bb(o) if o.type!='EMPTY' else tuple(round(v,2) for v in o.location), o.data.body if o.type=='FONT' else '', [m.name for m in getattr(o.data,'materials',[]) if m] if o.type in('MESH','FONT') else '')
print('BUREAU', [(o.name,o.type) for o in bpy.data.collections['V5_Bureau'].all_objects if o.name.startswith('COL') or 'COL' in o.name])
print('V6COLL', [c.name for c in bpy.data.collections])
