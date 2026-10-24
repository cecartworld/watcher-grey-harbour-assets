extends SceneTree
## xvfb: godot --path game -s res://tests/preview_selkie_tripo.gd -- OUTDIR
## Standalone Selkie Tripo preview (harbour-finish-selkie-tripo). Does NOT touch main.tscn: Selkie is instanced at
## runtime beside the Watcher on the pier, shot at noon + dark (front / 3-4 / back), then her own baked
## in-place selkie_walk_wavy loop plays while the root glides forward at 0.9 m/s (24 fps frames).
const SELKIE := "res://assets/selkie/selkie-tripo.glb"
func _init() -> void: _run.call_deferred()
func _shot(world: Node3D, path: String, pos: Vector3, at: Vector3, fov: float) -> void:
	world.set_camera(pos, at, fov)
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(o + "/walk")
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 60: await process_frame
	var m: Node3D = world.main
	var w: Node3D = m.get_node("Watcher")
	var fwd: Vector3 = w.global_transform.basis.z.normalized()
	var side: Vector3 = fwd.cross(Vector3.UP).normalized()
	var sel: Node3D = load(SELKIE).instantiate()
	m.add_child(sel)
	var sp: Vector3 = w.global_position + side * 1.6
	sel.global_position = sp
	sel.look_at(sp + fwd, Vector3.UP, true)   # glTF front (+Z) toward the camera side
	var tris := 0
	for mi in sel.find_children("*", "MeshInstance3D", true, false):
		var mesh: Mesh = (mi as MeshInstance3D).mesh
		for s in mesh.get_surface_count(): tris += mesh.surface_get_arrays(s)[Mesh.ARRAY_INDEX].size() / 3
	print("[selkie] tris=%d meshes=%d" % [tris, sel.find_children("*", "MeshInstance3D", true, false).size()])
	var c := sp + Vector3(0, 0.9, 0)
	for period in ([] if OS.get_environment("SELKIE_WALK_ONLY") == "1" else ["noon", "dark"]):
		m.day_night.set_period(period, true)
		for i in 20: await process_frame
		await _shot(world, "%s/%s_front.png" % [o, period], c + fwd * 3.2 + Vector3(0, 0.5, 0), c, 40.0)
		await _shot(world, "%s/%s_34.png" % [o, period], c + (fwd + side).normalized() * 3.2 + Vector3(0, 0.5, 0), c, 40.0)
		await _shot(world, "%s/%s_back.png" % [o, period], c - fwd * 3.2 + Vector3(0, 0.5, 0), c, 40.0)
		await _shot(world, "%s/%s_face.png" % [o, period], sp + Vector3(0, 1.55, 0) + fwd * 0.9, sp + Vector3(0, 1.5, 0), 35.0)
		await _shot(world, "%s/%s_wide.png" % [o, period], c + fwd * 6.0 - side * 1.0 + Vector3(0, 0.8, 0), c - side * 0.8, 50.0)
	m.day_night.set_period("noon", true)
	# v2: Watcher's own in-place loop selkie_walk_wavy (32 f @24) baked into the GLB; drive the root at ~0.9 m/s
	var ap := sel.find_child("AnimationPlayer", true, false) as AnimationPlayer
	var clip := ""
	for n in ap.get_animation_list(): if "walk" in n: clip = n
	print("[selkie] anims=%s using=%s" % [ap.get_animation_list(), clip])
	ap.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	ap.play(clip)
	w.visible = false
	var dir := -side
	sel.look_at(sel.global_position + dir, Vector3.UP, true)
	for i in 4: await process_frame
	for f in 96:
		await process_frame
		sel.global_position += dir * 0.9 / 24.0
		ap.seek(fmod(f / 24.0, ap.current_animation_length), true)
		var p := sel.global_position + Vector3(0, 0.9, 0)
		world.set_camera(p + (fwd * 1.0 + dir * 0.5).normalized() * 3.4 + Vector3(0, 0.3, 0), p, 40.0)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/walk/f_%04d.png" % [o, f])
	quit()
