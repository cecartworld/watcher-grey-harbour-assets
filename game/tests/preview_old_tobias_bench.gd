extends SceneTree
func _init() -> void: _run.call_deferred()
func _shot(world: Node3D, path: String, pos: Vector3, at: Vector3, fov := 50.0) -> void:
	world.set_camera(pos, at, fov)
	for i in 12: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
	print("[old_tobias] ", path)
func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	GHOldManCover.store_override = {"old_man_cover_cutscene": true}
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 50: await process_frame
	GHNpcHooks.attach(world)
	for i in 20: await process_frame
	var ot: Node3D = world.main.get_node("OldTobiasBench")
	# Aim a little above the zinc rim (~0.89m) where his face peeks out.
	var c: Vector3 = ot.global_position + Vector3(0, 1.05, 0)
	world.place_player(ot.global_position + Vector3(2.0, 0.2, 2.0))
	for i in 20: await physics_frame
	if world.main.get("day_night"):
		world.main.day_night.set_period("noon", true)
	for i in 20: await process_frame
	# Face looks along -basis.z (landward, toward walkers coming up the pier).
	var toward: Vector3 = -ot.global_transform.basis.z
	var side: Vector3 = ot.global_transform.basis.x
	# High 3/4 from the approach side: face peeking over the rim, body down in the water.
	await _shot(world, o + "/tobias_bench_close.png", c + toward * 1.7 + side * 0.9 + Vector3(0, 1.1, 0), c + Vector3(0, 0.0, 0), 40.0)
	# Eye-level walk-past: player within NEAR_R so the pail is rattling.
	world.place_player(ot.global_position + toward * 0.6 - side * 1.8 + Vector3(0, 0.2, 0))
	for i in 10: await physics_frame
	await _shot(world, o + "/tobias_bench_walkpast.png", c + toward * 2.4 + side * 1.2 + Vector3(0, 0.3, 0), c + Vector3(0, 0.05, 0), 40.0)
	print("[old_tobias] vibe=%.2f near=%s dist=%.2f pail_off=%.4f" % [ot.vibe, ot.player_near, ot.player_xz_distance(), ot.pail.position.distance_to(ot.pail_base.origin)])
	await _shot(world, o + "/tobias_bench_face.png", c + toward * 1.2 + Vector3(0, 0.15, 0), c + Vector3(0, 0.05, 0), 36.0)
	await _shot(world, o + "/tobias_bench_wide.png", Vector3(6.0, 5.0, -28.0), c, 55.0)
	await _shot(world, o + "/tobias_bench_from_watcher.png", Vector3(-0.35, 2.2, -43.6) + Vector3(1.5, 0, 2.0), c, 48.0)
	quit()
