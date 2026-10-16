# Grey Harbour v3 town -> game GLB for godot-pier.
#   blender -b -t 2 -P tools/blender/build_town.py -- ../world-expansion/harbour-world-v3-expansion.glb assets/town/town.glb assets/town/town_lamps.json
#   v5 (1 Oct 2026): blender -b -t 2 -P tools/blender/build_town.py -- ../world-expansion-v5-townsfolk/harbour-world-v5-expansion.glb assets/town/town.glb assets/town/town_lamps.json
#   v6 (2 Oct 2026): tools/v6/import_ops_v6.sh runs it on ../world-expansion-v6/harbour-world-v6-expansion.glb (v6.1: same command)
# Reads the expansion GLB (new parts only, same frame as harbour-set.glb; never modified), then:
#  * sorts its 411 meshes into Ground / Walls / Solid (collide) and Dressing (no collision),
#  * joins each class per 24 m grid cell (411 draw calls -> a few dozen) and names the colliding chunks "-col",
#    so Godot's importer builds a trimesh StaticBody for each,
#  * writes the lamp-head positions (Godot coordinates) to a JSON so the game can light some of them.
# Round 2 (period look, 1840s-1920s):
#  * repaints every vertex colour into a period palette (brick, painted clapboard, tarred sheds, slate, granite,
#    timber, iron, gilt lettering) and stores a surface "kind" in the vertex alpha that shaders/town_period.gdshader
#    turns into soft procedural brick / clapboard / setts / planks / small-pane glazing / awning stripes / slate,
#  * replaces the 134 separate quay flags + plaza setts (gaps and height steps = dashed ink lines) with one flat
#    welded "TownCobbles" ground per cell,
#  * makes sign boards solid (no mirrored text from behind) and rebuilds the chandler's bracket sign and the
#    Bureau kiosk sign as double-sided lettering in Crimson Text Bold (SIL OFL 1.1),
#  * writes the cliff-stair flights + landings to the JSON for the game's invisible ramps (the stepped flights, the
#    landings and the terrain skin around them don't collide), and decimates dense single-paint props for mobile.
import bpy, sys, json, re, math
from mathutils import Vector, Matrix

argv = sys.argv[sys.argv.index("--") + 1:]
SRC, OUT, LAMPS = argv[0], argv[1], argv[2]
CELL = 24.0

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=SRC)
objs = [o for o in bpy.context.scene.objects if o.type == "MESH"]
print("imported meshes:", len(objs))
# Grey Harbour v4 (../world-expansion-v4/harbour-world-v4-expansion.glb): Ops' 1840s fronts (V4F_*), continuous paving,
# the beach booth and stair-top fix. v4 ships its own simple colliders (harbour-world-v4-colliders.glb), so in v4 mode
# no chunk gets the "-col" (trimesh) suffix and the stair-corridor terrain cut is skipped.
V4 = any("V4F_" in o.name for o in objs) or "--v4" in sys.argv
print("v4 mode:", V4)
V5 = any("V5_" in o.name for o in objs)   # v5: Ops' pier fix (wall joint, bents, seabed), boardwalk berms, Bureau of Sand
print("v5 mode:", V5)
V6 = any("V6_" in o.name for o in objs)   # v6: Ops' timber canopy over the Arcade (ex-Tavern) door, stair-top steps, un-mirrored signs, v6 palette
print("v6 mode:", V6)
# ---- modern items out: telephone poles and their overhead wires read as 20th-century street clutter
MODERN = re.compile(r"TelephonePole|PhoneWire|TavernPorch|GH_BUREAU_")   # v5: the Bureau of Sand is instanced on its own (scripts/bureau_of_sand.gd) so its roof / front wall can be hidden   # round 3: the tavern porches give way to a period awning built in scripts/period_dressing.gd
for o in [o for o in objs if MODERN.search(o.name)]:
    objs.remove(o); bpy.data.objects.remove(o, do_unlink=True)
print("modern items removed; meshes now", len(objs))
import bmesh
from collections import defaultdict
FONT = "/usr/share/fonts/truetype/sand-box/google/Crimson Text/CrimsonText-Bold.ttf"

COBBLE = re.compile(r"QuayFlag|PlazaSett|PierJointFlag")
GROUND = re.compile(r"_Land\b|ShingleBank|WaterStep|BeachBoardwalk|BeachStepBridge|BoathouseWalk|BoathouseSlipway")
NOCOL = re.compile(r"CliffStair|StairCliffSkin|StairLanding|Grass|Moss|HungNet|PhoneWire|SignText|SignBoard|MessageBottle|Reed|Rowboat|Sloop|HarbourBuoy|Flagpole|Awning|StairRail|BeachRail|BoathouseRail")
WALLS = re.compile(r"V4F_|_Body|_Roof|SeaWall(?!Bench)|RetainingWall|CliffWall|CliffSpire|CoveStack|NetShed|BaitShed|Cottage|CoalShed|PrivyShed|LookoutShed|BoathouseWalls|BoathouseFrame|BoathouseRoof|Door|Shutter|Porch|ChandleryWindow|FireEscape")
LAMP = re.compile(r"StreetLamp|PierHeadLamp|LanternPost|CliffLamp")

