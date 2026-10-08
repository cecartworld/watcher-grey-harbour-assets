"""Grey Harbour v5 townsfolk: small pose toolkit used by build_townsfolk_v5.py (runs inside Blender).
- Pose: FK on the MPFB 53-bone game_engine rig from per-bone basis matrices (armature space, character faces -Y, +X = its left)
- world-axis bone rotations, bone aiming, analytic 2-bone IK (arms + legs) with a pole
- cyclic key curves (cosine-eased holds) for hand-keyed gesture channels
- quaternion helpers (power / mean) for scaling the mocap walk's swing about its mean
- write_action(): basis frames -> a LINEAR Blender action (rotation_quaternion for every bone + pelvis location)
- clip_metric(): counts leg vertices poking through a skirt tube / apron panel over a set of frames"""
import bpy, math
from mathutils import Vector, Matrix, Quaternion
XA, YA, ZA = Vector((1, 0, 0)), Vector((0, 1, 0)), Vector((0, 0, 1))

def qpow(q, s):
    q = q.copy()
    if q.w < 0: q.negate()
    axis, ang = q.to_axis_angle()
    if ang < 1e-7: return Quaternion()
    return Quaternion(axis, ang * s)

def qmean(qs):
    ref = qs[0]; acc = [0.0, 0.0, 0.0, 0.0]
    for q in qs:
        s = 1.0 if q.dot(ref) >= 0 else -1.0
        for i in range(4): acc[i] += s * q[i]
    m = Quaternion(acc); m.normalize(); return m

def qrot(axis, ang): return Quaternion(Vector(axis).normalized(), ang)

class Rig:
    def __init__(self, ob):
        self.ob = ob; B = ob.data.bones
        depth = {}
        def d(b): return 0 if b.parent is None else 1 + d(b.parent)
        self.order = sorted([b.name for b in B], key=lambda n: d(B[n]))
        self.parent = {b.name: (b.parent.name if b.parent else None) for b in B}
        self.rest = {b.name: b.matrix_local.copy() for b in B}
        self.rel = {n: (self.rest[p].inverted() @ self.rest[n] if p else self.rest[n].copy()) for n, p in self.parent.items()}
        self.kids = {n: [m for m, p in self.parent.items() if p == n] for n in self.parent}
        self.names = [b.name for b in B]
    def seg(self, n, child):
        return self.rel[child].translation.copy()
    def length(self, n, child):
        return self.rel[child].translation.length

class Pose:
    """basis: name -> 4x4 basis matrix (like PoseBone.matrix_basis)"""
    def __init__(self, rig, basis=None):
        self.rig = rig
        self.B = {n: (basis[n].copy() if basis and n in basis else Matrix.Identity(4)) for n in rig.names}
        self.M = None
    def copy(self):
        p = Pose(self.rig, self.B); return p
    def fk(self):
        r = self.rig; M = {}
        for n in r.order:
            p = r.parent[n]
            M[n] = ((M[p] @ r.rel[n]) if p else r.rel[n]) @ self.B[n]
        self.M = M; return M
    def head(self, n):
        if self.M is None: self.fk()
        return self.M[n].translation.copy()
    def rot(self, n):
        if self.M is None: self.fk()
        return self.M[n].to_3x3()
    def _parent_part(self, n):
        r = self.rig; p = r.parent[n]
        if self.M is None: self.fk()
        return (self.M[p] @ r.rel[n]) if p else r.rel[n]
    def set_world_rot(self, n, R3):
        """make bone n's armature-space rotation R3 (keeps its basis translation)"""
        pp = self._parent_part(n)
        Bt = self.B[n].translation.copy()
        Br = pp.to_3x3().inverted() @ R3
        m = Br.to_4x4(); m.translation = Bt; self.B[n] = m; self.fk()
    def set_world(self, n, M4):
        pp = self._parent_part(n)
        self.B[n] = pp.inverted() @ M4; self.fk()
    def rotate_world(self, n, q, about_head=True):
        R = q.to_matrix() @ self.rot(n); self.set_world_rot(n, R)
    def translate_world(self, n, d):
        M4 = self.M[n].copy() if self.M else self.fk()[n].copy()
        M4.translation = M4.translation + Vector(d); self.set_world(n, M4)
    def aim(self, n, child, target_dir):
        cur = self.rot(n) @ self.rig.seg(n, child)
        q = cur.normalized().rotation_difference(Vector(target_dir).normalized())
        self.rotate_world(n, q)
    def ik2(self, a, b, c, target, pole, keep_end_rot=None, soft=0.998):
        """2-bone IK: bones a (root), b (mid), c (end effector bone whose head is placed at target).
        pole: world point the middle joint bends toward.  keep_end_rot: optional 3x3 world rotation for bone c."""
        S = self.head(a); l1 = self.rig.length(a, b); l2 = self.rig.length(b, c)
        T = Vector(target); D = T - S; d = D.length
        dmax = (l1 + l2) * soft; dmin = abs(l1 - l2) + 1e-3
        if d > dmax: D = D * (dmax / d); d = dmax; T = S + D
        if d < dmin: D = D * (dmin / max(d, 1e-6)); d = dmin; T = S + D
        u = D / d
        x = (l1 * l1 - l2 * l2 + d * d) / (2 * d); h = math.sqrt(max(l1 * l1 - x * x, 0.0))
        pv = Vector(pole) - S; pv = pv - u * pv.dot(u)
        if pv.length < 1e-6: pv = Vector((0, -1, 0)) - u * (-u.y)
        pv.normalize()
        E = S + u * x + pv * h
        self.aim(a, b, E - S)
        self.aim(b, c, T - E)
        if keep_end_rot is not None: self.set_world_rot(c, keep_end_rot)
        return T

