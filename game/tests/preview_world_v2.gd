extends SceneTree
## xvfb: [GH_WORLD_V2=0] godot --path game -s res://tests/preview_world_v2.gd -- OUTDIR TAG
## Bureau of Sand (outside, peek inside), Bureau-Crabs close-up, lighthouse peninsula (wide, close).
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var a := OS.get_cmdline_user_args()
	root.size = Vector2i(1280, 720)
	for n in root.get_children():
		if n is CanvasLayer: n.visible = false
		for c in n.get_children(): if c is CanvasLayer: c.visible = false
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 60: await process_frame
	var b = world.main.bureau
	b.lunch_in = 9999.0
	world.place_player(Vector3(30, 0.2, 28))
	var shots := [
		["bureau", Vector3(43.4, 1.5, 30.3), Vector3(46.7, 0.35, 32.5), 50.0, false],
		["bureau_peek", Vector3(45.0, 1.6, 31.3), Vector3(46.8, 0.2, 32.6), 50.0, true],
		["crabs", Vector3(45.6, 0.9, 31.4), Vector3(46.8, 0.2, 32.6), 38.0, true],
		["lighthouse", Vector3(2.0, 5.0, -18.0), Vector3(-13.0, 8.0, -48.0), 55.0, false],
		["lighthouse_close", Vector3(-1.0, 6.0, -36.0), Vector3(-13.0, 6.0, -48.0), 60.0, false],
	]
	# Bureau-Crabs: the castle is ~1 m tall, so the crabs are a few cm; aim a close camera at each one (B, CEC 16 Oct)
	for k in b.crabs:
		var cp: Vector3 = b.crab_pos(k)
		var away := Vector3(cp.x - b.ROOT_POS.x, 0, cp.z - b.ROOT_POS.z).normalized()
		if away == Vector3.ZERO: away = Vector3(-1, 0, 0)
		print("[preview] crab %s at %s" % [k, cp])
		shots.append(["crab_" + String(k).trim_prefix("BureauCrab_").to_lower(), cp + away * 0.18 + Vector3(0, 0.55, 0), cp + Vector3(0, 0.02, 0), 40.0, true])
	shots.append(["lighthouse_beam", Vector3(10.0, 4.0, -10.0), Vector3(-13.0, 18.0, -48.0), 60.0, false])
	for s in shots:
		b.peek_forced = 1 if s[4] else -1
		b.set_peek(s[4])
		world.set_camera(s[1], s[2], s[3])
		for i in 12: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s_%s.png" % [a[0], s[0], a[1]])
	# lunch break: the two lunch crabs walk out to the table; shoot them outside
	b.start_lunch()
	b.peek_forced = -1
	for i in 600:
		await process_frame
		if i % 150 == 149:
			var lp: Vector3 = b.crab_pos("BureauCrab_Pinchley")
			print("[preview] lunch t=%d pinchley %s" % [i, lp])
			world.set_camera(lp + Vector3(-0.6, 0.45, -0.6), lp + Vector3(0, 0.03, 0), 45.0)
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s/lunch%d_%s.png" % [a[0], i / 150, a[1]])
	quit()
