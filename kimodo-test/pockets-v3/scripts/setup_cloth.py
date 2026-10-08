"""pockets-v3 step 2: hybrid cloth set-up on the open-front v3 model (no bake here).
Run: blender -b model/watcher_v3.blend -P setup_cloth.py -- <out.blend>
Layout
 * CoatSim (hidden from render): copy of the Coat base mesh with Armature -> Cloth only. Pin group ClothPin:
     1.0  sleeves, shoulders, chest, everything above the waist (z > 1.12) = exactly the skinned coat
     ramp 1.0 -> 0.55 from waist to z 0.95 (soft goal, Blender squares the weight twice), 0.55 -> 0.30 down to the hem
     0.75 in a ring around each pocket slit (holds the slit in place, but the sleeve/hand can push it open)
 * Coat, CoatPocketBags, CoatButtonsFlaps: the Armature modifier is swapped for Surface Deform bound to CoatSim
   in the rest pose, so the render coat, pocket bags, welts and buttons all follow the simulated cloth.
 * Colliders (single-sided, push along the collider normal): the suit (legs/hips), SleeveCollider = the coat's own
   forearm sleeve (pinned, so it is exactly the visible sleeve) and HandCollider = the hands/fingers.
Cloth: mass 0.08 kg/vertex, tension/compression 40, shear 15, bending 6, air 1, quality 8, collision quality 3,
distance 4 mm, no self-collision (all values in the report)."""
import bpy, bmesh, json, sys, os
from mathutils import Vector
OUT = sys.argv[sys.argv.index('--') + 1:][0]
sc = bpy.context.scene; rig = bpy.data.objects['Human.rig']
coat = bpy.data.objects['Coat']
ARMN = ('upperarm', 'lowerarm', 'hand', 'clavicle', 'thumb', 'index', 'middle', 'ring', 'pinky')
SLITS = (Vector((0.193, -0.089, 1.05)), Vector((-0.197, -0.079, 1.05)))

def lerp(a, b, t): return a + (b - a) * max(0.0, min(1.0, t))
# ---------- CoatSim proxy
sim = coat.copy(); sim.data = coat.data.copy(); sim.name = 'CoatSim'; sim.data.name = 'CoatSim'
sc.collection.objects.link(sim)
for m in list(sim.modifiers):
    if m.type != 'ARMATURE': sim.modifiers.remove(m)
sim.hide_render = True; sim.display_type = 'WIRE'
bm = bmesh.new(); bm.from_mesh(sim.data)
nv0 = len(bm.verts)
bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=0.0015)          # slivers left by the bisect cuts
bmesh.ops.dissolve_degenerate(bm, edges=bm.edges[:], dist=0.0015)
bmesh.ops.triangulate(bm, faces=bm.faces[:], quad_method='BEAUTY', ngon_method='BEAUTY')
print('SIM mesh cleaned', nv0, '->', len(bm.verts), 'verts,', len(bm.faces), 'tris, min area',
      min(f.calc_area() for f in bm.faces))
bm.to_mesh(sim.data); bm.free()
gi = {g.index: g.name for g in sim.vertex_groups}
pg = sim.vertex_groups.new(name='ClothPin')
pins = []
for v in sim.data.vertices:
    arm = sum(g.weight for g in v.groups if gi[g.group].startswith(ARMN))
    z = v.co.z
    if arm > 0.25 or z > 1.12: p = 1.0
    elif z > 0.95: p = lerp(0.55, 1.0, (z - 0.95) / 0.17)
    else: p = lerp(0.30, 0.55, (z - 0.50) / 0.45)
    if arm <= 0.25:
        d = min((v.co - s).length for s in SLITS)
        if d < 0.11: p = min(p, lerp(0.75, p, (d - 0.08) / 0.03))
    pins.append(p)
for i, p in enumerate(pins): pg.add([i], p, 'REPLACE')
print('PIN verts', len(pins), 'pinned', sum(p > 0.999 for p in pins), 'free-ish(<0.6)', sum(p < 0.6 for p in pins))
cl = sim.modifiers.new('ClothSim', 'CLOTH')
S = cl.settings
P = dict(quality=8, mass=0.08, air_damping=1.0, tension_stiffness=40.0, compression_stiffness=40.0, shear_stiffness=15.0,
         bending_stiffness=float(os.environ.get('BEND', 12.0)), tension_damping=5.0, compression_damping=5.0, shear_damping=5.0, bending_damping=0.5,
         pin_stiffness=1.0, use_dynamic_mesh=False)
for k, v in P.items(): setattr(S, k, v)
S.vertex_group_mass = 'ClothPin'
CS = cl.collision_settings
CP = dict(use_collision=True, use_self_collision=False, distance_min=0.004, collision_quality=3, impulse_clamp=0.0)
for k, v in CP.items(): setattr(CS, k, v)
cl.point_cache.frame_start = 1; cl.point_cache.frame_end = 250

