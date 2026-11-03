extends SceneTree
## Headless: godot --path game -s res://tests/test_polyfork_v4.gd
## CEC 2 Nov t292u: second encroaching screen tree hidden, "Eighth Channel" on the stage banner.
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
	for q in [Vector2(41.45, 29.67), Vector2(41.10, 30.58), Vector2(41.03, 32.37)]:
		ok(c.screen_trees.filter(func(t): return Vector2(t[0].x, t[0].z).distance_to(q) < 0.3).is_empty(), "screen tree %s hidden (t290u/t292u)" % q)
	for q in [Vector2(40.4008, 30.0623), Vector2(39.6825, 29.1904), Vector2(41.1896, 33.0194), Vector2(40.5243, 32.0778)]:   # t293s1360: #60 now hidden
		ok(c.screen_trees.any(func(t): return Vector2(t[0].x, t[0].z).distance_to(q) < 0.01), "neighbour tree kept %s" % q)
	ok(c.has_node("ScreenCol"), "tree-line wall kept")
	ok(c.seats.filter(func(se): return Vector2(se.x, se.z).distance_to(Vector2(44.25, 27.44)) < 0.5).is_empty() and c.seats.size() == 2, "floating log seat (CEC t196u) hidden, other 2 seats kept")
	var bt := p.find_children("BannerText_v4", "MeshInstance3D", true, false)
	ok(bt.size() == 1, "Eighth Channel banner decal present")
	if bt.size() == 1:
		var tex: Texture2D = (bt[0] as MeshInstance3D).material_override.albedo_texture
		ok(tex != null and tex.resource_path.ends_with("eighth-channel_v4.png"), "banner texture v4")
		var fwd: Vector3 = (bt[0] as Node3D).global_transform.basis.z.normalized()
		var fire := c.fire_pos - (bt[0] as Node3D).global_position
		ok(fwd.dot(Vector3(fire.x, 0, fire.z).normalized()) > 0.5, "banner text faces the fire side")
	print("RESULT %s" % ("OK" if fails == 0 else "FAIL %d" % fails))
	quit(fails)
