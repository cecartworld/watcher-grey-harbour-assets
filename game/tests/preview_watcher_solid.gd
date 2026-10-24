extends SceneTree
## CEC t256u solidity QA: Tripo Watcher (LOD1 in game, LOD0 15k close) turntable + sitting + walking, ink-free
## (no full-screen ink pass in this scene; GHWatcherLook over-ink look as in game). xvfb: godot --path game -s res://tests/preview_watcher_solid.gd -- OUTDIR
func _init(): _r.call_deferred()
var main: Node3D; var cam: Camera3D
func _snap(p: String) -> void:
	for i in 4: await process_frame
	root.get_viewport().get_texture().get_image().save_png(p)
func _fig(path: String, x: float) -> Node3D:
	var w := Node3D.new(); main.add_child(w); w.position.x = x
	var m: Node3D = load(path).instantiate(); m.name = "Model"; w.add_child(m)
	GHWatcherLook.apply(w)
	return w
func _r():
	var o: String = OS.get_cmdline_user_args()[0]
	main = Node3D.new(); root.add_child(main)
	var e := WorldEnvironment.new(); e.environment = Environment.new()
	e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color(0.36, 0.38, 0.38)
	e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color(0.55, 0.55, 0.55); main.add_child(e)
	var l := DirectionalLight3D.new(); main.add_child(l); l.rotation_degrees = Vector3(-35, 30, 0); l.shadow_enabled = true
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(20, 20); fl.mesh = pm; main.add_child(fl)
	cam = Camera3D.new(); main.add_child(cam); cam.current = true; cam.fov = 35
	for spec in [["res://assets/watcher/watcher-tripo-lod1.glb", "lod1"], ["res://assets/watcher/watcher-tripo.glb", "15k"]]:
		var w := _fig(spec[0], 0.0)
		var ap := w.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if ap and ap.has_animation("Watcher_Idle"): ap.play("Watcher_Idle"); ap.seek(0.0, true); ap.pause()
		for v in [["front", 0.0], ["34", 45.0], ["side", 90.0], ["back", 180.0]]:
			var a := deg_to_rad(v[1]); var d := Vector3(sin(a), 0, cos(a))
			cam.position = Vector3(0, 1.05, 0) + d * 5.2; cam.look_at(Vector3(0, 0.95, 0))
			await _snap("%s/21_watcher_solid_%s_%s.png" % [o, spec[1], v[0]])
		if spec[1] == "lod1" and ap and ap.has_animation("Watcher_WalkCycle_InPlace"):
			ap.play("Watcher_WalkCycle_InPlace")
			for k in [0.25, 0.6]:
				ap.seek(ap.current_animation_length * k, true); ap.pause()
				cam.position = Vector3(3.6, 1.2, 3.6); cam.look_at(Vector3(0, 0.95, 0))
				await _snap("%s/21_watcher_solid_walk_%02d.png" % [o, int(k * 100)])
		w.queue_free(); await process_frame
	# sitting (bench pose, LOD1 as in game)
	var r := GHReadingWatcher.make(main, Vector3(0, 0.46, 0), 0.0, true, "Sit")
	var br := GHBenchReturn.new(); br.reader = r; br.use_model(GHBenchReturn.TRIPO_LOD1)
	var seat := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(1.6, 0.06, 0.42); seat.mesh = bm; main.add_child(seat); seat.position = Vector3(0, 0.43, -0.12)
	for v in [["front", 0.0], ["side", 90.0], ["34", 40.0]]:
		var a := deg_to_rad(v[1]); var d := Vector3(sin(a), 0, cos(a))
		cam.position = Vector3(0, 1.1, 0) + d * 3.2; cam.look_at(Vector3(0, 0.75, 0))
		await _snap("%s/21_watcher_solid_sit_%s.png" % [o, v[0]])
	quit()
