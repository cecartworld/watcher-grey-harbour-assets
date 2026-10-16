# Lighthouse interior concept (CEC 10-16): tall enterable tower, keeper's quarters on the ground floor, a spiral stair
# up the wall to the lamp room. Low-poly, phone-light, murky Watcher palette. Not wired into main.tscn.
#   blender -b --factory-startup -P build_lighthouse_interior.py -- <out.glb> [preview.png]
# Furniture: Kenney Furniture Kit 2.0 (CC0, assets/lighthouse/kenney_furniture/), recoloured. Shell, stair, stove,
# logbook, lamp room: built here. Origin = tower axis at floor level, Y up in Godot; the door faces +Z (Godot).
import bpy, bmesh, math, sys, os
from mathutils import Vector
a = sys.argv[sys.argv.index("--") + 1:]
OUT = a[0]; PNG = a[1] if len(a) > 1 else None
KD = os.path.join(os.path.dirname(os.path.abspath(OUT)), "kenney_furniture")
bpy.ops.wm.read_factory_settings(use_empty=True)
R0, R1, H, LAMP = 3.2, 2.4, 14.0, 14.0     # inner radius at floor / at the top, tower height, lamp-room floor
SIDES = 12
def mat(n, c, r=0.9, e=None, alpha=None):
    m = bpy.data.materials.new(n); m.use_nodes = True; b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*c, 1); b.inputs["Roughness"].default_value = r
    if e: b.inputs["Emission Color"].default_value = (*e, 1); b.inputs["Emission Strength"].default_value = 3.0
    if alpha is not None:
        b.inputs["Alpha"].default_value = alpha; m.blend_method = "BLEND"
        try: m.surface_render_method = "BLENDED"
        except Exception: pass
    return m
M = {"stone": mat("LHI_Stone", (0.16, 0.16, 0.16)), "plaster": mat("LHI_Plaster", (0.24, 0.23, 0.21)),
     "wood": mat("LHI_Wood", (0.13, 0.085, 0.055)), "wooddk": mat("LHI_WoodDark", (0.07, 0.05, 0.035)),
     "iron": mat("LHI_Iron", (0.05, 0.055, 0.06), 0.6), "cloth": mat("LHI_Cloth", (0.09, 0.12, 0.16)),
     "paper": mat("LHI_Paper", (0.42, 0.38, 0.30)), "brass": mat("LHI_Brass", (0.30, 0.22, 0.10), 0.4),
     "glass": mat("LHI_Glass", (0.20, 0.25, 0.29), 0.08, alpha=0.3), "glow": mat("LHI_LampGlow", (0.5, 0.42, 0.25), e=(1.0, 0.8, 0.45)),
     "ember": mat("LHI_Ember", (0.3, 0.1, 0.03), e=(0.9, 0.3, 0.08))}
def obj(name, bm, m):
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free(); me.materials.append(M[m])
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o); return o
def box(name, size, loc, m, rotz=0.0):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=size, verts=bm.verts)
    bmesh.ops.rotate(bm, cent=(0, 0, 0), matrix=__import__("mathutils").Matrix.Rotation(rotz, 3, "Z"), verts=bm.verts)
    bmesh.ops.translate(bm, vec=loc, verts=bm.verts); return obj(name, bm, m)
def cyl(name, r1, r2, h, loc, m, seg=12, cap=True):
    bm = bmesh.new(); bmesh.ops.create_cone(bm, cap_ends=cap, segments=seg, radius1=r1, radius2=r2, depth=h)
    bmesh.ops.translate(bm, vec=(loc[0], loc[1], loc[2] + h / 2), verts=bm.verts); return obj(name, bm, m)
# --- shell: tapered 12-sided tube seen from inside (normals in), door gap at -Y (Blender) = +Z Godot, two windows
bm = bmesh.new()
rings = [0.0, 1.0, 2.2, 7.0, 7.8, H]
vs = [[bm.verts.new(((R0 + (R1 - R0) * z / H) * math.cos(2 * math.pi * i / SIDES),
                     (R0 + (R1 - R0) * z / H) * math.sin(2 * math.pi * i / SIDES), z)) for i in range(SIDES)] for z in rings]
