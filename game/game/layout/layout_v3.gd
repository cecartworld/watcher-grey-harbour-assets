class_name GHLayoutV3
extends RefCounted
## CEC 16 Oct layout canon (t113u), runtime only: Ops' GLBs, Cornelius's audio/music zones and every existing
## design (Bureau lunch table + clerks inside, piers, booths, gulls, whale, rig) are kept; we only move/scale/add.
##  1. Lighthouse + its peninsula far WEST, out at sea away from the piers (+ colliders). LATER: an enterable tall
##     lighthouse with a keeper living inside (not built yet; see docs/LAYOUT_V3.md).
##  2. Bureau of Sand = 2.5 ft (0.76 m) tall, 3 ft (0.91 m) from the old wooden beach bench; crabs scale with it.
##  3. Three piers: Main pier (telephone booth) / Market pier (the Market branch) / new Library pier (Octopus
##     Librarian's Pier Library underneath, placeholder), the pier closest to the Bureau (~20 ft = 6.1 m).
##  4. Gulls: the existing GullManager also lands / pecks scraps on the Library pier and perches on the buoy.
##  5. Whale: Ops' WhaleController band pushed far out to the horizon flanks, away from the PSY-CORP rig.
##  6. Barnacled buoy ~100 ft (30 m) off the Library pier with Sirena (sometimes there; clue + song hooks).
## Disable with env GH_LAYOUT=0 (before shots). Force Sirena with env GH_SIRENA=1 (or =0 to keep her away).

const FT := 0.3048
const LH_OLD := Vector3(-12.5, 0.0, -47.0)
const LH_NEW := Vector3(-46.0, 0.0, -42.0)          # far west of the piers (main pier x 0), open sea
const BENCH := Vector3(36.5, 0.0, 30.6)             # GH_PF_BeachBench centre; 2.0 m long along x
const BENCH_HALF_X := 1.0
const BUREAU_H_OLD := 1.01                          # measured castle AABB height (v6.1 GLB)
const BUREAU_H := 2.5 * FT                          # 0.762 m
const BUREAU_HALF_W := 1.12                         # castle half-footprint before scaling
const LIB_X := 32.6                                 # Library pier centre line
const LIB_Z := Vector2(-2.5, 27.5)                  # seaward / landward ends
const LIB_TOP := -0.4                               # deck top
const LIB_HALF_W := 1.4
const BUOY := Vector3(37.0, -1.7, -32.0)            # ~30 m off the Library pier's seaward end (water y -1.7)
const WHALE_SEGMENTS := [
	{"x": [-430.0, -270.0], "z": [-340.0, -270.0]},
	{"x": [270.0, 430.0], "z": [-340.0, -270.0]},
]

static func enabled() -> bool:
	return OS.get_environment("GH_LAYOUT") != "0"

static func bureau_scale() -> float:
	return BUREAU_H / BUREAU_H_OLD

static func bureau_pos() -> Vector3:
	# east of the bench: bench end + 3 ft gap + scaled half-footprint
	return Vector3(BENCH.x + BENCH_HALF_X + 3.0 * FT + BUREAU_HALF_W * bureau_scale(), -0.36, BENCH.z)

static func apply(main: Node3D) -> void:
	if not enabled(): return
	move_lighthouse(main)
	scale_bureau(main)
	build_library_pier(main)
	gulls(main)
	far_whale(main)
	var buoy := build_buoy(main)
	main.set_meta("layout_v3", true)
	main.set_meta("layout_buoy", buoy)
	GHLayoutV4.apply(main)   # CEC 16 Oct t124u: five-pier map (NW spit lighthouse, far PSY-CORP, ship leaving)
	GHPierShells.apply(main)  # Brautigan: Pier 1-5 shells + anchors (GH_PIER_SHELLS=0 off)
	GHGordoEmporium.apply(main)  # Brautigan: Great Gordo's Sweet Emporium + back-room lab (GH_GORDO_EMPORIUM=0 off)
	GHPeninsulaExtension.apply(main)  # Brautigan: lighthouse peninsula extension + saucer clearing (GH_PENINSULA_EXT=0 off)
	GHLighthouseInterior.apply(main)  # CEC t361u: keeper interior, bigger on the inside (GH_LIGHTHOUSE_INTERIOR=0 off)

