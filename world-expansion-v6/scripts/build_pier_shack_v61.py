"""v6.1 (CEC): join the storehouse on stilts (PF_Storehouse, west of the main pier at Blender y 24.5..29) to the pier.
 - V61_PierShack_Gangway: timber boardwalk from the deck edge (x -1.39) to the shack wall, top 5 mm under the deck top
   (no gap, no z-fight); bearers + 4 piles to the seabed (V5_PierSeabed_Strip ~ -2.45..-2.52).
 - Rope rail: the pier's west rope (RopeRail spline 0) is split between the posts at y 24 and 27 (godot-pier's main.gd west-rail
   colliders already leave exactly this gap: Godot z -27..-24). New rope posts (pier-post size/material) + rope segments
   (V61_PierShack_Rope, separate mesh so godot-pier's pier_shed.gd rope cut cannot touch them) close the gangway's sides.
 - V61_PierShack_Door: period ledged-and-braced plank door (5 boards, 2 ledges, brace), timber frame + sill, strap hinges,
   iron ring handle + thumb latch, set on the slanted east wall (the shack is yawed -80 deg + tilted 2.5 deg); timber step;
   small lean-to hood. Closed.
 - Colliders (V6_Colliders): gangway deck, step (as a 23 deg wedge so any walker climbs it), rails, and the shack body (hull).
 - Empty DOOR_PierShack (+Y = outward facing) with Godot position / yaw props.
 blender -b harbour-world-v6.blend -t 2 -P scripts/build_pier_shack_v61.py"""
import bpy, bmesh, sys, os, math, json
from mathutils import Vector, Matrix
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gh5_lib import MB, coll, tri_count, new_obj, mean_colour
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
V6 = coll('V6'); COLS = coll('V6_Colliders', V6); SH = coll('V61_PierShack', V6); SLOTS = bpy.data.collections['V5_Slots']
D = bpy.data.objects; M = bpy.data.materials
for o in list(SH.objects): bpy.data.objects.remove(o, do_unlink=True)
for n in [o.name for o in D if o.name.startswith(('COL_V61_PierShack', 'DOOR_PierShack'))]: bpy.data.objects.remove(D[n], do_unlink=True)
sc = bpy.context.scene
# ---------------------------------------------------------------- geometry facts (probed: work/probe_shack2.py)
DECK_EDGE = -1.39; DECK_TOP = 0.0; TOP = DECK_TOP - 0.005
SE = Vector((-2.06, 25.35))                             # shack south-east corner
U = Vector((-0.187, 0.982)).normalized()                # along the east wall, south -> north
N = Vector((U.y, -U.x))                                  # outward wall normal (towards the pier) = (0.982, 0.187)
def wall_x(y):                                           # east wall face (board faces) at height ~0.4..1.0
    return -2.155 - 0.19 * (y - 25.55) if y >= 25.5 else -2.07
Y0, Y1 = 24.62, 26.88                                     # gangway south / north edges (rope posts at 24.62 and the pier post at 26.95)
XW_S = -2.22                                              # west end of the part south of the corner (open water there)
FLOOR = 0.34                                              # shack floor / door sill (probed 0.33..0.35)
DOOR_C = Vector((wall_x(26.05), 26.05)); DW, DH = 0.86, 1.86
def bed(x, y):
    dg = bpy.context.evaluated_depsgraph_get(); o = Vector((x, y, -0.2))
    for _ in range(8):
        h, loc, n, i, ob, m = sc.ray_cast(dg, o, Vector((0, 0, -1)))
        if not h: return -2.5
        if ob.name.startswith('V5_PierSeabed') or ob.name.startswith('EXP_Land') or 'Seabed' in ob.name: return loc.z
        o = loc + Vector((0, 0, -0.003))
    return -2.5
# materials + colours like their neighbours (exporter bakes the 'Color' attribute where the material asks for it)
mWood, mPost, mRope, mIron = M['PierWood'], M['PierPost'], M['Rope'], M['GH_IronStraps']
cPost = mean_colour('PierPost'); cIron = (0.02, 0.021, 0.022)
def flat(name, rgb):
    m = M.get(name) or M.new(name); m.use_nodes = True; b = m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = (*rgb, 1); b.inputs['Roughness'].default_value = 0.85; m['bake_flat'] = list(rgb); m.diffuse_color = (*rgb, 1); return m
