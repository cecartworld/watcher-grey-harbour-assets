extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_thought_cloud.gd
## Thought Cloud Man head EFFECT: API, stepped boil/frames, fade/clear, eye push-in skip.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func _init() -> void: _run.call_deferred()
func _run() -> void:
	# flipbooks
	var ids := GHThoughtFlipbooks.ids()
	ok(ids.size() >= 3, "3 placeholder flipbooks (%s)" % [ids])
	for id in ids:
		var b := GHThoughtFlipbooks.get_book(id)
		ok(String(id).begins_with("placeholder_") and b.placeholder, "%s labelled placeholder" % id)
		var img: Image = b.image
		ok(img.get_size() == Vector2i(512, 256), "%s sheet 4x2 of 128px" % id)
		ok(not img.is_invisible() and img.get_pixel(0, 0).a == 0.0, "%s has ink on transparent" % id)
	var a := GHThoughtFlipbooks.get_book(&"placeholder_walk").image as Image
	ok(a.get_region(Rect2i(0, 0, 128, 128)).get_data() != a.get_region(Rect2i(128, 0, 128, 128)).get_data(), "frames differ (it moves)")
	# cloud
	var c := GHThoughtCloud.new(); c.manual_step = true
	root.add_child(c); await process_frame
	ok(c.mesh_instance.mesh is ArrayMesh and c.mesh_instance.mesh.get_surface_count() == 1 and c.mesh_instance.mesh.get_faces().size() / 3 < 3000, "one merged lumpy cloud mesh < 3k tris, 1 draw")
	var ab: AABB = c.mesh_instance.mesh.get_aabb()
	ok(ab.size.x > ab.size.y * 1.1 and ab.size.x > 2.0, "cumulus silhouette wider than tall")
	ok(c.material.shader.code.find("TIME") == -1, "shader has no TIME (boil is stepped by script)")
	ok(not c.is_showing() and c.state == GHThoughtCloud.State.IDLE, "starts idle")
	ok(not c.show_thought(&"nope"), "unknown id rejected")
	var formed := []; var cleared := []
	c.thought_formed.connect(func(i): formed.append(i)); c.thought_cleared.connect(func(): cleared.append(1))
	# boil stepping ~10 fps
	var b0 := c.boil_step
	c.advance(0.05); ok(c.boil_step == b0, "no boil step before 1/10 s")
	c.advance(0.06); ok(c.boil_step == b0 + 1, "boil steps at 10 fps")
	ok(c.show_thought(&"placeholder_walk") and c.is_showing() and c.current_id == &"placeholder_walk", "show_thought starts forming")
	ok(c.projection == 0.0 and c.fog_mix == 0.0, "starts as solid shell, no fog yet")
	var sh: String = c.material.shader.code
	ok(sh.find("shell_light") != -1 and sh.find("fog_mix") != -1, "mix look: opaque shell + fog centre")
	ok(sh.find("blend_") == -1 and sh.find("ALPHA") == -1, "shell stays opaque (phone-light)")
	var rx := RegEx.create_from_string("shell_light : source_color = vec4\\(([0-9.]+), ([0-9.]+), ([0-9.]+)")
	var mt := rx.search(sh)
	ok(mt != null and float(mt.get_string(1)) < 0.97 and float(mt.get_string(1)) > float(mt.get_string(3)), "shell is warm off-white, not pure white")
	var ld := RegEx.create_from_string("lump_depth = ([0-9.]+)").search(sh); var lc := RegEx.create_from_string("lump_count = ([0-9.]+)").search(sh)
	ok(float(ld.get_string(1)) >= 0.25 and float(lc.get_string(1)) >= 9.0, "bold comic lumps")
	c.advance(0.124); ok(c.frame == 0, "frame holds before 1/8 s")
	c.advance(0.002); ok(c.frame == 1, "frame steps at 8 fps")
	ok(c.projection > 0.0 and c.projection < 1.0, "fading in")
	for i in 8: c.advance(0.125)
	ok(c.frame == 1, "flipbook loops (8 frames)")
	ok(c.state == GHThoughtCloud.State.SHOWING and formed == [&"placeholder_walk"], "fully formed + signal")
	ok(c.fog_mix == 1.0 and c.material.get_shader_parameter("fog_mix") == 1.0, "fog fully open while showing")
	ok(c.material.get_shader_parameter("projection") == 1.0 and c.material.get_shader_parameter("frame") == 1.0, "shader params pushed")
	# switch: dissolve old, then form new
	c.show_thought(&"placeholder_boat")
	ok(c.state == GHThoughtCloud.State.DISSOLVING and c.current_id == &"placeholder_walk", "switch dissolves current first")
	for i in 10: c.advance(0.1)
	ok(c.current_id == &"placeholder_boat" and c.is_showing(), "then forms the new one")
	# clear
	c.clear(); ok(c.state == GHThoughtCloud.State.DISSOLVING, "clear dissolves")
	for i in 10: c.advance(0.1)
	ok(c.state == GHThoughtCloud.State.IDLE and c.current_id == &"" and c.projection == 0.0 and cleared.size() == 1, "clear ends idle + signal")
	ok(c.fog_mix > 0.0, "fog lingers a moment after the movie goes")
	for i in 15: c.advance(0.1)
	ok(c.fog_mix == 0.0 and c.material.get_shader_parameter("fog_mix") == 0.0, "settles back to solid white shell")
	c.show_thought(&"placeholder_point"); c.advance(0.3); c.clear_now()
	ok(c.state == GHThoughtCloud.State.IDLE and c.projection == 0.0 and c.fog_mix == 0.0, "clear_now is instant (solid shell)")
	# eye push-in
	var cam := Camera3D.new(); root.add_child(cam); cam.position = Vector3(0, 0, 3); cam.look_at(Vector3.ZERO)
	var start := cam.global_transform; var fov := cam.fov
	var e := GHThoughtEyePushIn.new(); e.manual_step = true; root.add_child(e)
	var fin := []
	e.finished.connect(func(s): fin.append(s))
	e.enabled = false; ok(not e.play(cam, c), "disabled toggle: play does nothing")
	e.enabled = true; ok(e.play(cam, c) and e.playing and e.overlay.visible, "push-in starts")
	e.advance(0.8)
	ok(cam.global_position.distance_to(Vector3.ZERO) < 1.0 and cam.fov < fov, "camera pushed into the cloud")
	e.advance(0.4); ok((e.overlay.material as ShaderMaterial).get_shader_parameter("amount") > 0.5, "halftone eye showing")
	var ev := InputEventAction.new(); ev.action = "ui_cancel"; ev.pressed = true
	Input.parse_input_event(ev); await process_frame; await process_frame
	ok(not e.playing and fin == [true], "ui_cancel skips")
	ok(cam.global_transform.is_equal_approx(start) and is_equal_approx(cam.fov, fov) and not e.overlay.visible, "skip returns camera + control")
	e.play(cam, c); for i in 30: e.advance(0.1)
	ok(not e.playing and fin == [true, false] and cam.global_transform.is_equal_approx(start), "plays out < 3 s and returns")
	ok(e.duration < 3.0, "short moment")
	# demo scene
	var d: Node = load("res://game/fx/thought_cloud/thought_cloud_demo.tscn").instantiate()
	root.add_child(d); await process_frame
	ok(d.cloud != null and d.get_node("HeadBone").is_ancestor_of(d.cloud), "demo: cloud on placeholder head bone")
	print("RESULT %s (%d fails)" % ["OK" if fails == 0 else "FAIL", fails])
	quit(fails)
