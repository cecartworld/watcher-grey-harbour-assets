"""Grey Harbour v6.1: PSY-CORP offshore rig (distant horizon prop). Vertex colour, <= 5k tris.
Builds psycorp/psycorp_rig_v6.blend + psycorp/psycorp_rig_v6.glb + psycorp/psycorp_rig_v6.json.
Local origin = waterline centre of the rig; local -Y (Blender) = the shore-facing front (sign side) = Godot +Z.
Objects: PSYCORP_Rig (vertex colour, one material) and PSYCORP_Rig_Glow (windows, sign letters, flare, beacon)."""
import bpy, bmesh, math, json, os, sys
from mathutils import Vector, Matrix
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUTD = os.path.join(ROOT, 'psycorp')
FONT = '/usr/share/fonts/truetype/sand-box/google/Crimson Text/CrimsonText-Bold.ttf'
# placement (Blender world) - see the json for the clearance reasoning
PLACE = Vector((2.0, 236.0, -1.7)); YAW = 0.0
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene

# --- palette (linear-ish, the v6 harbour greys / rust / lichen) ---
C = dict(iron=(0.16, 0.17, 0.18), rust=(0.34, 0.17, 0.09), deck=(0.24, 0.23, 0.21), hull=(0.30, 0.31, 0.30),
         paint=(0.42, 0.40, 0.33), white=(0.62, 0.62, 0.58), dark=(0.07, 0.07, 0.08), red=(0.42, 0.08, 0.07),
         lichen=(0.26, 0.29, 0.20), sign=(0.05, 0.06, 0.07), pad=(0.20, 0.21, 0.20), stripe=(0.55, 0.47, 0.12))
G = dict(win=(1.0, 0.72, 0.36), sign=(0.62, 1.0, 0.70), flare=(1.0, 0.45, 0.12), beacon=(1.0, 0.12, 0.08))

class MB:
    def __init__(s): s.bm = bmesh.new(); s.col = s.bm.loops.layers.color.new('Col')
    matmap = None
    def _paint(s, faces, c):
        for f in faces:
            for l in f.loops: l[s.col] = (*c, 1.0)
            if s.matmap: f.material_index = s.matmap[tuple(c)]
    def box(s, c0, c1, color, M=None):
        r = bmesh.ops.create_cube(s.bm, size=1.0)
        vs = r['verts']; ctr = (Vector(c0) + Vector(c1)) / 2; sz = Vector(c1) - Vector(c0)
        bmesh.ops.scale(s.bm, vec=sz, verts=vs); bmesh.ops.translate(s.bm, vec=ctr, verts=vs)
        if M: bmesh.ops.transform(s.bm, matrix=M, verts=vs)
        s._paint({f for v in vs for f in v.link_faces}, color); return vs
    def beam(s, a, b, w, color, h=None):
        """square beam a->b, width w (h = second width)"""
        a, b = Vector(a), Vector(b); d = b - a; L = d.length
        r = bmesh.ops.create_cube(s.bm, size=1.0); vs = r['verts']
        bmesh.ops.scale(s.bm, vec=(w, h or w, L), verts=vs)
        q = d.to_track_quat('Z', 'Y' if abs(d.normalized().z) < 0.99 else 'X')
        bmesh.ops.transform(s.bm, matrix=Matrix.Translation((a + b) / 2) @ q.to_matrix().to_4x4(), verts=vs)
        s._paint({f for v in vs for f in v.link_faces}, color); return vs
    def cyl(s, a, b, r0, r1, n, color, caps=False):
        a, b = Vector(a), Vector(b); d = (b - a); q = d.to_track_quat('Z', 'Y' if abs(d.normalized().z) < 0.99 else 'X').to_matrix()
        ring = lambda c, r: [s.bm.verts.new(c + q @ Vector((r * math.cos(2 * math.pi * i / n), r * math.sin(2 * math.pi * i / n), 0))) for i in range(n)]
        A, B = ring(a, r0), ring(b, r1); fs = []
        for i in range(n):
            j = (i + 1) % n; f1 = s.bm.faces.new((A[i], A[j], B[j])); f2 = s.bm.faces.new((A[i], B[j], B[i])); fs += [f1, f2]
        if caps:
            for R, rev in ((A, True), (B, False)):
                for i in range(1, n - 1):
                    t = (R[0], R[i + 1], R[i]) if rev else (R[0], R[i], R[i + 1]); fs.append(s.bm.faces.new(t))
        s._paint(fs, color); return fs
    def quad(s, pts, color):
        f = s.bm.faces.new([s.bm.verts.new(Vector(p)) for p in pts]); s._paint([f], color); return f
    def obj(s, name, mat):
        bmesh.ops.triangulate(s.bm, faces=s.bm.faces[:])
        me = bpy.data.meshes.new(name); s.bm.to_mesh(me); s.bm.free()
        o = bpy.data.objects.new(name, me); sc.collection.objects.link(o); me.materials.append(mat)
        for p in me.polygons: p.use_smooth = False
        return o

