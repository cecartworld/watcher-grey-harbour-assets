extends SceneTree
## xvfb: godot --path game -s res://tests/preview_crosshatch.gd -- OUTDIR
## CEC 22 Oct crosshatch: matched before/after (beach by the Bureau, buildings, landscape, lighthouse) x noon/dark.
func _init() -> void: _run.call_deferred()
func _lum(img: Image) -> float:
	img.resize(160, 90); var s := 0.0
	for y in 90: for x in 160: s += img.get_pixel(x, y).get_luminance()
	return s / 14400.0
func _shot(world: Node3D, path: String, a: Array) -> float:
	world.set_camera(a[0], a[1], a[2])
	for i in 14: await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image(); img.save_png(path)
	return _lum(img)
func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 60: await process_frame
	var m: Node3D = world.main
	var b: Node3D = m.bureau
	b.lunch_in = 9999.0
	var bp := b.global_position
	world.place_player(Vector3(-20.0, 0.3, 2.0))
	for i in 30: await physics_frame
	var angles := {
		"beach_bureau": [bp + Vector3(-3.5, 1.6, -2.5), bp, 50.0],
		"buildings": [Vector3(0.0, 3.0, 14.0), Vector3(10.0, 2.0, 30.0), 60.0],
		"town_wide": [Vector3(-10.0, 9.0, 0.0), Vector3(15.0, 1.0, 25.0), 60.0],
		"landscape": [Vector3(2.0, 5.0, -18.0), Vector3(-13.0, 6.0, -48.0), 55.0]}
	print("[hatch] bureau at ", bp, " ", GHCrosshatch.apply(m))
	for period in ["noon", "dark"]:
		m.day_night.set_period(period, true)
		for i in 20: await process_frame
		for k in angles:
			GHCrosshatch.remove(m)
			var l0 := await _shot(world, "%s/%s_%s_before.png" % [o, k, period], angles[k])
			var r := GHCrosshatch.apply(m)
			var l1 := await _shot(world, "%s/%s_%s_after.png" % [o, k, period], angles[k])
			print("[hatch] %s %s lum before %.4f after %.4f (%+.1f%%) %s" % [k, period, l0, l1, (l1 - l0) / max(l0, 0.0001) * 100.0, r])
	quit()
