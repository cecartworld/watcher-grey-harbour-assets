"""Shared geometry kit for INT_ARCADE / Salvoltar (same MB builder as build_int_times.py, plus spheres, lofts and tubes).
Everything is authored in GODOT coordinates through g(): Godot (x, y, z) -> Blender (x, -z, y)."""
import bpy, bmesh, math
from mathutils import Vector, Matrix
ATL = {}
def g(x, y, z): return Vector((x, -z, y))
def sc(): return bpy.context.scene
class MB:
    def __init__(s, uv=False):
        s.bm = bmesh.new(); s.col = s.bm.loops.layers.color.new('Col'); s.uv = s.bm.loops.layers.uv.new('UVMap') if uv else None
    def paint(s, faces, c, mat=0):
        for f in faces:
            f.material_index = mat
            for l in f.loops: l[s.col] = (*c, 1.0)
        return faces
    def boxg(s, x0, x1, y0, y1, z0, z1, c, M=None, mat=0):
        r = bmesh.ops.create_cube(s.bm, size=1.0); vs = r['verts']
        bmesh.ops.scale(s.bm, vec=(x1 - x0, z1 - z0, y1 - y0), verts=vs)
        bmesh.ops.translate(s.bm, vec=g((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), verts=vs)
        if M: bmesh.ops.transform(s.bm, matrix=M, verts=vs)
        return s.paint({f for v in vs for f in v.link_faces}, c, mat)
    def beamg(s, a, b, w, c, h=None, mat=0):
        a, b = g(*a), g(*b); d = b - a; L = d.length
        r = bmesh.ops.create_cube(s.bm, size=1.0); vs = r['verts']
        bmesh.ops.scale(s.bm, vec=(w, h or w, L), verts=vs)
        q = d.to_track_quat('Z', 'Y' if abs(d.normalized().z) < 0.99 else 'X')
        bmesh.ops.transform(s.bm, matrix=Matrix.Translation((a + b) / 2) @ q.to_matrix().to_4x4(), verts=vs)
        return s.paint({f for v in vs for f in v.link_faces}, c, mat)
    def cylg(s, a, b, r0, r1, n, c, caps=True, mat=0, rot=0.0):
        a, b = g(*a), g(*b); d = b - a; q = d.to_track_quat('Z', 'Y' if abs(d.normalized().z) < 0.99 else 'X').to_matrix()
        ring = lambda p, r: [s.bm.verts.new(p + q @ Vector((r * math.cos(rot + 2 * math.pi * i / n), r * math.sin(rot + 2 * math.pi * i / n), 0))) for i in range(n)]
        A, B = ring(a, r0), ring(b, r1); fs = [s.bm.faces.new((A[i], A[(i + 1) % n], B[(i + 1) % n], B[i])) for i in range(n)]
        if caps: fs += [s.bm.faces.new(A[::-1]), s.bm.faces.new(B)]
        return s.paint(fs, c, mat)
    def quadg(s, pts, c, uvs=None, mat=0):
        f = s.bm.faces.new([s.bm.verts.new(g(*p)) for p in pts])
        if uvs and s.uv:
            for l, uv in zip(f.loops, uvs): l[s.uv].uv = uv
        return s.paint([f], c, mat)
    def sign(s, key, centre, w, h, normal, c=(1, 1, 1), mat=0):
        """atlas quad, centre (godot), w x h, facing the godot normal; right = (n.z, 0, -n.x) for wall signs"""
        u0, v0, u1, v1 = ATL[key]; n = Vector(normal).normalized()
        if abs(n.y) < 0.9: up = Vector((0, 1, 0)); rt = Vector((n.z, 0, -n.x)).normalized()
        else: up = Vector((0, 0, -1)); rt = Vector((1, 0, 0))
        ctr = Vector(centre); P = lambda a, b: tuple(ctr + rt * (a * w / 2) + up * (b * h / 2))
        return s.quadg([P(-1, -1), P(1, -1), P(1, 1), P(-1, 1)], c, [(u0, 1 - v1), (u1, 1 - v1), (u1, 1 - v0), (u0, 1 - v0)], mat)
    def signq(s, key, pts, c=(1, 1, 1), mat=0):
        u0, v0, u1, v1 = ATL[key]; return s.quadg(pts, c, [(u0, 1 - v1), (u1, 1 - v1), (u1, 1 - v0), (u0, 1 - v0)], mat)
    def sphereg(s, ctr, rad, c, u=12, v=8, keep=None, M=None, mat=0):
        """ellipsoid at ctr (godot) with radii rad (godot x, y, z); keep(p_godot_local_unit) -> bool drops faces whose centre fails"""
        r = bmesh.ops.create_uvsphere(s.bm, u_segments=u, v_segments=v, radius=1.0); vs = r['verts']
        fs = {f for vv in vs for f in vv.link_faces}
        if keep:
            dead = [f for f in fs if not keep(Vector((f.calc_center_median().x, f.calc_center_median().z, -f.calc_center_median().y)))]
            bmesh.ops.delete(s.bm, geom=dead, context='FACES'); fs = fs - set(dead); vs = [vv for vv in vs if vv.is_valid]
        bmesh.ops.scale(s.bm, vec=(rad[0], rad[2], rad[1]), verts=vs)
        if M: bmesh.ops.transform(s.bm, matrix=M, verts=vs)
        bmesh.ops.translate(s.bm, vec=g(*ctr), verts=vs)
        return s.paint([f for f in fs if f.is_valid], c, mat)
    def loftg(s, rings, n, c, caps=(True, True), mat=0):
        """vertical loft: rings = [(y, half_x, half_z, centre_x, centre_z)] bottom->top, n segments"""
        R = [[s.bm.verts.new(g(cx + hx * math.cos(2 * math.pi * i / n), y, cz + hz * math.sin(2 * math.pi * i / n))) for i in range(n)] for (y, hx, hz, cx, cz) in rings]
        fs = []
        for A, B in zip(R[:-1], R[1:]): fs += [s.bm.faces.new((A[i], B[i], B[(i + 1) % n], A[(i + 1) % n])) for i in range(n)]
        if caps[0]: fs.append(s.bm.faces.new(R[0]))
        if caps[1]: fs.append(s.bm.faces.new(R[-1][::-1]))
        return s.paint(fs, c, mat)
    def tubeg(s, pts, radii, n, c, mat=0, caps=True):
        """tube along a godot polyline with per-point radii"""
        P = [g(*p) for p in pts]; rings = []
        for i, p in enumerate(P):
            t = (P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]).normalized()
            q = t.to_track_quat('Z', 'Y' if abs(t.z) < 0.99 else 'X').to_matrix()
            rings.append([s.bm.verts.new(p + q @ Vector((radii[i] * math.cos(2 * math.pi * k / n), radii[i] * math.sin(2 * math.pi * k / n), 0))) for k in range(n)])
        fs = []
        for A, B in zip(rings[:-1], rings[1:]): fs += [s.bm.faces.new((A[k], A[(k + 1) % n], B[(k + 1) % n], B[k])) for k in range(n)]
        if caps: fs += [s.bm.faces.new(rings[0][::-1]), s.bm.faces.new(rings[-1])]
        return s.paint(fs, c, mat)
    def tomesh(s, name, mats, origin_g=None, parent=None, smooth=False):
        me = bpy.data.meshes.new(name); s.bm.to_mesh(me); s.bm.free()
        for m in mats: me.materials.append(m)
        o = bpy.data.objects.new(name, me); sc().collection.objects.link(o)
        for p in me.polygons: p.use_smooth = smooth
        if origin_g is not None:
            off = g(*origin_g); me.transform(Matrix.Translation(-off)); o.location = off
        if parent: o.parent = parent
        return o