# Sign texts that read mirrored from their front in the source GLB (checked with front-on renders on 1 Oct 2026):
# reflect them across their own centre, along the sign's horizontal axis. TAVERN (front) reads correctly; the
# Bureau kiosk and the chandler's bracket sign (ROPE / NETS / OIL) run vertically and are left as they are.
MIRROR = ["GH_EXP_SignText_Boathouse", "GH_EXP_SignText_Chand", "GH_EXP_SignText_Times", "GH_EXP_SignText_Tavern_b", "GH_EXP_SignText_WH"]
if V6:   # Ops un-mirrored CHANDLER (+ _s) and TIMES in the source; flipping them again would mirror them back
    MIRROR = [m for m in MIRROR if m not in ("GH_EXP_SignText_Chand", "GH_EXP_SignText_Chand_s", "GH_EXP_SignText_Times")]

def unmirror(o):
    import bmesh
    M = o.matrix_world; Mi = M.inverted()
    n = Vector()
    for p in o.data.polygons:
        n += (M.to_3x3() @ p.normal) * p.area
    n.z = 0.0; n.normalize()
    t = Vector((-n.y, n.x, 0.0))
    ws = [M @ v.co for v in o.data.vertices]
    c = sum(ws, Vector()) / len(ws)
    for v, w in zip(o.data.vertices, ws):
        v.co = Mi @ (w - 2.0 * (w - c).dot(t) * t)
    bm = bmesh.new(); bm.from_mesh(o.data)
    bmesh.ops.reverse_faces(bm, faces=bm.faces[:])
    bm.to_mesh(o.data); bm.free(); o.data.update()

for o in objs:
    if o.name.split(".")[0] in MIRROR:
        unmirror(o)
        print("unmirrored", o.name)


# ---------------------------------------------------------------- period palette + surface kinds (vertex alpha)
PLAIN, CLAP, BRICK, ASHLAR, COBBLE_K, PLANK, VPLANK, GLASS, STRIPE, SLATE = 1.0, 0.9, 0.8, 0.7, 0.6, 0.5, 0.4, 0.3, 0.2, 0.1
def L(h):   # sRGB hex -> linear rgb
    h = h.lstrip("#"); c = [int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4)]
    return tuple(x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c)
def shash(t): return sum(ord(ch) * (i + 1) for i, ch in enumerate(t))
CNAME = next((o.data.color_attributes.active_color.name for o in objs if o.data.color_attributes.active_color), "Color")
print("colour attribute:", CNAME)
def lum(c): return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]
def otype(name):
    t = re.sub(r"^GH_(PF|EXP)_", "", name.split(".")[0])
    return t
# building shells: (wall colour, wall kind, trim colour)
BUILD = {"Tavern": ("#6e2f26", BRICK, "#d8ccb0"), "WarehouseNo3": ("#5a2a22", BRICK, "#2e3b33"),
         "Chandlery": ("#7a5634", CLAP, "#3e2b1d"), "GreyHarbourTimes": ("#5e6e64", CLAP, "#e2d9c0"),
         "BackWarehouse": ("#7a7266", ASHLAR, "#3a3029")}
