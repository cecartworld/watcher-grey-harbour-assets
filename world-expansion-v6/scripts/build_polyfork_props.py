"""Retint free Polyfork harbour props and place them in Godot metres.

Does not touch harbour-world-v6.glb. The game instances
polyfork/harbour-polyfork-props.glb at the world origin.

Godot (x, y, z) = Blender (x, z, -y). glTF export (Y-up) then
stores node translations in Godot coordinates.
"""
import json
import math
import os
import sys

import bpy
from mathutils import Vector

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
SRC = os.path.join(ROOT, "polyfork", "src")
OUT_GLB = os.path.join(ROOT, "polyfork", "harbour-polyfork-props.glb")
OUT_JSON = os.path.join(ROOT, "polyfork", "harbour-polyfork-props.json")
OUT_BLEND = os.path.join(ROOT, "polyfork", "harbour-polyfork-props.blend")
PREV_DECK = os.path.join(ROOT, "polyfork", "preview-polyfork-deck.png")
PREV_SHORE = os.path.join(ROOT, "polyfork", "preview-polyfork-shore.png")

# name, source id, retint, godot (x,y,z), yaw deg, uniform scale
PLACEMENTS = [
    ("PF_Barrel", "barrel-8d63c4", "wood", (0.96, 0.0, 13.40), 4, 1.0),
    ("PF_HoodedLantern", "hooded-lantern-b60021", "lantern", (0.92, 0.90, 13.40), -12, 1.0),
    ("PF_Crate", "wooden-crate-e46521", "wood", (0.98, 0.0, 12.30), 8, 1.0),
    ("PF_Sack", "cargo-sack-3cd3ab", "wood", (0.88, 0.0, 11.40), -28, 1.0),
    ("PF_Bucket", "wooden-teoke-bucket-e65f35", "wood", (1.00, 0.0, 10.40), 35, 1.0),
    ("PF_MooringPost", "mooring-post-2b83a4", "wood", (-1.05, 0.0, 13.10), 0, 1.0),
    ("PF_DockLantern", "dock-lantern-post-5e58a4", "lantern", (-1.02, 0.0, 10.15), 0, 1.0),
    ("PF_Anchor", "admiralty-anchor-bd6882", "iron", (17.2, -1.55, 15.4), 24, 1.0),
    ("PF_NetRack", "drying-net-rack-93ec3b", "wood", (30.2, -1.55, 17.6), -18, 1.0),
    ("PF_NavBeacon", "nav-beacon-1211c9", "beacon", (33.4, -1.55, 15.4), 12, 1.0),
    ("PF_Shells", "shell-scatter-6d36b7", "shell", (19.8, -1.55, 20.6), 15, 1.0),
    ("PF_Starfish", "blue-linckia-starfish-e07dd3", "star", (24.6, -1.55, 18.2), 40, 2.5),
    ("PF_Seaweed", "seaweed-drift-line-6566c3", "weed", (25.2, -1.54, 16.0), 20, 1.0),
    ("PF_Buoy", "dive-marker-buoy-21beb7", "buoy", (5.4, -2.45, 2.5), 8, 0.62),
    ("PF_HarbourFish", "royal-gramma-6c21fe", "fish", (3.8, -2.05, 5.5), 180, 6.0),
    ("PF_Driftwood", "driftwood-log-90340b", "wood", (22.2, -1.55, 16.0), 40, 1.0),
    ("PF_BeachGrass", "beach-grass-tuft-0e699f", "weed", (21.8, -1.55, 22.2), 12, 1.0),
    ("PF_Cattails", "cattail-reed-6abbb3", "weed", (14.6, -1.58, 14.2), -20, 1.0),
    ("PF_Bottle", "bottle-ca0f79", "shell", (26.9, -1.53, 18.8), 25, 1.0),
    ("PF_Wheelbarrow", "wheelbarrow-0f8406", "wood", (27.8, -1.55, 19.6), 80, 1.0),
    ("PF_Firewood", "firewood-stack-810f49", "wood", (36.4, -1.55, 16.8), 18, 1.0),
    ("PF_Boulder", "large-coastal-boulder-a2cab1", "stone", (12.4, -1.55, 13.2), 20, 1.0),
    ("PF_Trough", "water-trough-df3ced", "wood", (29.4, -1.55, 15.0), -8, 1.0),
]