door_i, win = 9, {(3, 3), (1, 3), (6, 1)}           # side 9 ~ -Y; (side, ring band) = window openings
for k in range(len(rings) - 1):
    for i in range(SIDES):
        if (i == door_i and k <= 1) or (i, k) in win: continue
        bm.faces.new((vs[k][i], vs[k + 1][i], vs[k + 1][(i + 1) % SIDES], vs[k][(i + 1) % SIDES]))
obj("LH_Int_Walls", bm, "plaster")
cyl("LH_Int_Floor", R0, R0, 0.05, (0, 0, -0.05), "stone", SIDES)
cyl("LH_Int_LampFloor", R1, R1, 0.12, (0, 0, LAMP - 0.12), "wooddk", SIDES)
# --- spiral stair along the wall: 64 treads, one and a half turns, up to the lamp-room hatch
N = 64
for s in range(N):
    z = (s + 1) * LAMP / N; t = 0.15 * math.pi + s / N * 3.0 * math.pi
    r = (R0 + (R1 - R0) * z / H) - 0.55
    box("LH_Int_Stair_%02d" % s, (1.0, 0.36, 0.06), (r * math.cos(t), r * math.sin(t), z - 0.03), "wood", t)
st = [o for o in bpy.data.objects if o.name.startswith("LH_Int_Stair_")]
cyl("LH_Int_StairNewel", 0.0, 0.0, 0.01, (0, 0, 0), "iron")  # placeholder removed below
bpy.data.objects.remove(bpy.data.objects["LH_Int_StairNewel"])
# handrail: iron posts on the open (inner) edge of every 4th tread
for s in range(0, N, 4):
    z = (s + 1) * LAMP / N; t = 0.15 * math.pi + s / N * 3.0 * math.pi; r = (R0 + (R1 - R0) * z / H) - 1.0
    cyl("LH_Int_RailPost_%02d" % s, 0.02, 0.02, 0.9, (r * math.cos(t), r * math.sin(t), z), "iron", 6, False)
# --- keeper's quarters (ground floor): Kenney furniture, recoloured
def kenney(fn, loc, rotz, scale=1.0, recol=None):
    before = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=os.path.join(KD, fn))
    new = [o for o in bpy.data.objects if o not in before]
    root = [o for o in new if o.parent is None]
    for o in root: o.location = loc; o.rotation_euler = (0, 0, rotz); o.scale = (scale,) * 3
    for o in new:
        if o.type == "MESH":
            for i, sl in enumerate(o.material_slots):
                n = (sl.material.name if sl.material else "").lower()
                sl.material = M[(recol or {}).get(n.split(".")[0], "wood")] if recol is not None else M["wood"]
            o.name = "LH_Int_" + fn[:-4]
    return new
def dims(new):
    vs = [o.matrix_world @ Vector(c) for o in new if o.type == "MESH" for c in o.bound_box]
    return [round(max(v[i] for v in vs) - min(v[i] for v in vs), 2) for i in range(3)]
for fn, loc, rz, rc in [("bedSingle.glb", (1.6, 1.0, 0), math.radians(-30), {"_defaultmat": "wood", "carpet": "cloth", "carpetwhite": "paper", "wood": "wood"}),
                        ("desk.glb", (-1.9, 1.2, 0), math.radians(60), None),
                        ("chairDesk.glb", (-1.3, 0.8, 0), math.radians(240), None),
                        ("bookcaseOpenLow.glb", (-2.4, -0.6, 0), math.radians(90), None),
                        ("rugRound.glb", (0.2, 0.3, 0), 0, {}),
                        ("lampRoundTable.glb", (-2.0, 1.55, 0.77), 0, {})]:
    new = kenney(fn, loc, rz, 2.0, rc)   # Kenney furniture kit is ~0.5 m-scale
    if fn == "rugRound.glb":
        for o in new:
            if o.type == "MESH": o.data.materials.clear(); o.data.materials.append(M["cloth"])
    if fn == "lampRoundTable.glb":
        for o in new:
            if o.type == "MESH": o.data.materials.clear(); o.data.materials.append(M["glow"])
    print("kenney", fn, dims(new))
