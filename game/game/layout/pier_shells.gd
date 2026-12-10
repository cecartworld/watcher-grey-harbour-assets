class_name GHPierShells
extends Node3D
## Runtime pier SHELLS for PUZZLES Piers 1-5 (Brautigan). Walkable decks, posts, ramps/gangways,
## colliders, and empty Marker3D anchors for Arthur's later dressing. No new mesh imports, no
## edits to main.tscn / GLBs / the baked landscape. Disable with env GH_PIER_SHELLS=0. The Pier 4 wheel is off with GH_PIER4_FERRIS=0.
## Mapping and anchors are PROPOSED until CEC confirms. Needs CEC's own yes to merge.
## Puzzle split and per-pier prop list: Inspira's
## /workspace/watcher-grey-harbour/savepoints/inspira_pier_rebalance_PROPOSED_20261112.md
## (not in this repo; do not treat as canon until CEC says yes).

const DECK := 0.0
const BOAT_OFF := 3.6          # metres off the centreline, in the water beside the deck
const WORKER_OFF := 0.85       # on the deck, toward the mooring rail
const SIGN_BONE := Color("#e8dcc0")
const SIGN_DARK := Color("#16120f")

# Live layout_v4 / probe 2026-11-12 (America/Los_Angeles). Built pieces are not moved.
const LH4 := Vector3(-150.0, 0.0, -170.0)
const RIG4 := Vector3(-10.0, -1.85, -470.0)
const PEN_X := Vector2(-166.48, -134.29)
const PEN_Z := Vector2(-186.49, -152.51)

const END_BUILDING := Vector3(-50.0, 0.0, -33.0)
const END_MIDDLE := Vector3(-12.0, 0.0, -26.0)
const END_MAIN := Vector3(0.0, 0.0, -46.0)
const END_CAVE := Vector3(-76.0, 0.0, 0.8)
const END_FARSIDE := Vector3(-108.0, 0.0, -10.0)
const EXISTING_ENDS: Array[Vector3] = [END_BUILDING, END_MIDDLE, END_MAIN, END_CAVE, END_FARSIDE]

# Reused live decks (PUZZLES numbers; not GHLayoutV4's older header labels).
const PIER1_A := Vector3(-35.0, 0.0, -0.6)
const PIER1_B := Vector3(-50.0, 0.0, -33.0)
const PIER2_A := Vector3(-12.0, 0.0, -0.6)
const PIER2_B := Vector3(-12.0, 0.0, -26.0)
const PIER3_A := Vector3(0.0, 0.0, 16.0)
const PIER3_B := Vector3(0.0, 0.0, -46.0)

# Pier 4: the one new deck, cloned via GHLayoutV4.build_pier at reserved PIER_SLOT_E1.
# No east shift: Market ends x 13.70, west rail at 14.05, 0.35 m clear; Times porch is landward
# (z ~26) of the root (z 15.97); coal shed (~16.9, 38.17) is far inland.
const PIER4_X := 15.5
const PIER4_A := Vector3(15.5, 0.0, 15.97)
const PIER4_B := Vector3(15.5, 0.0, -4.03)
const PIER4_SHIFTED := false
const PIER4_SHIFT_M := 0.0
const PIER4_GAP_X := Vector2(14.05, 16.95)
# Landward span is raised over the library shore path (SHORE sample 15.2, -1.6, 8.6,
# radius 2.3). Higher than the Market raise so a standing player (capsule 1.72 m) can
# walk the spit: underside y = 0.50 → 2.10 m headroom over sand at y -1.6 (need ≥ 1.52 m
# for the test, and ≥ ~1.72 m for the walk). Seaward deck stays at y 0 and still ties
# into the boardwalk. Ramps are 3.2 m so the slope stays close to the Market ramp.
const PIER4_RAISE := 0.80
const PIER4_RAMP_RUN := 3.2
const PIER4_BRIDGE_SEA_Z := 6.0

# Wheel-only T-head at the seaward end (CEC 5:47 and 5:54 AM PT, 19 Nov 2026,
# America/Los_Angeles): "Instead of the idea of carnival games over there, we
# could just have the ferris wheel by itself, to cut down on code." Then:
# "Yes please draw it." About 18 x 12 m, tied to the current end at z -4.03.
# No booths, no game logic. Off: GH_PIER4_FERRIS=0. Pier 4 is the only
# Ferris (CEC 2 Dec 2026, 7:54 AM PT).
const PIER4_THEAD_W := 18.0
const PIER4_THEAD_D := 12.0
const PIER4_THEAD_X0 := 6.5
const PIER4_THEAD_X1 := 24.5
const PIER4_THEAD_Z0 := -16.03
const PIER4_THEAD_Z1 := -4.03
## Hub at the T-head centre. Same numbers as GHPier4Ferris.HUB.
const PIER4_WHEEL_C := Vector3(
	(PIER4_THEAD_X0 + PIER4_THEAD_X1) * 0.5,
	11.0,
	(PIER4_THEAD_Z0 + PIER4_THEAD_Z1) * 0.5)
const PIER4_WHEEL_R := 9.0

