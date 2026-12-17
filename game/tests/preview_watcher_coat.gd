extends SceneTree
## xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --path game -s res://tests/preview_watcher_coat.gd -- OUTDIR
## Pier contact sheet: idle breeze, walk, turn, stop, under the in-game ink look.
func _init() -> void:
	_run.call_deferred()

func _shot(world: Node3D, path: String, pos: Vector3, at: Vector3, fov: float) -> void:
	world.set_camera(pos, at, fov)
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.save_png(path)
	print("shot ", path)

func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 45:
		await process_frame
	var m: Node3D = world.main
	if m.get("day_night"):
		m.day_night.set_period("noon", true)
	var w: Node3D = m.get_node("Watcher")
	w.set_process(false)
	var ap := w.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if ap:
		ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_IDLE
		if ap.has_animation("Watcher_IdlePockets"):
			ap.play("Watcher_IdlePockets")
	for i in 70:
		await process_frame
	var fwd := Vector3(0, 0, 1)
	var side := Vector3(1, 0, 0)
	var wp := w.global_position
	# The rig's face is toward -Z in Godot (glTF +Z is the back of this export).
	await _shot(world, "%s/01_face.png" % o, wp + Vector3(0.15, 1.62, -1.05), wp + Vector3(0, 1.58, 0), 26.0)
	await _shot(world, "%s/02_idle_side.png" % o, wp + side * 1.7 + Vector3(0, 0.85, -0.35), wp + Vector3(0, 0.7, 0), 28.0)
	if ap and ap.has_animation("Watcher_Walk"):
		ap.play("Watcher_Walk")
	for f in 50:
		w.global_position += fwd * (1.15 / 60.0)
		await process_frame
		if f == 18:
			wp = w.global_position
			await _shot(world, "%s/03_walk_a.png" % o, wp + side * 1.65 + Vector3(0, 0.72, -0.15), wp + Vector3(0, 0.62, 0), 26.0)
		if f == 42:
			wp = w.global_position
			await _shot(world, "%s/04_walk_b.png" % o, wp + side * 1.55 + Vector3(0.1, 0.7, 0.45), wp + Vector3(0, 0.58, 0), 26.0)
	for f in 36:
		w.rotate_y(deg_to_rad(150.0) / 36.0)
		w.global_position += w.global_transform.basis.z * (0.45 / 60.0)
		await process_frame
		if f == 12:
			wp = w.global_position
			await _shot(world, "%s/05_turn_a.png" % o, wp + Vector3(1.6, 0.78, 0.9), wp + Vector3(0, 0.62, 0), 28.0)
		if f == 28:
			wp = w.global_position
			await _shot(world, "%s/06_turn_b.png" % o, wp + Vector3(-1.55, 0.75, 0.55), wp + Vector3(0, 0.6, 0), 28.0)
	if ap and ap.has_animation("Watcher_IdlePockets"):
		ap.play("Watcher_IdlePockets")
	for f in 20:
		await process_frame
		if f == 8:
			wp = w.global_position
			await _shot(world, "%s/07_stop.png" % o, wp + Vector3(1.6, 0.75, 0.25), wp + Vector3(0, 0.58, 0), 26.0)
	for i in 70:
		await process_frame
	wp = w.global_position
	await _shot(world, "%s/08_settled.png" % o, wp + Vector3(1.55, 0.78, -0.4), wp + Vector3(0, 0.6, 0), 26.0)
	print("preview done")
	quit()
