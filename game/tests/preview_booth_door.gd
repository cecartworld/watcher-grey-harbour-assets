extends SceneTree
## xvfb: godot --path game -s res://tests/preview_booth_door.gd -- OUTDIR
## CEC 16 Oct: booth_door_open.png, booth_inside_call.png, cliff_stairs.png.
func _init() -> void: _run.call_deferred()
func _cap(lb: Label, t: String) -> void: lb.text = t
func _shot(p: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(p)
func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 30: await process_frame
	GHJournal.reset()
	GHNpcHooks.attach(world)
	var h: GHBoothHelpline = world.main.get_node("BoothHelpline")
	var b := h.booth
	var cl := CanvasLayer.new(); cl.layer = 80; root.add_child(cl)
	var lb := Label.new()
	lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; lb.position = Vector2(140, 590); lb.size = Vector2(1000, 140)
	lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lb.add_theme_font_size_override("font_size", 26); lb.add_theme_color_override("font_color", Color("#e8dcc0"))
	lb.add_theme_color_override("font_outline_color", Color("#16120f")); lb.add_theme_constant_override("outline_size", 10)
	cl.add_child(lb)
	var c := b.global_position
	# 1: door open, the player beside it for scale
	world.place_player(b.front_point() + Vector3(0.1, 0.1, 0.55))
	b.set_open(true)
	for i in 60: await physics_frame
	world.set_camera(c + Vector3(4.2, 1.6, 2.6), c + Vector3(0.2, 1.2, 0), 50.0)
	lb.text = "Pier 1 booth: 1.2 m floor, 2.6 m headroom, hinged door 2.15 m"
	for i in 5: await process_frame
	await _shot(o + "/booth_door_open.png")
	# 2: inside, door shut, the salesman on the line
	world.place_player(b.inside_point() + Vector3(0, 0.1, 0))
	b.set_open(false)
	var call: Dictionary = h.lines().calls.wrong_number_lookout
	for i in 60: await physics_frame
	world.set_camera(c + Vector3(2.6, 1.7, 1.5), c + Vector3(0, 1.3, 0), 50.0)
	lb.text = "\"%s\"" % call.lines[1].text
	for i in 5: await process_frame
	await _shot(o + "/booth_inside_call.png")
	# 3: cliff stairs, chain still up
	world.place_player(Vector3(-15.0, 0.2, 41.6))
	for i in 30: await physics_frame
	world.set_camera(Vector3(-17.5, 2.6, 38.6), Vector3(-11.0, 3.2, 45.5), 62.0)
	lb.text = "LOOKOUT CLOSED. KEEPER NOT RECEIVING. (Not my business... yet.)"
	for i in 5: await process_frame
	await _shot(o + "/cliff_stairs.png")
	print("[booth_door] done")
	quit()