mDoor = flat('GH_V61_DoorOxblood', (0.27, 0.10, 0.075)); mDoorDk = flat('GH_V61_DoorLedge', (0.19, 0.07, 0.055))
mFrame = flat('GH_V61_DoorFrameLime', (0.42, 0.40, 0.35)); mStep = flat('GH_V61_StepTimber', (0.12, 0.10, 0.08))
LOG = {}
# ---------------------------------------------------------------- gangway planks + bearers + piles
mb = MB(); y = Y0; k = 0
widths = [0.21, 0.19, 0.22, 0.2, 0.18, 0.21, 0.2, 0.22, 0.19, 0.21, 0.2, 0.22]
while y < Y1 - 0.02:
    w = min(widths[k % len(widths)], Y1 - y); yc = y + w / 2
    xw = (min(wall_x(y), wall_x(y + w)) - 0.02) if y + w > SE.y else XW_S                 # tuck 2 cm under the wall boards
    tone = 0.9 + 0.08 * ((k * 7) % 5) / 4
    mb.box((xw, y + 0.006, TOP - 0.05), (DECK_EDGE - 0.002, y + w - 0.006, TOP + 0.002 * ((k % 3) - 1) * 0), 0, (tone, tone, tone))
    y += w; k += 1
for bx in (-1.52, -2.06):                                                                  # bearers under the planks (along y)
    mb.box((bx - 0.06, Y0 + 0.02, TOP - 0.17), (bx + 0.06, (Y1 - 0.02) if bx > -1.9 else 25.3, TOP - 0.05), 0, (0.6, 0.6, 0.6))
mb.box((XW_S + 0.02, Y0 + 0.02, TOP - 0.17), (DECK_EDGE - 0.05, Y0 + 0.13, TOP - 0.05), 0, (0.6, 0.6, 0.6))   # edge joist
plank_me = mb.to_mesh('V61_PierShack_Gangway', [mWood]); plank_me.color_attributes.new('plank_tint', 'BYTE_COLOR', 'CORNER')
# per-plank tint (PierWood multiplies by plank_tint)
pt = plank_me.color_attributes['plank_tint']; ftones = mb.fcol if hasattr(mb, 'fcol') else None
gw = new_obj('V61_PierShack_Gangway', plank_me, SH)
for p in gw.data.polygons:
    for li in p.loop_indices: pt.data[li].color = (1, 1, 1, 1)
# piles (pier-post section 0.19 x 0.2) and rope posts
POSTS = {'S0': (-1.415, Y0), 'S1': (XW_S, Y0), 'S2': (XW_S, 25.20), 'N1': (wall_x(26.95) + 0.13, 26.95)}
PILES = [(-1.6, 24.75), (-2.08, 24.75), (-2.08, 25.22)]
mp = MB()
for nm, (x, yy) in POSTS.items():
    mp.box((x - 0.095, yy - 0.1, bed(x, yy) - 0.15), (x + 0.095, yy + 0.1, 1.0), 0, cPost)
    mp.box((x - 0.11, yy - 0.115, 0.985), (x + 0.11, yy + 0.115, 1.02), 0, tuple(c * 0.8 for c in cPost))     # cap
for (x, yy) in PILES:
    mp.box((x - 0.08, yy - 0.08, bed(x, yy) - 0.15), (x + 0.08, yy + 0.08, TOP - 0.17), 0, cPost)
mp.box((-2.08 - 0.03, 24.75, -1.6), (-2.08 + 0.03, 25.22, -1.5), 0, cPost)                 # a cross-brace between the two west piles
posts = new_obj('V61_PierShack_Posts', mp.to_mesh('V61_PierShack_Posts', [mPost], [cPost]), SH)
# ---------------------------------------------------------------- rope: split the pier rope, add the gangway rope
R = D['RopeRail']; cu = R.data; s0 = cu.splines[0]
pts = [tuple(p.co) for p in s0.points]
ia = max(i for i, p in enumerate(pts) if p[1] <= 24.0 + 1e-3); ib = min(i for i, p in enumerate(pts) if p[1] >= 27.0 - 1e-3)
if pts[ib][1] - pts[ia][1] > 2.9:                     # not yet split
    A, Bp = pts[:ia + 1], pts[ib:]
    cu.splines.remove(s0)
    for part in (A, Bp):
        sp = cu.splines.new('POLY'); sp.points.add(len(part) - 1)
        for p, q in zip(sp.points, part): p.co = q
    LOG['rope_split'] = dict(kept_to_y=A[-1][1], resumes_at_y=Bp[0][1], removed_points=ib - ia - 1)
