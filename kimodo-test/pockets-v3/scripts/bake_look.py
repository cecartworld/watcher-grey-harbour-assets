"""Bake one action and render a few workbench stills. blender -b cloth.blend -P bake_look.py -- action fend outdir"""
import bpy, sys, os, time
from mathutils import Vector
ACT, FEND, OUT = sys.argv[sys.argv.index('--') + 1:]
FEND = int(FEND); os.makedirs(OUT, exist_ok=True)
sc = bpy.context.scene; rig = bpy.data.objects['Human.rig']
rig.animation_data.action = bpy.data.actions[ACT]
sc.frame_start = 1; sc.frame_end = FEND
coat = bpy.data.objects['CoatSim']; cl = coat.modifiers['ClothSim']
S = cl.settings
print('MASS GROUP', S.bl_rna.properties['vertex_group_mass'].description)
print('GOAL DEF', S.goal_default, S.goal_min, S.goal_max, S.pin_stiffness)
import json
P = json.loads(os.environ.get('CLOTHP', '{}'))
for k, v in P.items():
    if k.startswith('c.'): setattr(cl.collision_settings, k[2:], v)
    elif k.startswith('o.'):
        for n in ('HandCollider', 'SleeveCollider', 'Human.male_casualsuit01'): setattr(bpy.data.objects[n].modifiers['ClothCollision'].settings, k[2:], v)
    elif k == 'nocollide':
        for n in ('HandCollider', 'SleeveCollider', 'Human.male_casualsuit01'): bpy.data.objects[n].modifiers['ClothCollision'].show_viewport = not v
    elif k == 'disable':
        for n in v: bpy.data.objects[n].modifiers['ClothCollision'].show_viewport = False
    else: setattr(S, k, v)
print('PARAMS', P)
cl.point_cache.frame_start = 1; cl.point_cache.frame_end = FEND
bpy.context.view_layer.objects.active = coat
t0 = time.time()
with bpy.context.temp_override(point_cache=cl.point_cache):
    bpy.ops.ptcache.free_bake(); bpy.ops.ptcache.bake(bake=True)
print('BAKE_S', round(time.time()-t0, 1))
# measure with only armature+cloth (later modifiers off, check-only)
off = []
for m in coat.modifiers:
    if m.type in ('DISPLACE', 'SOLIDIFY', 'SUBSURF'):
        off.append((m, m.show_viewport)); m.show_viewport = False
pg = coat.vertex_groups['ClothPin'].index
pin = [next(g.weight for g in v.groups if g.group == pg) for v in coat.data.vertices]
restz = [v.co.z for v in coat.data.vertices]
def surf(cloth_on):
    cl.show_viewport = cloth_on
    dg = bpy.context.evaluated_depsgraph_get(); e = coat.evaluated_get(dg); m = e.to_mesh()
    r = [e.matrix_world @ v.co for v in m.vertices]; e.to_mesh_clear(); return r
for f in (1, max(2, FEND//2), FEND):
    sc.frame_set(f); sk = surf(False); sm = surf(True)
    d = [(sm[i]-sk[i]).length for i in range(len(sk))]
    dp = [d[i] for i in range(len(d)) if pin[i] > 0.99]
    df = [d[i] for i in range(len(d)) if pin[i] < 0.6]
    hem = [d[i] for i in range(len(d)) if restz[i] < 0.6]
    hz = sorted(p.z for p in sm)[:40]; hz0 = sorted(p.z for p in sk)[:40]
    hz = sorted(p.z for p in sm)[:40]; hz0 = sorted(p.z for p in sk)[:40]
    print('HEMZ', f, 'sim %.3f skin %.3f' % (sum(hz)/40, sum(hz0)/40))
    mm = lambda xs: 0 if not xs else sum(xs) / len(xs) * 1000
    print('F', f, 'pinned_max_mm %.1f' % (max(dp or [0])*1000), 'skirt_mean_mm %.1f' % mm(df), 'hem_mean_mm %.1f' % mm(hem), 'max_mm %.1f' % (max(d)*1000))
cl.show_viewport = True
for m, v in off: m.show_viewport = v
# stills
for m in bpy.data.objects['Coat'].modifiers:
    if m.type == 'SUBSURF': m.render_levels = 1
sc.render.engine = 'BLENDER_WORKBENCH'; sh = sc.display.shading
sh.light = 'STUDIO'; sh.color_type = 'MATERIAL'; sh.show_shadows = False
sc.render.resolution_x = 700; sc.render.resolution_y = 900
cd = bpy.data.cameras.new('C'); cam = bpy.data.objects.new('C', cd); sc.collection.objects.link(cam); sc.camera = cam
cd.lens = 38
VIEWS = os.environ.get('VIEWS', 'q')
FRS = [int(x) for x in os.environ['FRS'].split(',')] if os.environ.get('FRS') else (1, max(2, FEND//2), FEND)
for f in FRS:
  for vw in VIEWS:
    sc.frame_set(f)
    off_v, aim, cd.lens = {'q': (Vector((1.9, -2.7, 0.35)), Vector((0, 0, -0.05)), 38), 's': (Vector((3.3, 0, 0.3)), Vector((0, 0, -0.05)), 38),
                           'f': (Vector((0, -3.3, 0.3)), Vector((0, 0, -0.05)), 38),
                           'c': (Vector((0.95, -1.05, 0.2)), Vector((0.12, -0.08, -0.05)), 50),
                           'r': (Vector((-0.95, -1.05, 0.2)), Vector((-0.12, -0.08, -0.05)), 50)}[vw]
    pel = (rig.matrix_world @ rig.pose.bones['pelvis'].matrix).to_translation(); pel.z = 1.05
    cam.location = pel + off_v
    d = (pel + aim) - cam.location
    cam.rotation_euler = d.to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = os.path.join(OUT, 'f%03d_%s.png' % (f, vw)); bpy.ops.render.render(write_still=True)
print('STILLS', OUT)
