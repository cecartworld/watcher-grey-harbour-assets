extends SceneTree
## xvfb: godot --path game -s res://tests/preview_finkman_beach.gd -- OUTDIR
## Finkman Beach R1.01 open seaward sand — feet on Land, clear of trees/poles (CEC pt345u).
func _init() -> void: _run.call_deferred()
func _shot(world: Node3D, path: String, pos: Vector3, at: Vector3, fov := 50.0) -> void:
	world.set_camera(pos, at, fov)
	for i in 12: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
	print("[finkman_beach] ", path)
func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	GHLiefStand.store_override = {}
	GHOldManCover.store_override = {"old_man_cover_cutscene": true}
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 50: await process_frame
	GHNpcHooks.attach(world)
	for i in 15: await process_frame
	var fb: Node3D = world.main.get_node("FinkmanBeach")
	var c: Vector3 = fb.global_position + Vector3(0, 1.0, 0)
	var booth: Vector3 = GHBoothHelpline.BEACH_BOOTH
	var tc: Node = world.main.get_node_or_null("TroupeCamp")
	if tc:
		for nm in ["ScreenPinesMM", "ScreenTrunksMM", "ScreenUndergrowthMM", "ScreenCol"]:
			var n: Node3D = tc.get_node_or_null(nm)
			if n: n.visible = false
	var cover = world.main.get_node_or_null("OldManCover")
	if cover: cover.set_process(false)
	world.place_player(fb.global_position + Vector3(2.0, 0.2, 2.0))
	for i in 30: await physics_frame
	if world.main.get("day_night"):
		world.main.day_night.set_period("noon", true)
	for i in 20: await process_frame
	await _shot(world, o + "/finkman_beach_close.png", c + Vector3(2.6, 0.45, 1.8), c + Vector3(0, 0.15, 0), 46.0)
	await _shot(world, o + "/finkman_beach_wide.png", Vector3(30.0, 6.5, 16.0), c, 58.0)
	await _shot(world, o + "/finkman_beach_from_booth.png", booth + Vector3(-2.0, 2.4, -1.5), c, 50.0)
	quit()
