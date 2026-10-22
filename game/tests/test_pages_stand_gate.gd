extends SceneTree
## Headless: godot --path game -s res://tests/test_pages_stand_gate.gd
## CEC 22 Oct canon: first sighting of Pages' Liquid Lief table is through Vane's coin telescope ("pages_stand").
## Before telescope_saw_pages_stand: no stand/Pages/crate/Echo on the pier, CS.19 can't run. After: stand at its slot.
const LS := preload("res://game/library/library_state.gd")
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var store := {}
	GHLiefStand.store_override = store; LS.store_override = store; GHOldManCover.store_override = store
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 20: await process_frame
	GHNpcHooks.attach(w)
	var st := w.main.get_node("LiefStand") as GHLiefStand
	var slot: Array = GHLiefStand.slots()[0].pos
	ok(st.global_position.distance_to(Vector3(slot[0], slot[1], slot[2])) < 0.01, "stand built at its stand_slots.json slot")
	ok(not st.is_visible_in_tree(), "before: stand, Pages, crate, Echo not on the pier")
	var live := st.get_children().filter(func(c): return String(c.name).begins_with("Hook_") and (c as CollisionObject3D).collision_layer != 0)
	ok(live.is_empty(), "before: no stand hotspot clickable")
	ok(not GHLiefStand.flag("lief_table_seen"), "before: lief_table_seen not set (sighting 3 can't start)")
	var pl: Node3D = w.get("player")
	pl.global_position = st.global_position + st.global_transform.basis.z * 2.0
	st.time_scale = 10.0
	for i in 60: await process_frame
	ok(GHLiefStand.num("lief_visits") == 0 and GHLiefStand.frags_caught() == 0, "before: CS.19 can't trigger (no visit, no mutters)")
	var ll = w.main.get_node_or_null("LibraryLoop")
	if ll: ok(ll.want_sighting() != 3, "before: Watcher sighting 3 at Pages' table not wanted")
	pl.global_position = Vector3(30, 0.2, 34)
	# telescope
	var lens := w.main.get_node("Lens") as GHLens
	ok("pages_stand" in lens.telescope_views(), "telescope offers pages_stand")
	var q := PhysicsRayQueryParameters3D.create(GHLens.TELESCOPE_EYE, st.global_position + Vector3(0, 1.0, 0))
	var h := w.get_world_3d().direct_space_state.intersect_ray(q)
	ok(h.is_empty(), "telescope sightline to the stand is clear (%s)" % [h.get("collider", null)])
	var sc := w.main.get_node("CoinTelescope") as GHCoinTelescope
	w.main.get_node("Lookout").gate_open = true
	LS.S().groten = 0
	GHLens.time_scale = 1.0
	sc.use("pages_stand")
	for i in 3: await process_frame
	ok(st.is_visible_in_tree() and (st.get("pages") as Node3D).is_visible_in_tree(), "during the view: Pages + stand seen")
	ok(st.find_child("ScopeSampleJar", true, false) != null, "during the view: Pages handing out a sample")
	ok(not GHLiefStand.revealed(), "during the view: not yet live")
	while lens.viewing != "": await process_frame
	await process_frame
	ok(GHLiefStand.flag("telescope_saw_pages_stand"), "view sets telescope_saw_pages_stand")
	ok(GHCoinTelescope.first_used("pages_stand") and LS.groten() == 0, "first look at the stand is free too (0 Groten)")
	ok(not GHCoinTelescope.first_used("selkie_cave"), "the cave's free first look is still there")
	ok(st.is_visible_in_tree() and st.find_child("ScopeSampleJar", true, false) == null, "after: stand on the pier at its slot")
	live = st.get_children().filter(func(c): return String(c.name).begins_with("Hook_") and (c as CollisionObject3D).collision_layer != 0)
	ok(live.size() == 4, "after: Pages / jars / crate / Echo hotspots live (%d)" % live.size())
	ok(GHLiefStand.flag("lief_table_seen"), "after: lief_table_seen (sighting 3 chain reachable)")
	# CS.19 + hideout chain still reachable
	pl.global_position = st.global_position + st.global_transform.basis.z * 2.0
	for i in 5: await process_frame
	ok(GHLiefStand.num("lief_visits") >= 1, "after: a visit counts (CS.19 runs)")
	st.mutter(); st.mutter()
	print("frags caught via the stand: ", GHLiefStand.frags_caught())
	for f in GHLiefStand.fragments():   # later visits / Revenant catches are covered by test_lief_stand
		if GHLiefStand.frags_caught() < 2: GHLiefStand.set_flag(String(f.flag_id))
	GHCaveFoliage.telescope_saw()
	ok(GHLiefStand.check_unlock(), "hooded_echo_hideout_path still reachable (2 fragments + cave context)")
	st.time_scale = 1.0
	print("RESULT: %s (%d fails)" % ["OK" if fails == 0 else "FAILED", fails])
	quit(fails)