RZ = 0.93
def sag_line(a, b, sag, n=8):
    a = Vector(a); b = Vector(b); return [a.lerp(b, i / n) - Vector((0, 0, sag * 4 * (i / n) * (1 - i / n))) for i in range(n + 1)]
segs = [sag_line((-1.41, 24.0, RZ), (*POSTS['S0'], RZ), 0.04), sag_line((*POSTS['S0'], RZ), (*POSTS['S1'], RZ), 0.05),
        sag_line((*POSTS['S1'], RZ), (*POSTS['S2'], RZ), 0.035), sag_line((-1.41, 27.0, RZ), (*POSTS['N1'], RZ), 0.05)]
rc = bpy.data.curves.new('V61_PierShack_Rope', 'CURVE'); rc.dimensions = '3D'; rc.bevel_depth = cu.bevel_depth; rc.bevel_resolution = cu.bevel_resolution
rc.use_fill_caps = True; rc.materials.append(mRope)
for sg in segs:
    sp = rc.splines.new('POLY'); sp.points.add(len(sg) - 1)
    for p, q in zip(sp.points, sg): p.co = (*q, 1)
rope_ob = bpy.data.objects.new('V61_PierShack_Rope', rc); SH.objects.link(rope_ob)
# ---------------------------------------------------------------- door, frame, step, hood (built in the wall frame)
def wall_frame(c, off):
    m = Matrix(((U.x, N.x, 0, 0), (U.y, N.y, 0, 0), (0, 0, 1, 0), (0, 0, 0, 1))); m.translation = Vector((c.x, c.y, 0)) + Vector((N.x, N.y, 0)) * off; return m
WF = wall_frame(DOOR_C, 0.0)
md = MB(); hw = DW / 2; Z0 = FLOOR
md.box((-hw - 0.09, 0.0, Z0 - 0.005), (-hw, 0.07, Z0 + DH + 0.06), 2, None, WF)        # jambs
md.box((hw, 0.0, Z0 - 0.005), (hw + 0.09, 0.07, Z0 + DH + 0.06), 2, None, WF)
md.box((-hw - 0.15, 0.0, Z0 + DH + 0.06), (hw + 0.15, 0.085, Z0 + DH + 0.16), 2, None, WF)   # head
md.box((-hw - 0.1, -0.02, Z0 - 0.04), (hw + 0.1, 0.11, Z0), 4, None, WF)               # oak sill
bw = DW / 5
for b in range(5):                                                                    # leaf: five vertical boards
    tone = 0.86 + 0.07 * ((b * 3) % 4)
    md.box((-hw + b * bw + 0.005, 0.015, Z0 + 0.01), (-hw + (b + 1) * bw - 0.005, 0.05, Z0 + DH - 0.01), 0, tuple(c * tone for c in (0.27, 0.10, 0.075)), WF)
for lz in (0.30, 1.50):                                                               # ledges
    md.box((-hw + 0.04, 0.05, Z0 + lz - 0.06), (hw - 0.04, 0.078, Z0 + lz + 0.06), 1, None, WF)
dz = 1.50 - 0.30 - 0.1; du = DW - 0.22; L = math.hypot(dz, du); ang = math.atan2(dz, du)    # brace, rising from the hinge-side bottom
Mb = WF @ Matrix.Translation((-du / 2 + (-0.0), 0.05, Z0 + 0.35)) @ Matrix.Rotation(ang, 4, 'Y').inverted()
md.box((0, 0, -0.045), (L, 0.026, 0.045), 1, None, WF @ Matrix.Translation((-du / 2, 0.05, Z0 + 0.36)) @ Matrix.Rotation(-ang, 4, 'Y'))
for lz in (0.30, 1.50):                                                               # strap hinges (hinge side = -U, south)
    md.box((-hw - 0.03, 0.078, Z0 + lz - 0.022), (-hw + 0.42, 0.09, Z0 + lz + 0.022), 3, cIron, WF)
    md.box((-hw - 0.075, 0.07, Z0 + lz - 0.035), (-hw - 0.02, 0.1, Z0 + lz + 0.035), 3, cIron, WF)
