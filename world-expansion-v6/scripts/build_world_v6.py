"""v6 world fixes on harbour-world-v6.blend (saved in place):
 (a) Tavern: the v3 3-bay sloped canvas shop awnings (PF_TavernPorch_0..3, a modern 'porch-awning-run') are retired
     (V6_Retired, never exported) and replaced by one bracketed timber plank canopy, as on the Grey Harbour Arcade
     reference (plank roof on joists, wall plate, fascia, diagonal wall brackets; no ground posts, so no collider and
     nothing in the NPC lanes).
 (b) Stairs: bake the stair fixes into the colliders: one smooth ramp slab over each cliff-stair flight (foot -> 3 cm
     over the landing it serves) and a ~29 deg apron on the south/east faces of the stair-top lip (0.36 m proud of the
     cliff-top land; the Sailor hung there for the whole second half of the v5 sim). Two visible timber steps at the lip.
 (c) Building detail: the CHANDLER (front + side) and TIMES sign texts were mirrored (readable only from inside the
     wall); mirrored in place so they read from the street.
blender -b harbour-world-v6.blend -t 2 -P scripts/build_world_v6.py"""
import bpy, bmesh, sys, os, math, random, json
from mathutils import Vector
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gh5_lib import MB, coll, mean_colour, tri_count, new_obj
LOG = {}
V6 = coll('V6'); TAV = coll('V6_Tavern', V6); COLS = coll('V6_Colliders', V6); FIX = coll('V6_Fixes', V6); RET = coll('V6_Retired', V6)
def retire(o):
    for c in list(o.users_collection): c.objects.unlink(o)
    RET.objects.link(o); o.hide_render = True; o.hide_set(True) if bpy.context.view_layer.objects.get(o.name) else None
# ---------------------------------------------------------------- (a) tavern canopy
old = [bpy.data.objects[n] for n in ('PF_TavernPorch_0', 'PF_TavernPorch_1', 'PF_TavernPorch_2', 'PF_TavernPorch_3') if n in bpy.data.objects]
old_tris = sum(tri_count(o) for o in old)
for o in old: retire(o)
mt = bpy.data.materials['GH_TownTimber']; mw = bpy.data.materials['GH_WeatheredWood']; mi_ = bpy.data.materials['GH_IronStraps']
cT = mean_colour('GH_TownTimber'); cW = mean_colour('GH_WeatheredWood')
X0, X1 = -18.12, -9.88; YW, YF = -26.40, -25.17; ZB, ZF = 2.98, 2.64     # wall line, front edge, board-top heights
def zat(y): return ZB + (ZF - ZB) * (y - YW) / (YF - YW)
rnd = random.Random(1840); mb = MB()
x = X0
while x < X1 - 0.05:
    w = min(rnd.uniform(0.17, 0.23), X1 - x); xc = x + w / 2
    dz = rnd.uniform(-0.008, 0.008); yf = YF + rnd.uniform(-0.04, 0.03)
    k = rnd.uniform(0.85, 1.12)
    mb.beam((xc, YW + 0.02, zat(YW) + dz), (xc, yf, zat(yf) + dz), w - 0.014, 0.032, 0, tuple(c * k for c in cW), up=(0, 0, 1))
    x += w
for xb in (-17.98, -16.3, -14.7, -12.4, -10.02):
    mb.beam((xb, YW, zat(YW) - 0.085), (xb, YF + 0.03, zat(YF + 0.03) - 0.085), 0.085, 0.12, 0, cT)          # joist
    mb.beam((xb, YW + 0.01, 1.98), (xb, YF + 0.32, zat(YF + 0.32) - 0.13), 0.08, 0.08, 0, cT, up=(1, 0, 0))   # wall bracket
    mb.box((xb - 0.06, YW - 0.005, 1.9), (xb + 0.06, YW + 0.035, 2.08), 1, None)                             # iron strap foot
