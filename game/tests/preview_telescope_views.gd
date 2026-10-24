extends SceneTree
## xvfb: godot --path game -s res://tests/preview_telescope_views.gd -- OUTDIR
## Telescope-stairs pass: one still per new coin-telescope view + the airship cabin with crew.
func _init() -> void: _run.call_deferred()
func _shot(p: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(p)
func _look(lens: GHLens, id: String, o: String, n: String) -> void:
	var f := func(): await lens.view_telescope(id)
	f.call()
	await create_timer(1.4).timeout
	await _shot(o + "/" + n + ".png")
	await create_timer(2.0).timeout
func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 30: await process_frame
	GHLiefStand.store_override = {}
	GHNpcHooks.attach(world)
	var lens: GHLens = world.main.get_node("Lens")
	world.main.day_night.set_period("morning", true)
	for i in 30: await process_frame
	await _look(lens, "lighthouse_details", o, "17_scope_lighthouse_gallery")
	await _look(lens, "sealab_rig", o, "17_scope_psycorp_rig")
	await _look(lens, "bureau_shells", o, "17_scope_bureau_shells")
	var b = world.main.find_child("SirenaBuoy", true, false)
	if b and b.has_method("arrive"): b.arrive()
	await _look(lens, "sirena_buoy", o, "17_scope_sirena_buoy")
	lens.blimp_phase = 40.0
	var fb := func(): await lens.view("blimp")
	fb.call()
	await create_timer(1.6 + 4 * 1.1 + 0.3).timeout
	await _shot(o + "/17_scope_airship_crew.png")
	await create_timer(2.6).timeout
	world.main.day_night.set_period("dark", true)
	for i in 30: await process_frame
	await _look(lens, "moon", o, "17_scope_moon")
	quit()
