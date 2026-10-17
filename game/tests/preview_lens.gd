extends SceneTree
## xvfb: godot --path game -s res://tests/preview_lens.gd -- OUTDIR
## CEC 17 Oct: the Watcher's binoculars (airship window, lighthouse at night) and the PSY-CORP crate opening.
func _init() -> void: _run.call_deferred()
func _shot(p: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(p)
func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 30: await process_frame
	world.main.dialogue.persist = false; world.main.dialogue.flags.clear()
	GHJournal.reset()
	GHCrate.force_present = true
	GHNpcHooks.attach(world)
	var lens: GHLens = world.main.get_node("Lens")
	var crate: GHCrate = world.main.get_node("PsyCorpCrate")
	world.place_player(lens.watcher.global_position + Vector3(0, 0.3, 1.6))
	# 0: the menu, Watcher raising the binoculars (context)
	world.set_camera(lens.watcher.global_position + Vector3(2.6, 2.0, 3.2), lens.watcher.global_position + Vector3(0, 1.4, 0), 50.0)
	var ch := [""]
	var f0 := func(): ch[0] = await lens.choose()
	f0.call()
	for i in 20: await process_frame
	await _shot(o + "/lens_menu.png")
	for b in lens.overlay.find_children("*", "Button", true, false):
		if (b as Button).text == "Lower the binoculars": (b as Button).pressed.emit()
	for i in 5: await process_frame
	# 1: airship window, all four digits written
	lens.blimp_phase = 40.0
	var fb := func(): await lens.view("blimp")
	fb.call()
	await create_timer(1.6 + 4 * 1.1 + 0.3).timeout
	await _shot(o + "/lens_blimp_window.png")
	await create_timer(2.6).timeout
	# 2: lighthouse at night, on a blink
	world.main.day_night.set_period("dark", true)
	for i in 30: await process_frame
	var fl := func(): await lens.view("lighthouse")
	fl.call()
	await create_timer(1.0).timeout
	for i in 400:
		await process_frame
		if lens.lamp_light.light_energy > 1.0 and i > 5: break
	lens.set_process(false)   # hold the flash for the frame we save
	print("[lens] lamp on at shot: ", lens.lamp.visible)
	await process_frame
	await _shot(o + "/lens_lighthouse_night.png")
	lens.set_process(true)
	await create_timer(8.0).timeout
	# 3: crate opening (journal now has the code)
	world.main.day_night.set_period("morning", true)
	for i in 30: await process_frame
	world.place_player(crate.global_position + Vector3(0.4, 0.3, 1.3))
	for i in 20: await physics_frame
	var lines: Array = crate.use()
	world.set_camera(crate.global_position + Vector3(1.6, 1.3, 1.9), crate.global_position + Vector3(0, 0.35, 0), 45.0)
	var cl := CanvasLayer.new(); cl.layer = 80; root.add_child(cl)
	var lb := Label.new(); lb.text = String(lines[-2]) if lines.size() > 1 else String(lines[0])
	lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; lb.position = Vector2(140, 600); lb.size = Vector2(1000, 100)
	lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lb.add_theme_font_size_override("font_size", 26); lb.add_theme_color_override("font_color", Color("#e8dcc0"))
	lb.add_theme_color_override("font_outline_color", Color("#16120f")); lb.add_theme_constant_override("outline_size", 10)
	cl.add_child(lb)
	await create_timer(1.0).timeout
	await _shot(o + "/crate_open.png")
	print("[lens] done ", lines)
	quit()
