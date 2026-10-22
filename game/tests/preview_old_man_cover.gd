extends SceneTree
## xvfb: godot --path game -s res://tests/preview_old_man_cover.gd -- OUTDIR
## old_man_cover_cutscene: grabs the pages shot and the cover shot as the cutscene plays.
func _init() -> void: _run.call_deferred()
func _grab(path: String) -> void:
	for i in 6: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
	print("[old_man_cover] ", path)
func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	GHOldManCover.store_override = {}
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 60: await process_frame
	var c := GHOldManCover.attach(w)
	var wa: Node3D = c.watcher; var fw := wa.global_transform.basis.z
	w.set_camera(wa.global_position + fw * 2.6 + Vector3(1.2, 0.9, 0), wa.global_position + Vector3(0, 0.3, 0), 50.0)
	await _grab(o + "/old_man_cover_bench_wide.png")
	c.time_scale = 0.25    # slow, so the frames land inside each shot
	c.play()
	while c.last_shot != "pages": await process_frame
	var t := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t < 9500: await process_frame   # push-in done (2.2 s / 0.25)
	await _grab(o + "/old_man_cover_pages.png")
	while c.last_shot != "cover": await process_frame
	t = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t < 2500: await process_frame   # card faded in
	await _grab(o + "/old_man_cover_cover.png")
	quit()
