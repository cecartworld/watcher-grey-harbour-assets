"""Dump collider footprints and a walk-height grid (top collider surface) for route planning -> work/walkmap.json"""
import bpy, json, sys, numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
dg = bpy.context.evaluated_depsgraph_get()
cols = [o for o in bpy.data.objects if o.type == 'MESH' and o.name.startswith('COL_')]
GROUNDISH = ('COL_Land', 'COL_QuayStreet', 'COL_Plaza', 'COL_PierJoint', 'COL_WaterSteps', 'COL_BoathouseWalk',
             'COL_CliffStair', 'COL_StairLanding', 'COL_StairTop', 'COL_BeachStepBridge', 'COL_BeachBoardwalk', 'COL_SeaWall')
trees, out = [], {'boxes': [], 'grid': {}}
for o in cols:
    m = o.evaluated_get(dg).to_mesh()
    vs = [o.matrix_world @ v.co for v in m.vertices]
    tris = []
    m.calc_loop_triangles()
    tris = [tuple(t.vertices) for t in m.loop_triangles]
    trees.append((o.name, BVHTree.FromPolygons(vs, tris)))
    xs = [v.x for v in vs]; ys = [v.y for v in vs]; zs = [v.z for v in vs]
    # 2D convex hull footprint
    pts = sorted(set((round(v.x, 3), round(v.y, 3)) for v in vs))
    def cross(o_, a, b): return (a[0]-o_[0])*(b[1]-o_[1]) - (a[1]-o_[1])*(b[0]-o_[0])
    lo, up = [], []
    for p in pts:
        while len(lo) >= 2 and cross(lo[-2], lo[-1], p) <= 0: lo.pop()
        lo.append(p)
    for p in reversed(pts):
        while len(up) >= 2 and cross(up[-2], up[-1], p) <= 0: up.pop()
        up.append(p)
    hull = lo[:-1] + up[:-1]
    out['boxes'].append({'name': o.name, 'ground': o.name.startswith(GROUNDISH), 'zmin': min(zs), 'zmax': max(zs),
                         'hull': hull if len(hull) < 60 else None, 'mn': [min(xs), min(ys)], 'mx': [max(xs), max(ys)]})
    o.evaluated_get(dg).to_mesh_clear()
# pier deck (main.gd box): top z = 0 for |x|<1.39, -16<y<46
X0, X1, Y0, Y1, S = -48.0, 48.0, -58.0, 47.0, 0.5
nx, ny = int((X1 - X0) / S) + 1, int((Y1 - Y0) / S) + 1
H = np.full((ny, nx), -9.0); WHO = [[''] * nx for _ in range(ny)]
for j in range(ny):
    for i in range(nx):
        x, y = X0 + i * S, Y0 + j * S
        best, who = -9.0, ''
        for nm, t in trees:
            hit = t.ray_cast(Vector((x, y, 40.0)), Vector((0, 0, -1)), 60.0)
            if hit[0] is not None and hit[0].z > best: best, who = hit[0].z, nm
        if abs(x) < 1.39 and -16 < y < 46 and best < 0.0: best, who = 0.0, 'PIER(main.gd)'
        H[j, i] = best; WHO[j][i] = who
out['grid'] = {'x0': X0, 'y0': Y0, 's': S, 'nx': nx, 'ny': ny, 'h': np.round(H, 3).tolist(), 'who': WHO}
json.dump(out, open(sys.argv[sys.argv.index('--') + 1], 'w'))
print("WALKMAP", len(cols), nx, ny)