hu = hw - 0.14                                                                        # ring handle + thumb latch (latch side = +U)
md.box((hu - 0.04, 0.05, Z0 + 0.95), (hu + 0.04, 0.062, Z0 + 1.07), 3, cIron, WF)       # back plate
ring = [(hu + 0.05 * math.cos(2 * math.pi * i / 10), 0.075, Z0 + 0.93 + 0.05 * math.sin(2 * math.pi * i / 10)) for i in range(10)]
for i in range(10):
    a, b = Vector(ring[i]), Vector(ring[(i + 1) % 10])
    md.beam(WF @ a, WF @ b, 0.014, 0.014, 3, cIron, up=(N.x, N.y, 0))
md.box((hu - 0.12, 0.062, Z0 + 1.105), (hu + 0.06, 0.08, Z0 + 1.13), 3, cIron, WF)      # latch bar
md.box((hu + 0.07, 0.07, Z0 + 1.09), (hu + 0.11, 0.1, Z0 + 1.15), 3, cIron, WF)        # keeper on the jamb
# timber step (one riser 0.17 from the gangway, 0.17 more to the sill)
md.box((-0.55, 0.0, TOP - 0.01), (0.55, 0.36, 0.17), 4, None, WF)
md.box((-0.57, 0.33, 0.14), (0.57, 0.39, 0.175), 4, None, WF)                          # nosing
# lean-to hood on two brackets
HZ = Z0 + DH + 0.32; dep = 0.5; sl = math.radians(18)
md.box((-0.68, 0.0, -0.02), (0.68, dep, 0.02), 4, None, WF @ Matrix.Translation((0, 0, HZ)) @ Matrix.Rotation(-sl, 4, 'X'))
for su in (-0.6, 0.6):
    md.beam(WF @ Vector((su, 0.02, HZ - 0.45)), WF @ Vector((su, dep * 0.8, HZ - math.sin(sl) * dep * 0.8 - 0.03)), 0.05, 0.05, 4, None, up=(0, 0, 1))
door = new_obj('V61_PierShack_Door', md.to_mesh('V61_PierShack_Door', [mDoor, mDoorDk, mFrame, mIron, mStep],
               [(0.27, 0.10, 0.075), (0.19, 0.07, 0.055), (0.42, 0.40, 0.35), cIron, (0.12, 0.10, 0.08)]), SH)
# ---------------------------------------------------------------- colliders
cm = M['GH_V4_Collider']
def hull(name, P):
    bm = bmesh.new(); vs = [bm.verts.new(Vector(p)) for p in P]; bmesh.ops.convex_hull(bm, input=vs)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free(); me.materials.append(cm)
    o = new_obj(name, me, COLS); o.hide_render = True; o.display_type = 'WIRE'; o['collider'] = 'v6.1 pier shack'; return o
def boxpts(x0, y0, z0, x1, y1, z1): return [(x, y, z) for x in (x0, x1) for y in (y0, y1) for z in (z0, z1)]
cols = []
# gangway deck: flush with the pier deck collider top (0.0); the north part runs to the wall line, the south part to XW_S
cols.append(hull('COL_V61_PierShack_Deck-convcolonly', [(DECK_EDGE + 0.01, Y0 - 0.06, z) for z in (-0.3, 0.0)] + [(DECK_EDGE + 0.01, Y1, z) for z in (-0.3, 0.0)] +
                 [(XW_S, Y0 - 0.06, z) for z in (-0.3, 0.0)] + [(XW_S, SE.y, z) for z in (-0.3, 0.0)] + [(wall_x(Y1) - 0.02, Y1, z) for z in (-0.3, 0.0)]))
# step wedge: z 0 at 0.75 m out -> 0.17 at 0.36 m out -> flat to the wall
st = []
for su in (-0.55, 0.55):
    for (nn, zz) in ((0.75, 0.0), (0.36, 0.17), (-0.02, 0.17)):
        st += [tuple(WF @ Vector((su, nn, zz))), tuple(WF @ Vector((su, nn, -0.05)))]