# Pier 5: existing boathouse slipway. No short jetty — a seaward landing at x ~-42 would clip
# the boardwalk (z 0.8, x to -44) and crowd BuildingPier (x -35..-50). Anchors only.
const PIER5_SLIP := Vector3(-42.0, -0.38, 13.59)
const PIER5_JETTY_BUILT := false
const SLOT_W1 := Vector3(-18.0, 0.0, 15.97)

# Eighth Channel stage, locked. No new geometry here.
const STAGE_KEEP_X := Vector2(39.0, 51.0)
const STAGE_KEEP_Z := Vector2(26.5, 37.0)


const _Pier4Ferris := preload("res://game/layout/pier4_ferris.gd")


static func enabled() -> bool:
	return OS.get_environment("GH_PIER_SHELLS") != "0"


static func ferris_enabled() -> bool:
	return enabled() and OS.get_environment("GH_PIER4_FERRIS") != "0"


static func apply(main: Node3D) -> Node3D:
	if main == null: return null
	var existing := main.get_node_or_null("PierShells") as GHPierShells
	if existing:
		return existing
	if not enabled():
		main.set_meta("pier_shells", false)
		return null
	var layer := GHPierShells.new()
	layer.name = "PierShells"
	main.add_child(layer)
	layer._build(main)
	main.set_meta("pier_shells", true)
	return layer


static func attach(world: Node3D) -> Node3D:
	if world == null or world.get("main") == null:
		return null
	return apply(world.main as Node3D)


static func xz_dist(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x, a.z).distance_to(Vector2(b.x, b.z))


static func dist_to_lighthouse(p: Vector3) -> float:
	return xz_dist(p, LH4)


static func dist_to_peninsula(p: Vector3) -> float:
	var cx := clampf(p.x, PEN_X.x, PEN_X.y)
	var cz := clampf(p.z, PEN_Z.x, PEN_Z.y)
	return Vector2(p.x, p.z).distance_to(Vector2(cx, cz))


static func dist_to_rig(p: Vector3) -> float:
	return xz_dist(p, RIG4)


static func closest_existing_to_lighthouse() -> float:
	var best := 1.0e9
	for p in EXISTING_ENDS:
		best = minf(best, dist_to_lighthouse(p))
	return best


static func closest_existing_to_peninsula() -> float:
	var best := 1.0e9
	for p in EXISTING_ENDS:
		best = minf(best, dist_to_peninsula(p))
	return best


static func closest_existing_to_rig() -> float:
	var best := 1.0e9
	for p in EXISTING_ENDS:
		best = minf(best, dist_to_rig(p))
	return best


static func in_stage_keepout(p: Vector3) -> bool:
	return p.x >= STAGE_KEEP_X.x and p.x <= STAGE_KEEP_X.y and p.z >= STAGE_KEEP_Z.x and p.z <= STAGE_KEEP_Z.y


## Four corners and the seaward midpoint of the Pier 4 T-head (and the wheel hub xz).
static func pier4_ferris_clearance_points() -> Array[Vector3]:
	return [
		Vector3(PIER4_THEAD_X0, DECK, PIER4_THEAD_Z0),
		Vector3(PIER4_THEAD_X1, DECK, PIER4_THEAD_Z0),
		Vector3(PIER4_THEAD_X0, DECK, PIER4_THEAD_Z1),
		Vector3(PIER4_THEAD_X1, DECK, PIER4_THEAD_Z1),
		Vector3(PIER4_X, DECK, PIER4_THEAD_Z0),
		Vector3(PIER4_WHEEL_C.x, DECK, PIER4_WHEEL_C.z),
	]


static func along(a: Vector3, b: Vector3, t: float) -> Vector3:
	return a.lerp(b, t)


## Deck height along Pier 4's centreline. Raised over the spit, ramps at both ends,
## y 0 at the quay tip of the landward ramp, at the boardwalk, and seaward of it.
static func pier4_deck_y(z: float) -> float:
	var z_quay := PIER4_A.z
	var z_bridge_land := z_quay - PIER4_RAMP_RUN
	var z_bridge_sea := PIER4_BRIDGE_SEA_Z
	var z_sea_deck := z_bridge_sea - PIER4_RAMP_RUN
	if z >= z_quay or z <= z_sea_deck:
		return DECK
	if z <= z_bridge_land and z >= z_bridge_sea:
		return PIER4_RAISE
	if z > z_bridge_land:
		var t := (z_quay - z) / PIER4_RAMP_RUN
		return lerpf(DECK, PIER4_RAISE, clampf(t, 0.0, 1.0))
	var t2 := (z_bridge_sea - z) / PIER4_RAMP_RUN
	return lerpf(PIER4_RAISE, DECK, clampf(t2, 0.0, 1.0))


## Perpendicular in XZ, left of the seaward direction (a -> b). For the N/S piers that is +X:
## the harbour / beach side, away from the lighthouse peninsula.
static func harbour_side(a: Vector3, b: Vector3) -> Vector3:
	var v := (b - a) * Vector3(1, 0, 1)
	if v.length() < 0.001:
		return Vector3.RIGHT
	return Vector3(-v.z, 0, v.x).normalized()


