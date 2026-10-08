"""Grey Harbour v4, step 4: put the townsfolk extras into harbour-world-v4.blend walking their routes, add the waypoint
empties + path curves, and write townsfolk/waypoints.json for Godot.
- characters: appended from work/townsfolk_src/<Name>.blend (built by build_townsperson.py) into V4_Townsfolk/TF_<Name>
- routes: work/routes_planned.json (plan_routes.py: A* on the collider walk map, clearance + slope + reserved-spot rules)
- Blender preview: Follow Path (fixed position, keyed offset) + the in-place walk NLA strip repeated, so any frame shows
  them mid-stride somewhere on their route.  Godot does the real wandering from waypoints.json.
Run: blender -b harbour-world-v4.blend -t 2 -P scripts/v4_step4_townsfolk.py"""
import bpy, os, sys, json, math
from mathutils import Vector
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE); import gh_lib as G
sc = bpy.context.scene; FPS = sc.render.fps
TF = G.coll('V4_Townsfolk'); WPC = G.coll('V4_Waypoints')
for c in list(TF.children) + list(WPC.children):                       # idempotent re-run
    for o in list(c.all_objects): bpy.data.objects.remove(o, do_unlink=True)
    bpy.data.collections.remove(c)
for o in list(WPC.objects) + list(TF.objects): bpy.data.objects.remove(o, do_unlink=True)
_names = ('FishermanOilskin', 'FishermanKnit', 'SailorStriped', 'DockWorker', 'GentlemanTopHat', 'WomanBonnet', 'GirlPinafore', 'BoyCap')
for coll in (bpy.data.actions, bpy.data.materials, bpy.data.meshes, bpy.data.armatures, bpy.data.curves):
    for d in list(coll):
        if d.name.startswith(_names) or d.name.startswith('PATH_'):
            if coll is bpy.data.actions or d.users == 0: coll.remove(d)
routes = {r['id']: r for r in json.load(open(os.path.join(ROOT, 'work/routes_planned.json')))['routes']}
# who walks where (start phase = fraction of the lap); background extras only, never parked in a reserved spot
ASSIGN = [('FishermanOilskin', 'beach_shore', 0.06), ('WomanBonnet', 'beach_quay_link', 0.62), ('GirlPinafore', 'beach_children', 0.0),
          ('BoyCap', 'beach_children', 0.42), ('FishermanKnit', 'pier_stroll', 0.18), ('GentlemanTopHat', 'quay_front', 0.155),
          ('DockWorker', 'boathouse_walk', 0.25), ('SailorStriped', 'cliff_stairs', 0.08)]
NFR = 720; sc.frame_start, sc.frame_end = 1, NFR                         # 30 s of preview animation
def gx(p): return [round(p[0], 3), round(p[2], 3), round(-p[1], 3)]     # Blender (x, y, z) -> Godot (x, y_up, z) = (x, z, -y)
out_routes, npcs = [], []
for rid, r in routes.items():
    sub = G.coll('WP_' + rid, WPC)
    pts = [Vector(p) for p in r['points_blender']]
    for k, p in enumerate(pts):
        e = bpy.data.objects.new('WP_%s_%02d' % (rid, k), None); sub.objects.link(e)
        e.empty_display_type = 'PLAIN_AXES'; e.empty_display_size = 0.3; e.location = p
        e['route'] = rid; e['index'] = k
    lap = pts + (pts[-2:0:-1] if not r['loop'] else [])                 # pingpong routes: there and back as one closed lap
    cu = bpy.data.curves.new('PATH_' + rid, 'CURVE'); cu.dimensions = '3D'; cu.use_path = True
    sp = cu.splines.new('POLY'); sp.points.add(len(lap) - 1); sp.use_cyclic_u = True
    for k, p in enumerate(lap): sp.points[k].co = (p.x, p.y, p.z, 1.0)
    co = bpy.data.objects.new('PATH_' + rid, cu); sub.objects.link(co)
    lap_len = sum((lap[(k + 1) % len(lap)] - lap[k]).length for k in range(len(lap)))
    # pauses: nearest waypoint to each paused goal
    pauses = []
    for gi, secs in r['pause_goals']:
        g = Vector((*r['goals'][gi], 0)); k = min(range(len(pts)), key=lambda i: (Vector((pts[i].x, pts[i].y, 0)) - g).length)
        pauses.append(dict(index=k, seconds=secs))
    out_routes.append(dict(id=rid, kind=r['kind'], mode='loop' if r['loop'] else 'pingpong', note=r['note'],
                           points=[gx(p) for p in r['points_blender']], points_blender=r['points_blender'],
                           pauses=pauses, length_m=r['length_m'], lap_length_m=round(lap_len, 1), passes_reserved=r['passes_reserved'],
                           blender_path='PATH_' + rid, blender_empties='WP_%s_NN' % rid))
    r['_curve'] = co; r['_lap'] = lap_len
