extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_old_man_cover.gd
## CEC 22 Oct: old_man_cover_cutscene (CS.18), sighting 1 = the Watcher reading on the BEACH bench. Trigger on first sighting of the Watcher reading, deferred
## while busy, plays once, click skips, position + inventory unchanged, book_recognized unlocked.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func _init() -> void: _run.call_deferred()
func _run() -> void:
	GHOldManCover.store_override = {}
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 40: await process_frame
	var c := GHOldManCover.attach(w)
	c.time_scale = 8.0
	ok(c.book != null and c.closed_book.find_child("CoverTitle", true, false) != null, "book prop with a readable cover title")
	ok(c.open_book.find_child("MarginNote_L", true, false) != null, "margin notes on the open pages")
	ok(c.get_script().ID == "old_man_cover_cutscene" and c.get_script().CS == "CS.18", "cutscene id CS.18")
	var wa: Node3D = c.watcher
	var fw := wa.global_transform.basis.z.normalized()
	var post: Node3D = w.main.get_node("Watcher")
	var post_xf := post.global_transform
	ok(c.reader.visible and c.reader.seated and wa.global_position.distance_to(Vector3(36.5, 0.5, 30.6)) < 0.2, "he sits reading on the beach bench")
	ok(not post.visible, "post Watcher hidden (not moved) while he reads")
	var hl := c.reader.hands_mid_local(); var bp := c.book.position
	ok(bp.distance_to(hl) < 0.06, "book held between his hands (%s vs %s)" % [bp, hl])
	ok(c.reader.head_world().y < 1.45, "seated pose: head lowered (%.2f m)" % c.reader.head_world().y)
	# out of sight: far away, camera elsewhere -> no trigger
	w.place_player(wa.global_position + fw * 30.0)
	w.set_camera(Vector3(0, 3, 30), Vector3(0, 0, 40))
	for i in 20: await process_frame
	ok(not GHOldManCover.flag("first_watcher_reading_sighting"), "no sighting while he's off screen / far")
	# seen, but the player is busy (walking) -> sighting recorded, cutscene deferred
	var spot := Vector3(33.5, 0.0, 27.0)   # on the sand in front of the bench
	w.place_player(spot)
	w.set_camera(Vector3(31.0, 2.6, 22.0), wa.global_position + Vector3(0, 0.6, 0))
	w.walk_to(spot + Vector3(-3, 0, -3))
	for i in 10: await process_frame
	ok(GHOldManCover.flag("first_watcher_reading_sighting"), "REQ first_watcher_reading_sighting set on sight")
	ok(not c.playing, "deferred while the player is walking")
	w.target = Vector3.INF
	for i in 30: await physics_frame
	var before: Dictionary = c.snapshot()
	var t := Time.get_ticks_msec()
	while not c.playing and Time.get_ticks_msec() - t < 3000: await process_frame
	ok(c.playing, "plays once the player is idle")
	while c.last_shot != "cover" and c.playing: await process_frame
	ok(c.card != null and c.card.visible, "cover shot shows the cover card")
	var txt := ""
	for l in c.card.find_children("*", "Label", true, false): txt += (l as Label).text + "\n"
	ok(txt.contains("1 Groten per day") and not txt.contains("farthing"), "canon fee on the card")
	while c.playing: await process_frame
	await process_frame
	var after: Dictionary = c.snapshot()
	ok(before.pos.distance_to(after.pos) < 0.001, "position unchanged (%s -> %s)" % [before.pos, after.pos])
	ok(before.inv == after.inv, "inventory unchanged")
	ok(GHOldManCover.flag("book_recognized") and GHOldManCover.flag("know_pier_library") and GHOldManCover.flag("old_man_cover_cutscene"), "UNLOCK book_recognized + know_pier_library; marked played")
	ok(not c.reader.visible and post.visible and post.global_transform.is_equal_approx(post_xf), "back at his post, untouched (lens anchors intact)")
	var lh := w.main.get_node_or_null("Lens/Hook_Binoculars") as CollisionObject3D
	ok(lh == null or lh.collision_layer != 0, "binocular hook live again")
	ok(root.find_child("OldManCoverView", true, false) == null, "overlay gone, control back")
	# play once
	for i in 60: await process_frame
	c.play()
	ok(not c.playing, "never plays twice")
	# skip on click: fresh flags
	GHOldManCover.store_override = {}
	c.time_scale = 1.0
	var b2: Dictionary = c.snapshot()
	c.play()
	for i in 5: await process_frame
	var ev := InputEventMouseButton.new(); ev.button_index = MOUSE_BUTTON_LEFT; ev.pressed = true
	var catcher := (root.find_child("OldManCoverView", true, false) as CanvasLayer).get_child(0) as Control
	catcher.gui_input.emit(ev)
	t = Time.get_ticks_msec()
	while c.playing and Time.get_ticks_msec() - t < 2000: await process_frame
	ok(not c.playing and Time.get_ticks_msec() - t < 1000, "click skips")
	ok(GHOldManCover.flag("book_recognized"), "skipping still unlocks book_recognized")
	ok(b2.pos.distance_to(c.snapshot().pos) < 0.001, "position unchanged after skip")
	print("RESULT: %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	quit(fails)
