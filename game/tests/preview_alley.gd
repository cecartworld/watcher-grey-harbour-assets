extends SceneTree
## xvfb: godot --path game -s res://tests/preview_alley.gd -- OUTDIR
## CEC 22 Oct Alley/Woods mood: matched before/after x noon/dark.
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
	GHLiefStand.store_override = {}
	GHNpcHooks.attach(world)
	for i in 10: await physics_frame
	var a: GHAlleyMood = GHAlleyMood.attach(world)
	for i in 3: await process_frame
	print("[alley] ", a.report())
	var withb := []
	for s in a.strip:
		if s.back != null: withb.append(s)
		print("[alley] x=%.0f face=%s back=%s" % [s.x, s.face, (s.back.position if s.back != null else "-")])
	var glow: Vector3 = a.light.global_position if a.light else Vector3.ZERO
	print("[alley] glow ", glow)
	var mid: Dictionary = withb[withb.size() / 2]
	var sc: Dictionary = a.get_node("AlleyScrap_scrap_h35").get_meta("x", {}) if false else {}
	var s0: Vector3 = a.get_node("AlleyScrap_scrap_h35").global_position
	var sn: Vector3 = (a.get_node("AlleyScrap_scrap_h35") as Node3D).global_basis.z
	var f0: Vector3 = a.get_node("AlleyScrap_scrap_frog").global_position
	var fn: Vector3 = (a.get_node("AlleyScrap_scrap_frog") as Node3D).global_basis.z
	var angles := {
		"alley_along": [Vector3(-12, 2.2, 39.5), Vector3(8, 1.0, 44.5), 62.0],
		"woods_glow": [Vector3(-42, 2.6, 35.0), glow, 55.0],
		"alley_high": [Vector3(16, 6.5, 37.0), Vector3(-18, 0.5, 46.0), 60.0],
		"scrap_close": [s0 + sn * 1.4 + Vector3(0, 0.1, 0), s0, 50.0],
		"frog_close": [f0 + fn * 1.3, f0, 50.0]}
	for period in ["noon", "dark"]:
		m.day_night.set_period(period, true)
		for i in 20: await process_frame
		for k in angles:
			GHAlleyMood.remove(world)
			for i in 3: await process_frame
			var l0 := await _shot(world, "%s/%s_%s_before.png" % [o, k, period], angles[k])
			GHAlleyMood.attach(world)
			for i in 3: await process_frame
			var l1 := await _shot(world, "%s/%s_%s_after.png" % [o, k, period], angles[k])
			print("[alley] %s %s lum before %.4f after %.4f (%+.1f%%)" % [k, period, l0, l1, (l1 - l0) / max(l0, 0.0001) * 100.0])
	quit()