def vc_mat(name, emissive=False):
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; b = nt.nodes['Principled BSDF']
    at = nt.nodes.new('ShaderNodeVertexColor'); at.layer_name = 'Col'
    if emissive:
        b.inputs['Base Color'].default_value = (0, 0, 0, 1)
        nt.links.new(at.outputs['Color'], b.inputs['Emission Color']); b.inputs['Emission Strength'].default_value = 6.0
    else:
        nt.links.new(at.outputs['Color'], b.inputs['Base Color'])
    b.inputs['Roughness'].default_value = 0.85; b.inputs['Metallic'].default_value = 0.0
    return m
M_RIG = vc_mat('GH_PsyCorp_VC'); M_GLOW = vc_mat('GH_PsyCorp_Glow', True)

R = MB(); L = MB(); L.matmap = {tuple(v): i for i, v in enumerate(G.values())}
# --- legs: 4 tapered caissons, waterline 0, down to -6 (fog hides the rest), up to deck underside 11 ---
DECK_Z = 11.0; LX, LY = 6.5, 9.0
legs = [(sx * LX, sy * LY) for sx in (-1, 1) for sy in (-1, 1)]
for (x, y) in legs:
    R.cyl((x, y, -6), (x, y, 0.6), 1.25, 1.15, 10, C['rust'])          # splash zone, rusted
    R.cyl((x, y, 0.6), (x, y, DECK_Z), 1.15, 0.85, 10, C['hull'])
    R.cyl((x, y, DECK_Z - 1.2), (x, y, DECK_Z - 0.9), 1.05, 1.05, 10, C['stripe'])  # painted band
# bracing: horizontal + X braces on all four faces, two bays
for z0, z1 in ((1.2, 5.8), (5.8, DECK_Z - 0.6)):
    for (a, b) in (((-LX, -LY), (LX, -LY)), ((LX, -LY), (LX, LY)), ((LX, LY), (-LX, LY)), ((-LX, LY), (-LX, -LY))):
        R.beam((a[0], a[1], z0), (b[0], b[1], z0), 0.32, C['iron'])
        R.beam((a[0], a[1], z0), (b[0], b[1], z1), 0.24, C['iron'])
        R.beam((b[0], b[1], z0), (a[0], a[1], z1), 0.24, C['iron'])
