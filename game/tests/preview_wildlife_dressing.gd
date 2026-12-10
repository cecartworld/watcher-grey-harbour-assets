extends SceneTree
## xvfb: godot --path game -s res://tests/preview_wildlife_dressing.gd -- OUTDIR
## Noon stills. Scrubs the short loops, then freezes them so a still shows the creatures off home.
func _init() -> void: _run.call_deferred()

func _shot(world: Node3D, path: String, pos: Vector3, at: Vector3, fov: float) -> void:
	world.set_camera(pos, at, fov)
	for i in 6: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
	print("SHOT ", path)

func _focus(wild: GHWildlifeDressing, id: String, tag: String) -> Vector3:
	for p in wild.placed:
		if p.name == id and (tag == "" or p.tag == tag):
			return p.pos
	return Vector3.ZERO

func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 40: await process_frame
	GHLiefStand.store_override = {}
	GHNpcHooks.attach(world)
	for i in 20: await physics_frame
	world.place_player(Vector3(48.0, 0.2, 18.0))
	for i in 12: await physics_frame
	world.main.day_night.set_period("noon", true)
	for i in 8: await process_frame
	var wild := world.main.get_node("WildlifeDressing_v1") as GHWildlifeDressing
	for m in wild.movers:
		m.set_process(false)
	wild.scrub(2.0)
	print("WILDLIFE placed=", wild.placed)
	print("WILDLIFE skipped=", wild.skipped)
	var shore := _focus(wild, "shore_crab", "crawl_w")
	await _shot(world, o + "/01_bureau_crabs.png", shore + Vector3(-1.7, 1.05, -1.45), shore + Vector3(0, 0.08, 0), 36.0)
	var worm := _focus(wild, "earthworm", "sand_w")
	await _shot(world, o + "/02_worms.png", worm + Vector3(-1.7, 1.05, -1.45), worm + Vector3(0, 0.06, 0), 34.0)
	var pig := _focus(wild, "pigeon", "queue_e")
	await _shot(world, o + "/03_mail_pigeons.png", Vector3(pig.x - 0.4, pig.y + 6.2, pig.z - 4.5), pig + Vector3(0, 0.3, 0), 36.0)
	var frog := _focus(wild, "frog", "rain_b")
	await _shot(world, o + "/04_frog_rain.png", frog + Vector3(-1.3, 0.9, 1.2), frog + Vector3(0, 0.05, 0), 38.0)
	var pool := _focus(wild, "hermit_crab", "pool_mid")
	await _shot(world, o + "/05_rock_pool.png", pool + Vector3(1.8, 1.3, 1.6), pool + Vector3(-0.2, 0.05, -0.3), 46.0)
	var duck := _focus(wild, "duck", "waterline")
	await _shot(world, o + "/06_waterline_duck.png", duck + Vector3(-1.5, 1.0, 1.2), duck + Vector3(0, 0.15, 0), 40.0)
	var octo := _focus(wild, "octopus", "scale_ref")
	await _shot(world, o + "/07_octopus_scale.png", octo + Vector3(-1.6, 1.15, 1.4), octo + Vector3(0, 0.12, 0), 42.0)
	var jelly := _focus(wild, "moon_jellyfish", "fog_east")
	await _shot(world, o + "/08_jelly_fog.png", jelly + Vector3(-2.4, 1.6, 2.2), jelly + Vector3(0, 0.25, 0), 46.0)
	var crow := _focus(wild, "crow", "corvid")
	await _shot(world, o + "/09_lookout_crow.png", crow + Vector3(1.8, 1.2, -1.6), crow + Vector3(0, 0.15, 0), 40.0)
	var reef := _focus(wild, "reef_crab", "market_south")
	await _shot(world, o + "/10_market_reef_crab.png", reef + Vector3(2.2, 1.5, -2.0), reef + Vector3(0, 0.1, 0), 40.0)
	await _shot(world, o + "/11_stage_untouched.png", Vector3(40.5, 5.5, 23.5), Vector3(44.8, 1.6, 31.7), 52.0)
	quit()
