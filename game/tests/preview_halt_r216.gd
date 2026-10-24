extends SceneTree
## xvfb: godot --path game -s res://tests/preview_halt_r216.gd -- OUTDIR [walk]
## R2.16 Grey Harbour Halt: hatch on Pier 1, waiting room wide, ticket window + clock; optional walk-through frames.
func _init() -> void: _run.call_deferred()
func _shot(p: String) -> void:
	for i in 2: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(p)
func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 30: await process_frame
	w.main.dialogue.persist = false; w.main.dialogue.flags.clear(); GHJournal.reset()
	GHNpcHooks.attach(w)
	w.main.day_night.set_period("morning", true)
	var h := w.main.get_node("HaltDepot") as GHHaltDepot
	h.find_hatch("detector")
	var cam := Camera3D.new(); w.main.add_child(cam); cam.fov = 55
	cam.global_position = GHHaltDepot.HATCH_POS + Vector3(0.6, 2.6, 1.6); cam.look_at(GHHaltDepot.HATCH_POS); cam.make_current()
	for i in 30: await process_frame
	await _shot(o + "/22_halt_r216_hatch.png")
	h.room.visible = true
	var c := GHHaltDepot.ORIGIN
	cam.global_position = c + Vector3(-3.6, 2.4, 2.6); cam.look_at(c + Vector3(1.5, 1.2, -1.5))
	await _shot(o + "/22_halt_r216_room.png")
	cam.global_position = c + Vector3(0.5, 1.7, 0.5); cam.look_at(c + Vector3(-2.6, 1.6, -3.0))
	await _shot(o + "/22_halt_r216_window_clock.png")
	if OS.get_cmdline_user_args().size() > 1:
		DirAccess.make_dir_recursive_absolute(o + "/frames_halt")
		root.size = Vector2i(960, 540)
		for i in 300:
			var t := i / 299.0
			cam.global_position = c + Vector3(-3.4 + 6.4 * t, 1.65, 2.2 - 1.4 * t)
			cam.look_at(c + Vector3(-2.0 + 6.0 * t, 1.5, -2.8))
			await _shot(o + "/frames_halt/f_%04d.png" % i)
	quit()