def mat_vc(name, tex=None, cull=False):
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; b = nt.nodes['Principled BSDF']
    vc = nt.nodes.new('ShaderNodeVertexColor'); vc.layer_name = 'Col'
    if tex:
        t = nt.nodes.new('ShaderNodeTexImage'); t.image = bpy.data.images.load(tex, check_existing=True); mul = nt.nodes.new('ShaderNodeMix'); mul.data_type = 'RGBA'; mul.blend_type = 'MULTIPLY'
        mul.inputs['Factor'].default_value = 1.0; nt.links.new(t.outputs['Color'], mul.inputs['A']); nt.links.new(vc.outputs['Color'], mul.inputs['B'])
        nt.links.new(mul.outputs['Result'], b.inputs['Base Color'])
    else:
        nt.links.new(vc.outputs['Color'], b.inputs['Base Color'])
    b.inputs['Roughness'].default_value = 0.9; b.inputs['Specular IOR Level'].default_value = 0.25
    m.use_backface_culling = bool(tex) or cull
    return m
def mat_glow(name, col, strength, tex=None):
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; b = nt.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = (*col, 1); b.inputs['Emission Color'].default_value = (*col, 1); b.inputs['Emission Strength'].default_value = strength
    if tex:
        t = nt.nodes.new('ShaderNodeTexImage'); t.image = bpy.data.images.load(tex, check_existing=True)
        nt.links.new(t.outputs['Color'], b.inputs['Base Color']); nt.links.new(t.outputs['Color'], b.inputs['Emission Color'])
        m.use_backface_culling = True
    return m
def mat_glass(name, col=(0.62, 0.66, 0.72), alpha=0.16):
    m = bpy.data.materials.new(name); m.use_nodes = True; b = m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = (*col, 1); b.inputs['Alpha'].default_value = alpha; b.inputs['Roughness'].default_value = 0.05
    try: m.surface_render_method = 'BLENDED'
    except Exception: pass
    try: m.blend_method = 'BLEND'
    except Exception: pass
    m['glass_alpha'] = alpha
    return m
def tone(alb, L, LOOK):
    """the v3 bright-ink tone (INT_TAVERN v3 / INT_TIMES v2): luminance-only exposure curve, then saturation"""
    raw = Vector([alb[k] * L[k] * LOOK['gain'] for k in range(3)]); rl = max(1e-6, 0.2126 * raw.x + 0.7152 * raw.y + 0.0722 * raw.z)
    lit = raw * ((1.0 - math.exp(-rl)) / rl); mx = max(lit); lit = lit / mx if mx > 1.0 else lit
    ll = 0.2126 * lit.x + 0.7152 * lit.y + 0.0722 * lit.z
    return Vector([ll + (lit[k] - ll) * LOOK['bake_saturation'] for k in range(3)])