def ease(t): return 0.5 - 0.5 * math.cos(math.pi * min(max(t, 0.0), 1.0))

def cyc(keys, T, t):
    """keys: [(time, value)], value float or tuple; cyclic with period T; cosine-eased between keys"""
    t = t % T; ks = sorted(keys, key=lambda k: k[0])
    if len(ks) == 1: return ks[0][1]
    for i in range(len(ks)):
        t0, v0 = ks[i]; t1, v1 = ks[(i + 1) % len(ks)]
        if i == len(ks) - 1: t1 += T
        tt = t if t >= t0 else t + T
        if t0 <= tt <= t1:
            s = ease((tt - t0) / max(t1 - t0, 1e-6))
            if isinstance(v0, (int, float)): return v0 + (v1 - v0) * s
            return tuple(a + (b - a) * s for a, b in zip(v0, v1))
    return ks[0][1]

def write_action(rig_ob, name, frames, loc_bones=('pelvis',), fps=24):
    """frames: list of {bone: basis Matrix}; writes keys at 1..len(frames) (LINEAR). For a seamless loop pass
    the first frame again at the end."""
    act = bpy.data.actions.get(name)
    if act: bpy.data.actions.remove(act)
    act = bpy.data.actions.new(name); act.use_fake_user = True
    if rig_ob.animation_data is None: rig_ob.animation_data_create()
    bones = list(frames[0].keys())
    for bn in bones:
        qs = []
        for fr in frames:
            q = fr[bn].to_quaternion()
            if qs and q.dot(qs[-1]) < 0: q.negate()
            qs.append(q)
        dp = 'pose.bones["%s"].rotation_quaternion' % bn
        for i in range(4):
            fc = act.fcurves.new(dp, index=i, action_group=bn)
            fc.keyframe_points.add(len(qs))
            for k, q in enumerate(qs):
                kp = fc.keyframe_points[k]; kp.co = (k + 1, q[i]); kp.interpolation = 'LINEAR'
        if bn in loc_bones:
            dp = 'pose.bones["%s"].location' % bn
            for i in range(3):
                fc = act.fcurves.new(dp, index=i, action_group=bn)
                fc.keyframe_points.add(len(frames))
                for k, fr in enumerate(frames):
                    kp = fc.keyframe_points[k]; kp.co = (k + 1, fr[bn].translation[i]); kp.interpolation = 'LINEAR'
    return act

def sample_action(rig_ob, act, bones):
    """per integer frame of the action: {bone: basis 4x4}"""
    f0, f1 = int(act.frame_range[0]), int(act.frame_range[1])
    by = {}
    for fc in act.fcurves:
        if '"' not in fc.data_path: continue
        bn = fc.data_path.split('"')[1]; prop = fc.data_path.rsplit('.', 1)[1]
        by.setdefault(bn, {}).setdefault(prop, {})[fc.array_index] = fc
    out = []
    for f in range(f0, f1 + 1):
        fr = {}
        for bn in bones:
            q = Quaternion(); l = Vector()
            d = by.get(bn, {})
            if 'rotation_quaternion' in d: q = Quaternion([d['rotation_quaternion'][i].evaluate(f) for i in range(4)]); q.normalize()
            if 'location' in d: l = Vector([d['location'][i].evaluate(f) for i in range(3)])
            m = q.to_matrix().to_4x4(); m.translation = l; fr[bn] = m
        out.append(fr)
    return out