func _build(main: Node3D) -> void:
	_pier4_deck(main)
	_open_boardwalk_crossing(main)
	_anchors_pier1()
	_anchors_pier2()
	_anchors_pier3()
	_anchors_pier4()
	_anchors_pier5()
	_unused_w1()
	_signs()
	_pier4_ferris(main)
	set_meta("pier4_shifted", PIER4_SHIFTED)
	set_meta("pier5_jetty_built", PIER5_JETTY_BUILT)
	set_meta("pier4_ferris", ferris_enabled())
	set_meta("playable", ["Pier 1 BuildingPier (reused)", "Pier 2 MiddlePier (reused, already walkable)", "Pier 3 PierMain+Market (unchanged)", "Pier 4 new E1 deck", "Pier 5 boathouse slipway (anchors only)"])
	GHPierDressing.apply(main)


func _pier4_deck(main: Node3D) -> void:
	if main.get_node_or_null("Pier4") != null:
		return
	var z_quay := PIER4_A.z
	var z_bridge_land := z_quay - PIER4_RAMP_RUN
	var z_bridge_sea := PIER4_BRIDGE_SEA_Z
	var z_sea_deck := z_bridge_sea - PIER4_RAMP_RUN
	# Raised landward span over the library shore path. Horizontal E1 slot unchanged.
	var bridge := GHLayoutV4.build_pier(main, "Pier4Landward", Vector3(PIER4_X, DECK, z_bridge_land), Vector3(PIER4_X, DECK, z_bridge_sea), true)
	if bridge:
		bridge.position.y = PIER4_RAISE
		_disable_seaward_cap(bridge)
		bridge.set_meta("pier_number", 4)
		bridge.set_meta("playable", true)
		bridge.set_meta("shell_layer", true)
		bridge.set_meta("raised", PIER4_RAISE)
	_pier4_ramp(main, "Pier4RampLandward", z_quay, DECK, z_bridge_land, PIER4_RAISE)
	_pier4_ramp(main, "Pier4RampSeaward", z_bridge_sea, PIER4_RAISE, z_sea_deck, DECK)
	# Seaward deck stays at y 0 and still includes the boardwalk crossing (z 0.8).
	var root := GHLayoutV4.build_pier(main, "Pier4", Vector3(PIER4_X, DECK, z_sea_deck), PIER4_B, true)
	if root:
		root.set_meta("pier_number", 4)
		root.set_meta("playable", true)
		root.set_meta("shell_layer", true)


func _pier_deck_material(main: Node3D) -> Material:
	var harbour := main.get_node_or_null("Harbour")
	var deck := harbour.get_node_or_null("GH_PierDeck") as MeshInstance3D if harbour else null
	if deck == null:
		return null
	return deck.material_override if deck.material_override else deck.get_active_material(0)


func _pier4_ramp(main: Node3D, nm: String, z0: float, y0: float, z1: float, y1: float) -> void:
	# z0 is landward (higher z), z1 seaward. Same box-slab pattern as MarketRamp, along Z.
	var run := absf(z0 - z1)
	var rise := y1 - y0
	var hyp := sqrt(run * run + rise * rise)
	var mid_z := (z0 + z1) * 0.5
	var mid_y := (y0 + y1) * 0.5
	var ang := atan2(rise, z0 - z1)
	var mat := _pier_deck_material(main)
	var ramp := MeshInstance3D.new()
	ramp.name = nm
	var bm := BoxMesh.new()
	bm.size = Vector3(2.8, 0.06, hyp)
	ramp.mesh = bm
	if mat:
		ramp.material_override = mat
	ramp.position = Vector3(PIER4_X, mid_y + 0.03, mid_z)
	ramp.rotation.x = ang
	main.add_child(ramp)
	var body := StaticBody3D.new()
	body.name = nm + "Colliders"
	main.add_child(body)
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(2.8, 0.1, hyp)
	cs.shape = bx
	cs.position = ramp.position - Vector3(0, 0.02, 0)
	cs.rotation.x = ang
	body.add_child(cs)
	for side in [-1.45, 1.45]:
		var rail := CollisionShape3D.new()
		var rs := BoxShape3D.new()
		rs.size = Vector3(0.1, 1.2, hyp)
		rail.shape = rs
		rail.position = Vector3(PIER4_X + side, mid_y + 0.6, mid_z)
		rail.rotation.x = ang
		body.add_child(rail)


func _disable_seaward_cap(root: Node3D) -> void:
	if root == null:
		return
	var body := root.get_node_or_null(String(root.name) + "Colliders") as StaticBody3D
	if body == null:
		return
	for node in body.get_children():
		if not (node is CollisionShape3D) or not ((node as CollisionShape3D).shape is BoxShape3D):
			continue
		var cs := node as CollisionShape3D
		var bs := (cs.shape as BoxShape3D).size
		# build_pier seaward end cap is 2.8 × 1.2 × 0.1
		if bs.z <= 0.15 and bs.x >= 2.0 and bs.y >= 1.0:
			cs.disabled = true


func _pier4_ferris(main: Node3D) -> void:
	if not ferris_enabled():
		return
	# Open the existing Pier 4 seaward cap so the T-head is a continuous walk.
	_disable_seaward_cap(main.get_node_or_null("Pier4") as Node3D)
	_pier4_thead(main)
	var ferris := _Pier4Ferris.new()
	ferris.name = "Pier4Ferris"
	add_child(ferris)
	ferris.build(main)


