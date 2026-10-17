extends SceneTree
## xvfb: godot --path game -s res://tests/preview_bureau_beach.gd -- OUTDIR --lunch_in=0
## CEC 16 Oct: Bureau on light sand (top), the wooden lunch table + shells (close-up), the crab's note revealed.
func _init() -> void: _run.call_deferred()
func _shot(world: Node3D, path: String, pos: Vector3, at: Vector3, fov: float) -> void:
	world.set_camera(pos, at, fov)
	for i in 12: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 40: await process_frame
	var b: Node3D = world.main.bureau
	var c := b.global_position
	world.place_player(c + Vector3(-3.5, 0.3, 3.0))
	for i in 60: await physics_frame
	await _shot(world, o + "/bureau_beach_top_v2.png", c + Vector3(0.0, 3.6, 1.6), c, 55.0)
	await _shot(world, o + "/bureau_beach_wide_v2.png", c + Vector3(-1.0, 4.5, 9.0), c + Vector3(0, -0.2, 0), 55.0)   # wide standing / main-camera style
	var img := root.get_texture().get_image(); var cam := root.get_camera_3d()
	for d in [1.5, 2.5, 4.5, 6.0]:
		var sp := cam.unproject_position(c + Vector3(0, -0.05, d))
		print("[bureau_beach] ground d=%.1f %s" % [d, img.get_pixelv(Vector2i(sp)).to_html(false)])
	var t := b.global_transform * Vector3(0.8, 0.1, 0.9)
	var bk := (b.global_transform.basis * Vector3(0, 0, 1)).normalized()
	await _shot(world, o + "/bureau_beach_closeup.png", t + bk * 0.9 + Vector3(0, 0.55, 0), t + Vector3(0, -0.05, 0), 50.0)
	var ns: Node3D = b.get_node("BureauBeach/Shell_Note")
	var np0 := ns.global_position
	await _shot(world, o + "/bureau_note_shell_v2.png", np0 + bk * 0.35 + Vector3(0.1, 0.28, 0), np0, 40.0)   # intact, note peeking out
	GHJournal.reset()
	var r := GHBureauBeach.reveal(ns)
	var cl := CanvasLayer.new(); cl.layer = 80; root.add_child(cl)
	var pn := PanelContainer.new(); var sb := StyleBoxFlat.new(); sb.bg_color = Color("#efe4cc"); sb.border_color = Color("#3a2f25")
	sb.set_border_width_all(3); sb.set_content_margin_all(18); pn.add_theme_stylebox_override("panel", sb)
	pn.position = Vector2(660, 110); pn.custom_minimum_size = Vector2(540, 0); cl.add_child(pn)
	var lb := Label.new(); lb.text = r.text; lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lb.add_theme_color_override("font_color", Color("#2a2219")); lb.add_theme_font_size_override("font_size", 20)
	lb.add_theme_font_override("font", load("res://assets/fonts/CrimsonText-Bold.ttf")); pn.add_child(lb)
	var np := ns.global_position
	await _shot(world, o + "/bureau_shell_note.png", np + bk * 0.45 + Vector3(0.15, 0.35, 0), np, 45.0)
	print("[bureau_beach] done, journal ", r.journal)
	quit()