for name, rid, phase in ASSIGN:
    meta = json.load(open(os.path.join(ROOT, 'work/townsfolk_src', name + '.json')))
    src = os.path.join(ROOT, 'work/townsfolk_src', name + '.blend')
    with bpy.data.libraries.load(src, link=False) as (dfrom, dto):
        dto.objects = list(dfrom.objects)
    sub = G.coll('TF_' + name, TF)
    rig = None
    for o in dto.objects:
        if o is None: continue
        sub.objects.link(o)
        if o.type == 'ARMATURE': rig = o
    r = routes[rid]; speed = meta['walk_speed_mps'] * meta['speed_scale']
    # walk strip repeated over the preview, slowed / sped by speed_scale; idle muted in the preview
    ad = rig.animation_data
    for t in ad.nla_tracks:
        t.mute = not t.name.endswith('_Walk')
        if t.name.endswith('_Walk'):
            st = t.strips[0]; st.scale = 1.0 / meta['speed_scale']
            st.repeat = math.ceil(NFR / (meta['walk_frames'] * st.scale)) + 2
            st.frame_start = 1 - int(phase * meta['walk_frames'] * st.scale) - 0
    rig.location = (0, 0, 0)
    con = rig.constraints.new('FOLLOW_PATH'); con.target = r['_curve']; con.use_curve_follow = True
    con.use_fixed_location = True; con.forward_axis = 'TRACK_NEGATIVE_Y'; con.up_axis = 'UP_Z'
    # offset keyed linearly lap after lap (a 1-frame wrap from 1 back to 0 on the closed path)
    lap_frames = r['_lap'] / speed * FPS
    f, val = 1.0, phase
    con.offset_factor = val; con.keyframe_insert('offset_factor', frame=1)
    while f < NFR:
        f_wrap = f + (1.0 - val) * lap_frames
        if f_wrap >= NFR:
            con.offset_factor = val + (NFR - f) / lap_frames; con.keyframe_insert('offset_factor', frame=NFR); break
        con.offset_factor = 0.9999; con.keyframe_insert('offset_factor', frame=f_wrap)
        con.offset_factor = 0.0; con.keyframe_insert('offset_factor', frame=f_wrap + 0.01)
        f, val = f_wrap + 0.01, 0.0
    for fc in rig.animation_data.action.fcurves if rig.animation_data.action else []:
        for kp in fc.keyframe_points: kp.interpolation = 'LINEAR'
    rig['route'] = rid; rig['start_phase'] = phase
    npcs.append(dict(name=name, role=meta['role'], glb='townsfolk/%s.glb' % name, root_node=name + '.rig',
                     anims=dict(walk=meta['walk_clip'], idle=meta['idle_clip']), walk_loop_frames=meta['walk_frames'], fps=meta['walk_fps'],
                     walk_speed_mps=meta['walk_speed_mps'], anim_speed_scale=meta['speed_scale'], move_speed_mps=round(speed, 3),
                     route=rid, start_phase=phase, height_m=meta['height_m'], tris=meta['tris']))
    print("TF", name, rid, "speed %.2f m/s lap %.1f m (%.0f s)" % (speed, r['_lap'], r['_lap'] / speed))
# the offset fcurves live on each rig's object action (constraint data path); make them linear
for o in TF.all_objects:
    if o.type == 'ARMATURE' and o.animation_data and o.animation_data.action:
        for fc in o.animation_data.action.fcurves:
            for kp in fc.keyframe_points: kp.interpolation = 'LINEAR'
data = dict(format='grey-harbour-waypoints/1', units='metres',
            coords='Godot world coordinates (x, y_up, z) = Blender (x, z, -y); same origin/scale as harbour-set.glb, town.glb and harbour-world-v4.glb (identity transforms in main.tscn)',
            facing='each townsperson GLB faces +Z in Godot (glTF convention, same as revenant.glb): look_at(next_point) then rotate_y(PI), or use basis from -direction',
            ground='point y is the collider ground height; snap with a ray down onto the world colliders if needed',
            routes=out_routes, npcs=npcs,
            reserved_spots_rule='routes may pass through a reserved character spot but never pause in one (no pause index lies inside one)',
            credits='Walk: CMU Graphics Lab Motion Capture Database (mocap.cs.cmu.edu), subject 91 trial 14; bodies: MPFB2/MakeHuman (CC0).')
json.dump(data, open(os.path.join(ROOT, 'townsfolk/waypoints.json'), 'w'), indent=1)
# preview camera for the townsfolk (beach)
cam = bpy.data.objects.get('PreviewCam_Townsfolk')
if cam is None:
    cam = bpy.data.objects.new('PreviewCam_Townsfolk', bpy.data.cameras.new('PreviewCam_Townsfolk'))
    (bpy.data.collections.get('EXP_PreviewCams') or sc.collection).objects.link(cam)
bpy.ops.file.pack_all()
bpy.ops.wm.save_as_mainfile(filepath=bpy.data.filepath, compress=True)
print("SAVED", bpy.data.filepath, "npcs", len(npcs), "routes", len(out_routes))
