extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_lief_stand.gd
## CS.19 pages_liquid_lief_table: reusable stand slot on the Market deck; facing rules; Echo steps once; coded mutters
## 1-2 per visit with persisting flags; unlock rule; jar drunk/kept tracking; Bernays rule (no signs, Lief unexplained).
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var store := {}
	GHLiefStand.store_override = store
	GHLiefStand.set_flag(GHLiefStand.FLAG_SCOPE)   # CEC 22 Oct canon: the stand is on the pier only after the telescope sighting
	GHOldManCover.store_override = {"old_man_cover_cutscene": true}
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 40: await process_frame
	ok(GHLiefStand.slots().size() >= 1 and GHLiefStand.slots()[0].id == "market_pier_1", "slot list, slot 1 = Market pier")
	ok(not GHLiefStand.pick_slot("Tuesday", "day").is_empty(), "slot picked for a day/period")
	var s := GHLiefStand.attach(w)
	s.time_scale = 10.0
	var sp := w.get_world_3d().direct_space_state
	var hit := sp.intersect_ray(PhysicsRayQueryParameters3D.create(s.table.global_position + Vector3(0, 0.6, 0), s.table.global_position + Vector3(0, -3, 0)))
	ok(not hit.is_empty() and absf(hit.position.y - 0.35) < 0.1 and s.global_position.x < 6.0, "stands on the Market deck, west end away from the Library (%s)" % s.global_position)
	ok(s.global_position.distance_to(GHLayoutV4.LIBRARY) > 6.0, "well away from the Pier Library")
	for n in ["ProfessorPages/LabCoat", "ProfessorPages/LoosePapers", "ProfessorPages/Spectacle", "LiefCrate/Stencil", "HoodedEcho/Hood", "Table/Jar_0"]:
		ok(s.get_node_or_null(n) != null, "built %s" % n)
	ok((s.get_node("LiefCrate/Stencil") as Label3D).text == "LIQUID LIEF", "crate stamped LIQUID LIEF")
	var labels := s.find_children("*", "Label3D", true, false)
	ok(labels.size() == 2, "no signs: only the crate stencil + the Echo's mutter line")
	var all := " ".join(PackedStringArray([GHLiefStand.PAGES_GIVE] + GHLiefStand.PAGES_HELLO + [GHLiefStand.LOOK_TABLE]))
	ok(all.contains("tonic for the fog") and all.contains("free"), "offered free, as a tonic for the fog")
	var every := ""
	for c in GHLiefStand.new().get_script().get_script_constant_map().values(): if c is String: every += c
	ok(not every.to_lower().contains("misspel") and not every.to_lower().contains("spelled"), "'Lief' never explained")
	# facing rules over a ring of player positions
	var bad_e := 0; var bad_c := 0
	for a in 16:
		var ang := TAU * a / 16.0
		w.place_player(s.global_position + Vector3(cos(ang), 0, sin(ang)) * 4.0)
		s._process(0.016)
		if s.pages_faces_echo(): bad_e += 1
		if s.pages_back_to_crate(): bad_c += 1
	ok(bad_e == 0, "Pages never faces the Echo (16 visitor positions)")
	ok(bad_c == 0, "Pages never turns his back on the crate")
	ok(s.echo_sees_crate(), "Echo faces the crate")
	# talk / jars (Act 3: Watcher)
	w.set("act3", true)
	var l := s.interact("pages", "talk")
	ok(store.get("lief_taken", false) and store.get("lief_jars_taken", 0) == 1, "Pages hands over a free jar")
	ok(l.size() >= 2, "Pages' own lines")
	var home := s.echo.position
	s.interact("lief_jar", "take")
	for i in 30: await process_frame
	ok(s.echo_stepped and s.echo.position.distance_to(home) > 0.4 and s.echo.position.distance_to(home) < 0.8, "extra jar: Echo steps closer once")
	ok(s.echo_sees_crate(), "and keeps the crate in sight")
	var p1 := s.echo.position
	s.interact("lief_jar", "take")
	for i in 30: await process_frame
	ok(s.echo.position.distance_to(p1) < 0.01, "only once; then he stops")
	ok(store.lief_jars_taken == 3, "3 jars taken")
	ok(GHLiefStand.drink() != "" and store.lief_jars_drunk == 1 and store.lief_jars_kept == 2 and store.lief_drunk and store.lief_kept, "drunk / kept tracked per jar")
	# mutters: visit 1 (Act 3 = watcher catches EF1), cap 2 per visit
	w.set("act3", false)
	w.place_player(s.global_position + s.global_transform.basis.z * 4.0)
	for i in 3: await process_frame
	ok(s.visit == 1, "visit 1 counted")
	var f1 := s.mutter()
	ok(not f1.is_empty() and store.get(String(f1.flag_id), false), "fragment muttered + flag set (%s)" % f1.get("id"))
	ok(String(f1.get("flag_id")) == "echo_frag_tidebook", "Revenant on visit 1 catches EF2 (tide book)")
	var f2 := s.mutter()
	ok(f2.is_empty() or s._mutters_this_visit <= 2, "at most 2 per visit")
	ok(s.mutter_label.text.begins_with("\"") , "mutter shown as its own line over the Echo")
	# idle timer path on visit 2
	w.place_player(s.global_position + Vector3(30, 0, 0)); for i in 3: await process_frame
	w.place_player(s.global_position + s.global_transform.basis.z * 4.0); for i in 3: await process_frame
	ok(s.visit == 2, "visit 2 after leaving and coming back")
	var t := Time.get_ticks_msec()
	var before := GHLiefStand.frags_caught()
	while GHLiefStand.frags_caught() == before and Time.get_ticks_msec() - t < 3000: await process_frame
	ok(GHLiefStand.frags_caught() > before, "idle near the stand -> a mutter (visit 2: EF3 'second echo')")
	ok(store.get("echo_frag_second_echo", false), "EF3 flag persisted")
	ok(store.get("observe_pier_long_enough", false), "REQ observe_pier_long_enough (2 frags)")
	ok(not store.get("hooded_echo_hideout_path", false), "not unlocked without cave / Selkie context")
	store["F_SELKIE_KNOWN"] = true
	ok(GHLiefStand.check_unlock() and store.hooded_echo_hideout_path, "UNLOCK hooded_echo_hideout_path")
	# provoked: no more mutters
	store["echo_provoked"] = true
	w.place_player(s.global_position + Vector3(30, 0, 0)); for i in 3: await process_frame
	w.place_player(s.global_position + s.global_transform.basis.z * 4.0); for i in 3: await process_frame
	before = GHLiefStand.frags_caught()
	for i in 60: await process_frame
	ok(GHLiefStand.frags_caught() == before, "no mutters once provoked (non-aggressive flag)")
	ok(ResourceLoader.exists("res://game/inventory_items/liquid_lief/liquid_lief_icon.png") and (load("res://game/inventory_items/liquid_lief/liquid_lief_icon.png") as Texture2D).get_width() >= 128, "large distinct Liquid Lief icon")
	print("RESULT: %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	quit(fails)
