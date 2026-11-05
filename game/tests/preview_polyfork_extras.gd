extends SceneTree
## xvfb: godot --path game -s res://tests/preview_polyfork_extras.gd -- OUTDIR
## Noon stills of the background extras. Scrub is fixed-step so the pose does not depend on frame time.
func _init() -> void: _run.call_deferred()

func _shot(world: Node3D, path: String, pos: Vector3, at: Vector3, fov: float) -> void:
	world.set_camera(pos, at, fov)
	for i in 6: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
	print("SHOT ", path)

func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 40: await process_frame
	GHLiefStand.store_override = {}
	GHNpcHooks.attach(world)
	var extras := world.main.get_node("PolyforkExtras_v1") as GHPolyforkExtras
	print("EXTRAS placed=", extras.placed)
	print("EXTRAS skipped=", extras.skipped)
	for walker in extras.walkers:
		walker.set_process(false)
	world.place_player(Vector3(48.0, 0.2, 18.0))
	for i in 20: await physics_frame
	world.main.day_night.set_period("noon", true)
	for i in 8: await process_frame
	extras.scrub(2.6)
	await _shot(world, o + "/01_boardwalk_west.png", Vector3(-18.0, 2.4, 6.2), Vector3(-25.0, 0.9, 0.7), 55.0)
	await _shot(world, o + "/02_boardwalk_east.png", Vector3(10.2, 2.1, -3.6), Vector3(10.2, 0.9, 0.8), 50.0)
	await _shot(world, o + "/03_pier_angler.png", Vector3(-2.6, 1.85, -4.6), Vector3(1.05, 1.05, -6.1), 46.0)
	await _shot(world, o + "/04_quay_pair.png", Vector3(-12.5, 2.6, 17.5), Vector3(-19.5, 1.1, 22.6), 48.0)
	await _shot(world, o + "/05_tavern_saloon.png", Vector3(4.4, 2.15, 34.6), Vector3(4.5, 1.15, 32.05), 42.0)
	extras.scrub(6.2)
	await _shot(world, o + "/06_boardwalk_chat.png", Vector3(-22.0, 1.8, 4.8), Vector3(-25.2, 1.2, 0.75), 42.0)
	var stage := Vector3(44.8, 0.4, 31.7)
	await _shot(world, o + "/07_stage_untouched.png", Vector3(46.0, 26.0, 14.0), Vector3(47.5, 0.0, 28.5), 58.0)
	await _shot(world, o + "/08_times_box.png", Vector3(-39.2, 1.7, 4.4), Vector3(-42.4, 0.55, 1.72), 42.0)
	await _shot(world, o + "/09_tavern_beach.png", Vector3(1.2, 1.85, 29.4), Vector3(1.55, 0.7, 32.45), 46.0)
	await _shot(world, o + "/10_pier_main.png", Vector3(-1.6, 2.0, 1.4), Vector3(1.25, 0.6, -1.7), 48.0)
	await _shot(world, o + "/11_pier_middle.png", Vector3(-6.5, 5.5, 4.0), Vector3(-17.0, 0.4, -8.0), 58.0)
	await _shot(world, o + "/14_ship_gap.png", Vector3(-14.5, 2.5, -0.6), Vector3(-14.5, 0.6, -12.0), 48.0)
	await _shot(world, o + "/12_pier_building.png", Vector3(-33.4, 2.3, 1.1), Vector3(-37.1, 0.55, -2.4), 46.0)
	await _shot(world, o + "/13_market_day.png", Vector3(10.4, 2.3, 0.2), Vector3(13.2, 0.9, 3.4), 46.0)
	print("STAGE ref ", stage)
	quit()