func _pier4_thead(main: Node3D) -> void:
	# About 18 x 12 m walkable apron, tied to the current seaward end at z -4.03.
	# Visuals are GH_PierDeck / GH_PierPosts clones, same as GHLayoutV4.build_pier,
	# tiled in 2.8 m strips so the texture is not stretched. One 18 x 12 floor
	# collider; only the outer west, east and seaward rails, so the player can
	# walk on from the existing shaft.
	if main.get_node_or_null("Pier4FerrisDeck") != null:
		return
	var root := Node3D.new()
	root.name = "Pier4FerrisDeck"
	main.add_child(root)
	root.set_meta("playable", true)
	root.set_meta("pier_number", 4)
	root.set_meta("shell_layer", true)
	root.set_meta("thead", true)
	var z1 := PIER4_THEAD_Z1
	var z0 := PIER4_THEAD_Z0
	# Six 2.8 m strips, slightly overlapping, covering x 6.5..24.5.
	for k in 6:
		var cx := PIER4_THEAD_X0 + 1.4 + float(k) * ((PIER4_THEAD_W - 2.8) / 5.0)
		_clone_pier_visual(root, "Strip%d" % k, Vector3(cx, DECK, z1), Vector3(cx, DECK, z0))
	var body := StaticBody3D.new()
	body.name = "Pier4FerrisDeckColliders"
	root.add_child(body)
	var mid := Vector3(PIER4_X, DECK, (z0 + z1) * 0.5)
	# Overlap the shaft by 0.15 m so there is no seam to fall through.
	var floor := CollisionShape3D.new()
	var fs := BoxShape3D.new()
	fs.size = Vector3(PIER4_THEAD_W, 0.3, PIER4_THEAD_D + 0.15)
	floor.shape = fs
	floor.position = mid + Vector3(0, -0.15, 0.075)
	body.add_child(floor)
	# Outer collision rails: west, east, seaward. The landward side stays open at the
	# stem; the two flanks beside that opening get their own rail below.
	for rail in [
		[Vector3(PIER4_THEAD_X0, DECK + 0.6, mid.z), Vector3(0.1, 1.2, PIER4_THEAD_D)],
		[Vector3(PIER4_THEAD_X1, DECK + 0.6, mid.z), Vector3(0.1, 1.2, PIER4_THEAD_D)],
		[Vector3(PIER4_X, DECK + 0.6, z0), Vector3(PIER4_THEAD_W, 1.2, 0.1)],
	]:
		var cs := CollisionShape3D.new()
		var bx := BoxShape3D.new()
		bx.size = rail[1]
		cs.shape = bx
		cs.position = rail[0]
		body.add_child(cs)
	_clip_thead_piles(root)
	_pier4_thead_rail(root, body)


func _clone_pier_visual(parent: Node3D, nm: String, a: Vector3, b: Vector3) -> void:
	# Same mesh clone as GHLayoutV4.build_pier, parented under the T-head.
	var harbour := parent.get_parent().get_node_or_null("Harbour") if parent.get_parent() else null
	var v := b - a
	var plen := v.length()
	var s := plen / 62.0
	var yaw := atan2(-v.x, -v.z)
	var mid := (a + b) * 0.5
	for src_nm in ["GH_PierDeck", "GH_PierPosts"]:
		var src := harbour.get_node_or_null(src_nm) as MeshInstance3D if harbour else null
		if src == null:
			continue
		var mi := MeshInstance3D.new()
		mi.name = nm + "_" + src_nm.trim_prefix("GH_")
		mi.mesh = src.mesh
		for i in src.get_surface_override_material_count():
			mi.set_surface_override_material(i, src.get_surface_override_material(i))
		mi.material_override = src.material_override
		parent.add_child(mi)
		var xf := Transform3D(Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3(1, 1, s)), Vector3(mid.x, DECK, mid.z)) \
				* Transform3D(Basis.IDENTITY, Vector3(0, 0, 15.0))
		mi.global_transform = xf * src.global_transform


## Cut every T-head GH_PierPosts clone off at the deck. The above-deck uprights go;
## the piles from the water up to y 0 stay. The shared harbour mesh is not edited.
func _clip_thead_piles(root: Node3D) -> void:
	for child in root.get_children():
		if child is MeshInstance3D and String(child.name).ends_with("PierPosts"):
			_clip_post_tops(child as MeshInstance3D)


func _clip_post_tops(mi: MeshInstance3D) -> void:
	var mesh := mi.mesh
	if mesh == null or mesh.get_surface_count() == 0:
		return
	var arrays: Array = mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	if verts.is_empty():
		return
	var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var indexed := not idx.is_empty()
	var n := idx.size() if indexed else verts.size()
	var clipped := PackedVector3Array()
	clipped.resize(verts.size())
	for i in verts.size():
		var v := verts[i]
		if v.y > 0.0:
			v.y = 0.0
		clipped[i] = v
	var keep := PackedInt32Array()
	var t := 0
	while t + 2 < n:
		var ia: int = idx[t] if indexed else t
		var ib: int = idx[t + 1] if indexed else t + 1
		var ic: int = idx[t + 2] if indexed else t + 2
		# Drop the cap that sat on top of each upright. Sides now end at the deck.
		if verts[ia].y > 0.15 and verts[ib].y > 0.15 and verts[ic].y > 0.15:
			t += 3
			continue
		keep.append(ia)
		keep.append(ib)
		keep.append(ic)
		t += 3
	arrays[Mesh.ARRAY_VERTEX] = clipped
	arrays[Mesh.ARRAY_INDEX] = keep
	var rebuilt := ArrayMesh.new()
	rebuilt.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var mat := mesh.surface_get_material(0)
	if mat:
		rebuilt.surface_set_material(0, mat)
	mi.mesh = rebuilt