# pot-belly stove + flue (own), logbook on the desk (own)
cyl("LH_Int_Stove", 0.32, 0.26, 0.75, (1.9, -1.4, 0.0), "iron", 10)
cyl("LH_Int_StoveFire", 0.12, 0.12, 0.02, (1.9, -1.72, 0.25), "ember", 8)
cyl("LH_Int_StoveFlue", 0.07, 0.07, 6.2, (1.9, -1.4, 0.75), "iron", 8, False)
d = [o for o in bpy.data.objects if o.name.startswith("LH_Int_desk")]
top = max((o.matrix_world @ Vector(c)).z for o in d if o.type == "MESH" for c in o.bound_box) if d else 0.75
box("LH_Int_Logbook", (0.32, 0.24, 0.05), (-1.95, 1.15, top + 0.025), "cloth", math.radians(60))
box("LH_Int_LogbookPages", (0.30, 0.22, 0.04), (-1.95, 1.15, top + 0.03), "paper", math.radians(60))
# --- lamp room: glazed ring, iron mullions, brass lens on a pedestal, cone roof
cyl("LH_Int_LampGlass", R1, R1, 2.2, (0, 0, LAMP), "glass", SIDES, False)
for i in range(SIDES):
    t = 2 * math.pi * i / SIDES
    box("LH_Int_Mullion_%02d" % i, (0.06, 0.06, 2.2), (R1 * math.cos(t), R1 * math.sin(t), LAMP + 1.1), "iron", t)
cyl("LH_Int_LensPedestal", 0.35, 0.3, 0.9, (0, 0, LAMP), "iron", 8)
cyl("LH_Int_Lens", 0.45, 0.45, 0.9, (0, 0, LAMP + 0.9), "brass", 10)
cyl("LH_Int_LampLight", 0.18, 0.18, 0.5, (0, 0, LAMP + 1.1), "glow", 8)
cyl("LH_Int_LampRoof", R1 + 0.25, 0.1, 1.4, (0, 0, LAMP + 2.2), "iron", SIDES)
for o in bpy.data.objects: o.select_set(o.type == "MESH")
bpy.ops.export_scene.gltf(filepath=OUT, export_format="GLB", use_selection=True, export_apply=True, export_yup=True)
print("faces", sum(len(o.data.polygons) for o in bpy.data.objects if o.type == "MESH"))
if PNG:   # cut-away preview: hide the door-side half of the wall by a camera inside-ish, plus a dim warm light
    sc = bpy.context.scene; sc.render.engine = "BLENDER_EEVEE_NEXT" if "BLENDER_EEVEE_NEXT" in [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items] else "BLENDER_EEVEE"
    sc.render.resolution_x, sc.render.resolution_y = 900, 1400
    w = bpy.data.worlds.new("W"); w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (0.03, 0.035, 0.045, 1); sc.world = w
    walls = bpy.data.objects["LH_Int_Walls"]; walls.hide_render = False
    # cutaway: duplicate-free trick, delete wall faces facing the camera in the preview only
    me = walls.data; bm = bmesh.new(); bm.from_mesh(me)
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if f.calc_center_median().y < -0.5], context="FACES"); bm.to_mesh(me); bm.free()
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam
    cam.location = (0, -15.0, 6.5); cam.rotation_euler = (math.radians(88), 0, 0); cam.data.lens = 22
    for loc, en, col in [((0, 0, 2.4), 120, (1.0, 0.75, 0.45)), ((0, 0, LAMP + 1.2), 150, (1.0, 0.85, 0.55)), ((0, -6, 8), 400, (0.55, 0.65, 0.8))]:
        L = bpy.data.objects.new("L", bpy.data.lights.new("L", "POINT")); L.data.energy = en; L.data.color = col; L.location = loc; sc.collection.objects.link(L)
    sc.render.filepath = PNG; bpy.ops.render.render(write_still=True)
    # second still: the keeper's quarters close up
    cam.location = (0, -6.5, 2.6); cam.rotation_euler = (math.radians(72), 0, 0); cam.data.lens = 20
    sc.render.resolution_x, sc.render.resolution_y = 1280, 800
    sc.render.filepath = PNG.replace(".png", "-quarters.png"); bpy.ops.render.render(write_still=True)
