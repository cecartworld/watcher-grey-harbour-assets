extends SceneTree
## xvfb: godot --path game -s res://tests/preview_watcher_tripo.gd -- OUTDIR
## Tripo v3 Watcher (harbour-finish-watcher-tripo): pier noon + night stills, Act 3 walk-cycle frames (Kimodo walk).
func _init() -> void: _run.call_deferred()
func _shot(world: Node3D, path: String, pos: Vector3, at: Vector3, fov: float) -> void:
	world.set_camera(pos, at, fov)
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 60: await process_frame
	var m: Node3D = world.main
	var w: Node3D = m.get_node("Watcher")
	var wp: Vector3 = w.global_position
	var fwd: Vector3 = w.global_transform.basis.z.normalized()
	var side: Vector3 = fwd.cross(Vector3.UP).normalized()
	for period in ["noon", "dark"]:
		m.day_night.set_period(period, true)
		for i in 20: await process_frame
		await _shot(world, "%s/pier_%s_wide.png" % [o, period], wp + fwd * 5.5 + side * 2.0 + Vector3(0, 1.6, 0), wp + Vector3(0, 1.0, 0), 50.0)
		await _shot(world, "%s/pier_%s_close.png" % [o, period], wp + fwd * 2.2 + side * 0.6 + Vector3(0, 1.6, 0), wp + Vector3(0, 1.35, 0), 45.0)
	if OS.get_environment("GH_PREVIEW_NOWALK") == "1": quit(); return
	m.day_night.set_period("noon", true)
	world.apply_act(3)
	var start := Vector3(30, 0.2, 28)
	world.place_player(start)
	for i in 30: await physics_frame
	world.walk_to(start + Vector3(-12, 0, 0))
	for f in 150:
		await physics_frame
		var p: Vector3 = world.player.global_position
		world.set_camera(p + Vector3(0.4, 1.1, 2.4), p + Vector3(0, 0.95, 0), 42.0)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/walk/f_%04d.png" % [o, f])
	quit()
