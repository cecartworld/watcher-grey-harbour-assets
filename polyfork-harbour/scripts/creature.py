"""The Pier Thing: a tall, hunched, gilled, octopus-headed figure built from Skin-modifier tubes.
Imported by build_v2.py. build(coll, root_loc, root_rot_z, frames) -> root empty."""
import bpy, math
from mathutils import Vector, Euler

def catmull(pts, rads, sub=5):
    """smooth chain through control points (Catmull-Rom), radius interpolated linearly."""
    P = [Vector(p) for p in pts]; out = []; rr = []
    n = len(P)
    for i in range(n - 1):
        p0 = P[i - 1] if i > 0 else P[i] * 2 - P[i + 1]
        p1, p2 = P[i], P[i + 1]
        p3 = P[i + 2] if i + 2 < n else P[i + 1] * 2 - P[i]
        for k in range(sub):
            t = k / sub
            t2, t3 = t * t, t * t * t
            q = 0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2 + (-p0 + 3 * p1 - 3 * p2 + p3) * t3)
            out.append(q); rr.append(rads[i] + (rads[i + 1] - rads[i]) * t)
    out.append(P[-1]); rr.append(rads[-1])
    return out, rr

def skin_obj(name, chains, coll, pivot, mat, sub=5, levels=2):
    """chains: list of (points, radii). pivot: creature-local point that becomes the object origin."""
    V = []; E = []; R = []; roots = []
    for pts, rads in chains:
        cp, cr = catmull(pts, rads, sub)
        base = len(V); roots.append(base)
        for j, (p, r) in enumerate(zip(cp, cr)):
            V.append(tuple(p - Vector(pivot))); R.append(r)
            if j: E.append((base + j - 1, base + j))
    me = bpy.data.meshes.new(name); me.from_pydata(V, E, [])
    ob = bpy.data.objects.new(name, me); coll.objects.link(ob)
    m = ob.modifiers.new('Skin', 'SKIN'); m.use_smooth_shade = True
    sv = me.skin_vertices[0].data
    for i, r in enumerate(R): sv[i].radius = (r, r); sv[i].use_root = False
    for i in roots: sv[i].use_root = True
    s = ob.modifiers.new('Sub', 'SUBSURF'); s.levels = s.render_levels = levels
    for o in bpy.context.view_layer.objects: o.select_set(False)
    bpy.context.view_layer.objects.active = ob; ob.select_set(True)
    bpy.ops.object.modifier_apply(modifier='Skin'); bpy.ops.object.modifier_apply(modifier='Sub')
    for p in ob.data.polygons: p.use_smooth = True
    ob.data.materials.append(mat)
    return ob

def make_mats():
    body = bpy.data.materials.new('PierThing_Skin'); body.use_nodes = True
    b = body.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = (0.022, 0.028, 0.027, 1)
    b.inputs['Roughness'].default_value = 0.42
    b.inputs['Specular IOR Level'].default_value = 0.6     # wet sheen picks up the cold sky a little
    eye = bpy.data.materials.new('PierThing_EyeGlint'); eye.use_nodes = True
    nt = eye.node_tree; nt.nodes.clear()
    em = nt.nodes.new('ShaderNodeEmission'); em.inputs['Color'].default_value = (0.78, 0.9, 1.0, 1)
    em.inputs['Strength'].default_value = 2.4
    out = nt.nodes.new('ShaderNodeOutputMaterial'); nt.links.new(em.outputs[0], out.inputs[0])
    return body, eye

def parent(ch, par, loc):
    ch.parent = par; ch.matrix_parent_inverse.identity(); ch.location = loc