SIGNB = {"Boathouse": "#2f4a3a", "Bureau": "#263a52", "Chand": "#5a2422", "Times": "#1f3328", "WH": "#3a2a1e"}
DOORS = ["#2f4a3a", "#5a2422", "#263a52", "#4a3524"]
def rule(t):
    """returns f(c, rel) -> (rgb, kind) for one object type; rel = vertex luminance / object mean"""
    m = re.match(r"(Tavern|WarehouseNo3|Chandlery|GreyHarbourTimes|BackWarehouse)_(Body|Roof)", t)
    if m:
        wall, kind, trim = BUILD[m.group(1)]
        if m.group(2) == "Roof":
            return lambda c, r: (L("#3d434c"), SLATE)
        # the shells use 9 flat source tones (checked with a false-colour render): 0.02 window glass, 0.089 window
        # frames, 0.051 fascia band, 0.08 recess floor / soffits, 0.138 the open ground-floor recess (the modern
        # cafe front -> glazed small-pane shopfront), 0.171 / 0.323 / 0.283 walls, 0.242 pilasters and surrounds
        SRC = {0.02: "glass", 0.089: "trim", 0.051: "fascia", 0.08: "floor", 0.138: "shop", 0.171: "wall",
               0.323: "wall", 0.283: "wall2", 0.242: "trim"}
        def f(c, r):
            k = SRC[min(SRC, key=lambda v: abs(v - c[0]))]
            if k == "glass" or k == "shop": return (L("#232a30"), GLASS)
            if k == "trim": return (L(trim), PLAIN)
            if k == "fascia": return (L("#22352b"), PLAIN)
            if k == "floor": return (L("#4a3a2b"), PLANK)
            if k == "wall2": return (tuple(x * 0.85 for x in L(wall)), kind)
            return (L(wall), kind)
        return f
    if "TavernCanopy" in t:   # v6: Ops' bracketed timber plank canopy (Arcade_front style) over the Arcade door
        return lambda c, r: (L("#4f3d31"), PLANK) if r > 0.75 else (L("#2b221d"), PLAIN)
    if "StairTopSteps" in t:
        return lambda c, r: (L("#5d4c3b"), PLANK)
    if "PierShack_Door" in t:   # v6.1 baked shack door: godot-pier's approved red (pier_shed.gd's 0.46/0.17/0.12), dark iron
        return lambda c, r: (L("#151515"), PLAIN) if lum(c) < 0.004 else (L("#752b1f"), VPLANK)
    if re.search(r"Door", t):
        col = DOORS[shash(t) % len(DOORS)]
        return lambda c, r: (L("#151515"), PLAIN) if lum(c) < 0.004 else (L(col), VPLANK)
    if "WarehouseShutter" in t: return lambda c, r: (L("#5b4632"), VPLANK) if lum(c) > 0.01 else (L("#2a2018"), PLAIN)
    if "Porch" in t:   # shopfront canopies: striped canvas (oxblood / cream) on dark timber posts
        col = "#7a2a26" if shash(t) % 3 else "#2f4a3a"
        return lambda c, r: (L("#3a2c20"), PLAIN) if lum(c) < 0.05 else (L(col), STRIPE)
    if "ChandleryAwning" in t: return lambda c, r: (L("#8a2e2a"), STRIPE)
    if "ChandleryWindow" in t: return lambda c, r: (L("#232a30"), GLASS) if r < 1.8 else (L("#3a2c20"), PLAIN)
    if "FishStall" in t: return lambda c, r: (L("#2f4a3a"), STRIPE) if r > 1.1 else (L("#5a4634"), PLANK)
    if re.search(r"SeaWall(?!Bench)|RetainingWall|CliffWall", t): return lambda c, r: (L("#77716a"), ASHLAR)
    if t == "Land": return lambda c, r: (L("#5f5c52"), PLAIN)
    if "V5_PierMain_Bent" in t: return lambda c, r: (L("#4a3a2b") if r > 0.8 else L("#2e241b"), PLAIN)   # v5 retrofit bents: tarred timber
    if "V5_PierSeabed" in t: return lambda c, r: (L("#5e574c") if r > 0.9 else L("#4a463e"), PLAIN)
    if re.match(r"Beach_|Beach$", t) or "ShingleBank" in t or "BoardwalkBerm" in t: return lambda c, r: (L("#857a66") if r > 0.9 else L("#5e574c"), PLAIN)
    if re.search(r"Boardwalk|StairLanding|BoathouseWalk|StepBridge|Slipway|CliffStair|WaterStepTread|WaterStep", t):
        return lambda c, r: (L("#5d4c3b"), PLANK)
    if re.search(r"NetShed|BaitShed|CoalShed|LookoutShed|PrivyShed", t):
        wall = "#2c2a27" if shash(t) % 2 else "#6a3428"
        return lambda c, r: (L(wall), CLAP) if lum(c) > 0.02 else (L("#cfc6b0"), PLAIN)
    if "Cottage" in t: return lambda c, r: (L("#c2baa6"), CLAP) if lum(c) > 0.02 else (L("#2c2a27"), PLAIN)
    if "BoathouseWalls" in t: return lambda c, r: (L("#4b3d30"), CLAP)
    if "BoathouseRoof" in t: return lambda c, r: (L("#3d434c"), SLATE)
    if re.search(r"BoathouseFrame|BoathousePile|QuayNetRack|BeachNetRack|TavernSignPost|Bench|LookoutFlagpole", t):
        return lambda c, r: (L("#4a3a2b") if r > 0.8 else L("#2e241b"), PLAIN)
    if re.search(r"Barrel|barrel|Crate|cargo|freight|timber|ChandStock|Firewood|Wheelbarrow|RainTrough", t):
        return lambda c, r: (tuple(a + (b - a) * min(max((r - 0.5) / 1.2, 0), 1) for a, b in zip(L("#3a2a1e"), L("#9a7650"))), PLAIN)
    if "Sack" in t: return lambda c, r: (L("#8b7a5c"), PLAIN)
    if re.search(r"StreetLamp|LanternPost|CliffLamp|PierHeadLamp", t):
        return lambda c, r: (L("#9a7a3a"), PLAIN) if lum(c) > 0.03 else (L("#1d1f22"), PLAIN)
    if "TelephonePole" in t: return lambda c, r: (L("#3e3226"), PLAIN) if lum(c) > 0.01 else (L("#1d1f22"), PLAIN)
    if re.search(r"PlazaAnchor", t): return lambda c, r: (L("#5b6063") if r < 1.5 else L("#72777a"), PLAIN)   # weathered iron, light enough for the ink to outline it in fog (was a black blob)
    if re.search(r"PhoneWire|StairRail|FireEscape|Bollard", t): return lambda c, r: (L("#1f2124") if r < 1.5 else L("#4a4c4f"), PLAIN)
    if t.startswith("SignBoard_"): return lambda c, r: (L(SIGNB.get(t.split("_", 1)[1], "#2f4a3a")), PLAIN)
    if t.startswith("SignText"): return lambda c, r: (L("#e3cf8e"), PLAIN)
    if "BureauOfSandKiosk" in t: return lambda c, r: (L("#3c5b58"), VPLANK) if lum(c) > 0.004 else (L("#1d1f22"), PLAIN)
    if "ChandlerySign" in t: return lambda c, r: (L("#1d1f22"), PLAIN)
    if re.search(r"Boulder|CliffSpire|CoveStack", t): return lambda c, r: (L("#4f4c48"), PLAIN)
    if "Grass" in t: return lambda c, r: (L("#56613f"), PLAIN)
    if "Moss" in t: return lambda c, r: (L("#4a5636"), PLAIN)
    if "HungNet" in t: return lambda c, r: (L("#5a5040"), PLAIN)
    if re.search(r"Rowboat|Sloop", t): return lambda c, r: (L("#6b5440") if r > 1.1 else L("#2a2522"), PLAIN)
    if "PlazaNoticeBoard" in t: return lambda c, r: (L("#d6ccb0"), PLAIN) if lum(c) > 0.05 else (L("#4a3a2b"), PLAIN)
    if "StoneTrough" in t: return lambda c, r: (L("#77716a"), ASHLAR)
    return None

