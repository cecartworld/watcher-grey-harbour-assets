extends SceneTree
## xvfb: godot --path game -s res://tests/preview_vane_scope_views.gd -- OUTDIR
## Player telescope views from Lookout coin scope (circular vignette via GHLens._mask).
## CEC pt348u: Selkie cave, Bureau shells / note under seashell, + harbour landmarks.
func _init() -> void: _run.call_deferred()
func _shot(path: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
	print("[vane_scope] ", path)
func _look(lens: GHLens, id: String, path: String, hold := 1.5) -> void:
	var f := func(): await lens.view_telescope(id)
	f.call()
	await create_timer(hold).timeout
	await _shot(path)
	await create_timer(2.2).timeout
func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	GHLiefStand.store_override = {}
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 40: await process_frame
	GHNpcHooks.attach(world)
	for i in 15: await process_frame
	var lk: GHLookout = world.main.get_node("Lookout")
	lk.open_gate()
	world.main.set_meta("lookout_unlocked", true)
	var lens: GHLens = world.main.get_node("Lens")
	world.main.day_night.set_period("morning", true)
	for i in 25: await process_frame
	# Story views CEC named + two clear harbour landmarks
	await _look(lens, "selkie_cave", o + "/scope_selkie_cave.png", 1.6)
	await _look(lens, "bureau_shells", o + "/scope_bureau_shells.png", 1.6)
	await _look(lens, "pages_stand", o + "/scope_pages_stand.png", 1.6)
	await _look(lens, "lighthouse_details", o + "/scope_lighthouse.png", 1.6)
	quit()