DECK_NAMES = {
    "PF_Barrel", "PF_Crate", "PF_Sack", "PF_Bucket",
    "PF_MooringPost", "PF_DockLantern",
}
# Walk corridor on PierMain. Props must stay on the edges.
CORRIDOR = (-0.50, 0.50, 0.0, 2.2, -46.0, 16.5)
# Shack gangway, west of the pier. Nothing new goes here.
SHACK = (-2.6, -1.3, -0.2, 2.6, -27.2, -24.3)
KEEP_CLEAR = [
    ("GROTEN_BeachSand", (20.5, -1.52, 18.4), 1.15),
    ("FORTUNE_Beach", (28.0, -1.50, 16.5), 1.15),
    ("FLYER_23", (23.0, -1.56, 20.0), 1.05),
    ("FLYER_34", (34.0, -1.65, 19.0), 1.15),
    ("GROTEN_PierMain", (0.35, 0.02, 2.0), 0.8),
]

TARGETS = {
    "wood": (0.29, 0.21, 0.22),
    "iron": (0.34, 0.36, 0.39),
    "weed": (0.24, 0.28, 0.24),
    "shell": (0.50, 0.44, 0.42),
    "star": (0.30, 0.33, 0.40),
    "fish": (0.58, 0.60, 0.63),
    "buoy": (0.32, 0.34, 0.37),
    "beacon": (0.32, 0.30, 0.32),
    "lantern": (0.28, 0.25, 0.24),
    "stone": (0.38, 0.36, 0.38),
}


def retint_color(r, g, b, mode):
    y = 0.299 * r + 0.587 * g + 0.114 * b
    if mode == "buoy" and r > g + 0.08 and r > b:
        return (
            min(1.0, 0.35 * r + 0.48),
            0.25 * g + 0.06,
            0.22 * b + 0.05,
        )
    if mode == "beacon" and r > g + 0.10 and r > b + 0.04:
        return (
            0.55 * r + 0.45 * 0.52,
            0.55 * g + 0.45 * 0.13,
            0.55 * b + 0.45 * 0.13,
        )
    if mode == "lantern" and y > 0.55 and r + 0.05 > b:
        return (min(1.0, y * 0.85 + 0.18), y * 0.52, y * 0.20)
    t = TARGETS[mode]
    desat = 0.22 if mode == "fish" else 0.36
    r2 = r * desat + y * (1.0 - desat)
    g2 = g * desat + y * (1.0 - desat)
    b2 = b * desat + y * (1.0 - desat)
    k = 0.48 if mode == "fish" else 0.36
    return (
        r2 * (1.0 - k) + t[0] * k,
        g2 * (1.0 - k) + t[1] * k,
        b2 * (1.0 - k) + t[2] * k,
    )


def ensure_color(me):
    if me.color_attributes:
        return me.color_attributes[0]
    attr = me.color_attributes.new("Color", "FLOAT_COLOR", "CORNER")
    for d in attr.data:
        d.color = (0.42, 0.40, 0.38, 1.0)
    return attr


MATS = {}


def vc_material(mode, attr_name):
    key = (mode, attr_name)
    if key in MATS:
        return MATS[key]
    mat = bpy.data.materials.new("PF_%s_%s" % (mode, attr_name))
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    attr = nt.nodes.new("ShaderNodeAttribute")
    attr.attribute_name = attr_name
    bsdf.inputs["Roughness"].default_value = 0.86
    spec = bsdf.inputs.get("Specular IOR Level")
    if spec is not None:
        spec.default_value = 0.12
    nt.links.new(attr.outputs["Color"], bsdf.inputs["Base Color"])
    nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])
    out.location = (300, 0)
    bsdf.location = (80, 0)
    attr.location = (-160, 0)
    MATS[key] = mat
    return mat