# v6 look (Ops' look_v6.py family tints, AESTHETIC_REFERENCE.md): mauve-brown timber, cool blue-grey stone, mauve-grey
# sand. Applied at half strength on top of the game's period palette so the 1840s colours stay readable.
V6_WOOD, V6_STONE, V6_SAND = (0.85, 0.8, 0.82), (0.965, 0.985, 1.03), (1.02, 0.965, 1.04)
def v6_tint(t, k, rgb):
    if re.match(r"Beach_|Beach$", t) or "ShingleBank" in t or "BoardwalkBerm" in t or t == "Land": m = V6_SAND
    elif k in (PLANK, VPLANK) or re.search(r"Bent|Pile|Frame|Bench|NetRack|Barrel|Crate|Rowboat|Sloop|TavernCanopy", t): m = V6_WOOD
    elif k in (ASHLAR, SLATE, COBBLE_K) or re.search(r"Boulder|CliffSpire|CoveStack|SeaWall|Stone", t): m = V6_STONE
    else: return rgb
    return tuple(min(x * y, 1.0) for x, y in zip(rgb, m))

def repaint(o):
    t = otype(o.name); f = rule(t)
    me = o.data
    ca = me.color_attributes.active_color
    if ca is None:
        ca = me.color_attributes.new(CNAME, "FLOAT_COLOR", "CORNER")
    if ca.domain == "POINT":
        cols = [tuple(d.color) for d in ca.data]
        idx = [me.loops[i].vertex_index for i in range(len(me.loops))]
        loopc = [cols[i] for i in idx]
        me.color_attributes.remove(ca)
        ca = me.color_attributes.new(CNAME, "FLOAT_COLOR", "CORNER")
        for i, c in enumerate(loopc): ca.data[i].color = c
    me.color_attributes.active_color = ca
    cs = [tuple(d.color) for d in ca.data]
    if not cs: return
    mean = max(sum(lum(c) for c in cs) / len(cs), 1e-4)
    for i, c in enumerate(cs):
        r = lum(c) / mean
        if f is None:
            rgb, k = tuple(min(x * 1.35, 1.0) for x in c[:3]), PLAIN
        else:
            rgb, k = f(c, r)
            v = min(max(0.82 + 0.18 * r, 0.7), 1.25)
            rgb = tuple(min(x * v, 1.0) for x in rgb)
        if V6:
            rgb = v6_tint(t, k, rgb)
        ca.data[i].color = (rgb[0], rgb[1], rgb[2], k)

# ---- quay flags + plaza setts -> one flat welded quad per tile (top surface), cobble kind
for o in objs:
    if not COBBLE.search(o.name): continue
    if re.search(r"Street|Surface", o.name):
        # v4: already one continuous sheet; replace the painted joints (they'd ink as luminance edges) with the
        # plain sett colour + cobble kind, and let town_period.gdshader draw soft setts
        for ca in list(o.data.color_attributes): o.data.color_attributes.remove(ca)
        ca = o.data.color_attributes.new(CNAME, "FLOAT_COLOR", "CORNER")
        for d in ca.data: d.color = (v6_tint("", COBBLE_K, L("#6f6a62")) if V6 else L("#6f6a62")) + (COBBLE_K,)
        o.data.color_attributes.active_color = ca
        continue
    bb = [o.matrix_world @ Vector(c) for c in o.bound_box]
    x0, x1 = min(v.x for v in bb), max(v.x for v in bb); y0, y1 = min(v.y for v in bb), max(v.y for v in bb)
    z = max(v.z for v in bb)
    x0, x1, y0, y1 = (round(v * 2) / 2 for v in (x0, x1, y0, y1))   # snap to the 0.5 m grid so neighbours weld
    bm = bmesh.new()
    vs = [bm.verts.new(o.matrix_world.inverted() @ Vector(p)) for p in ((x0, y0, z), (x1, y0, z), (x1, y1, z), (x0, y1, z))]
    bm.faces.new(vs)
    bm.to_mesh(o.data); bm.free()
    for ca in list(o.data.color_attributes): o.data.color_attributes.remove(ca)
    ca = o.data.color_attributes.new(CNAME, "FLOAT_COLOR", "CORNER")
    for d in ca.data: d.color = L("#6f6a62") + (COBBLE_K,)
    o.data.color_attributes.active_color = ca