## Weathered timber in the same dark ink family as GH_PierPosts vertex colour,
## and a murky tan-grey hemp for the rope.
const RAIL_POST_H := 1.05
const RAIL_POST_T := 0.16
const RAIL_SPACING := 1.75
const RAIL_WOOD := Color(0.055, 0.048, 0.042)
const RAIL_ROPE := Color(0.34, 0.30, 0.24)
const RAIL_SAG := 0.18
const RAIL_TIE := 0.88


## Posts around the T-head rim, rope between neighbours, and an opening where the
## Pier 4 stem comes aboard. Anything the wheel would hit is left out.
func _pier4_thead_rail(root: Node3D, body: StaticBody3D) -> void:
	var rail := Node3D.new()
	rail.name = "Pier4TheadRail"
	root.add_child(rail)
	var wood := StandardMaterial3D.new()
	wood.albedo_color = RAIL_WOOD
	wood.roughness = 0.9
	var rope_mat := StandardMaterial3D.new()
	rope_mat.albedo_color = RAIL_ROPE
	rope_mat.roughness = 0.96
	var gap0 := PIER4_GAP_X.x
	var gap1 := PIER4_GAP_X.y
	var x0 := PIER4_THEAD_X0
	var x1 := PIER4_THEAD_X1
	var z0 := PIER4_THEAD_Z0
	var z1 := PIER4_THEAD_Z1
	var edges: Array = [
		[Vector3(x0, DECK, z0), Vector3(x0, DECK, z1)],
		[Vector3(x0, DECK, z0), Vector3(x1, DECK, z0)],
		[Vector3(x1, DECK, z0), Vector3(x1, DECK, z1)],
		[Vector3(x0, DECK, z1), Vector3(gap0, DECK, z1)],
		[Vector3(gap1, DECK, z1), Vector3(x1, DECK, z1)],
	]
	var placed: Array[Vector3] = []
	var spans: Array = []
	var post_mesh := BoxMesh.new()
	post_mesh.size = Vector3(RAIL_POST_T, RAIL_POST_H, RAIL_POST_T)
	for edge in edges:
		var pts: Array = _rail_points(edge[0], edge[1], RAIL_SPACING)
		var kept: Array[Vector3] = []
		for p in pts:
			var at: Vector3 = p
			if _rail_near(placed, at):
				kept.append(at)
				continue
			var box := AABB(at + Vector3(-RAIL_POST_T * 0.5, 0.0, -RAIL_POST_T * 0.5), Vector3(RAIL_POST_T, RAIL_POST_H, RAIL_POST_T))
			if GHPier4Ferris.post_conflict(box) != "":
				continue
			var mi := MeshInstance3D.new()
			mi.name = "RailPost"
			mi.mesh = post_mesh
			mi.material_override = wood
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			rail.add_child(mi)
			mi.position = at + Vector3(0.0, RAIL_POST_H * 0.5, 0.0)
			placed.append(at)
			kept.append(at)
		for i in range(kept.size() - 1):
			var a: Vector3 = kept[i]
			var b: Vector3 = kept[i + 1]
			if a.distance_to(b) < 0.2 or a.distance_to(b) > 2.15:
				continue
			var rope_box := AABB(
				Vector3(minf(a.x, b.x) - 0.05, RAIL_POST_H * RAIL_TIE - RAIL_SAG - 0.04, minf(a.z, b.z) - 0.05),
				Vector3(absf(a.x - b.x) + 0.1, RAIL_SAG + 0.12, absf(a.z - b.z) + 0.1))
			if GHPier4Ferris.post_conflict(rope_box) != "":
				continue
			_rail_rope(rail, a, b, rope_mat)
			spans.append([a, b])
	# Landward flanks only. West, east and seaward already have collision rails.
	for flank in [[x0, gap0], [gap1, x1]]:
		var cs := CollisionShape3D.new()
		var bx := BoxShape3D.new()
		bx.size = Vector3(flank[1] - flank[0], 1.05, 0.12)
		cs.shape = bx
		cs.position = Vector3((flank[0] + flank[1]) * 0.5, DECK + 0.52, z1)
		body.add_child(cs)
	rail.set_meta("posts", placed)
	rail.set_meta("spans", spans)
	rail.set_meta("gap_x", PIER4_GAP_X)


func _rail_near(placed: Array[Vector3], p: Vector3) -> bool:
	for q in placed:
		if q.distance_to(p) < 0.25:
			return true
	return false


func _rail_points(a: Vector3, b: Vector3, target: float) -> Array:
	var length := a.distance_to(b)
	if length < 0.4:
		return [a, b]
	var intervals := maxi(1, int(round(length / target)))
	var step := length / float(intervals)
	while step > 2.0:
		intervals += 1
		step = length / float(intervals)
	while step < 1.5 and intervals > 1:
		intervals -= 1
		step = length / float(intervals)
	var pts: Array = []
	for i in intervals + 1:
		pts.append(a.lerp(b, float(i) / float(intervals)))
	return pts


