import bpy
o = bpy.data.objects['INT_TIMES_Shell']; me = o.data; ca = me.color_attributes['Col']; mw = o.matrix_world
rows = []
for p in me.polygons:
    c = mw @ p.center
    if abs(c.z) < 0.01 and 29.0 < -c.y < 29.6 and 12 < c.x < 14.5:
        rows.append((round(c.x, 3), round(p.normal.z, 2), [tuple(round(v, 3) for v in ca.data[li].color[:3]) for li in p.loop_indices][:2]))
rows.sort()
print('N', len(rows))
for r in rows[:16]: print('F', r)
