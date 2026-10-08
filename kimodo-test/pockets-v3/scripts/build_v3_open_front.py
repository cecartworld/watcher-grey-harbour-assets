"""pockets-v3 step 1: open (unbuttoned) coat front, on a COPY of the pockets-v2 model.
Run: blender -b pockets-v2/model/watcher_pockets.blend -P build_v3_open_front.py -- <out.blend>
(the pockets-v2 file is only read; the result is written with save_as to <out.blend>)
 * Coat: the closed double-breasted front below the V-neck is cut along a straight line per side
   (bisect, so UVs/weights are interpolated) and the overlap strip is removed; the opening runs from the
   bottom of the V (z 1.36, 1.8 cm half-gap) to the hem (z 0.50, 7.5 cm half-gap), so the two front panels
   hang free and the knit / suit underneath shows. Solidify gives the cut edge real fabric thickness.
 * Buttons: the wearer's right column is removed; the wearer's left column stays as decoration, moved 3.5 cm in
   from the new panel edge and re-seated on the coat surface (rotated to the local surface normal).
 * Hem: lengthened 14 cm from the knee (z 0.50) to mid-calf (z 0.36) with a slight flare (3 rows, weights copied
   from the old hem row), as in the reference video.
 * Pockets, bags, welts, rig and weights are untouched."""
import bpy, bmesh, sys, math
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree
OUT = sys.argv[sys.argv.index('--') + 1:][0]
Z_TOP, H_TOP, Z_HEM, H_HEM = 1.36, 0.018, 0.48, 0.075
FRONT_Y = -0.03
def h_of(z): return H_TOP + (Z_TOP - z) * (H_HEM - H_TOP) / (Z_TOP - Z_HEM)

coat = bpy.data.objects['Coat']
bm = bmesh.new(); bm.from_mesh(coat.data)
n0 = len(bm.faces)
for sg in (1, -1):
    dh, dz = (H_HEM - H_TOP), (Z_HEM - Z_TOP)
    no = Vector((dz * sg, 0, -dh)).normalized()        # in-plane directions (0,1,0) and (sg*dh,0,dz)
    co = Vector((sg * H_TOP, 0, Z_TOP))
    faces = [f for f in bm.faces if f.calc_center_median().z < Z_TOP + 0.03 and f.calc_center_median().y < FRONT_Y + 0.02
             and abs(f.calc_center_median().x) < 0.14]
    edges = list({e for f in faces for e in f.edges}); verts = list({v for f in faces for v in f.verts})
    bmesh.ops.bisect_plane(bm, geom=faces + edges + verts, plane_co=co, plane_no=no, dist=1e-5)
dele = []
for f in bm.faces:
    c = f.calc_center_median()
    if c.z < Z_TOP and c.y < FRONT_Y and abs(c.x) < h_of(c.z): dele.append(f)
bmesh.ops.delete(bm, geom=dele, context='FACES')
bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
print('OPEN deleted faces', len(dele), 'faces', n0, '->', len(bm.faces))
bnd = [e for e in bm.edges if e.is_boundary]
print('OPEN boundary edges now', len(bnd))
# ---- lengthen the hem from knee (z 0.50) to mid-calf (z 0.36) like the reference video: 3 extruded rows, slight flare
HEM_Z, HEM_DROP, ROWS, FLARE = 0.53, 0.14, 3, 0.07
hem_edges = [e for e in bm.edges if e.is_boundary and all(v.co.z < HEM_Z for v in e.verts)]
ring = hem_edges
for r in range(ROWS):
    res = bmesh.ops.extrude_edge_only(bm, edges=ring)
    nv = [g for g in res['geom'] if isinstance(g, bmesh.types.BMVert)]
    ring = [g for g in res['geom'] if isinstance(g, bmesh.types.BMEdge) and all(v in nv for v in g.verts)]
    for v in nv:
        rad = Vector((v.co.x, v.co.y + 0.02, 0.0))
        k = (FLARE / ROWS) * (1.0 + 0.0 * r)
        v.co += rad * k + Vector((0, 0, -HEM_DROP / ROWS))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
print('HEM extended', len(hem_edges), 'edges x', ROWS, 'rows; new hem z', round(min(v.co.z for v in bm.verts), 3))
bm.to_mesh(coat.data); coat.data.update(); bm.free()
coat['open_front'] = dict(z_top=Z_TOP, h_top=H_TOP, z_hem=Z_HEM, h_hem=H_HEM)

# ---- buttons: keep wearer's left column (x > 0), move in from the new edge, re-seat on the coat surface
bt = bpy.data.objects['CoatButtonsFlaps']
bvh = BVHTree.FromObject(coat, bpy.context.evaluated_depsgraph_get(), deform=False)   # rest coat (modifiers off -> use mesh)
cbm = bmesh.new(); cbm.from_mesh(coat.data); cbm.faces.ensure_lookup_table(); bvh = BVHTree.FromBMesh(cbm)
bbm = bmesh.new(); bbm.from_mesh(bt.data)
mats = [m.name for m in bt.data.materials]; bi = [i for i, m in enumerate(mats) if m == 'CoatButton']
seen = set(); comps = []
for f in bbm.faces:
    if f.material_index not in bi or f.index in seen: continue
    st = [f]; seen.add(f.index); comp = []
    while st:
        g = st.pop(); comp.append(g)
        for e in g.edges:
            for h in e.link_faces:
                if h.material_index in bi and h.index not in seen: seen.add(h.index); st.append(h)
    comps.append(comp)
def surf(x, z):
    hit = bvh.ray_cast(Vector((x, -1.0, z)), Vector((0, 1, 0)), 2.0)
    return hit[0], hit[1]
removed = moved = 0
for comp in comps:
    vs = list({v for f in comp for v in f.verts})
    cen = sum((v.co for v in vs), Vector()) / len(vs)
    if cen.x < 0:
        bmesh.ops.delete(bbm, geom=vs, context='VERTS'); removed += 1; continue
    p_old, n_old = surf(cen.x, cen.z)
    nx = h_of(cen.z) + 0.035
    p_new, n_new = surf(nx, cen.z)
    off = cen - p_old
    R = n_old.rotation_difference(n_new).to_matrix()
    for v in vs:
        v.co = p_new + R @ (v.co - p_old)
    moved += 1
    print('BUTTON moved (%.3f,%.3f,%.3f) -> (%.3f,%.3f,%.3f)' % (*cen, *(p_new + R @ off)))
bbm.to_mesh(bt.data); bt.data.update(); bbm.free(); cbm.free()
print('BUTTONS removed', removed, 'kept/moved', moved)
bpy.ops.wm.save_as_mainfile(filepath=OUT)
print('SAVED', OUT)
