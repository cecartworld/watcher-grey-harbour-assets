extends SceneTree
## xvfb: godot --path game -s res://tests/capture_thought_cloud.gd -- OUTDIR
## Stills + 24 fps frame sequence of a thought forming (for ffmpeg).
func _init() -> void: _run.call_deferred()
func _snap(p: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(p)
func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(o + "/frames")
	root.size = Vector2i(960, 540)
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN  # no cursor in captures
	var d: Node = load("res://game/fx/thought_cloud/thought_cloud_demo.tscn").instantiate()
	root.add_child(d)
	for i in 5: await process_frame
	var cur: Node = root.get_node_or_null("Cursor")
	if cur: cur.toggle_visibility(false); cur.block()  # Popochiu cursor sprite out of shots
	var c: GHThoughtCloud = d.cloud; c.manual_step = true
	var e: GHThoughtEyePushIn = d.eye; e.manual_step = true
	for id in GHThoughtFlipbooks.ids(): (GHThoughtFlipbooks.get_book(id).image as Image).save_png(o + "/16_sheet_%s.png" % id)
	var dt := 1.0 / 24.0
	var n := 0
	var plan := [[0.8, ""], [0.0, "placeholder_walk"], [2.6, ""], [0.0, "placeholder_boat"], [2.8, ""], [0.0, "clear"], [1.0, ""], [0.0, "eye"], [3.0, ""]]
	var shots := {12: "16_idle_fog", 40: "16_walk_forming", 70: "16_walk_formed", 100: "16_boat_dissolve_in", 140: "16_boat_formed", 196: "16_eye_pushin", 214: "16_eye_halftone"}
	for step in plan:
		if step[1] == "clear": c.clear()
		elif step[1] == "eye": e.play(d.cam, c)
		elif step[1] != "": c.show_thought(StringName(step[1]))
		for i in int(step[0] / dt):
			c.advance(dt); e.advance(dt)
			await process_frame
			await _snap(o + "/frames/f%04d.png" % n)
			if shots.has(n): await _snap(o + "/%s.png" % shots[n])
			n += 1
	print("[capture] frames ", n)
	quit()
