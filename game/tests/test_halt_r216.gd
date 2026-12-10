extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_halt_r216.gd
## v36 R2.16 Grey Harbour Halt: Pier 1 hatch (P2.224/P2.255), brass key (P2.225), waiting room (P2.226), exit.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 20: await process_frame
	w.main.dialogue.persist = false
	GHNpcHooks.attach(w)
	var h := w.main.get_node_or_null("HaltDepot") as GHHaltDepot
	ok(h != null and GHHaltDepot.attach(w) == h, "GHHaltDepot attached once via npc_hooks")
	w.main.dialogue.flags.clear(); GHJournal.reset()
	for k in ["depot_hatch_found", "I.halt_plate", "I.depot_key", "halt_plate_shown", "W_HALT", "F_TELEGRAPH", "halt_sounder_answered"]:
		if w.main.has_meta(k): w.main.remove_meta(k)
	w.act3 = false
	var hk := h.get_node("Hook_halt_hatch") as GHHotspot
	ok(hk.get_meta("handler") == h and hk.get_meta("npc_kind") == "halt_hatch", "hatch hotspot uses the generic handler hook")
	ok(not h.hatch.visible and h.interact("halt_hatch", "look") == [GHHaltDepot.LOOK_PLANKS], "hatch hidden before the sweep")
	ok(h.interact("halt_hatch", "use").size() == 1 and not h.inside, "can't open what isn't found")
	w.place_player(GHHaltDepot.HATCH_POS + Vector3(0.8, 0.05, 0.6))
	h.find_hatch("detector")
	ok(h.hatch.visible and h.has("depot_hatch_found") and h.has("I.halt_plate"), "P2.224: sweep -> hatch + I.halt_plate")
	ok(h.interact("halt_hatch", "look") == [GHHaltDepot.LOOK_HATCH], "plate text visible on look")
	ok(h.interact("halt_hatch", "use") == [GHHaltDepot.POINT_LINE, GHHaltDepot.TOO_HEAVY] and not h.inside, "Revenant points, can't lift (body needed)")
	w.act3 = true
	ok(h.interact("halt_hatch", "use") == [GHHaltDepot.LOCKED] and not h.inside, "Watcher lifts; door locked without I.depot_key")
	h.give_depot_key()
	ok(h.has("I.depot_key") and h.has("halt_plate_shown"), "P2.225: Rummage trade -> I.depot_key")
	var r := h.interact("halt_hatch", "use")
	ok(h.inside and h.room.visible and r[-1] == GHHaltDepot.WATCHER_HALT, "P2.226: key opens; room loads; :watcher_halt line")
	ok(h.has("W_HALT"), "W_HALT set")
	await physics_frame
	ok(w.player.global_position.distance_to(GHHaltDepot.ORIGIN + GHHaltDepot.INSIDE_SPAWN) < 0.5, "player placed in the waiting room")
	for i in 10: await physics_frame
	ok(w.player.global_position.y > GHHaltDepot.ORIGIN.y - 0.5, "room floor holds the player")
	ok(h.interact("halt_clock", "look")[0].contains("9:15") and h.interact("halt_board", "look")[0].contains("Later"), "clock 9:15, board 'Later'")
	ok(h.interact("halt_window", "use") == [GHHaltDepot.SOUNDER_IDLE], "sounder silent without F_TELEGRAPH")
	h.set_flag("F_TELEGRAPH")
	ok(h.interact("halt_window", "use") == [GHHaltDepot.SOUNDER_ANSWER] and h.interact("halt_window", "use") == [GHHaltDepot.SOUNDER_DONE], "sounder answers once with F_TELEGRAPH")
	ok(h.interact("halt_ladder", "use") == [GHHaltDepot.UP] and not h.inside and not h.room.visible, "ladder exits")
	await physics_frame
	ok(w.player.global_position.distance_to(GHHaltDepot.DECK_SPAWN) < 0.5, "back on Pier 3 by the hatch")
	# P2.255 route 2
	w.main.remove_meta("depot_hatch_found"); w.main.dialogue.flags.erase("depot_hatch_found"); h._sync()
	h.find_hatch("pier_plan")
	ok(h.has("depot_hatch_found"), "P2.255: pier plan also finds the hatch")
	print("RESULT %s (%d fails)" % ["OK" if fails == 0 else "FAIL", fails])
	quit(fails)