func _rail_rope(parent: Node3D, a: Vector3, b: Vector3, mat: Material) -> void:
	var tie_y := RAIL_POST_H * RAIL_TIE
	var from := a + Vector3(0.0, tie_y, 0.0)
	var to := b + Vector3(0.0, tie_y, 0.0)
	var segs := 4
	var prev := from
	for i in segs:
		var t := float(i + 1) / float(segs)
		var p := from.lerp(to, t)
		# Parabola, zero at the posts and deepest at mid-span.
		p.y -= RAIL_SAG * 4.0 * t * (1.0 - t)
		_rail_segment(parent, prev, p, mat)
		prev = p


func _rail_segment(parent: Node3D, a: Vector3, b: Vector3, mat: Material) -> void:
	var d := b - a
	var length := d.length()
	if length < 0.02:
		return
	var mi := MeshInstance3D.new()
	mi.name = "RailRope"
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.018
	cyl.bottom_radius = 0.018
	cyl.height = length
	cyl.radial_segments = 5
	mi.mesh = cyl
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	mi.position = (a + b) * 0.5
	var up := d / length
	var side := up.cross(Vector3.FORWARD if absf(up.z) < 0.9 else Vector3.RIGHT).normalized()
	var fwd := side.cross(up).normalized()
	mi.transform = Transform3D(Basis(side, up, fwd), mi.position)


func _open_boardwalk_crossing(main: Node3D) -> void:
	# Leave a gap in the boardwalk rails so the player can walk from the east boardwalk onto Pier 4.
	var body := main.find_child("BoardwalkColliders", true, false) as StaticBody3D
	if body == null:
		return
	var x0 := PIER4_GAP_X.x
	var x1 := PIER4_GAP_X.y
	var z_sea := GHLayoutV4.BW_Z - GHLayoutV4.BW_HALF
	for cs in body.get_children():
		if not (cs is CollisionShape3D) or not ((cs as CollisionShape3D).shape is BoxShape3D):
			continue
		var box := cs as CollisionShape3D
		if box.disabled:
			continue
		var bs := (box.shape as BoxShape3D).size
		var c: Vector3 = box.global_position
		# East end cap (thin in x, at the boardwalk's east end) sits inside Pier 4's width.
		if bs.x <= 0.3 and bs.z >= 1.0 and absf(c.x - GHLayoutV4.BW_X.y) < 0.4:
			box.disabled = true
			body.set_meta("pier4_end_cap_cut", true)
			continue
		# X-aligned rails (thin in z) that cross the pier: seaward rail and the short landward stub at x 15.
		if bs.z <= 0.3 and bs.x >= 0.5:
			var lo := c.x - bs.x * 0.5
			var hi := c.x + bs.x * 0.5
			if hi <= x0 or lo >= x1:
				continue
			box.disabled = true
			for seg in [[lo, x0], [x1, hi]]:
				if seg[1] - seg[0] < 0.05:
					continue
				var n := CollisionShape3D.new()
				var nb := BoxShape3D.new()
				nb.size = Vector3(seg[1] - seg[0], bs.y, bs.z)
				n.shape = nb
				body.add_child(n)
				n.global_position = Vector3((seg[0] + seg[1]) * 0.5, c.y, c.z)
				n.rotation = box.rotation
			body.set_meta("pier4_rail_cut", true)
	# Keep z_sea referenced so a future tighter cut can key off the seaward rail line.
	body.set_meta("pier4_gap_z_sea", z_sea)


func _unused_w1() -> void:
	# Leave PIER_SLOT_W1 as an unused marker, not a deck (MiddlePier is Pier 2).
	var m := Marker3D.new()
	m.name = "UnusedSlot_W1"
	add_child(m)
	m.global_position = SLOT_W1
	m.set_meta("note", "Reserved baked slot; unused. Pier 2 is MiddlePier.")


func _anchors_pier1() -> void:
	# Arrival and messages. Reuses BuildingPier; no new W2 deck (would duplicate).
	var a := _anchor_group("Pier1_Anchors")
	var A := PIER1_A
	var B := PIER1_B
	_mark(a, "Booth", along(A, B, 0.08), 0.0)                 # PROPOSED second dial-out booth; live booth is still on Pier 3
	_mark(a, "MoonPhone", along(A, B, 0.11) + harbour_side(A, B) * -0.8, 0.0)  # P2.191-192, beside the booth approach
	_mark(a, "FerryStage", along(A, B, 0.18), 0.0)             # P2.131 ferry arrival
	_mark(a, "Tender", along(A, B, 0.22) + harbour_side(A, B) * BOAT_OFF, 0.0)  # look-only tender; not aimed at the Sealab
	_mark(a, "CoffeeBench", along(A, B, 0.28), 0.0)
	_mark(a, "SteamRacer", along(A, B, 0.42), 0.0)             # rope-off slot; wave-gated
	_mark(a, "PlatformBarrow", along(A, B, 0.35), 0.0)
	_mark(a, "HaltHatchProposed", along(A, B, 0.14), 0.0)      # PROPOSED; live GHHaltDepot hatch stays on PierMain until CEC picks
	_mark(a, "End", along(A, B, 0.86), 0.0)                    # short of the moored large ship
	_shared_approach(a, A, B, 0.04)
	_moorings(a, 1, A, B, 0.30, 0.58)