# --- main deck (18 x 24) and cellar deck ---
DX, DY = 9.0, 12.0
R.box((-DX, -DY, DECK_Z), (DX, DY, DECK_Z + 1.4), C['deck'])
R.box((-DX + 0.6, -DY + 0.6, DECK_Z - 2.2), (DX - 0.6, DY - 0.6, DECK_Z - 1.6), C['iron'])
R.box((-DX - 0.05, -DY - 0.05, DECK_Z + 1.0), (DX + 0.05, DY + 0.05, DECK_Z + 1.4), C['rust'])   # rusty deck edge
# railings (one thin box per side + posts)
TOP = DECK_Z + 1.4
for (a, b) in (((-DX, -DY), (DX, -DY)), ((DX, -DY), (DX, DY)), ((DX, DY), (-DX, DY)), ((-DX, DY), (-DX, -DY))):
    R.beam((a[0], a[1], TOP + 1.05), (b[0], b[1], TOP + 1.05), 0.08, C['white'])
    n = int((Vector(b) - Vector(a)).length // 3)
    for i in range(n + 1):
        p = Vector(a).lerp(Vector(b), i / n); R.beam((p.x, p.y, TOP), (p.x, p.y, TOP + 1.05), 0.07, C['white'])
# --- accommodation block (front, shore side) : 3 storeys, lit windows, PSY-CORP sign on top ---
AX0, AX1, AY0, AY1 = -7.5, 7.5, -11.4, -5.0
for k, (z0, z1, inset) in enumerate(((TOP, TOP + 3.0, 0.0), (TOP + 3.0, TOP + 6.0, 0.4), (TOP + 6.0, TOP + 8.6, 1.4))):
    R.box((AX0 + inset, AY0 + inset * 0.5, z0), (AX1 - inset, AY1 - inset * 0.3, z1), C['paint'] if k != 1 else C['white'])
    R.box((AX0 + inset - 0.15, AY0 + inset * 0.5 - 0.15, z1 - 0.25), (AX1 - inset + 0.15, AY1 - inset * 0.3 + 0.15, z1), C['iron'])
    # windows on the front (y = AY0+inset*0.5) and on the two sides
    yf = AY0 + inset * 0.5 - 0.03; nwin = 6 if k < 2 else 4
    xs = [AX0 + inset + (i + 0.5) * (AX1 - AX0 - 2 * inset) / nwin for i in range(nwin)]
    for i, x in enumerate(xs):
        lit = (k * 7 + i * 3) % 5 != 0        # a few dark windows
        L.quad(((x - 0.55, yf, z0 + 1.0), (x + 0.55, yf, z0 + 1.0), (x + 0.55, yf, z0 + 2.1), (x - 0.55, yf, z0 + 2.1)), G['win'] if lit else (0.0, 0.0, 0.0)) if lit else \
            R.quad(((x - 0.55, yf, z0 + 1.0), (x + 0.55, yf, z0 + 1.0), (x + 0.55, yf, z0 + 2.1), (x - 0.55, yf, z0 + 2.1)), C['dark'])
    for sx in (-1, 1):
        xw = (AX1 - inset + 0.03) if sx > 0 else (AX0 + inset - 0.03)
        for j, yc in enumerate((AY0 + 1.8, AY0 + 4.2)):
            pts = [(xw, yc - 0.55, z0 + 1.0), (xw, yc + 0.55, z0 + 1.0), (xw, yc + 0.55, z0 + 2.1), (xw, yc - 0.55, z0 + 2.1)]
            if sx < 0: pts = pts[::-1]
            if (k + j + (sx > 0)) % 3: L.quad(pts, G['win'])
            else: R.quad(pts, C['dark'])
ROOF = TOP + 8.6
# --- helideck on the accommodation roof (octagon, cantilevered toward the shore) ---
hc = Vector((0, -9.2, ROOF + 0.6)); hr = 6.0
R.cyl(hc - Vector((0, 0, 0.35)), hc, hr, hr, 12, C['pad'], caps=True)
R.cyl(hc + Vector((0, 0, 0.01)), hc + Vector((0, 0, 0.02)), 2.2, 2.2, 12, C['stripe'])
for a in range(0, 360, 90):
    v = Vector((math.cos(math.radians(a + 45)), math.sin(math.radians(a + 45)), 0))
    R.beam(hc - Vector((0, 0, 0.35)) + v * (hr - 0.4), Vector((v.x * 4.5, -6.5 + v.y * 1.5, ROOF)), 0.3, C['iron'])
# --- PSY-CORP sign: dark board on two posts on the helideck's shore edge + glowing letters ---
SB = (-5.2, -15.0, ROOF + 1.6, 5.2, ROOF + 4.0)
R.box((SB[0], SB[1] - 0.15, SB[2]), (SB[3], SB[1] + 0.15, SB[4]), C['sign'])
R.box((SB[0] - 0.12, SB[1] - 0.2, SB[2] - 0.12), (SB[3] + 0.12, SB[1] + 0.2, SB[2]), C['iron'])
for x in (-3.8, 3.8): R.beam((x, SB[1], ROOF + 0.25), (x, SB[1], SB[2]), 0.25, C['iron'])
txt_c = bpy.data.curves.new('PSYCORP_SignText', 'FONT'); txt_c.body = 'PSY-CORP'
txt_c.font = bpy.data.fonts.load(FONT); txt_c.size = 2.05; txt_c.align_x = 'CENTER'; txt_c.align_y = 'CENTER'; txt_c.resolution_u = 1
txt_c.extrude = 0.0
to = bpy.data.objects.new('tmp_text', txt_c); sc.collection.objects.link(to)
to.rotation_euler = (math.radians(90), 0, 0); to.location = (0, SB[1] - 0.2, (SB[2] + SB[4]) / 2 - 0.05)
bpy.context.view_layer.update()
dg = bpy.context.evaluated_depsgraph_get(); tm = to.evaluated_get(dg).to_mesh()
tb = bmesh.new(); tb.from_mesh(tm); tb.transform(to.matrix_world); to.evaluated_get(dg).to_mesh_clear()
bmesh.ops.dissolve_limit(tb, angle_limit=math.radians(1), verts=tb.verts[:], edges=tb.edges[:])
tmp = bpy.data.meshes.new('tmp'); tb.to_mesh(tmp); tb.free(); L.bm.faces.ensure_lookup_table(); nf0 = len(L.bm.faces); L.bm.from_mesh(tmp); L.bm.faces.index_update()
for f in L.bm.faces:
    if f.index >= nf0:
        for l in f.loops: l[L.col] = (*G['sign'], 1.0)
        f.material_index = L.matmap[tuple(G['sign'])]
bpy.data.objects.remove(to); bpy.data.meshes.remove(tmp)
# a pale "eye" roundel left of nothing - keep it simple: two lit dots either side of the word (the PSY-CORP eye mark)
for x in (-4.6, 4.6):
    L.cyl((x, SB[1] - 0.17, (SB[2] + SB[4]) / 2), (x, SB[1] - 0.2, (SB[2] + SB[4]) / 2), 0.32, 0.32, 8, G['sign'], caps=True)
# --- derrick (lattice pyramid) mid-deck, slightly seaward ---
dcx, dcy, base, hb, ht, H = 0.0, 4.0, TOP, 3.4, 0.9, 24.0
crn = lambda z, h: [Vector((dcx + sx * h, dcy + sy * h, z)) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
R.box((dcx - 4.2, dcy - 4.2, TOP), (dcx + 4.2, dcy + 4.2, TOP + 2.2), C['paint'])   # drill floor
levels = [base + 2.2 + H * t for t in (0, 0.22, 0.44, 0.64, 0.82, 1.0)]
rings = [crn(z, hb + (ht - hb) * (z - levels[0]) / H) for z in levels]
for i in range(4):
    R.beam(rings[0][i], rings[-1][i], 0.32, C['red'] if i % 2 else C['iron'])
for li, rg in enumerate(rings[1:], 1):
    for i in range(4):
        R.beam(rg[i], rg[(i + 1) % 4], 0.18, C['iron'])
        R.beam(rings[li - 1][i], rg[(i + 1) % 4], 0.14, C['iron'])
R.box((dcx - 1.4, dcy - 1.4, levels[-1]), (dcx + 1.4, dcy + 1.4, levels[-1] + 1.2), C['red'])   # crown block
L.cyl((dcx, dcy, levels[-1] + 1.2), (dcx, dcy, levels[-1] + 1.6), 0.35, 0.25, 6, G['beacon'], caps=True)
# --- crane on the seaward-east corner, boom slewed toward the shore-east ---
cp = Vector((6.4, 9.4, TOP))
R.cyl(cp, cp + Vector((0, 0, 4.0)), 1.0, 0.9, 10, C['stripe'])
R.box(cp + Vector((-1.4, -1.0, 4.0)), cp + Vector((1.4, 1.8, 6.4)), C['stripe'])
R.quad((cp + Vector((-1.42, -1.02, 5.0)), cp + Vector((-1.42, 0.2, 5.0)), cp + Vector((-1.42, 0.2, 6.1)), cp + Vector((-1.42, -1.02, 6.1))), C['dark'])
bf = cp + Vector((0, -0.6, 5.0)); bt = cp + Vector((-9.0, -15.0, 15.5))     # boom over the deck toward the front-west
side = (bt - bf).cross(Vector((0, 0, 1))).normalized() * 0.55
up = (bt - bf).cross(side).normalized() * -0.55
chords = [bf + side, bf - side, bf + up * 1.6]
tips = [bt + side * 0.3, bt - side * 0.3, bt + up * 0.4]
for a, b in zip(chords, tips): R.beam(a, b, 0.16, C['stripe'])
for t in range(1, 7):
    p0 = [a.lerp(b, (t - 1) / 7) for a, b in zip(chords, tips)]; p1 = [a.lerp(b, t / 7) for a, b in zip(chords, tips)]
    R.beam(p0[0], p1[1], 0.09, C['stripe']); R.beam(p0[1], p1[2], 0.09, C['stripe'])
R.beam(bt, bt - Vector((0, 0, 8.0)), 0.06, C['dark'])      # hook cable
R.box(bt - Vector((0.3, 0.3, 8.8)), bt - Vector((-0.3, -0.3, 8.0)), C['stripe'])
R.beam(cp + Vector((0, 0.6, 6.4)), cp + Vector((0, 0.8, 9.5)), 0.2, C['iron'])  # A-frame
R.beam(cp + Vector((0, 0.8, 9.5)), bt, 0.05, C['dark'])
# --- flare boom (seaward, west) with a small flame ---
fb0 = Vector((-7.0, 12.0, TOP + 1.0)); fb1 = Vector((-8.6, 23.0, TOP + 9.0))
for off in (Vector((0, 0, 0)), Vector((0.5, -0.4, -0.9))):
    R.beam(fb0 + off, fb1 + off * 0.3, 0.2, C['iron'])
for t in range(1, 6):
    a = fb0.lerp(fb1, (t - 1) / 6); b = (fb0 + Vector((0.5, -0.4, -0.9))).lerp(fb1, t / 6); R.beam(a, b, 0.1, C['iron'])
R.cyl(fb1, fb1 + Vector((0, 0, 0.8)), 0.4, 0.35, 8, C['dark'])
L.cyl(fb1 + Vector((0, 0, 0.8)), fb1 + Vector((0.4, 0.3, 3.0)), 0.55, 0.05, 6, G['flare'])
# --- deck clutter: tanks, a shed, pipe rack ---
for i, (x, y) in enumerate(((-6.0, 1.0), (-6.0, 4.0), (-6.0, 7.0))):
    R.cyl((x, y, TOP + 0.9), (x, y + 0.01, TOP + 0.9), 0.01, 0.01, 3, C['iron']) if False else None
    R.cyl((x - 1.6, y, TOP + 1.0), (x + 1.6, y, TOP + 1.0), 1.0, 1.0, 8, C['white'] if i != 1 else C['lichen'], caps=True)
R.box((4.0, -4.6, TOP), (8.6, -0.8, TOP + 3.0), C['lichen'])
R.box((3.8, -4.8, TOP + 3.0), (8.8, -0.6, TOP + 3.3), C['iron'])
L.quad(((8.62, -3.6, TOP + 1.2), (8.62, -2.6, TOP + 1.2), (8.62, -2.6, TOP + 2.2), (8.62, -3.6, TOP + 2.2)), G['win'])
R.beam((-8.0, 9.5, TOP + 2.6), (4.5, 9.5, TOP + 2.6), 0.5, C['rust'])
R.beam((-8.0, 10.4, TOP + 2.6), (4.5, 10.4, TOP + 2.6), 0.5, C['iron'])
# --- boat landing + stairs down one front leg ---
R.box((-LX - 2.4, -LY - 2.6, 0.2), (-LX + 1.6, -LY - 1.0, 0.6), C['rust'])
for t in range(8):
    z = 0.6 + t * (DECK_Z - 1.0) / 8
    R.box((-LX - 2.2, -LY - 2.4 + t * 0.0, z), (-LX - 1.2, -LY - 1.2, z + 0.15), C['iron'])
R.beam((-LX - 1.7, -LY - 1.8, 0.6), (-LX - 1.7, -LY - 1.8, DECK_Z), 0.12, C['iron'])

rig = R.obj('PSYCORP_Rig', M_RIG); glow = L.obj('PSYCORP_Rig_Glow', M_GLOW)
# glTF cannot carry "emission = vertex colour": one fixed-colour emissive material per glow colour (4 surfaces)
gme = glow.data; _mi = [p.material_index for p in gme.polygons]; gme.materials.clear()
for ca in [a for a in gme.color_attributes if a.name != 'Col']: gme.color_attributes.remove(ca)
GM = {}
for key, cval in G.items():
    m = bpy.data.materials.new('GH_PsyCorp_Glow_' + key.capitalize()); m.use_nodes = True; b = m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = (*cval, 1); b.inputs['Emission Color'].default_value = (*cval, 1); b.inputs['Emission Strength'].default_value = 6.0
    gme.materials.append(m); GM[key] = len(gme.materials) - 1
for p_, i_ in zip(gme.polygons, _mi): p_.material_index = i_
if 'Col' in gme.color_attributes: gme.color_attributes.remove(gme.color_attributes['Col'])
bpy.data.materials.remove(M_GLOW)
root = bpy.data.objects.new('PSYCORP_RigRoot', None); sc.collection.objects.link(root)
rig.parent = glow.parent = root
root.location = PLACE; root.rotation_euler = (0, 0, YAW)
bpy.context.view_layer.update()
tris = {o.name: len(o.data.polygons) for o in (rig, glow)}
bb = [root.matrix_world @ Vector(c) for o in (rig, glow) for c in o.bound_box]
lo = Vector((min(v.x for v in bb), min(v.y for v in bb), min(v.z for v in bb))); hi = Vector((max(v.x for v in bb), max(v.y for v in bb), max(v.z for v in bb)))
print('TRIS', tris, sum(tris.values()), 'BB', tuple(round(c, 2) for c in lo), tuple(round(c, 2) for c in hi))
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUTD, 'psycorp_rig_v6.blend'))
# GLB: export with the root at the origin (Watcher places it), +Y up
root.location = (0, 0, 0); bpy.context.view_layer.update()
bpy.ops.export_scene.gltf(filepath=os.path.join(OUTD, 'psycorp_rig_v6.glb'), export_format='GLB', use_selection=False,
                          export_yup=True, export_apply=True, export_vertex_color='MATERIAL', export_lights=False, export_cameras=False, export_animations=False)
root.location = PLACE
json.dump(dict(tris=tris, tris_total=sum(tris.values()), bbox_blender_world=[[round(c, 2) for c in lo], [round(c, 2) for c in hi]]),
          open(os.path.join(ROOT, 'work', 'psycorp_build_v61.json'), 'w'), indent=1)