def retint_object(obj, mode):
    if obj.type != "MESH":
        return
    me = obj.data
    attr = ensure_color(me)
    for d in attr.data:
        col = d.color
        r, g, b = retint_color(col[0], col[1], col[2], mode)
        d.color = (r, g, b, col[3])
    me.materials.clear()
    me.materials.append(vc_material(mode, attr.name))


def import_glb(path):
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=path)
    new_objs = [o for o in bpy.data.objects if o not in before]
    # A skin import can leave Blender's default icosphere in the scene.
    stray = []
    for o in new_objs:
        if o.type == "MESH" and o.data and o.data.name in ("Icosphere", "Cube", "Plane"):
            stray.append(o)
    for o in stray:
        new_objs.remove(o)
        bpy.data.objects.remove(o, do_unlink=True)
    return new_objs


def place(new_objs, name, godot, yaw, scale):
    gx, gy, gz = godot
    empty = bpy.data.objects.new(name, None)
    bpy.context.scene.collection.objects.link(empty)
    empty.location = (gx, -gz, gy)
    empty.rotation_euler = (0.0, 0.0, math.radians(yaw))
    empty.scale = (scale, scale, scale)
    empty.empty_display_size = 0.25
    roots = [o for o in new_objs if o.parent not in new_objs]
    for o in roots:
        o.parent = empty
    i = 0
    for o in new_objs:
        if o.type == "MESH":
            o.name = "%s_mesh" % name if i == 0 else "%s_mesh_%d" % (name, i)
            i += 1
    return empty


def mesh_bounds_godot(obj):
    mw = obj.matrix_world
    xs, ys, zs = [], [], []
    for c in obj.bound_box:
        v = mw @ Vector(c)
        xs.append(v.x)
        ys.append(v.z)
        zs.append(-v.y)
    return (min(xs), max(xs), min(ys), max(ys), min(zs), max(zs))


def tree_bounds(empty):
    boxes = []
    for o in empty.children_recursive:
        if o.type == "MESH":
            boxes.append(mesh_bounds_godot(o))
    if not boxes:
        p = empty.location
        g = (p.x, p.z, -p.y)
        return (g[0], g[0], g[1], g[1], g[2], g[2])
    return (
        min(b[0] for b in boxes), max(b[1] for b in boxes),
        min(b[2] for b in boxes), max(b[3] for b in boxes),
        min(b[4] for b in boxes), max(b[5] for b in boxes),
    )


def overlaps(a, box):
    return not (
        a[1] < box[0] or a[0] > box[1]
        or a[3] < box[2] or a[2] > box[3]
        or a[5] < box[4] or a[4] > box[5]
    )


def centre(a):
    return ((a[0] + a[1]) * 0.5, (a[2] + a[3]) * 0.5, (a[4] + a[5]) * 0.5)


def dist2(p, q):
    return math.sqrt((p[0] - q[0]) ** 2 + (p[1] - q[1]) ** 2 + (p[2] - q[2]) ** 2)


def aim(obj, target):
    direction = Vector(target) - obj.location
    obj.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()


def add_light(name, loc, target, energy, size, color):
    light = bpy.data.lights.new(name, "AREA")
    light.energy = energy
    light.size = size
    light.color = color
    ob = bpy.data.objects.new(name, light)
    bpy.context.scene.collection.objects.link(ob)
    ob.location = loc
    aim(ob, target)
    return ob


def add_card(name, x0, x1, z0, z1, y, color):
    bpy.ops.mesh.primitive_plane_add()
    ob = bpy.context.active_object
    ob.name = name
    ob.location = ((x0 + x1) * 0.5, -((z0 + z1) * 0.5), y)
    ob.scale = ((x1 - x0) * 0.5, (z1 - z0) * 0.5, 1.0)
    mat = bpy.data.materials.new(name + "_mat")
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (color[0], color[1], color[2], 1)
    bsdf.inputs["Roughness"].default_value = 1.0
    if name == "PREVIEW_Water":
        bsdf.inputs["Alpha"].default_value = 0.42
        if hasattr(mat, "surface_render_method"):
            mat.surface_render_method = "BLENDED"
        else:
            mat.blend_method = "BLEND"
    ob.data.materials.append(mat)
    return ob


