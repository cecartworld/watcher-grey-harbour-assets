import bpy, json, sys
out = {}
for on in ('INT_TIMES_Partition',):
    o = bpy.data.objects[on]; me = o.data; ca = me.color_attributes['Col']; mw = o.matrix_world
    acc = {'dado_office_face': [], 'counter_front': []}
    for p in me.polygons:
        c = mw @ p.center; n = (mw.to_3x3() @ p.normal).normalized()
        if n.y > 0.9 and c.z < 0.98:            # Blender +y = Godot -z: faces toward the office
            z = -c.y; key = 'counter_front' if (15.0 < c.x < 16.4 and z < 29.8) else 'dado_office_face'
            for li in p.loop_indices: acc[key].append(ca.data[li].color[:3])
    for k, v in acc.items():
        import statistics
        out[k] = dict(n=len(v), mean_linear=[round(statistics.mean(c[i] for c in v), 4) for i in range(3)], min_lum=round(min(0.2126*c[0]+0.7152*c[1]+0.0722*c[2] for c in v), 4), median_lum=round(statistics.median(0.2126*c[0]+0.7152*c[1]+0.0722*c[2] for c in v), 4))
print('DADO', json.dumps(out))
