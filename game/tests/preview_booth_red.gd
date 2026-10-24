extends SceneTree
## xvfb: godot --path game -s res://tests/preview_booth_red.gd -- OUTDIR PREFIX
## Beach booth red pass: wide + close stills of the drowned beach booth, its branches and roof gulls.
func _init() -> void: _run.call_deferred()
func _shot(world: Node3D, path: String, pos: Vector3, at: Vector3, fov: float) -> void:
	world.set_camera(pos, at, fov)
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
func _run() -> void:
	var a := OS.get_cmdline_user_args(); var o: String = a[0]; var p: String = a[1] if a.size() > 1 else "19_booth_red"
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 40: await process_frame
	GHNpcHooks.attach(world)
	var c := world.main.get_node("BenchCorner") as GHBenchCorner
	c.set_process(false); c.crab_wait = 9999; c.stork_wait = 9999
	var bp := Vector3(39.5, c.roof_y - 1.2, 25.5)
	print("[booth] booth_pos ", c.booth_pos, " roof_y ", c.roof_y)
	world.place_player(bp + Vector3(-5.0, 1.0, -5.0))
	for i in 40: await physics_frame
	world.main.day_night.set_period("noon", true)
	for i in 20: await process_frame
	await _shot(world, o + "/" + p + "_wide.png", bp + Vector3(-2.5, 3.2, -6.5), bp + Vector3(0, 1.0, 0), 55.0)
	await _shot(world, o + "/" + p + "_close.png", bp + Vector3(-1.2, 2.2, -3.2), bp + Vector3(0, 1.3, 0), 50.0)
	quit()
