extends SceneTree
## xvfb: godot --path game -s res://tests/preview_booth_helpline.gd -- OUTDIR
## CEC 16 Oct: the Pier 1 booth ringing (shake + bell lamp) with the pirate's hint line on screen.
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 30: await process_frame
	GHNpcHooks.attach(world)
	var h: GHBoothHelpline = world.main.get_node("BoothHelpline")
	GHJournal.reset()
	var c: Vector3 = h.booths.pier.pos
	world.place_player(c + Vector3(-1.5, 0.3, 2.2))
	for i in 60: await physics_frame
	h.ring("pier")
	var line: Dictionary = h.hint()
	world.set_camera(c + Vector3(3.2, 0.9, 3.4), c + Vector3(0, 0.2, 0), 55.0)
	var cl := CanvasLayer.new(); cl.layer = 80; root.add_child(cl)
	var lb := Label.new(); lb.text = "(crackle) \"%s\"" % line.text
	lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; lb.position = Vector2(140, 590); lb.size = Vector2(1000, 140)
	lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lb.add_theme_font_size_override("font_size", 26); lb.add_theme_color_override("font_color", Color("#e8dcc0"))
	lb.add_theme_color_override("font_outline_color", Color("#16120f")); lb.add_theme_constant_override("outline_size", 10)
	cl.add_child(lb)
	for i in 400:   # land on a flash
		await process_frame
		if (h.booths.pier.lamp as OmniLight3D).light_energy > 1.0 and i > 20: break
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(o + "/booth_helpline.png")
	print("[booth] done ", line.id)
	quit()
