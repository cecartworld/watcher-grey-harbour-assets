import bpy, sys
from mathutils import Vector
sc=bpy.context.scene
w=bpy.data.objects['PreviewCam_Water']; print('WATERCAM', tuple(round(v,2) for v in w.location), tuple(round(v,3) for v in w.rotation_euler), w.data.lens)
for o in bpy.data.objects:
    if o.type=='LIGHT': print('LIGHT', o.name, o.data.type, round(o.data.energy,2), tuple(round(v,1) for v in o.location), o.hide_render)
print('VIEW', sc.view_settings.view_transform, sc.view_settings.look, sc.view_settings.exposure)
for n in sc.world.node_tree.nodes: print('WN', n.type, n.name, [ (i.name, i.default_value if not hasattr(i.default_value,'__len__') else tuple(i.default_value)) for i in n.inputs if hasattr(i,'default_value')][:4])
M=bpy.data.objects['BUREAU_OF_SAND'].matrix_world
for n in ['BUREAU_Sign','BUREAU_FrontWall','BUREAU_Interior']:
    o=bpy.data.objects[n]; bb=[M.inverted()@(o.matrix_world@Vector(c)) for c in o.bound_box]
    print('BB',n,[round(min(v[i] for v in bb),3) for i in range(3)],[round(max(v[i] for v in bb),3) for i in range(3)])
