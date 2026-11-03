extends SceneTree
## xvfb: godot --path game -s res://tests/preview_polyfork_v1.gd -- OUTDIR
## CEC 2 Nov Polyfork placements: one still per placement (noon).
func _init() -> void: _run.call_deferred()
func _shot(world: Node3D, path: String, pos: Vector3, at: Vector3, fov: float) -> void:
	world.set_camera(pos, at, fov)
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 40: await process_frame
	GHLiefStand.store_override = {}
	GHNpcHooks.attach(world)
	var p := world.main.get_node("PolyforkDressing_v1") as GHPolyforkDressing
	print("POLY placed=", p.placed); print("POLY skipped=", p.skipped)
	if OS.get_environment("POLY_SCAN") == "1":
		var ab := AABB(Vector3(-4, 0, -2), Vector3(8, 3, 4))
		for zi in range(-2, 16):
			var row := ""
			for xi in range(-15, 16):
				var x := xi * 3.0; var z := zi * 3.0
				var ys := [p.floor_y(x, z), p.floor_y(x - 4, z - 2), p.floor_y(x + 4, z + 2), p.floor_y(x - 4, z + 2), p.floor_y(x + 4, z - 2)]
				if ys.any(func(v): return is_nan(v)): row += " ."; continue
				var lo: float = ys.min(); var hi: float = ys.max()
				if hi - lo > 0.4: row += " ~"; continue
				var ko := GHPropDressing.in_keep_out(x, z) != ""
				var hit := p._overlaps(Transform3D(Basis(), Vector3(x, ys[0], z)), ab)
				row += " X" if hit != "" else (" K" if ko else " O")
			print("SCAN z=%3d %s" % [zi * 3, row])
	var cf = world.main.get_node_or_null("CaveFoliage")
	if cf: cf.set_lens_reveal(true)
	world.place_player(Vector3(-20.0, 0.3, 1.0))
	for i in 40: await physics_frame
	world.main.day_night.set_period("noon", true)
	for i in 20: await process_frame
	var pos := {}
	for x in p.placed: pos[x.name] = x.pos
	await _shot(world, o + "/01_sloop.png", Vector3(-22.0, 3.0, 4.0), pos.get("sloop", Vector3(-27, -2, -44)) + Vector3(0, 2, 0), 50.0)
	var c: Vector3 = pos.get("cave_mouth", Vector3(-11, 0, 47))
	await _shot(world, o + "/02_cave_mouth.png", Vector3(-7.0, 1.4, 42.5), c + Vector3(0, 0.9, 0), 55.0)
	var s: Vector3 = pos.get("band_stage", Vector3(-24, 0, 9))
	await _shot(world, o + "/03_band_stage.png", s + Vector3(1.5, 2.6, -6.5), s + Vector3(0, 1.6, 0), 65.0)
	await _shot(world, o + "/03b_band_stage_high.png", s + Vector3(0.0, 18.0, -14.0), s, 55.0)
	await _shot(world, o + "/03c_band_stage_back.png", s + Vector3(-2.0, 1.8, 9.0), s + Vector3(0, 1.5, 0), 60.0)
	await _shot(world, o + "/04_boardwalk_extras.png", Vector3(-14.0, 1.8, 4.5), Vector3(-30.0, 0.6, 0.6), 55.0)
	await _shot(world, o + "/05_boardwalk_extras_west.png", Vector3(-10.0, 1.8, -3.0), Vector3(8.0, 0.6, 1.2), 55.0)
	quit()
