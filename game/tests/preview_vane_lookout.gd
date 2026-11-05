extends SceneTree
## xvfb: godot --path game -s res://tests/preview_vane_lookout.gd -- OUTDIR
## Vane Brackett on Cliff Lookout R2.10 — arthur-rig, feet on Land, Archives fog mood.
func _init() -> void: _run.call_deferred()
func _shot(world: Node3D, path: String, pos: Vector3, at: Vector3, fov := 50.0) -> void:
	world.set_camera(pos, at, fov)
	for i in 12: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
	print("[vane_lookout] ", path)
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
	var lk: GHLookout = world.main.get_node("Lookout")
	# Unlock lookout so we can stand up there without the chain fight for the preview
	lk.open_gate()
	world.main.set_meta("lookout_unlocked", true)
	var c: Vector3 = lk.keeper.global_position + Vector3(0, 1.0, 0)
	var cover = world.main.get_node_or_null("OldManCover")
	if cover: cover.set_process(false)
	world.place_player(lk.keeper.global_position + Vector3(1.5, 0.2, 1.8))
	for i in 30: await physics_frame
	if world.main.get("day_night"):
		world.main.day_night.set_period("noon", true)
	for i in 20: await process_frame
	# Close three-quarter (Archives keeper mood)
	await _shot(world, o + "/vane_lookout_close.png",
		c + Vector3(2.4, 0.35, 1.6), c + Vector3(0, 0.1, 0), 42.0)
	# Wide cliff Lookout: telescope rail + Vane + harbour beyond
	await _shot(world, o + "/vane_lookout_wide.png",
		Vector3(-6.5, 15.5, 46.0), c, 55.0)
	# From coin telescope toward Vane
	var tel := Vector3(-9.0, 14.2, 48.75)
	await _shot(world, o + "/vane_lookout_from_telescope.png",
		tel, c, 48.0)
	quit()