cols.append(hull('COL_V61_PierShack_Step-convcolonly', st))
# rails (0.12 thick, 0..1.4 like godot-pier's rope-rail boxes)
cols.append(hull('COL_V61_PierShack_RailEdgeS-convcolonly', boxpts(-1.48, 23.95, 0.0, -1.36, Y0 + 0.06, 1.4)))
cols.append(hull('COL_V61_PierShack_RailS-convcolonly', boxpts(XW_S - 0.06, Y0 - 0.06, 0.0, -1.42, Y0 + 0.06, 1.4)))
cols.append(hull('COL_V61_PierShack_RailW-convcolonly', boxpts(XW_S - 0.06, Y0, 0.0, XW_S + 0.06, SE.y - 0.02, 1.4)))
cols.append(hull('COL_V61_PierShack_RailN-convcolonly', boxpts(wall_x(27.0) - 0.05, 26.89, 0.0, -1.47, 27.01, 1.4)))
# shack body: walls hull (SE corner, east wall 3.6 m north, south wall 4.55 m west), z 0.05 .. 3.3
NE = SE + U * 3.6; SW = SE - N * 4.55; NW = SW + U * 3.6
cols.append(hull('COL_V61_PierShack_Body-convcolonly', [(p.x, p.y, z) for p in (SE + Vector((0.01, 0)), NE, SW, NW) for z in (0.05, 3.3)]))
# ---------------------------------------------------------------- door empty
e = bpy.data.objects.new('DOOR_PierShack', None); e.empty_display_type = 'SINGLE_ARROW'; e.empty_display_size = 0.6; SLOTS.objects.link(e)
outward = Vector((N.x, N.y, 0)); door_pt = Vector((DOOR_C.x, DOOR_C.y, FLOOR)) + outward * 0.05
e.matrix_world = Matrix.Translation(door_pt) @ Matrix(((-outward.y, outward.x, 0, 0), (outward.x, outward.y, 0, 0), (0, 0, 1, 0), (0, 0, 0, 1))).inverted().transposed().inverted() if False else \
    Matrix.Translation(door_pt) @ Matrix(((outward.y, outward.x, 0, 0), (-outward.x, outward.y, 0, 0), (0, 0, 1, 0), (0, 0, 0, 1)))
yaw_g = math.degrees(math.atan2(-outward.x, outward.y))       # Godot yaw whose -Z forward = outward (Blender +Y = Godot -Z)
stand = Vector((DOOR_C.x, DOOR_C.y, 0.17)) + outward * 0.55
e['godot'] = str([round(door_pt.x, 3), round(door_pt.z, 3), round(-door_pt.y, 3)]); e['yaw_deg_godot'] = round(yaw_g, 2)
e['facing'] = 'empty +Y (Blender) = Godot -Z = outward, towards the pier'; e['door_size_m'] = str([DW, DH]); e['sill_y_godot'] = FLOOR
e['stand_spot_godot'] = str([round(stand.x, 3), 0.17, round(-stand.y, 3)]); e['what'] = 'closed period door of the pier storehouse (PF_Storehouse); interior later'
bpy.context.view_layer.update()
fy = e.matrix_world.to_3x3() @ Vector((0, 1, 0))
LOG.update(door=dict(blender=[round(v, 3) for v in door_pt], godot=json.loads(e['godot']), yaw_deg_godot=e['yaw_deg_godot'], plusY=[round(v, 3) for v in fy], stand_godot=json.loads(e['stand_spot_godot'])),
           tris={o.name: tri_count(o) for o in SH.objects if o.type == 'MESH'}, colliders=[c.name for c in cols], posts=POSTS, piles=PILES,
           bed={k: round(bed(*v), 3) for k, v in POSTS.items()}, gangway=dict(y=[Y0, Y1], x_deck_edge=DECK_EDGE, x_wall_at_y1=round(wall_x(Y1), 3), x_west_south=XW_S, top=TOP))
bpy.ops.wm.save_mainfile()
json.dump(LOG, open(os.path.join(ROOT, 'work/pier_shack_v61.json'), 'w'), indent=1)
print('SHACK61', json.dumps(LOG))