func _anchors_pier2() -> void:
	# Work. Reuses MiddlePier (already walkable in GHLayoutV4). W1 stays unused.
	var a := _anchor_group("Pier2_Anchors")
	var A := PIER2_A
	var B := PIER2_B
	_mark(a, "CrateStack", along(A, B, 0.22), 0.0)
	_mark(a, "GoodsShed", along(A, B, 0.32) + harbour_side(A, B) * -2.4, 0.0)  # layer beside the deck, not Warehouse No. 3
	_mark(a, "CargoCrane", along(A, B, 0.40) + harbour_side(A, B) * 2.2, 0.0)
	_mark(a, "NetPiles", along(A, B, 0.50), 0.0)
	_mark(a, "HumanfishBucket", along(A, B, 0.26) + harbour_side(A, B) * -0.7, 0.0)  # P2.140, behind crates
	_mark(a, "FinkmanSpectacles", along(A, B, 0.20), 0.0)       # P2.43 moved here (PROPOSED)
	_mark(a, "CellarHatch", along(A, B, 0.55), 0.0)             # R2.13c fish cellar
	_mark(a, "Fishermen", along(A, B, 0.90), 0.0)
	_mark(a, "TourSloop", along(A, B, 0.70) + harbour_side(A, B) * (BOAT_OFF + 1.2), 0.0)  # off the side, short of the Sealab
	_shared_approach(a, A, B, 0.05)
	_moorings(a, 2, A, B, 0.34, 0.62)


func _anchors_pier3() -> void:
	# Civic hub, unchanged deck. Markers only: moorings + a newspaper box at the approach.
	var a := _anchor_group("Pier3_Anchors")
	var A := PIER3_A
	var B := PIER3_B
	_shared_approach(a, A, B, 0.04)  # on the quay approach, landward of the Market branch
	_moorings(a, 3, A, B, 0.48, 0.70)  # seaward of the Market (z 2.7-9.3) and the boardwalk


func _anchors_pier4() -> void:
	# Leisure by day, eerie at night. New E1 deck. FerrisSlot / TicketBooth stay
	# as dressing markers on this deck; the live 18 m wheel sits on the T-head
	# when GH_PIER4_FERRIS is on. Pier 4 is the only wheel (CEC 2 Dec 2026).
	var a := _anchor_group("Pier4_Anchors")
	var A := PIER4_A
	var B := PIER4_B
	_mark(a, "PromenadeShelter", along(A, B, 0.22), 0.0)
	_mark(a, "PromenadeBench", along(A, B, 0.30), 0.0)
	_mark(a, "EvidencePolaroid", along(A, B, 0.88) + harbour_side(A, B) * 1.2, 0.0)  # P2.45 seaward rail
	_mark(a, "Minstrels", along(A, B, 0.36), 0.0)               # P2.120 usual pitch
	_mark(a, "BarrelOrgan", along(A, B, 0.38) + harbour_side(A, B) * 0.7, 0.0)
	_mark(a, "NightLanternLine", along(A, B, 0.55), 0.0)        # P2.129 unicyclist
	_mark(a, "NellMotor", along(A, B, 0.90), 0.0)               # P2.144
	_mark(a, "StorkLanding", along(A, B, 0.18), 0.0)
	_mark(a, "FerrisSlot", along(A, B, 0.82), 0.0)              # dressing marker; live 18 m wheel is on the T-head (toggle)
	_mark(a, "TicketBooth", along(A, B, 0.74), 0.0)
	_mark(a, "Fishermen", along(A, B, 0.92), 0.0)
	_shared_approach(a, A, B, 0.08)
	_moorings(a, 4, A, B, 0.25, 0.85)
	# On-deck markers follow the raised span / ramps. Boat slots stay at water y 0.
	for node in a.find_children("*", "Marker3D", true, false):
		var m := node as Marker3D
		var p := m.global_position
		if String(m.name).contains("BoatSlot"):
			p.y = DECK
		else:
			p.y = pier4_deck_y(p.z)
		m.global_position = p


