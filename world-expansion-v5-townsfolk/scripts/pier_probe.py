import bpy, json, sys
from mathutils import Vector
dg = bpy.context.evaluated_depsgraph_get(); sc = bpy.context.scene
def hit(x, y, only=None):
    o = Vector((x, y, 30)); d = Vector((0, 0, -1)); res = []
    for _ in range(8):
        ok, loc, nrm, idx, ob, mat = sc.ray_cast(dg, o, d)
        if not ok: break
        if not ob.hide_render and not ob.name.startswith(('COL_', 'WP_')): res.append((ob.name, round(loc.z, 2)))
        o = loc + d * 0.01
    return res
out = {}
for y in (-17.0, -16.2, -15.8, -15.0, -14.0, -12.0, -10.0, -8.0, -6.5, -5.0, -2.0, 2.0, 10.0, 30.0):
    for x in (-1.45, 0.0, 1.45, 2.6):
        out['%g,%g' % (x, y)] = hit(x, y)
# post bottoms of the v2 pier posts mesh (lowest vertex per post cluster)
pp = bpy.data.objects['PierPosts']; mw = pp.matrix_world
vs = [mw @ v.co for v in pp.data.vertices]
cl = {}
for v in vs:
    k = (round(v.x * 2) / 2, round(v.y))
    cl.setdefault(k, []).append(v.z)
posts = sorted((k[0], k[1], round(min(z), 2), round(max(z), 2)) for k, z in cl.items())
deck = bpy.data.objects['PierDeck']
dv = [deck.matrix_world @ v.co for v in deck.data.vertices]
json.dump(dict(rays=out, posts=posts[:400], deck_min_y=min(v.y for v in dv), deck_verts=len(dv)), open(sys.argv[-1], 'w'), indent=0)
