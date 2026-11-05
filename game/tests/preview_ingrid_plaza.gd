extends SceneTree
func _init() -> void: _run.call_deferred()
func _shot(world: Node3D, path: String, pos: Vector3, at: Vector3, fov := 50.0) -> void:
	world.set_camera(pos, at, fov)
	for i in 12: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
	print("[ingrid_plaza] ", path)
func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	GHOldManCover.store_override = {"old_man_cover_cutscene": true}
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 50: await process_frame
	GHNpcHooks.attach(world)
	for i in 20: await process_frame
	var ig: Node3D = world.main.get_node("IngridPlaza")
	# Freeze wander for stills
	ig.set_process(false)
	var c: Vector3 = ig.global_position + Vector3(0, 1.0, 0)
	world.place_player(ig.global_position + Vector3(2.0, 0.2, 2.0))
	for i in 20: await physics_frame
	if world.main.get("day_night"):
		world.main.day_night.set_period("noon", true)
	for i in 20: await process_frame
	await _shot(world, o + "/ingrid_plaza_close.png", c + Vector3(2.2, 0.4, 1.6), c + Vector3(0, 0.1, 0), 46.0)
	await _shot(world, o + "/ingrid_plaza_wide.png", Vector3(-8.0, 5.5, 16.0), c, 58.0)
	await _shot(world, o + "/ingrid_plaza_arcade.png", Vector3(-15.2, 2.2, 20.0), c, 50.0)
	quit()