# ------------------------------------------------------------ 1. lighthouse
static func move_lighthouse(main: Node3D) -> void:
	var d := LH_NEW - LH_OLD
	var harbour := main.get_node_or_null("Harbour")
	if harbour:
		for n in harbour.get_children():
			if n is Node3D and String(n.name).begins_with("GH_LH"):
				(n as Node3D).global_position += d
	var pen := main.get_node_or_null("NorthPeninsula") as Node3D
	if pen and not pen.has_meta("layout_v3_placed"):   # world_v2 already builds it at the west spot; never offset twice
		pen.position = d
		pen.set_meta("layout_v3_placed", true)
	var body := StaticBody3D.new(); body.name = "LighthouseColliders"
	main.add_child(body)
	var tower := CollisionShape3D.new(); var cy := CylinderShape3D.new(); cy.radius = 2.1; cy.height = 18.0
	tower.shape = cy; tower.position = LH_NEW + Vector3(-2.0, 15.0, -2.0)
	body.add_child(tower)
	var mound := CollisionShape3D.new(); var sp := SphereShape3D.new(); sp.radius = 10.5
	mound.shape = sp; mound.position = LH_NEW + Vector3(0, -4.5, 0)
	body.add_child(mound)

# ------------------------------------------------------------ 2. Bureau of Sand
static func scale_bureau(main: Node3D) -> void:
	var b := main.get("bureau") as Node3D
	if b == null: return
	b.scale = Vector3.ONE * bureau_scale()
	b.global_position = bureau_pos()
	# the world's GH_COL_V5_Bureau_* hulls stay at the old spot: switch them off (not deleted) and give the
	# smaller castle one simple box
	var cols := main.get_node_or_null("TownColliders")
	if cols:
		for sb in cols.find_children("GH_COL_V5_Bureau_*", "CollisionObject3D", true, false):
			(sb as CollisionObject3D).collision_layer = 0
			(sb as CollisionObject3D).process_mode = Node.PROCESS_MODE_DISABLED
	var body := StaticBody3D.new(); body.name = "BureauCollider"
	var cs := CollisionShape3D.new(); var bx := BoxShape3D.new()
	var w := BUREAU_HALF_W * 2.0 * bureau_scale() * 0.8
	bx.size = Vector3(w, BUREAU_H, w); cs.shape = bx; cs.position = Vector3(0, BUREAU_H * 0.5, 0)
	body.add_child(cs); main.add_child(body)
	body.global_position = bureau_pos()

# ------------------------------------------------------------ 3. Library pier
static func build_library_pier(main: Node3D) -> void:
	var root := Node3D.new(); root.name = "LibraryPier"
	main.add_child(root)
	var plen := LIB_Z.y - LIB_Z.x
	var s := plen / 62.0
	var harbour := main.get_node_or_null("Harbour")
	# same deck + posts as the Main pier (shared meshes and materials: phone-light), shortened
	for nm in ["GH_PierDeck", "GH_PierPosts"]:
		var src := harbour.get_node_or_null(nm) as MeshInstance3D if harbour else null
		if src == null: continue
		var mi := MeshInstance3D.new(); mi.name = "Lib_" + nm.trim_prefix("GH_"); mi.mesh = src.mesh
		for i in src.get_surface_override_material_count():
			mi.set_surface_override_material(i, src.get_surface_override_material(i))
		mi.material_override = src.material_override
		root.add_child(mi)
		var t := Transform3D(Basis.from_scale(Vector3(1, 1, s)), Vector3(LIB_X, LIB_TOP, (LIB_Z.x + LIB_Z.y) * 0.5 + 15.0 * s))
		mi.global_transform = t * src.global_transform
	var body := StaticBody3D.new(); body.name = "LibraryPierColliders"; root.add_child(body)
	var cz := (LIB_Z.x + LIB_Z.y) * 0.5
	for d in [[Vector3(LIB_X, LIB_TOP - 0.15, cz), Vector3(LIB_HALF_W * 2, 0.3, plen)],
			[Vector3(LIB_X - LIB_HALF_W - 0.05, LIB_TOP + 0.6, cz), Vector3(0.1, 1.2, plen)],
			[Vector3(LIB_X + LIB_HALF_W + 0.05, LIB_TOP + 0.6, cz), Vector3(0.1, 1.2, plen)],
			[Vector3(LIB_X, LIB_TOP + 0.6, LIB_Z.x - 0.05), Vector3(LIB_HALF_W * 2, 1.2, 0.1)]]:
		var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = d[1]
		cs.shape = bx; cs.position = d[0]; body.add_child(cs)
	# the Pier Library underneath (placeholder until the Octopus Librarian's room is built): a lantern-lit shelf
	# between the shore-end bents and a hanging lsign
	var lib := Node3D.new(); lib.name = "PierLibrary"; lib.position = Vector3(LIB_X, 0, 19.0); root.add_child(lib)
	var shelf := MeshInstance3D.new(); var sb := BoxMesh.new(); sb.size = Vector3(1.6, 0.9, 0.35); shelf.mesh = sb
	shelf.material_override = GHCel.toon(Color("#4a3b2e")); shelf.position = Vector3(0, LIB_TOP - 0.85, 0)
	lib.add_child(shelf)
	var bc := [Color("#5e3a32"), Color("#3f4a52"), Color("#6b5d45"), Color("#4b3f38")]
	for k in 10:
		var bk := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(0.1, 0.28, 0.22); bk.mesh = bm
		bk.material_override = GHCel.toon(bc[k % 4])
		bk.position = Vector3(-0.68 + k * 0.15, LIB_TOP - 0.65 - (0.35 if k >= 5 else 0.0) + (0.0 if k < 5 else 0.0), 0.06)
		if k >= 5: bk.position.x -= 0.75
		lib.add_child(bk)
	var lamp := OmniLight3D.new(); lamp.light_color = Color(0.95, 0.72, 0.42); lamp.light_energy = 0.8
	lamp.omni_range = 3.0; lamp.position = Vector3(0.3, LIB_TOP - 0.3, 0.6); lib.add_child(lamp)
	var lsign := Label3D.new(); lsign.text = "PIER LIBRARY\nbelow"; lsign.font_size = 48; lsign.pixel_size = 0.004
	lsign.modulate = Color("#c9b994"); lsign.outline_modulate = Color("#1d1a17"); lsign.outline_size = 10
	lsign.position = Vector3(LIB_HALF_W + 0.08, LIB_TOP + 0.3, 2.0); lsign.rotation_degrees = Vector3(0, 90, 0)
	lib.add_child(lsign)
	root.set_meta("library", "Octopus Librarian teaches little crabs here (placeholder)")

