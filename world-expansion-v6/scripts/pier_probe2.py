import bpy, json
from mathutils import Vector
sc = bpy.context.scene; dg = bpy.context.evaluated_depsgraph_get()
def vis_ray(x, y, z=20):
    o = Vector((x, y, z))
    for _ in range(30):
        hit, loc, nrm, idx, ob, mx = sc.ray_cast(dg, o, Vector((0, 0, -1)))
        if not hit: return False, None, None
        if ob.hide_get() or ob.hide_render or ob.name.startswith('COL_') or ob.name.startswith('GroundMist'):
            o = loc - Vector((0, 0, 0.001)); continue
        return True, loc, ob
    return False, None, None
o = bpy.data.objects['PierPosts']; me = o.data
vs = [o.matrix_world @ v.co for v in me.vertices]
near = [v for v in vs if -15.6 < v.y < -14.4]
print('POSTS near y-15: n', len(near))
for side in (-1, 1):
    s = [v for v in near if v.x * side > 0]
    print(' side', side, 'x', round(min(v.x for v in s),3), round(max(v.x for v in s),3), 'y', round(min(v.y for v in s),3), round(max(v.y for v in s),3), 'z', round(min(v.z for v in s),3), round(max(v.z for v in s),3))
    zs = sorted(set(round(v.z, 2) for v in s)); print('  zlevels', zs)
# post y positions
ys = sorted(set(round(v.y) for v in vs)); print('post y centres', ys[:12], '...', len(ys))
d = bpy.data.objects['PierDeck']; dv = [d.matrix_world @ v.co for v in d.data.vertices]
e = [v for v in dv if v.y < -15.5]; print('deck end verts', len(e), 'z', sorted(set(round(v.z,3) for v in e)), 'x', round(min(v.x for v in e),3), round(max(v.x for v in e),3))
print('deck z levels', sorted(set(round(v.z,3) for v in dv))[:20])
print('deck mats', [m.name for m in d.data.materials], 'posts mats', [m.name for m in me.materials])
# quay hole: ray grid
res = {}
for x in (-2.3, -2.1, -1.9, 0, 1.9, 2.1, 2.3):
    for y in (-18.0, -17.8, -17.7, -17.6, -17.5, -16.5, -16.1, -16.0, -15.97):
        hit, loc, ob = vis_ray(x, y)
        res[f'{x},{y}'] = (ob.name if hit else None, round(loc.z, 3) if hit else None)
print('RAYS', res)
for n in ('PF_SeaWall_-4_0', 'PF_SeaWall_2_0'):
    w = bpy.data.objects[n]; wv = [w.matrix_world @ v.co for v in w.data.vertices]
    print(n, 'mats', [m.name for m in w.data.materials], 'tris', len(w.data.polygons))
    xs = sorted(v.x for v in wv); edge = xs[-1] if n.startswith('PF_SeaWall_-4') else xs[0]; inner = [v for v in wv if abs(v.x - edge) < 0.04]; print('  edge x', round(edge,3), 'y range all', round(min(v.y for v in wv),3), round(max(v.y for v in wv),3))
    print('  inner-face verts', len(inner), 'y', round(min(v.y for v in inner),3), round(max(v.y for v in inner),3), 'z', sorted(set(round(v.z,2) for v in inner)))
wa = bpy.data.objects['Water']; print('water mat', [m.name for m in wa.data.materials])
for c in ('Landmarks', 'SetDressing', 'Harbour'):
    for ob in bpy.data.collections[c].all_objects:
        if ob.type != 'MESH': continue
        bb = [ob.matrix_world @ Vector(c_) for c_ in ob.bound_box]
        print('BB', c, ob.name, [round(min(v[i] for v in bb),1) for i in range(3)], [round(max(v[i] for v in bb),1) for i in range(3)])
# land height samples for slots
for p in [(16, -6), (16, -8), (16, -10), (14, -12), (20, -6), (20, -8), (24, -4), (-20, -15.5), (-32, -15.5)]:
    hit, loc, ob = vis_ray(p[0], p[1])
    print('LAND', p, ob.name if hit else None, round(loc.z, 2) if hit else None)