func _anchors_pier5() -> void:
	# Craft and departure. Existing slipway; no new jetty. Launch must not aim at the Sealab or the spit.
	# Pier5_BoatSlot_A/B are empty Marker3Ds. They do not look up PF_Rowboat_Boathouse —
	# that name is a berths-JSON / kit label, not a live node. The only live rowboat
	# collider is GH_COL_Rowboat_Beached on the east beach, not at this slipway.
	var a := _anchor_group("Pier5_Anchors")
	var slip := PIER5_SLIP
	# A short local axis: seaward is -Z toward the harbour, stopping short of the boardwalk (z 0.8).
	var A := slip
	var B := Vector3(slip.x, 0.0, 4.0)  # still north of the boardwalk (z 2.2)
	_mark(a, "Slipway", slip, 0.0)
	_mark(a, "CanoeLaunch", Vector3(slip.x, 0.0, 8.5), 0.0)
	_mark(a, "Rowboat", Vector3(slip.x - 2.4, 0.0, 9.5), 0.0)
	_mark(a, "Dinghy", Vector3(slip.x - 3.2, 0.0, 7.5), 0.0)
	_mark(a, "BoatShed", Vector3(slip.x + 2.2, 0.0, 15.0), 0.0)  # layer, not a rebuild of the baked boathouse
	_mark(a, "BarnacledBeams", Vector3(slip.x, 0.0, 6.5), 0.0)  # P2.15 Groten
	_mark(a, "TideLineBottle", Vector3(slip.x - 1.6, 0.0, 5.2), 0.0)  # P2.251 find (payoff stays on Pier 3)
	_mark(a, "KelpPiles", Vector3(slip.x + 1.6, 0.0, 7.0), 0.0)  # P2.141
	_mark(a, "Fishermen", Vector3(slip.x, 0.0, 10.5), 0.0)
	_shared_approach(a, Vector3(slip.x, 0.0, 16.0), Vector3(slip.x, 0.0, slip.z), 0.2)
	_moorings(a, 5, A, B, 0.35, 0.75, -1.0)  # west side: open water, not toward BuildingPier / boardwalk


func _shared_approach(a: Node3D, A: Vector3, B: Vector3, t: float) -> void:
	var p := along(A, B, t)
	var s := harbour_side(A, B)
	_mark(a, "NewspaperBox", p + s * -1.15, 0.0)
	_mark(a, "DockLantern", p + s * 1.15, 0.0)
	_mark(a, "MooringBollard", along(A, B, minf(t + 0.08, 0.95)) + s * 1.2, 0.0)
	_mark(a, "Lifebuoy", along(A, B, minf(t + 0.12, 0.95)) + s * 1.2, 0.0)


func _moorings(a: Node3D, n: int, A: Vector3, B: Vector3, t_a: float, t_b: float, side_sign := 1.0) -> void:
	var s := harbour_side(A, B) * side_sign  # default +X / harbour, away from the lighthouse, short of the Sealab
	for pair in [["A", t_a], ["B", t_b]]:
		var tag: String = pair[0]
		var t: float = pair[1]
		var on := along(A, B, t)
		on.y = DECK
		var boat: Vector3 = on + s * BOAT_OFF
		boat.y = DECK
		var work: Vector3 = on + s * WORKER_OFF
		work.y = DECK
		_mark(a, "Pier%d_BoatSlot_%s" % [n, tag], boat, 0.0)
		_mark(a, "Pier%d_Dockworker_%s" % [n, tag], work, 0.0)


func _anchor_group(nm: String) -> Node3D:
	var n := Node3D.new()
	n.name = nm
	add_child(n)
	return n


func _mark(parent: Node3D, nm: String, pos: Vector3, yaw_deg: float = 0.0) -> Marker3D:
	var m := Marker3D.new()
	m.name = nm
	parent.add_child(m)
	var p := pos
	if is_zero_approx(p.y) and nm != "Slipway":
		p.y = DECK
	m.global_position = p
	m.rotation_degrees.y = yaw_deg
	return m


func _signs() -> void:
	# Small plank + Label3D, reused primitives only. No imported sign mesh.
	_sign_at("Sign_Pier1", along(PIER1_A, PIER1_B, 0.02) + harbour_side(PIER1_A, PIER1_B) * -1.5, 20.0, "PIER 1")
	_sign_at("Sign_Pier2", along(PIER2_A, PIER2_B, 0.02) + harbour_side(PIER2_A, PIER2_B) * -1.5, 0.0, "PIER 2")
	_sign_at("Sign_Pier3", Vector3(1.7, 0.0, 14.4), 0.0, "PIER 3")
	_sign_at("Sign_Pier4", along(PIER4_A, PIER4_B, 0.06) + harbour_side(PIER4_A, PIER4_B) * -1.5, 0.0, "PIER 4")
	_sign_at("Sign_Pier5", Vector3(PIER5_SLIP.x + 2.6, 0.0, 14.8), -20.0, "PIER 5")


func _sign_at(nm: String, pos: Vector3, yaw_deg: float, text: String) -> void:
	var n := Node3D.new()
	n.name = nm
	add_child(n)
	var sign_y := pier4_deck_y(pos.z) if nm == "Sign_Pier4" else DECK
	n.global_position = Vector3(pos.x, sign_y, pos.z)
	n.rotation_degrees.y = yaw_deg
	var mat := StandardMaterial3D.new()
	mat.albedo_color = SIGN_DARK
	mat.roughness = 1.0
	var post := MeshInstance3D.new()
	var pb := BoxMesh.new()
	pb.size = Vector3(0.06, 1.15, 0.06)
	post.mesh = pb
	post.material_override = mat
	post.position.y = 0.575
	post.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(post)
	var face := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.62, 0.30, 0.04)
	face.mesh = bm
	face.material_override = mat
	face.position.y = 1.20
	face.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(face)
	var lab := Label3D.new()
	lab.name = "Text"
	lab.text = text
	lab.font_size = 42
	lab.outline_size = 8
	lab.outline_modulate = Color(0, 0, 0, 1)
	lab.modulate = SIGN_BONE
	lab.pixel_size = 0.0045
	lab.position = Vector3(0, 1.20, 0.03)
	n.add_child(lab)