# ---- sign lettering sits on its board face; the boards get 4 cm thicker below (2 cm each side), so move each
# text 2.5 cm out along the board's thin axis first, or the board swallows part of it (".NDLER")
for o in objs:
    t = otype(o.name)
    if not t.startswith("SignText_"): continue
    key = t[len("SignText_"):].split("_")[0]
    bd = next((b for b in objs if otype(b.name) == "SignBoard_" + key), None)
    if bd is None: continue
    bw = [bd.matrix_world @ Vector(c) for c in bd.bound_box]
    lo = Vector([min(v[i] for v in bw) for i in range(3)]); hi = Vector([max(v[i] for v in bw) for i in range(3)])
    ax = min(range(3), key=lambda i: hi[i] - lo[i])
    tw = [o.matrix_world @ Vector(c) for c in o.bound_box]
    tc = sum(tw, Vector()) / 8.0
    sg = 1.0 if tc[ax] >= (lo[ax] + hi[ax]) / 2 else -1.0
    d = Vector((0, 0, 0)); d[ax] = 0.025 * sg
    o.matrix_world = Matrix.Translation(d) @ o.matrix_world
    print("sign text pushed out", o.name, "axis", ax, sg)

# ---- solid sign boards (4 cm thick, so text is never seen mirrored from behind)
for o in objs:
    if otype(o.name).startswith("SignBoard_"):
        mod = o.modifiers.new("solid", "SOLIDIFY"); mod.thickness = 0.04; mod.offset = 0.0
        bpy.context.view_layer.objects.active = o
        with bpy.context.temp_override(object=o, active_object=o):
            bpy.ops.object.modifier_apply(modifier="solid")

# ---- rebuilt lettering: double-sided, sitting on the board faces
def text_on(face_c, normal, width, height, body, name, size_cap):
    """lay a text mesh on a vertical face centred at face_c, facing `normal` (horizontal unit vector)"""
    cu = bpy.data.curves.new(name, "FONT"); cu.body = body
    cu.font = bpy.data.fonts.load(FONT, check_existing=True)
    cu.align_x = "CENTER"; cu.align_y = "CENTER"; cu.resolution_u = 2; cu.size = 1.0
    ob = bpy.data.objects.new(name, cu); bpy.context.scene.collection.objects.link(ob)
    bpy.context.view_layer.update()
    dims = ob.dimensions.copy()
    sc = min(width * 0.86 / max(dims.x, 1e-4), height * 0.7 / max(dims.y, 1e-4), size_cap)
    cu.size = sc
    # local text plane is XY facing +Z: rotate so +Z -> normal, +Y -> world up
    up = Vector((0, 0, 1)); right = up.cross(normal).normalized()
    from mathutils import Matrix
    R = Matrix((right, up, normal)).transposed().to_4x4()
    ob.matrix_world = Matrix.Translation(face_c + normal * 0.004) @ R
    bpy.context.view_layer.objects.active = ob
    for s_ in bpy.context.selected_objects: s_.select_set(False)
    ob.select_set(True)
    bpy.ops.object.convert(target="MESH")
    ob = bpy.context.view_layer.objects.active
    ca = ob.data.color_attributes.new(CNAME, "FLOAT_COLOR", "CORNER")
    for d in ca.data: d.color = L("#e3cf8e") + (PLAIN,)
    ob.data.color_attributes.active_color = ca
    ob.data.materials.append(objs[0].data.materials[0])
    return ob

def big_faces(o, axis_test):
    M = o.matrix_world; ps = [p for p in o.data.polygons if axis_test(M.to_3x3() @ p.normal)]
    if not ps: return None
    amax = max(p.area for p in ps); ps = [p for p in ps if p.area > amax * 0.5]
    pts = [M @ o.data.vertices[v].co for p in ps for v in p.vertices]
    return pts

