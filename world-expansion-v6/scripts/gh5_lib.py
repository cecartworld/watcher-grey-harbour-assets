"""Small mesh helpers for the v5 world builds (pier kit, Bureau of Sand). Pure bpy/bmesh, no add-ons."""
import bpy, bmesh, math, random
from mathutils import Vector, Matrix

def coll(name, parent=None):
    c = bpy.data.collections.get(name) or bpy.data.collections.new(name)
    p = parent if parent is not None else bpy.context.scene.collection
    if c.name not in [x.name for x in p.children]: p.children.link(c)
    return c

class MB:
    """Accumulates boxes / prisms into one bmesh with per-face material index and optional per-face colour."""
    def __init__(self):
        self.bm = bmesh.new(); self.fmat = []; self.fcol = []
    def _faces(self, vs, faces, mi, col):
        vv = [self.bm.verts.new(v) for v in vs]
        for f in faces:
            try: self.bm.faces.new([vv[i] for i in f]); self.fmat.append(mi); self.fcol.append(col)
            except ValueError: pass
    def box(self, mn, mx, mi=0, col=None, m=None, open_bottom=False, open_top=False):
        x0, y0, z0 = mn; x1, y1, z1 = mx
        vs = [Vector(v) for v in ((x0,y0,z0),(x1,y0,z0),(x1,y1,z0),(x0,y1,z0),(x0,y0,z1),(x1,y0,z1),(x1,y1,z1),(x0,y1,z1))]
        if m is not None: vs = [m @ v for v in vs]
        f = [(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)]
        if not open_bottom: f.append((3,2,1,0))
        if open_top: f = [x for x in f if x != (4,5,6,7)]
        self._faces(vs, f, mi, col)
    def prism(self, ring_bottom, ring_top, mi=0, col=None, caps=(True, True)):
        n = len(ring_bottom); vs = [Vector(v) for v in ring_bottom] + [Vector(v) for v in ring_top]
        f = [(i, (i+1) % n, n + (i+1) % n, n + i) for i in range(n)]
        if caps[0]: f.append(tuple(reversed(range(n))))
        if caps[1]: f.append(tuple(range(n, 2*n)))
        self._faces(vs, f, mi, col)
    def cyl(self, c, r, z0, z1, seg=8, mi=0, col=None, r_top=None, caps=(True, True)):
        rt = r if r_top is None else r_top
        rb = [(c[0] + r*math.cos(2*math.pi*i/seg), c[1] + r*math.sin(2*math.pi*i/seg), z0) for i in range(seg)]
        rr = [(c[0] + rt*math.cos(2*math.pi*i/seg), c[1] + rt*math.sin(2*math.pi*i/seg), z1) for i in range(seg)]
        self.prism(rb, rr, mi, col, caps)
    def beam(self, a, b, w, h, mi=0, col=None, up=(0, 0, 1)):
        """box of width w (side) x h (up-ish) along segment a->b"""
        a = Vector(a); b = Vector(b); d = (b - a); L = d.length; d.normalize()
        u = Vector(up); s = d.cross(u).normalized(); u = s.cross(d).normalized()
        m = Matrix((s, d, u)).transposed().to_4x4(); m.translation = a
        self.box((-w/2, 0, -h/2), (w/2, L, h/2), mi, col, m)
    def to_mesh(self, name, mats, colours=None, attr='Color', jitter=0.0, seed=1):
        me = bpy.data.meshes.new(name); self.bm.to_mesh(me); self.bm.free()
        for m in mats: me.materials.append(m)
        rnd = random.Random(seed)
        for p, mi in zip(me.polygons, self.fmat): p.material_index = mi
        if colours is not None:
            ca = me.color_attributes.new(attr, 'BYTE_COLOR', 'CORNER')
            for p, mi, fc in zip(me.polygons, self.fmat, self.fcol):
                base = fc if fc is not None else colours[mi]
                if base is None: base = (1, 1, 1)
                k = 1.0 + rnd.uniform(-jitter, jitter)
                c = (min(1, base[0]*k), min(1, base[1]*k), min(1, base[2]*k), 1.0)
                for li in p.loop_indices: ca.data[li].color = c
        me.update(); return me

def mean_colour(mat_name, attr='Color', pred=None):
    """average CORNER colour of faces using mat_name in any object that has the attribute (optionally filtered by face centre)"""
    acc = [0.0, 0.0, 0.0]; n = 0
    for o in bpy.data.objects:
        if o.type != 'MESH' or attr not in o.data.color_attributes: continue
        idx = [i for i, m in enumerate(o.data.materials) if m and m.name == mat_name]
        if not idx: continue
        a = o.data.color_attributes[attr]
        if a.domain != 'CORNER': continue
        for p in o.data.polygons:
            if p.material_index not in idx: continue
            if pred and not pred(o.matrix_world @ p.center): continue
            for li in p.loop_indices:
                c = a.data[li].color; acc[0] += c[0]; acc[1] += c[1]; acc[2] += c[2]; n += 1
        if n > 20000: break
    return tuple(x / n for x in acc) if n else (0.5, 0.5, 0.5)

def tri_count(ob):
    return sum(len(p.vertices) - 2 for p in ob.data.polygons)

def link(ob, c):
    c.objects.link(ob); return ob

def new_obj(name, me, c, loc=(0, 0, 0), rot=(0, 0, 0)):
    o = bpy.data.objects.new(name, me); o.location = loc; o.rotation_euler = rot; c.objects.link(o); return o
