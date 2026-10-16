extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_library_shore.gd
## CEC 16 Oct: the Pier Library's sand bank joins the main beach. Walk the player from the beach spawn
## (game/rooms/beach/room_beach.gd) with click-to-walk (demo_world.walk_to) to the library and check it arrives.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 10: await physics_frame
	var m: Node3D = w.main
	var L := GHLayoutV4
	ok(m.get_node_or_null("LibraryShore") != null and m.get_node_or_null("LibraryShoreCollider") != null, "shore spit + collider")
	var ss: PhysicsDirectSpaceState3D = m.get_world_3d().direct_space_state
	# walkable all along, above the water, nothing overhead lower than the Watcher (1.905 m)
	var all_ok := true; var head_ok := true
	for i in L.SHORE.size() - 1:
		var p: Array = L.SHORE[i]
		var q := PhysicsRayQueryParameters3D.create(Vector3(p[0], 3, p[2]), Vector3(p[0], -4, p[2])); q.collision_mask = 1
		var r: Dictionary = ss.intersect_ray(q)
		if r.is_empty() or r.position.y < -1.6: all_ok = false; print("  no ground at ", p)
		var up := PhysicsRayQueryParameters3D.create(Vector3(p[0], float(p[1]) + 0.1, p[2]), Vector3(p[0], float(p[1]) + 2.0, p[2]))
		up.collision_mask = 1
		if not ss.intersect_ray(up).is_empty(): head_ok = false; print("  low headroom at ", p)
	ok(all_ok, "ground above the water all along the spit")
	ok(head_ok, ">= 1.9 m headroom all along the walk")
	w.place_player(Vector3(30, 0.2, 28))    # beach spawn
	for i in 30: await physics_frame
	w.walk_to(L.SHORE_END)
	var t := 0.0; var got := [false]   # lambdas capture locals by value: use an array
	w.arrived.connect(func() -> void: got[0] = true)
	var last: Vector3 = w.player.global_position; var stuck := 0.0
	while t < 40.0 and not got[0]:
		await physics_frame
		t += 1.0 / 60.0
		if w.player.global_position.distance_to(last) < 0.002: stuck += 1.0 / 60.0
		else: stuck = 0.0
		last = w.player.global_position
		if stuck > 2.0: break
	var pp: Vector3 = w.player.global_position
	ok(got[0], "walked from the beach spawn to the library (%.1f s, at %s)" % [t, pp])
	ok(pp.y > -1.6, "never fell into the water (y %.2f)" % pp.y)
	var lib := m.get_node("PierLibrary") as GHPierLibrary
	for i in 6: await process_frame
	ok(lib.distance_to_player() < 3.5 and lib.reveal > 0.99, "library revealed at the end (%.1f m)" % lib.distance_to_player())
	print("RESULT: %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	quit(fails)
