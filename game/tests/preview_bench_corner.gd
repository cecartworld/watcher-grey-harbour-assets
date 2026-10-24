extends SceneTree
## xvfb: godot --path game -s res://tests/preview_bench_corner.gd -- OUTDIR [frames]
## CEC 23 Oct rough bench corner: wide, close, crab event, stork event (+ optional frame dump for an mp4).
func _init() -> void: _run.call_deferred()
func _shot(world: Node3D, path: String, pos: Vector3, at: Vector3, fov: float) -> void:
	world.set_camera(pos, at, fov)
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
func _run() -> void:
	var a := OS.get_cmdline_user_args(); var o: String = a[0]
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 40: await process_frame
	GHLiefStand.store_override = {}
	GHNpcHooks.attach(world)
	var c := world.main.get_node("BenchCorner") as GHBenchCorner
	c.set_process(false); c.crab_wait = 9999; c.stork_wait = 9999
	if c.cover: c.cover.set_process(false)   # keep CS.18 from firing over the stills; he stays reading
	var b := c.bench.global_position
	# framing only: the bench sits in the Bureau lane cut through the Troupe forest screen; hide the screen pines for every shot
	var tc: Node = world.main.get_node_or_null("TroupeCamp")
	var screen: Array = []
	if tc: for nm in ["ScreenPinesMM", "ScreenTrunksMM", "ScreenUndergrowthMM"]:
		var n: Node3D = tc.get_node_or_null(nm); if n: screen.append(n); n.visible = false
	world.place_player(b + Vector3(-6.0, 0.3, -4.0))
	for i in 40: await physics_frame
	world.main.day_night.set_period("noon", true)
	for i in 20: await process_frame
	await _shot(world, o + "/18_bench_wide.png", b + Vector3(0.5, 4.6, -8.5), b + Vector3(1.6, 0.8, -2.0), 55.0)
	await _shot(world, o + "/18_bench_close.png", b + Vector3(-0.2, 1.5, -2.2), b + Vector3(-0.3, 0.8, 0.0), 50.0)
	c.start_event("crab"); for i in 72: c.step(0.1)
	await _shot(world, o + "/18_bench_crab_event.png", b + Vector3(0.5, 1.8, -2.6), b + Vector3(-0.2, 0.5, -0.5), 50.0)
	for i in 80: c.step(0.1)
	c.start_event("stork"); for i in 110: c.step(0.1)
	await _shot(world, o + "/18_bench_stork_event.png", b + Vector3(-0.3, 2.4, -3.4), b + Vector3(-0.3, 0.5, -0.6), 60.0)
	for i in 80: c.step(0.1)
	if a.size() > 1:
		c.start_event("crab")
		world.set_camera(b + Vector3(0.6, 2.8, -4.4), b + Vector3(0.6, 0.5, -0.6), 60.0)
		for f in 360:
			if f == 0: pass
			if f == 160: c.start_event("stork")
			c.step(1.0 / 12.0)
			await process_frame; await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(a[1] + "/f%04d.png" % f)
	quit()
