extends SceneTree
## xvfb: godot --path game -s res://tests/preview_polyfork_v4_stage.gd -- OUTDIR
## CEC 2 Nov t290u: stage flipped + fitted to his sketch, yellow tree out (13 = same camera as v2 shot 10).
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
	var s: Vector3 = pos.get("band_stage", Vector3(45, -0.3, 32.4))
	print("STAGE at ", s)
	await _shot(world, o + "/16_stage_wide_overhead.png", Vector3(46.0, 26.0, 14.0), Vector3(47.5, 0.0, 28.5), 58.0)
	var e: Array = GHPolyforkDressing.PIECES["band_stage"][1][0]
	var f := Vector3(sin(deg_to_rad(e[2])), 0, cos(deg_to_rad(e[2])))   # stage front (model +Z)
	await _shot(world, o + "/17_stage_walkup.png", s + f * 9.0 + Vector3(0, 1.7, 0), s + Vector3(0, 1.4, 0), 62.0)
	await _shot(world, o + "/18_stage_close.png", s + f * 4.5 + f.cross(Vector3.UP) * 2.5 + Vector3(0, 2.0, 0), s + Vector3(0, 1.4, 0), 60.0)
	quit()