def tris_of(empty, skip_names):
    n = 0
    for o in empty.children_recursive:
        if o.type != "MESH":
            continue
        parent = o.parent
        skip = False
        while parent is not None and parent != empty:
            if parent.name in skip_names:
                skip = True
                break
            parent = parent.parent
        if skip:
            continue
        o.data.calc_loop_triangles()
        n += len(o.data.loop_triangles)
    return n


def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    root = bpy.data.objects.new("PF_HarbourProps", None)
    sc.collection.objects.link(root)

    placed = []
    for name, src_id, mode, godot, yaw, scale in PLACEMENTS:
        path = os.path.join(SRC, src_id + ".glb")
        if not os.path.isfile(path):
            print("MISSING", path)
            sys.exit(1)
        new_objs = import_glb(path)
        for o in new_objs:
            retint_object(o, mode)
        empty = place(new_objs, name, godot, yaw, scale)
        empty.parent = root
        placed.append((name, src_id, mode, godot, yaw, scale, empty))

    by_name = {name: empty for name, src_id, mode, godot, yaw, scale, empty in placed}
    lantern = by_name["PF_HoodedLantern"]
    barrel = by_name["PF_Barrel"]
    held = lantern.matrix_world.copy()
    lantern.parent = barrel
    lantern.matrix_world = held

    bpy.context.view_layer.update()

    # Nudge deck props off the walkway if a retint/import offset clips it.
    for name, src_id, mode, godot, yaw, scale, empty in placed:
        if name not in DECK_NAMES:
            continue
        for _ in range(6):
            bpy.context.view_layer.update()
            box = tree_bounds(empty)
            shift = 0.0
            if overlaps(box, CORRIDOR):
                if centre(box)[0] >= 0:
                    shift = (CORRIDOR[1] - box[0]) + 0.06
                else:
                    shift = -((box[1] - CORRIDOR[0]) + 0.06)
            elif box[1] > 1.30:
                shift = -(box[1] - 1.30 + 0.02)
            elif box[0] < -1.30:
                shift = (-1.30 - box[0]) + 0.02
            else:
                break
            empty.location.x += shift
            print("NUDGE", name, round(shift, 3))

    bpy.context.view_layer.update()
    report = []
    failed = False
    for name, src_id, mode, godot, yaw, scale, empty in placed:
        box = tree_bounds(empty)
        c = centre(box)
        flags = []
        if name in DECK_NAMES and overlaps(box, CORRIDOR):
            flags.append("walkway")
            failed = True
        if overlaps(box, SHACK):
            flags.append("shack")
            failed = True
        for label, pt, rad in KEEP_CLEAR:
            if dist2(c, pt) < rad:
                flags.append(label)
                failed = True
        item = {
            "name": name,
            "polyfork_id": src_id,
            "retint": mode,
            "godot": [round(godot[0], 3), round(godot[1], 3), round(godot[2], 3)],
            "yaw_deg": yaw,
            "scale": scale,
            "aabb_godot": [round(v, 3) for v in box],
            "tris": tris_of(empty, {p[0] for p in placed} - {name}),
            "clearance_flags": flags,
        }
        report.append(item)
        print("PLACE", name, "tris", item["tris"], "aabb", item["aabb_godot"], flags)

    # Preview stage. Cards and lights are not exported.
    add_card("PREVIEW_Deck", -1.7, 1.7, 8.6, 14.6, 0.0, (0.16, 0.13, 0.14))
    add_card("PREVIEW_Water", -8.0, 42.0, -2.0, 24.0, -1.72, (0.16, 0.20, 0.24))
    add_card("PREVIEW_Sand", 14.0, 38.0, 13.2, 22.4, -1.58, (0.30, 0.26, 0.30))

    world = bpy.data.worlds.new("PF_World")
    sc.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes["Background"]
    bg.inputs[0].default_value = (0.52, 0.55, 0.58, 1)
    bg.inputs[1].default_value = 0.55

    sc.render.engine = "BLENDER_EEVEE_NEXT"
    sc.render.resolution_x = 960
    sc.render.resolution_y = 540
    sc.render.film_transparent = False
    if hasattr(sc, "eevee"):
        sc.eevee.taa_render_samples = 16

    cam_data = bpy.data.cameras.new("PF_Cam")
    cam_data.lens = 38
    cam = bpy.data.objects.new("PF_Cam", cam_data)
    sc.collection.objects.link(cam)
    sc.camera = cam

    def shot(path, cam_g, look_g, key_g, lens):
        cam_data.lens = lens
        cam.location = (cam_g[0], -cam_g[2], cam_g[1])
        aim(cam, (look_g[0], -look_g[2], look_g[1]))
        key = add_light(
            "PF_Key",
            (key_g[0], -key_g[2], key_g[1]),
            (look_g[0], -look_g[2], look_g[1]),
            280, 5.0, (1.0, 0.94, 0.88),
        )
        fill = add_light(
            "PF_Fill",
            (look_g[0] - 3.0, -(look_g[2] + 2.0), look_g[1] + 2.2),
            (look_g[0], -look_g[2], look_g[1]),
            90, 6.0, (0.70, 0.76, 0.86),
        )
        sc.render.filepath = path
        bpy.ops.render.render(write_still=True)
        bpy.data.objects.remove(key, do_unlink=True)
        bpy.data.objects.remove(fill, do_unlink=True)
        print("RENDER", path)

    # High and seaward, so the buoy float, the fish and the deck cargo are all in frame.
    shot(PREV_DECK, (10.0, 6.0, -4.0), (3.0, 0.0, 12.0), (6.0, 5.0, 2.0), 20)
    shot(PREV_SHORE, (46.0, 8.5, 30.0), (24.0, 0.0, 17.0), (32.0, 8.0, 20.0), 22)

    for o in list(bpy.data.objects):
        o.select_set(False)

    def select_tree(o):
        o.select_set(True)
        for c in o.children:
            select_tree(c)

    select_tree(root)
    bpy.ops.export_scene.gltf(
        filepath=OUT_GLB,
        export_format="GLB",
        use_selection=True,
        export_apply=True,
        export_yup=True,
        export_vertex_color="MATERIAL",
    )
    bpy.ops.wm.save_as_mainfile(filepath=OUT_BLEND)

    payload = {
        "coordinates": "Godot (x, y, z), y up, metres. Instance the GLB at the world origin.",
        "not_merged_into": "harbour-world-v6.glb",
        "instance": "polyfork/harbour-polyfork-props.glb",
        "license": (
            "Source meshes are Polyfork free assets (https://polyfork.dev). "
            "Commercial use is allowed, attribution is not required, and the raw "
            "meshes must not be resold. Colours were shifted toward the Grey Harbour "
            "mauve and slate palette. The harbour fish is the free Royal Gramma mesh "
            "scaled up and retinted silver-grey so it reads as a harbour fish."
        ),
        "already_in_world": [
            "gulls/seagull_v6.glb",
            "whale/whale_v6.glb",
            "bureau crabs",
            "townsfolk (eight)",
        ],
        "skipped": [
            "No free pelican, cormorant, seal, octopus, lobster, lighthouse, rowboat, or sailor.",
            "Paid Polyfork animals were not downloaded.",
            "sailboat-3ee283 is free but a 0.24 m miniature, so it was left out.",
            "gangplank, pier-rope-railing, boardwalk, and dock-platform duplicate PierMain and the shack gangway.",
            "jolly-roger and the treasure chest are the wrong tone for Grey Harbour.",
        ],
        "water_y": -1.7,
        "deck_y": 0.0,
        "sand_y": -1.55,
        "tris": sum(i["tris"] for i in report),
        "placements": report,
        "clear": not failed,
    }
    with open(OUT_JSON, "w") as f:
        json.dump(payload, f, indent=1)
        f.write("\n")
    print("TRIS", payload["tris"], "CLEAR", payload["clear"])
    if failed:
        sys.exit(1)


if __name__ == "__main__":
    main()
