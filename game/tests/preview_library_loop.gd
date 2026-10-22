extends SceneTree
## xvfb: godot --path game -s res://tests/preview_library_loop.gd -- OUTDIR
## Library loop: Pier Library + bark, shore students + Juniper sign, sighting 2 (pier bench + Bureau-Crab), book + notice cards.
func _init() -> void: _run.call_deferred()
func _grab(path: String) -> void:
	for i in 10: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
	print("[library_loop] ", path)
func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	var LS = load("res://game/library/library_state.gd")
	var store := {}
	LS.store_override = store; GHLiefStand.store_override = store; GHOldManCover.store_override = store
	GHLiefStand.set_flag(GHLiefStand.FLAG_SCOPE)   # CEC 22 Oct canon: stand only after the telescope sighting
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 60: await process_frame
	GHLiefStand.attach(w)
	var L := GHLibraryLoop.attach(w)
	L.time_scale = 0.5
	var lp: Vector3 = L.library_pos
	w.place_player(lp + Vector3(-2.5, 0.35, -1.0))

	L.set_process(false); L.students.visible = true   # recess
	var sp: Vector3 = L.students.global_position
	w.set_camera(sp + Vector3(0.3, 0.8, 2.2), sp + Vector3(0, 0.15, 0), 50.0)
	await _grab(o + "/shore_student_crabs.png")
	var js: Vector3 = (L.get_node("MissingJuniper_1") as Node3D).global_position
	w.set_camera(js + Vector3(0.2, 1.0, 1.4), js + Vector3(0, 0.95, 0), 50.0)
	await _grab(o + "/missing_juniper_sign.png")
	L.set_process(true)
	store[GHOldManCover.ID] = true
	w.place_player(Vector3(0, 0, 30))
	for i in 5: await process_frame
	var r2: Node3D = L.readers[2]
	var f := r2.global_transform.basis.z
	w.place_player(r2.global_position + f * 5.0 + Vector3(0, 0, 3))
	w.set_camera(r2.global_position + f * 3.0 + Vector3(0, 1.3, 1.6), r2.global_position + Vector3(0, 0.3, 0), 50.0)
	var t := Time.get_ticks_msec()
	while (r2.get_node("Say") as Label3D).text.find("Fee is fee") < 0 and Time.get_ticks_msec() - t < 15000: await process_frame
	await _grab(o + "/sighting2_pier_bench_crab.png")
	LS.borrow("B1"); LS.advance_day(5)
	var v := GHBookView.open(self, GHLibraryLoop.examine_book("B1"))
	await _grab(o + "/book_B1_cover.png")
	v.turn(); await _grab(o + "/book_B1_inside_cover.png")
	v.turn(); await _grab(o + "/book_B1_margins.png")
	v.turn()
	LS.add_groten(9); LS.collect_fine(); LS.return_book()
	var nv := GHBookView.open(self, GHLibraryLoop.notice_pages())
	await _grab(o + "/late_notice_library_stamped.png")
	nv.turn()
	LS.bureau_stamp()
	GHBookView.open(self, GHLibraryLoop.notice_pages())
	await _grab(o + "/late_notice_both_stamps.png")
	quit()
