extends SceneTree
## xvfb: godot --path game -s res://tests/preview_billboard_radio.gd -- OUTDIR
## CEC 22 Oct: MEAT Clown billboard + Vane's Aetherphone, noon/dark wide + readable close-ups.
func _init() -> void: _run.call_deferred()
func _shot(world: Node3D, path: String, a: Array) -> void:
	world.set_camera(a[0], a[1], a[2])
	for i in 14: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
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
	var p: GHBillboardRadio = GHBillboardRadio.attach(world)
	for i in 3: await process_frame
	print("[props] ", p.report())
	var bb: Node3D = p.billboard; var fz: Vector3 = -bb.global_basis.z; var bx: Vector3 = bb.global_basis.x
	var face: Vector3 = p.get_node("MeatClownBillboard/BillboardFace").global_position
	var r: Node3D = p.radio; var rz: Vector3 = r.global_basis.z; var rx: Vector3 = r.global_basis.x
	var plate: Vector3 = p.get_node("Aetherphone/MakerPlate").global_position
	var dial: Vector3 = p.get_node("Aetherphone/FrequencyDial").global_position
	# billboard texture coords -> world: u right (from viewer), v down. face spans 6 x 3
	var uv := func(u: float, v: float) -> Vector3: return face - bx * (u - 0.5) * 6.0 + Vector3(0, (0.5 - v) * 3.0, 0)
	var small: Vector3 = uv.call(0.664, 0.86); var eye: Vector3 = uv.call(0.164, 0.47)
	var sky := {
		"billboard_sky_far": [face + fz * 26.0 + bx * 6.0 + Vector3(0, -0.8, 0), face + Vector3(0, 1.2, 0), 50.0],
		"billboard_sky_up": [face + fz * 7.0 + Vector3(0, -2.6, 0), face + Vector3(0, 2.4, 0), 60.0],
		"billboard_sky_low": [face + fz * 12.0 + Vector3(0, -1.6, 0), face + Vector3(0, 1.8, 0), 55.0]}
	var angles := {
		"billboard_wide": [face + fz * 13.0 + bx * 4.0 + Vector3(0, 0.2, 0), face, 55.0],
		"billboard_front": [face + fz * 6.5, face, 50.0],
		"billboard_0451_close": [small + fz * 0.9, small, 40.0],
		"billboard_eye8_close": [eye + fz * 1.3, eye, 40.0],
		"radio_wide": [r.global_position + Vector3(-3.6, 2.0, -1.0), r.global_position + Vector3(0, 0.9, 0), 55.0],
		"radio_close": [r.global_position + rz * 1.2 + Vector3(0, 1.15, 0), r.global_position + Vector3(0, 0.95, 0), 50.0],
		"radio_plate_close": [plate + rz * 0.45, plate, 45.0],
		"radio_dial_close": [dial + rz * 0.42 + rx * 0.06, dial + rx * 0.06, 45.0]}
	for period in ["noon", "dark"]:
		m.day_night.set_period(period, true)
		for i in 20: await process_frame
		for k in angles: await _shot(world, "%s/%s_%s.png" % [o, k, period], angles[k])
		for k in sky:
			p.set_murk(0.0); await _shot(world, "%s/%s_%s_before.png" % [o, k, period], sky[k])
			p.set_murk(1.0, true); await _shot(world, "%s/%s_%s_v1.png" % [o, k, period], sky[k])
			p.set_murk(1.0); await _shot(world, "%s/%s_%s_v2.png" % [o, k, period], sky[k])
	quit()