new_signs = []
byname = {o.name.split(".")[0]: o for o in objs}
# chandler's bracket sign: hanging board faces +-X; lettering on both faces
cs = byname.get("GH_PF_ChandlerySign")
if cs:
    pts = big_faces(cs, lambda n: abs(n.x) > 0.9)
    ys = [p.y for p in pts]; zs = [p.z for p in pts]; xs = [p.x for p in pts]
    c = Vector(((min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2, (min(zs) + max(zs)) / 2))
    half = (max(xs) - min(xs)) / 2
    w, h = max(ys) - min(ys), max(zs) - min(zs)
    print("chandler board", c, w, h, half)
    for sg in (1, -1):
        n = Vector((sg, 0, 0))
        new_signs.append(text_on(c + n * half, n, w, h, "ALES · SUPPER", "GH_EXP_SignText_ChandBracket_%d" % (sg > 0), 0.16))
    o = byname.get("GH_EXP_SignText_Chand_s")
    if o: bpy.data.objects.remove(o, do_unlink=True); objs.remove(o)
# round 3 (CEC): the plaza building's fascia board (the old CHANDLER) now reads GREY HARBOUR TAVERN, rebuilt the same
# way as the others (gold Crimson Text Bold on the dark board, laid on the face toward the plaza so it is never mirrored)
bd_ = byname.get("GH_EXP_SignBoard_Chand"); ot_ = byname.get("GH_EXP_SignText_Chand")
if bd_ and ot_:
    bw = [bd_.matrix_world @ Vector(c) for c in bd_.bound_box]
    lo = Vector([min(v[i] for v in bw) for i in range(3)]); hi = Vector([max(v[i] for v in bw) for i in range(3)])
    ax = min(range(3), key=lambda i: hi[i] - lo[i])
    tw = [ot_.matrix_world @ Vector(c) for c in ot_.bound_box]
    tc = sum(tw, Vector()) / 8.0
    sg = 1.0 if tc[ax] >= (lo[ax] + hi[ax]) / 2 else -1.0
    n = Vector((0, 0, 0)); n[ax] = sg
    c = (lo + hi) / 2
    across = [i for i in (0, 1) if i != ax][0]
    face = c.copy(); face[ax] = hi[ax] if sg > 0 else lo[ax]
    print("tavern board", c, "normal", n, "width", hi[across] - lo[across], "height", hi[2] - lo[2])
    new_signs.append(text_on(face, n, hi[across] - lo[across], hi[2] - lo[2], "GREY HARBOUR TAVERN", "GH_EXP_SignText_ChandGHT", 0.42))
    bpy.data.objects.remove(ot_, do_unlink=True); objs.remove(ot_)
# v6 (CEC, 2 Oct 2026): the quay building is the GREY HARBOUR ARCADE now, so its hanging sign (both faces) reads
# ARCADE instead of TAVERN: same plane, centre and letter height as Ops' lettering, laid facing out (never mirrored).
# Only for Ops' v6 one-word TAVERN (552 tris): Ops' v6.1 re-letters it GREY / HARBOUR / ARCADE (~1.75k tris), kept as is.
if V6:
    for nm in ("GH_EXP_SignText_Tavern", "GH_EXP_SignText_Tavern_b"):
        ot_ = byname.get(nm)
        if not ot_ or sum(len(p_.vertices) - 2 for p_ in ot_.data.polygons) > 1000: continue
        M3 = ot_.matrix_world.to_3x3()
        nsum = Vector((0, 0, 0))
        for p_ in ot_.data.polygons: nsum += (M3 @ p_.normal) * p_.area
        tw = [ot_.matrix_world @ Vector(c) for c in ot_.bound_box]
        lo = Vector([min(v[i] for v in tw) for i in range(3)]); hi = Vector([max(v[i] for v in tw) for i in range(3)])
        ax = 0 if hi[0] - lo[0] < hi[1] - lo[1] else 1
        n = Vector((0, 0, 0)); n[ax] = 1.0 if nsum[ax] >= 0 else -1.0
        across = 1 - ax
        c = (lo + hi) / 2
        print("arcade sign", nm, c, "normal", n, "text w", hi[across] - lo[across], "h", hi[2] - lo[2])
        new_signs.append(text_on(c, n, (hi[across] - lo[across]) / 0.86, (hi[2] - lo[2]) / 0.7, "ARCADE", nm.replace("Tavern", "Arcade"), 0.5))
        bpy.data.objects.remove(ot_, do_unlink=True); objs.remove(ot_)
# Bureau kiosk: board faces -X; letter both faces
bb_ = byname.get("GH_EXP_SignBoard_Bureau")
if bb_:
    vs = [bb_.matrix_world @ v.co for v in bb_.data.vertices]
    xs = [p.x for p in vs]; ys = [p.y for p in vs]; zs = [p.z for p in vs]
    c = Vector(((min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2, (min(zs) + max(zs)) / 2))
    half = (max(xs) - min(xs)) / 2
    for sg in (1, -1):
        n = Vector((sg, 0, 0))
        new_signs.append(text_on(c + n * half, n, max(ys) - min(ys), max(zs) - min(zs), "BUREAU OF SAND", "GH_EXP_SignText_BureauB_%d" % (sg > 0), 0.2))
    o = byname.get("GH_EXP_SignText_Bureau")
    if o: bpy.data.objects.remove(o, do_unlink=True); objs.remove(o)

for o in objs:
    if not COBBLE.search(o.name): repaint(o)

# 16 Oct 2026: Times / Arcade storefronts split into separate, unjoined nodes (glass, backing, door, boards);
# see tools/blender/storefronts.py. They stay out of objs, so no chunk swallows them.
if V6 and "--no-storefronts" not in sys.argv:
    sys.path.insert(0, __import__("os").path.dirname(__import__("os").path.abspath(__file__)))
    import storefronts
    SF_OBJS = storefronts.split(objs, {o.name.split(".")[0]: o for o in objs})

# ---- the coarse cliff terrain cuts through the stair landings: its faces inside the stair corridor become a
# separate non-colliding piece (still drawn); the game adds ramps + guard walls there instead
land_o = None if V4 else byname.get("GH_EXP_Land")
if land_o:
    M = land_o.matrix_world
    bm = bmesh.new(); bm.from_mesh(land_o.data); bm.faces.ensure_lookup_table()
    cut = [f for f in bm.faces if -14.4 < (M @ f.calc_center_median()).x < -5.6 and -51.6 < (M @ f.calc_center_median()).y < -42.2
           and 0.25 < (M @ f.calc_center_median()).z < 12.6]
    print("land faces cut for the stairs:", len(cut))
    cidx = set(f.index for f in cut)
    keep_bm = bm.copy()
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if f.index not in cidx], context="FACES")
    cut_me = bpy.data.meshes.new("LandStairCut"); bm.to_mesh(cut_me); bm.free()
    keep_bm.faces.ensure_lookup_table()
    bmesh.ops.delete(keep_bm, geom=[f for f in keep_bm.faces if f.index in cidx], context="FACES")
    keep_bm.to_mesh(land_o.data); keep_bm.free()
    for m in land_o.data.materials: cut_me.materials.append(m)
    cut_o = bpy.data.objects.new("GH_EXP_StairCliffSkin", cut_me); cut_o.matrix_world = M.copy()
    bpy.context.scene.collection.objects.link(cut_o); objs.append(cut_o)
