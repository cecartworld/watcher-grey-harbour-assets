extends SceneTree
## xvfb: godot --path game -s res://tests/preview_toon_pier.gd -- OUTDIR
## CEC 22 Oct SHADING_SPEC test: matched before/after of the Main pier (deck + posts), 3 angles x noon/dark.
func _init() -> void: _run.call_deferred()
func _shot(world: Node3D, path: String, pos: Vector3, at: Vector3, fov: float) -> void:
	world.set_camera(pos, at, fov)
	for i in 16: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 40: await process_frame
	var m: Node3D = world.main
	var x := 0.0
	var angles := {
		"wide": [Vector3(x + 14.0, 7.0, -8.0), Vector3(x, -0.5, -32.0), 55.0],
		"deck": [Vector3(x + 0.5, 1.7, -20.0), Vector3(x, 0.0, -42.0), 60.0],
		"posts": [Vector3(x + 8.0, -0.9, -36.0), Vector3(x, -1.4, -30.0), 55.0]}
	world.place_player(Vector3(-20.0, 0.3, 2.0))
	for i in 30: await physics_frame
	for period in ["noon", "dark"]:
		m.day_night.set_period(period, true)
		for i in 20: await process_frame
		for k in angles:
			var a: Array = angles[k]
			GHToonPierTest.remove(m)
			await _shot(world, "%s/%s_%s_before.png" % [o, k, period], a[0], a[1], a[2])
			var r := GHToonPierTest.apply(m)
			await _shot(world, "%s/%s_%s_after.png" % [o, k, period], a[0], a[1], a[2])
			print("[toon] ", k, " ", period, " ", r)
	GHToonPierTest.remove(m)
	quit()