mb.beam((X0 - 0.04, YF + 0.01, zat(YF) - 0.07), (X1 + 0.04, YF + 0.01, zat(YF) - 0.07), 0.04, 0.17, 0, cT, up=(0, 0, 1))  # fascia
mb.beam((X0, YW + 0.06, zat(YW) - 0.09), (X1, YW + 0.06, zat(YW) - 0.09), 0.11, 0.12, 0, cT, up=(0, 0, 1))              # wall plate
mb.beam((X0 - 0.03, YW + 0.03, zat(YW) + 0.03), (X1 + 0.03, YW + 0.03, zat(YW) + 0.03), 0.06, 0.05, 1, None, up=(0, 0, 1))  # lead flashing
me = mb.to_mesh('V6_TavernCanopy', [mw, mi_], [cW, (0.02, 0.021, 0.022)], jitter=0.05)
can = new_obj('V6_TavernCanopy', me, TAV); can['v6'] = 'bracketed timber plank canopy (1840s), replaces PF_TavernPorch_0..3'
LOG['tavern'] = dict(retired=[o.name for o in old], retired_tris=old_tris, canopy_tris=tri_count(can), span_x=[X0, X1], depth_y=[YW, YF], height_z=[ZB, ZF])
# ---------------------------------------------------------------- (c) mirrored sign texts
fixed = []
for o in bpy.data.objects:
    if o.type != 'MESH' or 'SignText' not in o.name or o.hide_render: continue
    m3 = o.matrix_world.to_3x3(); n = Vector()
    for p in o.data.polygons: n += p.normal * p.area
    n = (m3 @ n).normalized(); xa = (m3 @ Vector((1, 0, 0))).normalized()
    if xa.dot(Vector((0, 0, 1)).cross(n)) < -0.5:
        bm = bmesh.new(); bm.from_mesh(o.data)
        cx = sum(v.co.x for v in bm.verts) / len(bm.verts)
        for v in bm.verts: v.co.x = 2 * cx - v.co.x
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
        bm.to_mesh(o.data); bm.free(); o.data.update(); fixed.append(o.name)
LOG['mirrored_signs_fixed'] = fixed
# ---------------------------------------------------------------- (b) stair colliders
cm = bpy.data.materials['GH_V4_Collider']
def hull_obj(name, pts):
    bm = bmesh.new(); vs = [bm.verts.new(p) for p in pts]; bmesh.ops.convex_hull(bm, input=vs)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free(); me.materials.append(cm)
    o = new_obj(name, me, COLS); o.hide_render = True; o.display_type = 'WIRE'; return o
def wpts(o): return [o.matrix_world @ v.co for v in o.data.vertices]
landing_tops = []; landing_bb = []
for nm in ('COL_StairLanding_1-convcolonly', 'COL_StairLanding_2-convcolonly', 'COL_StairLanding_Top-convcolonly'):
    Q = wpts(bpy.data.objects[nm]); landing_tops.append(max(p.z for p in Q)); landing_bb.append((min(p.x for p in Q), max(p.x for p in Q), max(p.z for p in Q)))
ramps = []
for i in range(3):
    o = bpy.data.objects['COL_CliffStair_%d-convcolonly' % i]; P = wpts(o)
    x0 = min(p.x for p in P); x1 = max(p.x for p in P); y0 = min(p.y for p in P); y1 = max(p.y for p in P); ztop = max(p.z for p in P)
    hix = sum(p.x for p in P if p.z > ztop - 0.05) / max(1, len([p for p in P if p.z > ztop - 0.05]))
    dirx = 1.0 if hix > (x0 + x1) / 2 else -1.0
    lox, hx = (x0, x1) if dirx > 0 else (x1, x0)
    loz = max(p.z for p in P if abs(p.x - lox) < 0.05)
    hz = ztop; edge = hx
    for (lx0_, lx1_, t) in landing_bb:
        if abs(t - hz) < 0.35: hz = t; edge = lx0_ if dirx > 0 else lx1_
    # the slab must pass the landing's edge at or above the landing top (no exposed side face = no lip):
    # top end 4 cm past the edge, 4.5 cm proud (a 4.5 cm nosing the capsule rolls over)
    a = Vector((lox - dirx * 0.05, 0, loz - 0.03)); b = Vector((edge + dirx * 0.04, 0, hz + 0.045))
    th = 0.3; pts = []
    for yy in (y0 + 0.02, y1 - 0.02):
        for q in (a, b):
            pts += [Vector((q.x, yy, q.z)), Vector((q.x, yy, q.z - th))]
    r = hull_obj('COL_V6_FlightRamp_%d-convcolonly' % i, pts)
    ang = math.degrees(math.atan2(b.z - a.z, abs(b.x - a.x)))
    ramps.append(dict(name=r.name, foot=[round(a.x, 2), round(a.z, 2)], top=[round(b.x, 2), round(b.z, 2)], y=[round(y0, 2), round(y1, 2)], slope_deg=round(ang, 1)))
