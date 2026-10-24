extends SceneTree
## xvfb: godot --path game -s res://tests/preview_radio_move.gd -- OUTDIR
## CEC 23 Oct: Aetherphone moved onto Watcher's radio_crate (17.4, 36.0) by Vane's shack; noon/dark close + wide.
## The typewriter (hidden in game until Inspira's puzzle shows it) is unhidden here for framing only.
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
	var p := m.get_node("BillboardRadio") as GHBillboardRadio
	var tw := m.get_node_or_null("PropDressing/Prop_typewriter_clean") as Node3D
	if tw: tw.visible = true
	var r: Vector3 = p.radio.global_position; var rz: Vector3 = p.radio.global_basis.z
	var t := Vector3(18.9, r.y, 36.1); var mid := (r + t) * 0.5
	var angles := {
		"radio_crate_close": [mid + rz * 2.0 + Vector3(0, 0.9, 0), mid + Vector3(0, 0.15, 0), 50.0],
		"radio_front_close": [r + rz * 1.1 + Vector3(0, 0.45, 0), r + Vector3(0, 0.2, 0), 50.0],
		"radio_wide": [r + Vector3(2.5, 3.2, -7.0), r + Vector3(0.5, 0.5, 0.5), 55.0]}
	for period in ["noon", "dark"]:
		m.day_night.set_period(period, true)
		for i in 20: await process_frame
		for k in angles: await _shot(world, "%s/%s_%s.png" % [o, k, period], angles[k])
	quit()
