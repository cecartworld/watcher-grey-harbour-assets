extends SceneTree
## xvfb: godot --path game -s res://tests/preview_stair_repair.gd -- OUTDIR
## Cliff stairs second solution: merchant + barrow before, carrying, repaired.
func _init() -> void: _run.call_deferred()
func _shot(p: String) -> void:
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(p)
func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 30: await process_frame
	w.main.dialogue.persist = false; w.main.dialogue.flags.clear(); GHJournal.reset()
	GHNpcHooks.attach(w)
	w.main.day_night.set_period("morning", true)
	var sr := w.main.get_node("StairRepair") as GHStairRepair
	var cam := Camera3D.new(); w.main.add_child(cam); cam.fov = 55
	cam.global_position = Vector3(-6.5, 3.2, 35.5); cam.look_at(Vector3(-12.0, 1.0, 43.0)); cam.make_current()
	for i in 30: await process_frame
	await _shot(o + "/18_stairs_merchant_before.png")
	cam.global_position = Vector3(-9.0, 1.7, 38.6); cam.look_at(GHStairRepair.MERCHANT_POS + Vector3(-0.5, 0.9, 0)); 
	await _shot(o + "/18_stairs_merchant_close.png")
	w.place_player(GHStairRepair.MERCHANT_POS + Vector3(0.6, 0.2, -1.0))
	sr.interact("crafty_merchant"); sr.interact("repair_planks"); sr.interact("crafty_merchant")
	cam.global_position = Vector3(-6.5, 3.2, 35.5); cam.look_at(Vector3(-12.0, 1.0, 43.0))
	await _shot(o + "/18_stairs_repaired.png")
	quit()