LOG['flight_ramps'] = ramps
lip = bpy.data.objects['COL_StairTopLip-convcolonly']; P = wpts(lip)
lx0 = min(p.x for p in P); lx1 = max(p.x for p in P); ly0 = min(p.y for p in P); ly1 = max(p.y for p in P); top = max(p.z for p in P)
OUT, DROP = 0.9, 0.5
south = [Vector((lx0 - 0.0, ly0, top)), Vector((lx1, ly0, top)), Vector((lx0, ly0 - OUT, top - DROP)), Vector((lx1 + OUT, ly0 - OUT, top - DROP)),
         Vector((lx0, ly0, top - DROP - 0.2)), Vector((lx1, ly0, top - DROP - 0.2)), Vector((lx0, ly0 - OUT, top - DROP - 0.2)), Vector((lx1 + OUT, ly0 - OUT, top - DROP - 0.2))]
east = [Vector((lx1, ly0, top)), Vector((lx1, ly1, top)), Vector((lx1 + OUT, ly0 - OUT, top - DROP)), Vector((lx1 + OUT, ly1, top - DROP)),
        Vector((lx1, ly0, top - DROP - 0.2)), Vector((lx1, ly1, top - DROP - 0.2)), Vector((lx1 + OUT, ly0 - OUT, top - DROP - 0.2)), Vector((lx1 + OUT, ly1, top - DROP - 0.2))]
a1 = hull_obj('COL_V6_StairTopApron_S-convcolonly', south); a2 = hull_obj('COL_V6_StairTopApron_E-convcolonly', east)
LOG['stair_top_apron'] = dict(lip=[round(lx0, 2), round(lx1, 2), round(ly0, 2), round(ly1, 2), round(top, 2)], out_m=OUT, drop_m=DROP, slope_deg=round(math.degrees(math.atan2(DROP, OUT)), 1))
# visible timber steps on the lip's south face (the apron is invisible; these show the way down)
mb = MB(); cS = mean_colour('GH_WeatheredWood')
for k, (dy, zt) in enumerate(((0.0, top - 0.12), (0.32, top - 0.26))):
    mb.box((lx0 + 0.06, ly0 - 0.32 - dy, zt - 0.06), (lx1 - 0.06, ly0 - dy + 0.002, zt), 0, tuple(c * (0.95 + 0.08 * k) for c in cS))
    for xx in (lx0 + 0.1, lx1 - 0.18):
        mb.box((xx, ly0 - 0.3 - dy, zt - 0.32), (xx + 0.08, ly0 - 0.22 - dy, zt - 0.06), 0, cS)
st = new_obj('V6_StairTopSteps', mb.to_mesh('V6_StairTopSteps', [mw], [cS], jitter=0.05), FIX)
LOG['stair_top_steps_tris'] = tri_count(st)
json.dump(LOG, open(os.path.join(os.path.dirname(bpy.data.filepath), 'work', 'build_world_v6.json'), 'w'), indent=1)
print('BUILD_WORLD_V6', json.dumps(LOG))
bpy.ops.wm.save_as_mainfile(filepath=bpy.data.filepath, compress=True); print('SAVED')