def resample_cycle(frames, n_out):
    """frames: cyclic list (period len(frames)); returns n_out frames spread evenly over one period (slerp/lerp)"""
    N = len(frames); out = []
    for k in range(n_out):
        u = k * N / n_out; i = int(math.floor(u)) % N; j = (i + 1) % N; s = u - math.floor(u)
        fr = {}
        for bn in frames[0]:
            a, b = frames[i][bn], frames[j][bn]
            qa, qb = a.to_quaternion(), b.to_quaternion()
            if qa.dot(qb) < 0: qb.negate()
            q = qa.slerp(qb, s); m = q.to_matrix().to_4x4(); m.translation = a.translation.lerp(b.translation, s); fr[bn] = m
        out.append(fr)
    return out

# ------------------------------------------------------------------ clothing clip metric
def _eval_verts(ob, dg):
    e = ob.evaluated_get(dg); me = e.to_mesh()
    mw = ob.matrix_world
    vs = [mw @ v.co for v in me.vertices]
    e.to_mesh_clear(); return vs

def clip_metric(scene, rig_ob, tubes, panels, legs, frames, pelvis='pelvis', tol=0.004):
    """tubes: skirt-like meshes around the pelvis axis; panels: front aprons; legs: meshes that must stay inside / behind.
    Returns dict with per-frame poke counts and max depth (m)."""
    res = dict(frames=0, frames_poking=0, max_count=0, sum_count=0, max_depth=0.0)
    if not (tubes or panels) or not legs: return res
    for f in frames:
        scene.frame_set(f); dg = bpy.context.evaluated_depsgraph_get()
        pb = rig_ob.pose.bones[pelvis]; P = rig_ob.matrix_world @ pb.head
        LV = []
        for o in legs: LV += _eval_verts(o, dg)
        cnt = 0; dep = 0.0
        for t in tubes:
            TV = _eval_verts(t, dg)
            zt = max(v.z for v in TV)
            NA, HB = 36, 0.03
            grid = {}; zmin = {}
            for v in TV:
                a = (math.atan2(v.y - P.y, v.x - P.x) % (2 * math.pi)); ia = int(a / (2 * math.pi) * NA) % NA
                ih = int(math.floor(v.z / HB)); r = math.hypot(v.x - P.x, v.y - P.y)
                k = (ia, ih); grid[k] = max(grid.get(k, 0.0), r); zmin[ia] = min(zmin.get(ia, 9.0), v.z)
            for v in LV:
                if v.z > zt - 0.04: continue
                a = (math.atan2(v.y - P.y, v.x - P.x) % (2 * math.pi)); ia = int(a / (2 * math.pi) * NA) % NA
                if ia not in zmin or v.z < zmin[ia] + 0.015: continue      # below this side's hem: visible, not clipping
                ih = int(math.floor(v.z / HB))
                cand = [grid.get(((ia + da) % NA, ih + dh)) for da in (-1, 0, 1) for dh in (-1, 0, 1)]
                cand = [c for c in cand if c is not None]
                if len(cand) < 3: continue            # opening (coat front) or no cloth here
                rmax = max(cand)
                r = math.hypot(v.x - P.x, v.y - P.y)
                if r > rmax + tol: cnt += 1; dep = max(dep, r - rmax)
        for pnl in panels:
            PV = _eval_verts(pnl, dg)
            xs = [v.x for v in PV]; zs = [v.z for v in PV]
            x0, x1, z0, z1 = min(xs), max(xs), min(zs), max(zs)
            cell = {}
            for v in PV:
                k = (int((v.x - x0) / 0.03), int((v.z - z0) / 0.04)); cell[k] = min(cell.get(k, 9e9), v.y)
            for v in LV:
                if not (x0 + 0.02 < v.x < x1 - 0.02 and z0 + 0.02 < v.z < z1 - 0.02): continue
                k = (int((v.x - x0) / 0.03), int((v.z - z0) / 0.04))
                ys = [cell.get((k[0] + a, k[1] + b)) for a in (-1, 0, 1) for b in (-1, 0, 1)]
                ys = [y for y in ys if y is not None]
                if not ys: continue
                yp = min(ys)
                if v.y < yp - tol: cnt += 1; dep = max(dep, yp - v.y)
        res['frames'] += 1; res['sum_count'] += cnt
        if cnt: res['frames_poking'] += 1
        res['max_count'] = max(res['max_count'], cnt); res['max_depth'] = max(res['max_depth'], dep)
    res['max_depth'] = round(res['max_depth'], 4)
    return res
