extends SceneTree
## xvfb: godot --path game -s res://tests/preview_dorcas_counter.gd -- OUTDIR
## P2.240: Dorcas Pica's ticket counter in the middle of the Arcade, 3 angles.
const P := Vector3(800, 0, 0)
func _init() -> void: _run.call_deferred()
func _shot(world: Node3D, path: String, a: Array) -> void:
	world.set_camera(P + a[0], P + a[1], a[2])
	for i in 14: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 60: await process_frame
	var door = world.main.get("arcade_door")
	await door.enter()
	GHDorcasCounter.attach(door.interior)
	world.place_player(door.interior.empty_global("INT_ARCADE_SpawnIn") + Vector3(0.9, 0.1, 2.2))
	for i in 20: await process_frame
	await _shot(world, o + "/dorcas_counter_door_view.png", [Vector3(-15.2, 2.0, 27.4), Vector3(-13.4, 1.0, 31.9), 62.0])
	await _shot(world, o + "/dorcas_counter_from_salvoltar.png", [Vector3(-15.6, 2.2, 33.6), Vector3(-12.8, 1.0, 30.4), 62.0])
	await _shot(world, o + "/dorcas_counter_from_east.png", [Vector3(-10.4, 2.6, 28.0), Vector3(-13.4, 0.8, 31.9), 66.0])
	await _shot(world, o + "/dorcas_shelf_closeup.png", [Vector3(-12.75, 1.15, 31.85), Vector3(-11.95, 1.0, 31.85), 78.0])
	quit(0)