def build(coll, root_loc, root_rot_z, frames):
    body, eyem = make_mats()
    root = bpy.data.objects.new('PierThing_Root', None); coll.objects.link(root)
    root.location = root_loc; root.rotation_euler = (0, 0, root_rot_z)
    # creature-local: origin on the deck between the feet, -Y faces the camera / the Watcher
    HIP = Vector((0, 0.08, 1.95)); SH = {s: Vector((0.30 * s, -0.16, 3.05)) for s in (1, -1)}
    NECK = Vector((0, -0.62, 3.0))
    # ---- legs (static): long, thin, knees bent forward, long splayed toes
    ch = []
    for s in (1, -1):
        ch.append(([(0.21 * s, 0.10, 0.03), (0.22 * s, 0.14, 0.16), (0.25 * s, -0.12, 1.12), (0.15 * s, 0.10, 1.95)],
                   [0.045, 0.035, 0.06, 0.09]))
        for k, dx in enumerate((-0.07, 0.0, 0.07)):   # three long toes
            ch.append(([(0.21 * s, 0.10, 0.04), (0.21 * s + dx * 1.6, -0.10, 0.03), (0.21 * s + dx * 2.6, -0.30, 0.012)],
                       [0.03, 0.018, 0.006]))
    legs = skin_obj('PierThing_Legs', ch, coll, (0, 0, 0), body); parent(legs, root, (0, 0, 0))
    # ---- torso (pivot at the hips): emaciated waist, high hunched back, forward-thrust neck, dorsal spines
    ch = [([HIP, (0, 0.13, 2.25), (0, 0.10, 2.6), (0, 0.04, 2.95), (0, -0.16, 3.12), (0, -0.42, 3.08), NECK],
           [0.12, 0.075, 0.15, 0.17, 0.13, 0.07, 0.065]),
          ([SH[-1], (-0.14, -0.06, 3.14), (0, 0.0, 3.17), (0.14, -0.06, 3.14), SH[1]], [0.065, 0.09, 0.1, 0.09, 0.065])]
    for k, (y, z) in enumerate(((0.16, 2.55), (0.14, 2.75), (0.10, 2.93), (0.03, 3.08), (-0.08, 3.17))):
        ln = 0.13 + 0.05 * (k % 2)
        ch.append(([(0, y, z), (0, y + ln * 0.8, z + ln * 0.6)], [0.025, 0.003]))   # fish-like dorsal spines
    for s in (1, -1):                                                              # ribs, faintly showing
        for k, z in enumerate((2.45, 2.6, 2.75)):
            ch.append(([(0.10 * s, 0.14, z), (0.15 * s, 0.0, z - 0.04), (0.08 * s, -0.12, z - 0.10)], [0.02, 0.022, 0.015]))
    torso = skin_obj('PierThing_Torso', ch, coll, HIP, body); parent(torso, root, HIP)
    # ---- arms (pivot at each shoulder): far too long, hanging past the knees, long thin fingers
    arms = {}
    for s in (1, -1):
        S = SH[s]
        pts = [S, (0.42 * s, -0.32, 2.15), (0.40 * s, -0.40, 1.15), (0.39 * s, -0.42, 0.92)]
        ch = [(pts, [0.07, 0.05, 0.035, 0.045])]
        for k, (dx, dy) in enumerate(((-0.05, -0.03), (-0.015, -0.06), (0.025, -0.05), (0.06, -0.01))):
            ch.append(([(0.39 * s, -0.42, 0.92), (0.39 * s + dx * s, -0.42 + dy, 0.7), (0.39 * s + dx * 1.4 * s, -0.40 + dy * 1.6, 0.42 + 0.03 * k)],
                       [0.018, 0.012, 0.004]))
        a = skin_obj('PierThing_Arm_%s' % ('L' if s > 0 else 'R'), ch, coll, S, body)
        parent(a, torso, S - HIP); arms[s] = a
    # ---- head (pivot at the neck end): long drooping octopus mantle, gill-frill spines, eye glints
    ch = [([(0, -0.66, 3.0), (0, -0.74, 3.04), (0, -0.70, 3.18), (0, -0.52, 3.34), (0, -0.28, 3.42), (0, -0.05, 3.38), (0, 0.12, 3.26)],
           [0.08, 0.10, 0.15, 0.17, 0.14, 0.09, 0.03])]
    for s in (1, -1):
        for k in range(4):
            r0 = Vector((0.10 * s, -0.60 + 0.03 * k, 2.98 + 0.06 * k))
            ch.append(([r0, r0 + Vector((0.13 * s, 0.05, 0.03 + 0.04 * k)), r0 + Vector((0.24 * s, 0.12, 0.02 + 0.09 * k))],
                       [0.018, 0.010, 0.003]))
    head = skin_obj('PierThing_Head', ch, coll, NECK, body); parent(head, torso, NECK - HIP)
    eyes = []
    for s in (1, -1):
        me = bpy.data.meshes.new('PierThing_Eye'); ob = bpy.data.objects.new('PierThing_Eye_%s' % ('L' if s > 0 else 'R'), me)
        coll.objects.link(ob)
        import bmesh
        bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=10, v_segments=6, radius=0.022); bm.to_mesh(me); bm.free()
        me.materials.append(eyem); parent(ob, head, Vector((0.075 * s, -0.855, 3.08)) - NECK)
        ob.visible_shadow = False; eyes.append(ob)
    # ---- tentacles (pivot at each root under the face), hanging and curling
    tents = []
    roots = [(-0.075, -0.78, 2.98), (-0.03, -0.81, 2.96), (0.02, -0.81, 2.96), (0.07, -0.78, 2.98), (-0.05, -0.74, 2.95), (0.045, -0.74, 2.95)]
    lens = [0.95, 1.15, 1.05, 0.9, 0.7, 0.8]
    for i, (r, L) in enumerate(zip(roots, lens)):
        R0 = Vector(r); sx = 1 if r[0] > 0 else -1
        pts = [R0, R0 + Vector((0.02 * sx, -0.06, -L * 0.3)), R0 + Vector((0.05 * sx, -0.03, -L * 0.6)),
               R0 + Vector((0.03 * sx, 0.06, -L * 0.85)), R0 + Vector((-0.02 * sx, 0.04 + 0.04 * (i % 2), -L))]
        t = skin_obj('PierThing_Tentacle_%d' % i, [(pts, [0.03, 0.022, 0.015, 0.009, 0.003])], coll, R0, body, sub=6)
        parent(t, head, R0 - NECK); tents.append(t)
    # ---------------------------------------------------------------- slow, living motion (keyed every frame)
    TW = 2 * math.pi; rad = math.radians
    def ease(x): x = min(1, max(0, x)); return x * x * (3 - 2 * x)
    for f in range(frames[0], frames[1] + 1):
        t = (f - 1) / 24.0
        br = math.sin(TW * t / 4.2)                 # breathing, ~4 s
        sw = math.sin(TW * t / 6.8 + 0.7)            # weight sway, ~7 s
        torso.rotation_euler = (rad(-1.2 * br), rad(1.8 * sw), rad(1.2 * sw))
        torso.scale = (1 + 0.022 * br, 1 + 0.022 * br, 1 + 0.008 * br)
        torso.keyframe_insert('rotation_euler', frame=f); torso.keyframe_insert('scale', frame=f)
        # head: a slow uncanny cock to one side as he walks away, a little lift, tiny tremor
        tilt = 15 * ease((t - 0.8) / 3.6) + 0.8 * math.sin(TW * t / 1.7)
        lift = 6 * ease((t - 2.0) / 3.5) + 1.5 * br
        head.rotation_euler = (rad(lift), rad(tilt), rad(-3 * ease((t - 1.0) / 4.0)))
        head.keyframe_insert('rotation_euler', frame=f)
        for s, a in arms.items():
            a.rotation_euler = (rad(2.0 * math.sin(TW * t / 5.3 + (0 if s > 0 else 1.9))), rad(-1.5 * sw * s), 0)
            a.keyframe_insert('rotation_euler', frame=f)
        for i, tn in enumerate(tents):
            ph = i * 1.3
            tn.rotation_euler = (rad(6 * math.sin(TW * t / (2.6 + 0.3 * i) + ph)), rad(7 * math.sin(TW * t / (3.1 + 0.25 * i) + ph * 0.7)), 0)
            tn.keyframe_insert('rotation_euler', frame=f)
    for ob in [torso, head, *arms.values(), *tents]:
        if ob.animation_data and ob.animation_data.action:
            for fc in ob.animation_data.action.fcurves:
                for kp in fc.keyframe_points: kp.interpolation = 'LINEAR'
    return root
