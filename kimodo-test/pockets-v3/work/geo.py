import bpy
from mathutils import Vector
from collections import Counter
C = bpy.data.objects['Coat']
me = C.data
# front-most verts per z band: y is forward? bbox y -0.28 to 0.18 so negative y is front (camera looks from -y typically in blender? earlier cam was negative y)
# print y distribution of verts with |x|<0.15
front = [v for v in me.vertices if abs(v.co.x) < 0.12 and 0.6 < v.co.z < 1.6]
print('front strip count', len(front))
# histogram of y
import numpy as np
ys = np.array([v.co.y for v in front])
print('y percentiles', np.percentile(ys, [0,5,25,50,75,95,100]).round(3))
# at several z, list unique y clusters
for z0 in (1.4, 1.2, 1.0, 0.8, 0.6):
    band = [v.co for v in me.vertices if abs(v.co.x)<0.08 and abs(v.co.z-z0)<0.03]
    if not band: 
        print(z0, 'none'); continue
    ys2 = sorted(v.y for v in band)
    print(f'z~{z0} n={len(band)} y range {ys2[0]:.3f}..{ys2[-1]:.3f} xs {min(v.x for v in band):.3f}..{max(v.x for v in band):.3f}')
# button object
B = bpy.data.objects['CoatButtonsFlaps']
print('buttons bbox', [min(v.co[i] for v in B.data.vertices) for i in range(3)], [max(v.co[i] for v in B.data.vertices) for i in range(3)])
print('button mats faces', Counter(p.material_index for p in B.data.polygons))
# other clothing coverage at chest
for name in ('Human.short02','InnerKnitCollar','Human.male_casualsuit01','Human'):
    o = bpy.data.objects[name]
    vs = [v.co for v in o.data.vertices if abs(v.co.x)<0.2 and 0.9<v.co.z<1.45]
    if not vs:
        print(name, 'no chest verts'); continue
    print(name, 'chest n', len(vs), 'y', round(min(v.y for v in vs),3), round(max(v.y for v in vs),3), 'z', round(min(v.z for v in vs),3), round(max(v.z for v in vs),3))
print('short02 bbox', [round(min(v.co[i] for v in bpy.data.objects['Human.short02'].data.vertices),3) for i in range(3)], [round(max(v.co[i] for v in bpy.data.objects['Human.short02'].data.vertices),3) for i in range(3)])
print('collar bbox', [round(min(v.co[i] for v in bpy.data.objects['InnerKnitCollar'].data.vertices),3) for i in range(3)], [round(max(v.co[i] for v in bpy.data.objects['InnerKnitCollar'].data.vertices),3) for i in range(3)])
print('suit bbox', [round(min(v.co[i] for v in bpy.data.objects['Human.male_casualsuit01'].data.vertices),3) for i in range(3)], [round(max(v.co[i] for v in bpy.data.objects['Human.male_casualsuit01'].data.vertices),3) for i in range(3)])
# is coat manifold / boundary edges
import bmesh
bm = bmesh.new(); bm.from_mesh(me)
bmesh.ops.triangulate(bm, faces=bm.faces) if False else None
bnd = [e for e in bm.edges if e.is_boundary]
print('boundary edges', len(bnd), 'loose', sum(1 for v in bm.verts if not v.link_faces))
# front overlap: count verts with two surfaces. sample rays
print('done')
