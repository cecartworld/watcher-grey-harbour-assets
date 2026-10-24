extends SceneTree
## xvfb: godot --path game -s res://tests/preview_reading_watcher_look.gd -- OUTDIR
## Watcher look check: the reading cutscene copy (beach bench, seated) + full-body standing shots (pier post + standing reader).
func _init() -> void: _run.call_deferred()
func _shot(world: Node3D, path: String, pos: Vector3, at: Vector3, fov: float) -> void:
	world.set_camera(pos, at, fov)
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
func _aabb(n: Node) -> AABB:
	var out := AABB(); var first := true
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if not m.visible or m.mesh == null: continue
		var a := m.global_transform * m.get_aabb()
		out = a if first else out.merge(a); first = false
	return out
func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 40: await process_frame
	GHLiefStand.store_override = {}
	GHNpcHooks.attach(world)
	var main: Node3D = world.main
	main.day_night.set_period("noon", true)
	var c := main.get_node_or_null("BenchCorner") as GHBenchCorner
	if c:
		c.set_process(false); c.crab_wait = 9999; c.stork_wait = 9999
		if c.cover: c.cover.set_process(false)
	var tc: Node = main.get_node_or_null("TroupeCamp")
	if tc: for nm in ["ScreenPinesMM", "ScreenTrunksMM", "ScreenUndergrowthMM"]:
		var n: Node3D = tc.get_node_or_null(nm); if n: n.visible = false
	var reader: Node3D = c.cover.reader if c and c.cover and c.cover.reader else null
	if reader == null and c:
		reader = GHReadingWatcher.make(main, c.bench.global_position + Vector3(0, 0.45, 0), 0.0, true, "PreviewReader")
	var b: Vector3 = c.bench.global_position if c else Vector3.ZERO
	world.place_player(b + Vector3(-6.0, 0.3, -4.0))
	for i in 40: await physics_frame
	for i in 20: await process_frame
	if reader:
		var fwd := reader.global_transform.basis.z.normalized(); var rp := reader.global_position
		await _shot(world, o + "/reading_cutscene_close.png", rp + fwd * 1.9 + Vector3(0, 1.0, 0) + fwd.cross(Vector3.UP) * 0.5, rp + Vector3(0, 0.6, 0), 45.0)
	# standing reader (Pages-table pose), placed in the open on the beach
	var sp := b + Vector3(-3.0, 0.0, -3.0)
	var hit = world.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(sp + Vector3(0, 20, 0), sp + Vector3(0, -20, 0)))
	if hit: sp = hit.position
	var st := GHReadingWatcher.make(main, sp, 180.0, false, "PreviewStanding")
	for i in 4: await process_frame
	var sf := st.global_transform.basis.z.normalized()
	await _shot(world, o + "/reading_standing_fullbody.png", sp + sf * 3.2 + Vector3(0, 1.1, 0), sp + Vector3(0, 0.95, 0), 42.0)
	# pier post Watcher, full body front
	var w: Node3D = main.get_node("Watcher")
	w.visible = true
	var wp := w.global_position; var wf := w.global_transform.basis.z.normalized()
	await _shot(world, o + "/pier_watcher_fullbody.png", wp + wf * 3.4 + Vector3(0, 1.1, 0), wp + Vector3(0, 0.95, 0), 42.0)
	var a := _aabb(st.get_node("Model"))
	print("STANDING_READER_AABB y=", a.position.y - sp.y, "..", a.end.y - sp.y, " pier=", _aabb(w.get_node("Model")).size.y)
	quit()
