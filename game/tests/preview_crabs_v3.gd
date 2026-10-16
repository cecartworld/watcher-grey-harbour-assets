extends SceneTree
## xvfb: godot --path game -s res://tests/preview_crabs_v3.gd -- OUTDIR --lunch_in=0
## Bureau-Crabs that actually show: close top-down camera on each crab (peek open), with --lunch_in=0 the lunch pair is already out at the table.
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var out := OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	for n in root.get_children():
		if n is CanvasLayer: n.visible = false
		for c in n.get_children(): if c is CanvasLayer: c.visible = false
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 30: await process_frame
	var b = world.main.bureau
	world.place_player(b.global_position + Vector3(-2.5, 0.3, -1.5))
	b.peek_forced = 1; b.set_peek(true)
	for k in b.crabs:
		var cp: Vector3 = b.crab_pos(k)
		world.set_camera(cp + Vector3(0.05, 0.42, 0.12), cp, 40.0)
		for i in 10: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/crabs_v3_%s.png" % [out, String(k).trim_prefix("BureauCrab_").to_lower()])
	world.set_camera(b.global_position + Vector3(0.0, 1.5, 0.6), b.global_position, 50.0)
	for i in 10: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/crabs_v3_bureau_top.png" % out)
	print("[crabs_v3] done")
	quit()
