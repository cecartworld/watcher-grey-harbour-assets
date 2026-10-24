extends SceneTree
## xvfb: godot --path game -s res://tests/preview_beach_tan.gd -- OUTDIR TAG
## CEC 23 Oct: whole Grey Harbour beach in the Bureau of Sand's light tan. TAG = before | after (GH_BEACH_TAN=0 = before).
func _init() -> void: _run.call_deferred()
func _shot(world: Node3D, path: String, a: Array) -> void:
	world.set_camera(a[0], a[1], a[2])
	for i in 14: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var o: String = args[0]; var tag: String = args[1] if args.size() > 1 else "after"
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 60: await process_frame
	var m: Node3D = world.main
	var bp: Vector3 = m.bureau.global_position
	m.bureau.lunch_in = 9999.0
	world.place_player(Vector3(-20.0, 0.3, 2.0))
	for i in 30: await physics_frame
	var angles := {
		"bureau": [bp + Vector3(-3.5, 1.6, -2.5), bp, 50.0],
		"top": [bp + Vector3(-4.0, 11.0, 3.0), bp + Vector3(-6.0, -0.4, -2.0), 60.0],
		"wide": [Vector3(18.0, 7.0, 14.0), Vector3(34.0, -0.5, 28.0), 60.0],
		"shore": [bp + Vector3(4.0, 2.5, -9.0), Vector3(28.0, -0.5, 26.0), 60.0]}
	for period in ["noon", "dark"]:
		m.day_night.set_period(period, true)
		for i in 20: await process_frame
		for k in angles:
			await _shot(world, "%s/17_beach_%s_%s_%s.png" % [o, k, period, tag], angles[k])
	print("[beach_tan] shots done ", tag)
	quit()
