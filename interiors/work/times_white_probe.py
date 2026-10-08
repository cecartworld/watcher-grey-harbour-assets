import bpy, math, json
from mathutils import Vector
sc = bpy.context.scene
for o in bpy.data.objects:
    if o.name.startswith('COL_'): o.hide_viewport = True
bpy.context.view_layer.update(); dg = bpy.context.evaluated_depsgraph_get()
def g(x, y, z): return Vector((x, -z, y))
cam = bpy.data.objects['INT_TIMES_Cam_Entrance']; P = cam.location.copy(); M3 = cam.matrix_world.to_3x3()
fwd = (M3 @ Vector((0, 1, 0))).normalized(); up = Vector((0, 0, 1)); right = fwd.cross(up).normalized(); up = right.cross(fwd)
hits = {}
W, H = 64, 36; hf = math.tan(math.radians(35))
for j in range(H):
    for i in range(W):
        u = (i / (W - 1) - 0.5) * 2 * hf; v = (0.5 - j / (H - 1)) * 2 * hf * 9 / 16
        d = (fwd + right * u + up * v).normalized()
        h, loc, n, fi, ob, m = sc.ray_cast(dg, P, d, distance=40)
        if not h: continue
        col = None; me = ob.data
        if 'Col' in me.color_attributes and fi < len(me.polygons):
            ca = me.color_attributes['Col']; li = me.polygons[fi].loop_indices[0]
            col = [round(c, 3) for c in ca.data[li].color[:3]] if ca.domain == 'CORNER' else None
        mat = ob.material_slots[me.polygons[fi].material_index].material.name if ob.material_slots else ''
        lum = max(col) if col else -1
        key = (ob.name, mat)
        if lum > 0.55 or 'Glow' in mat or 'Card' in mat:
            hits.setdefault(str(key), []).append([i, j, [round(-loc.y, 2) if False else round(loc.x, 2), round(loc.z, 2), round(-loc.y, 2)], col])
for k, v in hits.items(): print('HIT', k, len(v), v[:3], 'left_half' if sum(1 for q in v if q[0] < W / 2) > len(v) / 2 else 'right_half')
print('CAM', [round(c, 2) for c in (P.x, P.z, -P.y)], 'fwd', [round(c, 2) for c in (fwd.x, fwd.z, -fwd.y)])
