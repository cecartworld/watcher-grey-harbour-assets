extends SceneTree
## xvfb: godot --path game -s res://tests/preview_pier_raise.gd -- OUTDIR
## CEC 16 Oct pier raise: side clearance, walk under the deck, Watcher crouched at the librarian, harbour overview.
func _init() -> void: _run.call_deferred()
func _shot(world: Node3D, a: String, pos: Vector3, at: Vector3, fov: float) -> void:
	world.set_camera(pos, at, fov)
	for i in 12: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(a)
func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 60: await process_frame
	world.place_player(Vector3(30, 0.2, 28))
	for i in 10: await physics_frame
	await _shot(world, o + "/pier_raise_side.png", Vector3(21, -0.9, 3.0), Vector3(9, -0.8, 6.8), 55.0)
	world.place_player(GHLayoutV4.SHORE_END + Vector3(1.6, 0.2, 0.9))
	for i in 40: await physics_frame
	await _shot(world, o + "/pier_raise_walk_under.png", Vector3(17.5, -0.55, 11.0), Vector3(11.5, -1.1, 6.6), 60.0)
	world.apply_act(3)
	world.place_player(GHLayoutV4.SHORE_END + Vector3(0, 0.15, 0))
	for i in 120: await physics_frame
	var p: Vector3 = world.player.global_position
	await _shot(world, o + "/pier_raise_watcher_librarian.png", p + Vector3(1.8, 0.9, 1.6), p + Vector3(-1.0, 0.5, -0.4), 60.0)
	world.place_player(Vector3(30, 0.2, 28))
	for i in 10: await physics_frame
	await _shot(world, o + "/pier_raise_overview.png", Vector3(15, 32, 40), Vector3(-55, 4, -35), 62.0)
	quit()
