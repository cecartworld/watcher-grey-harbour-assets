extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_npc_placement.gd
## GHNpcPlacement: floor-only ground snap + body clearance + nudge (for Pages/Ingrid/Vane/Tobias later).
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 50: await process_frame
	ok(GHNpcPlacement.is_floor_name("GH_COL_Land"), "Land is floor")
	ok(GHNpcPlacement.is_floor_name("GH_COL_V5_PierMain_Deck"), "Deck substr is floor")
	ok(not GHNpcPlacement.is_floor_name("GH_COL_BeachNetRack_1"), "net rack is NOT floor")
	ok(not GHNpcPlacement.is_floor_name("GH_COL_Boulder_7"), "boulder is NOT floor")
	ok(GHNpcPlacement.is_ignored_name("ScreenCol"), "TroupeCamp ScreenCol ignored")
	var rack_hint := Vector3(37.4, 0.0, 23.6)
	var naive: Dictionary = w.get_world_3d().direct_space_state.intersect_ray(
		PhysicsRayQueryParameters3D.create(rack_hint + Vector3(0, 8, 0), rack_hint + Vector3(0, -20, 0)))
	ok(not naive.is_empty() and String(naive.collider.name) == "GH_COL_BeachNetRack_1", "naive ray hits net rack")
	var land: Dictionary = GHNpcPlacement.ground_hit(w, rack_hint)
	ok(not land.is_empty() and String(land.name) == "GH_COL_Land", "ground_hit skips rack to Land")
	ok(land.position.y < 0.0, "Land under rack is below y=0 (%.2f)" % land.position.y)
	var spot: Dictionary = GHNpcPlacement.place_on_ground(w, rack_hint, {"prefer_y_max": 1.0})
	ok(not spot.is_empty(), "place_on_ground finds a spot from rack hint")
	ok(String(spot.floor) == "GH_COL_Land", "placed on Land")
	ok(GHNpcPlacement.is_clear(w, spot.position), "placed spot is clear")
	var on_land_under_rack := Vector3(rack_hint.x, land.position.y, rack_hint.z)
	var bl: Array = GHNpcPlacement.blockers(w, on_land_under_rack)
	ok(bl.has("GH_COL_BeachNetRack_1"), "Land under rack reports BeachNetRack blocker %s" % bl)
	var ko: Dictionary = GHNpcPlacement.place_on_ground(w, GHBoothHelpline.BEACH_BOOTH, {"prefer_y_max": 1.0, "keep_out": [[GHBoothHelpline.BEACH_BOOTH, 2.6]]})
	ok(not ko.is_empty() and Vector2(ko.position.x - GHBoothHelpline.BEACH_BOOTH.x, ko.position.z - GHBoothHelpline.BEACH_BOOTH.z).length() >= 2.6 - 0.05, "keep_out pushes outside booth tree circle")
	print("fails=", fails)
	quit(fails)
