extends SceneTree
## xvfb: godot --path game -s res://tests/preview_bench_return.gd -- OUTDIR [FRAMEDIR]
## CEC 24 Oct (t248u): after CS.18 the Watcher strolls to look at the booth gulls, walks back and reads on the bench.
func _init() -> void: _run.call_deferred()
func _snap(path: String) -> void:
	for i in 4: await process_frame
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
	var r := c.ret; r.set_process(false)
	var tc: Node = world.main.get_node_or_null("TroupeCamp")
	if tc: for nm in ["ScreenPinesMM", "ScreenTrunksMM", "ScreenUndergrowthMM"]:
		var n: Node3D = tc.get_node_or_null(nm); if n: n.visible = false
	var b := c.bench.global_position
	world.place_player(b + Vector3(-6.0, 0.3, 3.0))
	for i in 40: await physics_frame
	world.main.day_night.set_period("noon", true)
	GHOldManCover.set_flag(GHOldManCover.ID)
	for i in 10: await process_frame
	var cam_p := Vector3(35.0, b.y + 3.6, 21.0); var cam_at := Vector3(38.0, b.y + 0.6, 28.0)
	world.set_camera(cam_p, cam_at, 60.0)
	var fd: String = a[1] if a.size() > 1 else ""
	var f := 0; var shots := {}
	while r.state != GHBenchReturn.S.READ or f < 300:
		r.step(1.0 / 12.0)
		if r.state == GHBenchReturn.S.READ and r.turn_t < 0.0 and f % 60 == 0: r.turn_wait = 0.01
		if r.state == GHBenchReturn.S.WALK_OUT and r.t > 2.0 and not shots.has("walk"):
			shots["walk"] = 1; await _snap(o + "/20_bench_return_walk.png")
		if r.state == GHBenchReturn.S.LOOK and r.t > 2.0 and not shots.has("look"):
			shots["look"] = 1; await _snap(o + "/20_bench_return_gulls.png")
		if r.state == GHBenchReturn.S.READ and r.t > 3.0 and not shots.has("read"):
			shots["read"] = 1; await _snap(o + "/20_bench_return_reading.png")
		if fd != "":
			await process_frame; await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(fd + "/f%04d.png" % f)
		else: await process_frame
		f += 1
		if f > 1500: break
	world.set_camera(b + Vector3(0.5, 4.6, -8.5), b + Vector3(1.6, 0.8, -2.0), 55.0)
	await _snap(o + "/20_bench_return_reading_wide.png")
	# close on the book cover in his hands
	var hb := r.book.global_position
	world.set_camera(hb + Vector3(0.0, 0.25, -1.1), hb, 40.0)
	r.turn_t = -1.0; r.turn_wait = 999.0
	await _snap(o + "/20_bench_return_cover.png")
	r.turn_wait = 0.01
	for i in 6: r.step(0.1)
	await _snap(o + "/20_bench_return_pageturn.png")
	# CEC t249u: close on his coat while seated (Tripo LOD0, 15k) - no black marks
	r.use_model(GHBenchReturn.TRIPO_LOD0)
	hb = r.book.global_position
	var side: Vector3 = r.reader.global_transform.basis.x.normalized()
	world.set_camera(hb - side * 1.7 + Vector3(0.0, 0.35, 0.0) + r.reader.global_transform.basis.z * 0.4, hb - Vector3(0, 0.35, 0), 45.0)
	await _snap(o + "/20_bench_return_coat_close.png")
	if OS.get_environment("GH_DIAG_NOINK") == "1":   # diagnostic only: hide the full-screen ink pass (no shader edit)
		for q in root.find_children("InkV6", "", true, false): q.visible = false
		await _snap(o + "/diag_coat_close_noink.png")
		world.set_camera(hb + Vector3(0.0, 0.25, -1.1), hb, 40.0)
		await _snap(o + "/diag_cover_noink.png")
	quit()
