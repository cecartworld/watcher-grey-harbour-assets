import bpy
from mathutils import Vector
sc = bpy.context.scene; dg = bpy.context.evaluated_depsgraph_get()
def vis_ray(x, y, z=30):
    o = Vector((x, y, z))
    for _ in range(40):
        hit, loc, nrm, idx, ob, mx = sc.ray_cast(dg, o, Vector((0, 0, -1)))
        if not hit: return None, None
        if ob.hide_get() or ob.hide_render or ob.name.startswith(('COL_', 'GroundMist')) or not ob.visible_get():
            o = loc - Vector((0, 0, 0.001)); continue
        return ob.name, loc.z
    return None, None
print('MAP x -70..62 step 2, y 60..-20 step 2;  W water  .=land<0  -=0..1  #=>1  P pier  o other obj')
for y in range(60, -21, -2):
    row = ''
    for x in range(-70, 63, 2):
        n, z = vis_ray(x, y)
        if n is None: c = ' '
        elif n == 'Water': c = 'W'
        elif n.startswith('Pier'): c = 'P'
        elif n in ('EXP_Land',) or n.startswith(('EXP_Quay', 'PF_QuayFlag')): c = '.' if z < 0 else ('-' if z < 1 else '#')
        else: c = 'o'
        row += c
    print(f'{y:4d} {row}')
for c in ('EXP_SeaWall', 'EXP_Boathouse', 'SetDressing', 'Harbour'):
    for ob in bpy.data.collections[c].all_objects:
        if ob.type != 'MESH' or ob.hide_get(): continue
        bb = [ob.matrix_world @ Vector(c_) for c_ in ob.bound_box]
        mn = [min(v[i] for v in bb) for i in range(3)]; mx = [max(v[i] for v in bb) for i in range(3)]
        if mx[1] > -16 and mn[2] < 1:
            print('WB', c, ob.name, [round(v, 1) for v in mn], [round(v, 1) for v in mx])