objs += new_signs

# ---- mobile budget: collapse-decimate the dense single-surface props (one paint, one kind each, so the vertex
# colours / kinds survive the collapse). Shells, signs, ground and anything with mixed kinds are left alone.
DECIMATE = [(re.compile(r"SeaWall_|CoveStack|CliffSpire|Boulder|TopBoulder"), 0.35),
            (re.compile(r"Bollard|BoathousePile|TelephonePole|StairRail|BeachRail|BoathouseRail|Grass|Moss|HungNet"), 0.45),
            (re.compile(r"Barrel|barrel|Rowboat|Sloop|HarbourBuoy|ChandBuoy|DeadTree|StoneTrough|RainTrough"), 0.5)]
dec_before = dec_after = 0
for o in objs:
    nm = o.name
    ratio = next((r for rx, r in DECIMATE if rx.search(nm)), None)
    if ratio is None or len(o.data.polygons) < 200: continue
    o.data.calc_loop_triangles(); dec_before += len(o.data.loop_triangles)
    mod = o.modifiers.new("dec", "DECIMATE"); mod.ratio = ratio; mod.use_collapse_triangulate = True
    with bpy.context.temp_override(object=o, active_object=o):
        bpy.ops.object.modifier_apply(modifier="dec")
    o.data.calc_loop_triangles(); dec_after += len(o.data.loop_triangles)
print("decimated props: %d -> %d tris" % (dec_before, dec_after))

# ---- cliff stairs: flights for ramp colliders (Godot coords: (x, z, -y)). The stepped flights themselves become
# non-colliding dressing; the game lays one invisible ramp per flight from floor to landing (scripts/main.gd).
def top_z(o):
    from collections import Counter
    M = o.matrix_world
    zs = [round((M @ p.center).z, 2) for p in o.data.polygons if (M.to_3x3() @ p.normal).normalized().z > 0.9 and p.area > 0.05]
    return Counter(zs).most_common(1)[0][0] if zs else None
land = {n: top_z(byname[n]) for n in ("GH_PF_StairLanding_1", "GH_PF_StairLanding_2", "GH_PF_StairLanding_Top") if n in byname}
# the landings carry small cleats/bolts that snag a capsule: they don't collide either; flat boxes stand in
landings = []
for n in ("GH_PF_StairLanding_1", "GH_PF_StairLanding_2", "GH_PF_StairLanding_Top"):
    o = byname.get(n)
    if o is None or land.get(n) is None: continue
    bb = [o.matrix_world @ Vector(c) for c in o.bound_box]
    x0, x1 = min(v.x for v in bb), max(v.x for v in bb); y0, y1 = min(v.y for v in bb), max(v.y for v in bb)
    landings.append({"name": n, "center": [round((x0 + x1) / 2, 3), land[n], round(-(y0 + y1) / 2, 3)],
                     "size": [round(x1 - x0, 3), round(y1 - y0, 3)]})
