extends SceneTree
## xvfb: godot --path game -s res://tests/preview_vane_lookout.gd -- OUTDIR
## Vane beside coin telescope, rest pose, forest belt behind (CEC pt348u).
func _init() -> void: _run.call_deferred()
func _shot(world: Node3D, path: String, pos: Vector3, at: Vector3, fov := 50.0) -> void:
	world.set_camera(pos, at, fov)
	for i in 12: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
	print("[vane_lookout] ", path)
func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	GHLiefStand.store_override = {}
	GHOldManCover.store_override = {"old_man_cover_cutscene": true}
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 50: await process_frame
	GHNpcHooks.attach(world)
	for i in 15: await process_frame
	var lk: GHLookout = world.main.get_node("Lookout")
	lk.open_gate()
	world.main.set_meta("lookout_unlocked", true)
	var c: Vector3 = lk.keeper.global_position + Vector3(0, 1.0, 0)
	var scope: Node3D = world.main.get_node("CoinTelescope")
	var cover = world.main.get_node_or_null("OldManCover")
	if cover: cover.set_process(false)
	world.place_player(lk.keeper.global_position + Vector3(3.5, 0.2, -1.5))  # off-side; no Watcher ghost over Vane
	for i in 30: await physics_frame
	if world.main.get("day_night"):
		world.main.day_night.set_period("noon", true)
	for i in 20: await process_frame
	await _shot(world, o + "/vane_lookout_close.png",
		c + Vector3(2.2, 0.3, 1.5), c + Vector3(0, 0.05, 0), 42.0)
	await _shot(world, o + "/vane_lookout_wide.png",
		Vector3(-6.5, 16.0, 45.5), c + Vector3(1.0, 1.2, 6.0), 58.0)  # include forest belt on horizon
	await _shot(world, o + "/vane_lookout_with_scope.png",
		scope.global_position + Vector3(2.4, 1.6, 3.0), c, 46.0)  # scope FG, Vane beside
	await _shot(world, o + "/vane_lookout_forest.png",
		Vector3(-4.0, 15.0, 51.0), Vector3(0.0, 14.5, 58.0), 50.0)  # straight at the belt
	quit()