# ---------- colliders
def collider(ob, thick):
    for m in ob.modifiers:
        if m.type == 'SUBSURF': m.show_viewport = False; m.show_render = m.show_render
    c = ob.modifiers.new('ClothCollision', 'COLLISION')
    st = c.settings
    st.thickness_outer = thick; st.thickness_inner = 0.004; st.cloth_friction = 0.5; st.damping = 0.1
    st.use_culling = True; st.use_normal = True
    return st
def subset_copy(src, name, keep_fn, drop_masks=False):
    o = src.copy(); o.data = src.data.copy(); o.name = name; o.data.name = name; sc.collection.objects.link(o)
    for m in list(o.modifiers):
        if m.type != 'ARMATURE': o.modifiers.remove(m)
    g = {x.index: x.name for x in o.vertex_groups}
    bm = bmesh.new(); bm.from_mesh(o.data); dl = bm.verts.layers.deform.verify()
    kill = [v for v in bm.verts if not keep_fn({g[k]: w for k, w in v[dl].items()}, v)]
    bmesh.ops.delete(bm, geom=kill, context='VERTS'); bm.to_mesh(o.data); bm.free()
    o.hide_render = True; o.display_type = 'WIRE'
    print('COLLIDER', name, 'verts', len(o.data.vertices))
    return o
hand = subset_copy(bpy.data.objects['Human'], 'HandCollider',
                   lambda w, v: sum(x for n, x in w.items() if n.startswith(('hand_', 'thumb_', 'index_', 'middle_', 'ring_', 'pinky_'))) > 0.5)
sleeve = subset_copy(coat, 'SleeveCollider',
                     lambda w, v: sum(x for n, x in w.items() if n.startswith(('lowerarm', 'hand', 'thumb'))) > 0.3)
collider(sleeve, 0.004)
if os.environ.get('HAND_COLLIDER') == '1':
    collider(hand, 0.004)
else:      # hands pass through the cloth (they end up hidden inside the bag); only the sleeve/cuff parts the slit
    bpy.data.objects.remove(hand, do_unlink=True)
suit = bpy.data.objects['Human.male_casualsuit01']
st = collider(suit, 0.005); st.cloth_friction = 0.2   # single-sided: cloth is always pushed back outside the legs (never trapped between them)
# ---------- surface-deform the render meshes onto CoatSim (bound in the rest pose, cloth off)
rig.data.pose_position = 'REST'; cl.show_viewport = False
sc.frame_set(1); bpy.context.view_layer.update()
for name in ('Coat', 'CoatPocketBags', 'CoatButtonsFlaps'):
    ob = bpy.data.objects[name]
    keep_arm = (name == 'CoatPocketBags')
    for m in list(ob.modifiers):
        if m.type == 'ARMATURE' and not keep_arm: ob.modifiers.remove(m)
    sd = ob.modifiers.new('FollowCloth', 'SURFACE_DEFORM'); sd.target = sim; sd.falloff = 4.0
    ob.modifiers.move(ob.modifiers.find('FollowCloth'), 1 if keep_arm else 0)
    if keep_arm:
        # bag mouth follows the cloth slit, the deep part of the bag stays skinned (it is hidden and must not poke out)
        F = json.load(open(os.environ.get('POCKETS', '/workspace/watcher-grey-harbour/kimodo-test/pockets-v2/model/pocket_frames.json')))
        vg = ob.vertex_groups.get('BagMouth') or ob.vertex_groups.new(name='BagMouth')
        for v in ob.data.vertices:
            dmin = 9.0
            for sd_ in 'lr':
                c, t = Vector(F[sd_]['c']), Vector(F[sd_]['t'])
                u = max(-0.08, min(0.08, (v.co - c).dot(t)))
                dmin = min(dmin, (v.co - (c + t * u)).length)
            x = max(0.0, min(1.0, (0.07 - dmin) / 0.045)); vg.add([v.index], x * x * (3 - 2 * x), 'REPLACE')
        if os.environ.get('BAG_MOUTH_ONLY') == '1': sd.vertex_group = 'BagMouth'
    bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active = ob
    r = bpy.ops.object.surfacedeform_bind(modifier='FollowCloth')
    bpy.context.view_layer.update()
    print('DBG', name, r, sd.is_bound, ob.select_get(), bpy.context.view_layer.objects.active.name, ob.mode)
    if not ob.modifiers['FollowCloth'].is_bound: raise SystemExit('bind failed for ' + name)
    print('BIND', name, r, sd.is_bound, [m.name for m in ob.modifiers])
rig.data.pose_position = 'POSE'; cl.show_viewport = True
for m in coat.modifiers:
    if m.type == 'SUBSURF': m.levels = 0; m.render_levels = 1
sc['cloth_setup'] = json.dumps(dict(cloth=P, collision=CP, pins='see docstring'))
bpy.ops.wm.save_as_mainfile(filepath=OUT)
print('SAVED', OUT)