floors = [0.0, land.get("GH_PF_StairLanding_1"), land.get("GH_PF_StairLanding_2"), land.get("GH_PF_StairLanding_Top")]
stairs = []
for i, n in enumerate(("GH_PF_CliffStair_1", "GH_PF_CliffStair_2", "GH_PF_CliffStair_3")):
    o = byname.get(n)
    if o is None: continue
    M = o.matrix_world
    tr = [(M @ p.center) for p in o.data.polygons if (M.to_3x3() @ p.normal).normalized().z > 0.9 and p.area > 0.05]
    lo = min(tr, key=lambda c: c.z); hi = max(tr, key=lambda c: c.z)
    vs = [M @ v.co for v in o.data.vertices]
    x0, x1 = min(v.x for v in vs), max(v.x for v in vs); ys = [v.y for v in vs]
    lx, hx = (x0, x1) if lo.x < hi.x else (x1, x0)
    yc = (min(ys) + max(ys)) / 2
    stairs.append({"name": n, "low": [round(lx, 3), floors[i], round(-yc, 3)], "high": [round(hx, 3), floors[i + 1], round(-yc, 3)],
                   "width": round(max(ys) - min(ys), 3)})
print("stairs", stairs)

def cls(name):
    if "_Glow" in name: return "Glow"   # v6.1: emissive bulbs (Arcade marquee / canopy / fortune board): own chunk, main.gd lights it
    if COBBLE.search(name): return "Cobbles"
    if GROUND.search(name): return "Ground"
    if NOCOL.search(name): return "Dressing"
    if WALLS.search(name): return "Walls"
    return "Solid"

lamps = []
for o in objs:
    m = LAMP.search(o.name)
    if not m:
        continue
    bb = [o.matrix_world @ Vector(c) for c in o.bound_box]
    top = max(v.z for v in bb); bot = min(v.z for v in bb)
    # lamp head = mean of the vertices in the top 22 % of the post (Blender Z-up -> Godot (x, z, -y))
    vs = [o.matrix_world @ v.co for v in o.data.vertices]
    head = [v for v in vs if v.z > top - 0.22 * (top - bot)] or vs
    c = sum(head, Vector()) / len(head)
    lamps.append({"name": o.name, "kind": m.group(0), "pos": [round(c.x, 3), round(c.z, 3), round(-c.y, 3)],
                  "height": round(top - bot, 2)})

groups = {}
for o in objs:
    c = o.matrix_world @ (sum((Vector(v) for v in o.bound_box), Vector()) / 8.0)
    key = (cls(o.name), math.floor(c.x / CELL), math.floor(c.y / CELL))
    groups.setdefault(key, []).append(o)

stats = {}
for (k, gx, gy), group in sorted(groups.items()):
    bpy.ops.object.select_all(action="DESELECT")
    for o in group:
        o.select_set(True)
    bpy.context.view_layer.objects.active = group[0]
    if len(group) > 1:
        bpy.ops.object.join()
    ob = bpy.context.view_layer.objects.active
    name = "Town%s_%d_%d" % (k, gx, gy)
    ob.name = name + ("" if (k == "Dressing" or V4) else "-col")
    ob.data.name = name
    if k == "Cobbles":   # weld the tiles into one continuous sheet (no seams for the ink pass)
        bm = bmesh.new(); bm.from_mesh(ob.data)
        bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=0.02)
        bm.to_mesh(ob.data); bm.free()
    stats[k] = stats.get(k, 0) + sum(len(p.vertices) - 2 for p in ob.data.polygons)

print("chunks:", len(groups), "tris by class:", stats)
# the source material reads the vertex colour in its node tree, which makes the glTF exporter drop the alpha
# (our surface kind): give the materials a plain node tree so the ACTIVE colour attribute goes out as RGBA
for m in bpy.data.materials:
    if not m.use_nodes: continue
    nt = m.node_tree
    for n in list(nt.nodes):
        if n.type not in ("BSDF_PRINCIPLED", "OUTPUT_MATERIAL"): nt.nodes.remove(n)
for ob in bpy.context.scene.objects:
    if ob.type == "MESH" and ob.data.color_attributes:
        ca = ob.data.color_attributes.get(CNAME) or ob.data.color_attributes[0]
        ob.data.color_attributes.active_color = ca
        ob.data.color_attributes.render_color_index = list(ob.data.color_attributes).index(ca)
bpy.ops.export_scene.gltf(filepath=OUT, export_format="GLB", export_yup=True, export_apply=True,
    export_vertex_color="ACTIVE", export_animations=False, export_cameras=False, export_lights=False)
meta = {"_about": "lamp heads + cliff-stair flights of the town (Godot coords), written by tools/blender/build_town.py", "lamps": lamps, "stairs": stairs, "landings": landings}
if V4:
    meta["version"] = "v4"
    meta["colliders"] = "res://assets/town/town_colliders_v6.glb" if V6 else ("res://assets/town/town_colliders_v5.glb" if V5 else "res://assets/town/town_colliders_v4.glb")
    if V6: meta["world"] = "v6"   # Ops' convex boxes / ramps + land trimesh (v5: pier deck/wall joint, boardwalk ramps, Bureau)
json.dump(meta,
          open(LAMPS, "w"), indent=1)
print("lamps:", len(lamps))