# ------------------------------------------------------------ 4. gulls
static func gulls(main: Node3D) -> void:
	var gm := main.get_node_or_null("GullManager")
	if gm == null: return
	var dirs := [0, 30, 60, 90, 120, 150, 180, 210, 240, 270, 300, 330]
	var spots: Array = gm.get("spots")
	for k in 4:
		spots.append({"id": "lib_deck_%d" % k, "kind": "deck", "pos": [LIB_X + (0.5 if k % 2 else -0.5), LIB_TOP, 18.0 - k * 6.0],
			"walkable": true, "walk_radius": 1.2, "surface": "PierDeck", "approach_dirs_deg": dirs, "approach_ok": true})
	for k in 3:   # buoy rim perches
		var a := TAU * k / 3.0 + 0.6
		spots.append({"id": "buoy_rim_%d" % k, "kind": "rail_post", "pos": [BUOY.x + cos(a) * 0.95, BUOY.y + 2.05, BUOY.z + sin(a) * 0.95],
			"walkable": false, "surface": "Buoy", "approach_dirs_deg": dirs, "approach_ok": true})
	if gm.has_method("_add_food") and gm.get("food_scene") != null:
		gm.call("_add_food", {"id": "food_lib_0", "type": "Food_FishBit", "pos": [LIB_X + 0.3, LIB_TOP, 12.0], "yaw_deg": 40.0, "respawn_s": [45, 120]})
		gm.call("_add_food", {"id": "food_lib_1", "type": "Food_BreadCrust", "pos": [LIB_X - 0.4, LIB_TOP, 3.0], "yaw_deg": 200.0, "respawn_s": [45, 120]})
	if int(gm.get("standalone_count")) < 4:
		gm.set("standalone_count", 4)

# ------------------------------------------------------------ 5. whale
static func far_whale(main: Node3D) -> void:
	var wc = main.get("whale")
	if wc == null: return
	var band: Dictionary = wc.get("band")
	if band.is_empty(): return
	band["segments"] = WHALE_SEGMENTS.duplicate(true)
	wc.set("max_visible_distance", 700.0)

# ------------------------------------------------------------ 6. buoy + Sirena
static func build_buoy(main: Node3D) -> Node3D:
	var buoy := Node3D.new(); buoy.name = "SirenaBuoy"
	buoy.set_script(preload("res://game/layout/sirena_buoy.gd"))
	main.add_child(buoy)
	buoy.global_position = BUOY
	buoy.call("build")
	return buoy
