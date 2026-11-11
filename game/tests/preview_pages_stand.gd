extends SceneTree
## xvfb: godot --path game -s res://tests/preview_pages_stand.gd -- OUTDIR
func _init() -> void: _run.call_deferred()
func _shot(world: Node3D, path: String, pos: Vector3, at: Vector3, fov := 50.0) -> void:
	world.set_camera(pos, at, fov)
	for i in 12: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
	print("[pages_stand] ", path)
func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	GHLiefStand.store_override = {"telescope_saw_pages_stand": true}
	GHOldManCover.store_override = {"old_man_cover_cutscene": true}
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 50: await process_frame
	GHNpcHooks.attach(world)
	for i in 20: await process_frame
	var st: Node3D = world.main.get_node("LiefStand")
	var c: Vector3 = st.pages.global_position + Vector3(0, 1.0, 0)
	world.place_player(st.global_position + Vector3(0, 0.2, 2.5))
	for i in 20: await physics_frame
	if world.main.get("day_night"):
		world.main.day_night.set_period("noon", true)
	for i in 20: await process_frame
	await _shot(world, o + "/pages_stand_close.png", c + Vector3(1.8, 0.3, 2.2), c + Vector3(0, 0.1, 0), 44.0)
	await _shot(world, o + "/pages_stand_wide.png", st.global_position + Vector3(6.0, 4.5, 5.0), c, 55.0)
	await _shot(world, o + "/pages_stand_table.png", st.global_position + Vector3(0.2, 1.6, 2.8), c, 48.0)
	quit()
