"""harbour-townsfolk-v6.blend = harbour-world-v6.blend + the 8 v6 townsfolk (v5 routes, v6 clipping + palette pass), the east-quay pair
posed mid-conversation (Talk / Listen), route curves, and preview cameras. No lights added.
Run: blender -b harbour-world-v6.blend -t 2 -P scripts/build_townsfolk_blend_v6.py -- <out.blend>"""
import bpy, os, sys, json, math
from mathutils import Vector
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE); from gh5_lib import coll
OUT = sys.argv[sys.argv.index('--') + 1]
sc = bpy.context.scene
# the v4 extras and their waypoints leave this file (v4 is untouched on disk)
for cn in ('V4_Townsfolk', 'V4_Waypoints'):
    c = bpy.data.collections.get(cn)
    if c:
        for o in list(c.all_objects): bpy.data.objects.remove(o, do_unlink=True)
        for ch in list(c.children_recursive): bpy.data.collections.remove(ch)
        bpy.data.collections.remove(c)
for a in list(bpy.data.actions):
    if a.users == 0: bpy.data.actions.remove(a)
R = json.load(open(os.path.join(ROOT, 'routes_v6.json')))
routes = {r['id']: r for r in R['routes']}
TF = coll('V5_Townsfolk'); RC = coll('V5_Routes')
for rid, r in routes.items():
    pts = [Vector(p) for p in r['points_blender']]
    cu = bpy.data.curves.new('PATH_' + rid, 'CURVE'); cu.dimensions = '3D'
    sp = cu.splines.new('POLY'); sp.points.add(len(pts) - 1); sp.use_cyclic_u = r.get('mode') == 'loop'
    for k, p in enumerate(pts): sp.points[k].co = (p.x, p.y, p.z + 0.02, 1.0)
    co = bpy.data.objects.new('PATH_' + rid, cu); RC.objects.link(co); co.hide_render = True
NFR = 240; sc.frame_start, sc.frame_end = 1, NFR
CHAT = {'GentlemanTopHat': ('Talk', (6.75, -22.75, 0.0), (6.75, -21.75)), 'FishermanKnit': ('Listen', (6.75, -21.75, 0.0), (6.75, -22.75))}
# everyone else walks, placed at a point of their own route (index, fraction to the next point) chosen for the previews
WALK = {'FishermanOilskin': ('beach_bench', 22, 0.4), 'WomanBonnet': ('quay_beach_bench', 40, 0.3), 'GirlPinafore': ('beach_children', 4, 0.6),
        'BoyCap': ('beach_errand', 1, 0.4), 'SailorStriped': ('tavern_cliff', 3, 0.5), 'DockWorker': ('boathouse_jetty', 3, 0.5)}
placed = {}
for n in R['npcs']:
    name = n['name']; src = os.path.join(ROOT, 'work/src', name + '.blend')
    with bpy.data.libraries.load(src, link=False) as (dfrom, dto): dto.objects = list(dfrom.objects)
    sub = coll('TF_' + name, TF); rig = None
    for o in dto.objects:
        if o is None: continue
        sub.objects.link(o)
        if o.type == 'ARMATURE' and o.parent is None: rig = o
    if name in CHAT:
        clip, pos, face = CHAT[name]; loc = Vector(pos); d = Vector(face) - loc.xy
    else:
        rid, k, f = WALK[name]; pts = routes[rid]['points_blender']
        a, b = Vector(pts[k]), Vector(pts[min(k + 1, len(pts) - 1)]); loc = a.lerp(b, f); d = (b - a).xy; clip = 'Walk'
    rig.location = loc; rig.rotation_euler = (0, 0, math.atan2(d.x, -d.y))     # rig front = -Y (Godot +Z)
    ad = rig.animation_data; want = f'{name}_{clip}'
    ad.action = None
    for t in ad.nla_tracks:
        t.mute = t.name != want
        if t.name == want:
            st = t.strips[0]; L = st.frame_end - st.frame_start
            st.repeat = math.ceil(NFR / max(1, L)) + 2; st.frame_start = 1 - int((hash(name) % 7) / 7 * L)
    rig['v5_preview_clip'] = want
    placed[name] = dict(clip=want, at=[round(v, 3) for v in loc], route=n['route'])
# preview cameras (EXP_PreviewCams): the chatting pair, the beach group
CAMS = {'PreviewCam_V5Chat': ((11.4, -18.3, 1.5), (6.75, -22.25, 0.95), 30),
        'PreviewCam_V5Group': ((45.5, -36.5, 1.0), (38.5, -28.0, -0.4), 30)}
cc = bpy.data.collections.get('EXP_PreviewCams') or sc.collection
for nm, (loc, aim, lens) in CAMS.items():
    cam = bpy.data.objects.get(nm) or bpy.data.objects.new(nm, bpy.data.cameras.new(nm))
    if cam.name not in cc.objects: cc.objects.link(cam)
    cam.location = loc; cam.rotation_euler = (Vector(aim) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler(); cam.data.lens = lens; cam.data.clip_end = 400
print('PLACED', json.dumps(placed))
print('LIGHTS', [o.name for o in bpy.data.objects if o.type == 'LIGHT'])
bpy.ops.wm.save_as_mainfile(filepath=OUT, compress=True, relative_remap=True); print('SAVED', OUT)
