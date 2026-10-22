extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_library_loop.gd
## CEC 22 Oct: Octopus Librarian book loop (P2.80-P2.89) + Watcher reading sightings 2-3.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var LS = load("res://game/library/library_state.gd")
	var store := {}
	LS.store_override = store; GHLiefStand.store_override = store; GHOldManCover.store_override = store
	GHLiefStand.set_flag(GHLiefStand.FLAG_SCOPE)   # CEC 22 Oct canon: the stand is on the pier only after the telescope sighting
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 40: await process_frame
	var st := GHLiefStand.attach(w)
	var L := GHLibraryLoop.attach(w)
	L.time_scale = 10.0
	var ast := root.get_node_or_null("LibraryState")
	ok(ast != null and "borrowed_book" in ast and "days_late" in ast and "stamp_library" in ast and "stamp_bureau" in ast and "Groten" in ast, "LibraryState autoload with borrowed_book, days_late, stamp_library, stamp_bureau, Groten")
	ok(LS.books().size() == 3, "3 books")
	# lending: one at a time
	var r: Array = L.interact("librarian", "talk")
	ok(LS.S().borrowed_book == "B1" and String(r[0]).contains("One at a time"), "Librarian lends B1")
	ok(not LS.can_borrow(), "one at a time")
	# book view: cover / inside cover / margins, legibility grows with days kept
	var pg: Array = GHLibraryLoop.examine_book("B1")
	ok(pg.size() == 3 and String(pg[0].text).contains("OLD MAN") and String(pg[1].text).contains("Mortimer Gorm"), "cover + inside-cover borrowers")
	var m0: int = String(pg[2].text).count("~")
	LS.advance_day(2)
	var m2: int = String(GHLibraryLoop.examine_book("B1")[2].text).count("~")
	ok(m0 > 0 and m2 < m0, "margins more legible the longer it's kept (%d -> %d smudged)" % [m0, m2])
	ok(not String(pg[0].text).to_lower().contains("he was an old man"), "no quoted Hemingway text")
	# late chain: 4 days late, broke -> no soft-lock
	LS.advance_day(4)
	ok(LS.late_days() == 4 and LS.fine_due() == 4, "1 Groten per day late (4)")
	ok(ast.days_late == 4, "autoload days_late")
	var c1: Array = L.interact("collector", "talk")
	ok(not LS.S().notice_held and String(c1[0]).contains("Fee is fee"), "can't pay yet: told where Groten comes from")
	var ret0: Array = L.interact("librarian", "talk")
	ok(LS.S().borrowed_book == "B1", "late book not taken back without the notice")
	# shelving income, once a day
	L.interact("returns_slot", "use")
	ok(store.get("find_missing_brother_pamphlet", false), "Oliver MISSING pamphlet found behind the returns slot")
	var g0: int = LS.groten()
	L.interact("returns_slot", "use")
	ok(LS.groten() == g0, "shelving pays once a day")
	var days := 0
	while LS.groten() < LS.fine_due() and days < 20:
		LS.advance_day(); days += 1; L.interact("returns_slot", "use")
	ok(LS.fine_due() == 5, "fine capped at 5")
	ok(days < 20, "fine reachable from shelving pay alone (%d days)" % days)
	L.interact("collector", "talk")
	ok(LS.S().notice_held and ast.Groten == LS.groten(), "Bureau-Crab collects the fine, hands the notice")
	var np: Array = GHLibraryLoop.notice_pages()
	ok(String(np[0].text).count("...........") == 2, "notice: two empty stamp boxes")
	L.interact("librarian", "talk")
	ok(LS.S().stamp_library and LS.S().borrowed_book == "" and String(GHLibraryLoop.notice_pages()[0].text).count("STAMPED") == 1, "Librarian takes the book, Library stamp")
	ok(not LS.can_borrow(), "case still open until the Bureau stamp")
	while LS.groten() < 2: LS.advance_day(); L.interact("returns_slot", "use")
	L.interact("reception", "use")
	ok(LS.S().stamp_bureau and store.get("late_chain_complete", false) and String(GHLibraryLoop.notice_pages()[0].text).count("STAMPED") == 2, "Bureau charges 2 and stamps: case closed")
	ok(LS.can_borrow() and LS.max_case_cost() == 7, "next borrow open; worst case 7 Groten")
	L.interact("librarian", "talk")
	ok(LS.S().borrowed_book == "B2", "then B2")
	ok(store.get("very_late_B1", false) and String(GHLibraryLoop.examine_book("B1")[2].text).contains("seals"), "very-late extra note legible")
	# world bits
	ok(L.get_node_or_null("MissingJuniper_0") != null and String((L.get_node("MissingJuniper_0/Text") as Label3D).text).contains("JUNIPER"), "MISSING: JUNIPER signs")
	ok(L.students != null and L.students.get_child_count() >= 3, "student crabs with soggy books")
	w.place_player(L.library_pos + Vector3(-2, 0.35, 0))
	L.bark()
	ok(L.bark_label.visible and L.bark_label.text == "Return your books on time!", "Librarian bark under the pier")
	ok(L.bench != null and absf(L.bench.global_position.y) < 0.05, "pier bench (reused wooden-bench GLB) on the Main pier deck")
	# sightings 2 and 3
	store[GHOldManCover.ID] = true
	w.place_player(Vector3(0, 0, 10))
	for i in 5: await process_frame
	ok(L.active_sighting == 2 and L.readers[2].visible and L.readers[2].seated, "sighting 2: seated on the pier bench")
	var post: Node3D = w.main.get_node("Watcher")
	ok(not post.visible, "post hidden while he reads")
	var look: Array = L.interact("reader_2", "look")
	ok(String(look[0]).contains("great fish") and String(look[1]).contains("1 GROTEN PER DAY"), "over-the-shoulder page 2 (paraphrase + note)")
	var r2: Node3D = L.readers[2]
	w.place_player(r2.global_position + r2.global_transform.basis.z * 5.0)
	w.set_camera(r2.global_position + r2.global_transform.basis.z * 7.0 + Vector3(0, 2, 0), r2.global_position)
	var t: int = Time.get_ticks_msec()
	while not store.get("watcher_sighting_2", false) and Time.get_ticks_msec() - t < 4000: await process_frame
	ok(store.get("watcher_sighting_2", false) and store.get("know_late_fee_and_groten", false), "Bureau-Crab fines him + late notice (know_late_fee_and_groten)")
	w.place_player(Vector3(0, 0, 40)); for i in 5: await process_frame
	ok(L.active_sighting == 3 and not L.readers[3].seated, "sighting 3 at Pages' table (standing)")
	ok(not (st.get_node("ProfessorPages") as Node3D).visible, "off-hours: Pages + Echo away, table stays")
	var r3: Node3D = L.readers[3]
	w.place_player(r3.global_position + r3.global_transform.basis.z * 4.0)
	w.set_camera(r3.global_position + r3.global_transform.basis.z * 6.0 + Vector3(0, 2, 0), r3.global_position)
	t = Time.get_ticks_msec()
	while not store.get("watcher_sighting_3", false) and Time.get_ticks_msec() - t < 5000: await process_frame
	ok(store.get("crab_tapped_shoe", false) and store.get("groten_locations", false) and store.get("reinforced_late_loop", false), "sighting 3: claw taps his shoe first, fine, Groten note")
	w.place_player(Vector3(0, 0, 40)); for i in 5: await process_frame
	ok(L.active_sighting <= 0 and post.visible and (st.get_node("ProfessorPages") as Node3D).visible, "back at his post; stand staffed again")
	print("RESULT: %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	quit(fails)
