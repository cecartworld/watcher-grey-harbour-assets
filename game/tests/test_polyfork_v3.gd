extends SceneTree
## Headless: godot --path game -s res://tests/test_polyfork_v3.gd
## CEC 2 Nov t290u: stage flipped to face the fire/sea, fitted to his sketch outline; the yellow-highlighted screen tree taken out.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 20: await process_frame
	GHLiefStand.store_override = {}
	GHNpcHooks.attach(w)
	await physics_frame
	var p := w.main.get_node("PolyforkDressing_v1") as GHPolyforkDressing
	var c := w.main.get_node("TroupeCamp") as GHTroupeCamp
	var e: Array = GHPolyforkDressing.PIECES["band_stage"][1][0]
	var st = p.placed.filter(func(x): return x.name == "band_stage")
	ok(st.size() == 1, "stage placed (skipped: %s)" % [p.skipped])
	var front := Vector2(sin(deg_to_rad(e[2])), cos(deg_to_rad(e[2])))   # model front = local +Z
	var s2 := Vector2(e[0], e[1]); var fire := Vector2(c.fire_pos.x, c.fire_pos.z)
	ok(front.dot((fire - s2).normalized()) > 0.6, "stage front faces the fire (dot %.2f)" % front.dot((fire - s2).normalized()))
	ok(front.y < -0.8, "front faces away from the screen trees, seaward (front %s)" % front)
	ok(s2.distance_to(Vector2(44.8, 31.7)) < 1.0, "centre on CEC's sketch outline (%s)" % s2)
	ok(GHTroupeCamp.REMOVED_SCREEN_TREES_ENABLED, "removed-tree flag on")
	var near := c.screen_trees.filter(func(t): return Vector2(t[0].x, t[0].z).distance_to(Vector2(41.45, 29.67)) < 0.3)
	ok(near.is_empty(), "yellow tree (41.45, 29.67) gone")
	for q in [Vector2(40.4008, 30.0623), Vector2(39.6825, 29.1904), Vector2(41.1896, 33.0194)]:   # #60 hidden by t293s1360
		ok(c.screen_trees.any(func(t): return Vector2(t[0].x, t[0].z).distance_to(q) < 0.01), "neighbour tree kept in place %s" % q)
	print("screen_trees=", c.screen_trees.size())
	print("RESULT %s" % ("OK" if fails == 0 else "FAIL %d" % fails))
	quit(fails)
