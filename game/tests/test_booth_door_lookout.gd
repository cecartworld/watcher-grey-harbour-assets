extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_booth_door_lookout.gd
## CEC 16 Oct: walk-in Pier 1 booth with a hinged door, the salesman's wrong number, the lookout errand, soft hints.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func _init() -> void: _run.call_deferred()
func _ray(w: Node3D, a: Vector3, b: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(a, b); q.collision_mask = 1
	return w.main.get_world_3d().direct_space_state.intersect_ray(q)
func _run() -> void:
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 20: await process_frame
	w.main.dialogue.persist = false; w.main.dialogue.flags.clear()   # isolated flag state (shared user:// file)
	GHJournal.reset()
	GHNpcHooks.attach(w)
	var h := w.main.get_node("BoothHelpline") as GHBoothHelpline
	var b := h.booth
	# --- booth door
	ok(b != null and not (w.main.get_node("Harbour/GH_TelephoneBooth") as Node3D).visible, "walk-in booth replaces the solid mesh")
	ok(b.headroom() >= 2.4 and GHPierBooth.W >= 1.1 and GHPierBooth.DOOR_H >= 2.0, "person-sized: %.2f m headroom, door %.2f m (Watcher 1.905 m fits upright)" % [b.headroom(), GHPierBooth.DOOR_H])
	var ev := []
	b.door_opened.connect(func(): ev.append("open")); b.door_closed.connect(func(): ev.append("close"))
	await physics_frame
	var through := [b.front_point() + Vector3(0, 1.0, 0), b.inside_point() + Vector3(0, 1.0, 0)]
	ok(not _ray(w, through[0], through[1]).is_empty(), "closed door blocks the way in")
	b.set_open(true)
	for i in 50: await physics_frame
	ok(absf(b.hinge.rotation_degrees.y - GHPierBooth.OPEN_DEG) < 2.0 and ev == ["open"], "door swings open on its hinge (%.0f deg), door_opened emitted" % b.hinge.rotation_degrees.y)
	ok(_ray(w, through[0], through[1]).is_empty(), "open door: the doorway is clear")
	ok(_ray(w, b.inside_point() + Vector3(0, 0.3, 0), b.inside_point() + Vector3(0, 1.95, 0)).is_empty(), "nothing above the inside spot below 1.95 m")
	b.set_open(false)
	for i in 50: await physics_frame
	ok(absf(b.hinge.rotation_degrees.y) < 1.0 and ev == ["open", "close"], "door shuts, door_closed emitted")
	# walk in
	w.place_player(b.front_point() + Vector3(0.8, 0.1, 0))
	await b.enter(w)
	ok(w.player.global_position.distance_to(b.inside_point()) < 0.6 and not b.is_open, "player walks in, door closes behind")
	await b.leave(w)
	ok(w.player.global_position.distance_to(b.inside_point()) > 0.6, "and walks back out")
	# --- salesman story call
	var dr = w.main.get("dialogue")
	h.ring("pier")
	ok(h.answer("pier").get("call") == "hint", "first call is a pirate hint (story call needs a pirate call first)")
	h.ring("beach")
	ok(h.story_call_due("beach") == "", "story call is Pier 1 only")
	h.stop_ring(false)
	h.ring("pier")
	var cl := []
	h.call_started.connect(func(id, t): cl.append(t))
	var r := h.answer("pier")
	var sales: Array = r.speakers.filter(func(s): return s == "salesman")
	ok(r.call == "wrong_number_lookout" and sales.size() >= 6 and sales.size() <= 10 and cl == ["wrong_number_lookout"], "wrong-number call: %d salesman lines" % sales.size())
	ok(not GHJournal.has_entry("wrong_number_lookout"), "no journal entry before hanging up")
	h.hang_up("pier", r.call)
	ok(GHJournal.has_entry("wrong_number_lookout") and GHJournal.def("wrong_number_lookout").page == "Faces", "hang up -> wrong_number_lookout on the Faces page")
	h.ring("pier")
	ok(h.story_call_due("pier") == "" and h.answer("pier").ids[-1] == "helpline_lookout_key", "one-time; the pirate now points at the lantern man's key")
	# --- lookout gate + keeper
	var lk := w.main.get_node("Lookout") as GHLookout
	GHJournal.reset()
	lk._sync()
	await physics_frame
	var gate_a := Vector3(-15.0, 0.8, 43.2); var gate_b := Vector3(-12.5, 0.8, 43.2)
	ok(not lk.gate_open and not _ray(w, gate_a, gate_b).is_empty(), "stairs chained before the call")
	w.place_player(Vector3(0.0, 0.2, -6.0))   # far away: hotspots pick at any range, the errand must not
	ok(lk.interact("lookout_gate") == [GHLookout.TOO_FAR.lookout_gate] and lk.interact("lookout_keeper") == [GHLookout.TOO_FAR.lookout_keeper] and lk.interact("lantern_merchant") == [GHLookout.TOO_FAR.lantern_merchant], "too far: gate, Vane and Alistair need the player there")
	var at_gate := Vector3(-14.6, 0.2, 42.1)
	var at_vane := lk.keeper.global_position + Vector3(0, 0.2, 1.6)  # beside coin telescope (pt348u)
	var at_al := lk.alistair.global_position + Vector3(0, 0.2, 1.4)
	w.place_player(at_gate)
	ok(lk.interact("lookout_gate").any(func(l): return String(l).contains("Not my business")), "'not my business' at the chain")
	w.place_player(at_vane)
	ok(lk.interact("lookout_keeper")[0].contains("Go away") and not lk.unlocked(), "Vane: closed, no unlock without the message")
	w.place_player(at_gate)
	var go := []
	lk.gate_opened.connect(func(): go.append(1))
	# key only (no call): no reason to climb
	w.main.set_meta("has_lookout_key", true)
	ok(lk.gate_state() == "key" and lk.look_line("lookout_gate") == GHLookout.GATE_KEY_ONLY and lk.interact("lookout_gate") == [GHLookout.GATE_KEY_ONLY] and not lk.gate_open, "key only: 'A key, and no reason to climb.'")
	w.main.remove_meta("has_lookout_key")
	# call only: padlocked
	GHJournal.add_entry("wrong_number_lookout", false)
	for i in 3: await physics_frame
	ok(lk.gate_state() == "call" and lk.interact("lookout_gate") == [GHLookout.GATE_CALL_ONLY] and not lk.gate_open and not _ray(w, gate_a, gate_b).is_empty(), "call only: padlocked, still chained")
	# Alistair: tell him about Plume -> key
	var ahs := lk.get_node("Hook_lantern_merchant") as GHHotspot
	var mp := w.main.find_child("MarketPier", true, false) as Node3D
	ok(ahs.collision_layer == 2 and load("res://rooms/demo/demo_room.gd").default_command(ahs) == NineVerbCommands.Commands.TALK_TO and mp != null and ahs.global_position.distance_to(mp.to_global(GHLookout.MERCHANT_SPOT)) < 1.5, "Alistair at the lantern booth, left-click talks")
	w.place_player(at_al)
	var al := []
	lk.alistair_line.connect(func(id): al.append(id))
	var said_a := lk.interact("lantern_merchant")
	ok(lk.has_key() and GHJournal.has_entry("lookout_key") and al.size() == GHLookout.ALISTAIR_KEY.size() and said_a.any(func(l): return String(l).contains("bath")), "telling Alistair about Plume's call -> lookout key (+ journal lookout_key)")
	ok(lk.interact("lantern_merchant").any(func(l): return String(l).contains("third step")), "Alistair after: no second key")
	var inv := root.get_node_or_null("I")
	var cpl = root.get_node("C").get("player") if root.has_node("C") else null
	if inv and cpl: ok(inv.is_item_in_inventory("LookoutKey"), "LookoutKey in the Popochiu inventory")
	else: print("SKIP inventory check (no Popochiu player in the headless demo); flag has_lookout_key = %s" % w.main.dialogue.flags.has("has_lookout_key"))
	ok(GHBoothHelpline.hint_for_progress(func(e): return GHJournal.has_entry(e)).id == "helpline_lookout_errand", "pirate then points up the cliff")
	# both: Use drops the chain
	ok(lk.gate_state() == "both" and lk.look_line("lookout_gate") == GHLookout.GATE_BOTH_LOOK and not lk.gate_open, "both: Look doesn't open it")
	w.place_player(at_gate)
	ok(lk.interact("lookout_gate") == [GHLookout.GATE_DROP], "both: Use -> the chain drops")
	for i in 3: await physics_frame
	ok(lk.gate_open and go.size() == 1 and _ray(w, gate_a, gate_b).is_empty(), "chain down, gate_opened, way clear")
	var creaks := []
	lk.stair_creak.connect(func(n, p): creaks.append(n))
	w.place_player(Vector3(-11.0, 2.0, 43.2)); await process_frame; await process_frame
	w.place_player(Vector3(-10.0, 2.6, 43.2)); await process_frame
	ok(creaks.size() >= 1, "stair_creak while climbing (%d)" % creaks.size())
	w.place_player(at_vane); await process_frame
	var kl := []
	lk.keeper_line.connect(func(id): kl.append(id))
	var said := lk.interact("lookout_keeper")
	ok(lk.unlocked() and dr.flags.has("lookout_unlocked") and GHJournal.has_entry("lookout_open") and kl.size() == GHLookout.KEEPER_REPLY.size(), "telling Vane Brackett -> lookout_unlocked + journal lookout_open")
	ok(lk.interact("lookout_keeper")[0].contains("Telescope"), "after: friendly line")
	ok(load("res://rooms/demo/demo_room.gd").default_command(lk.get_node("Hook_lookout_keeper")) == NineVerbCommands.Commands.TALK_TO, "left-click talks to Vane")
	# --- soft hints
	var none := func(_e): return false
	ok(GHNpcHooks.soft_hint("crab", func(e): return e == "wrong_number_lookout").goal == "lookout_key", "soft hints point at the key after the call")
	ok(GHNpcHooks.soft_hint("crab", none).goal == "crate_code" and GHNpcHooks.soft_hint("crab", none).text != "", "soft hint follows the helpline table")
	var bad := []
	for row in GHBoothHelpline.hints():
		for k in ["crab", "librarian", "townsfolk", "patron", "market"]:
			var n: int = GHNpcHooks.soft_lines().goals.get(String(row.until), {}).get(k, []).size()
			if n < 1 or n > 2: bad.append("%s/%s" % [row.until, k])
	ok(bad.is_empty(), "1-2 soft lines per goal per NPC type %s" % [bad])
	var after_call := func(e): return e in ["wrong_number_lookout", "lookout_key"]
	ok(GHNpcHooks.soft_hint("townsfolk", after_call).goal == "lookout_open", "soft hints nudge up the cliff once the key is in hand")
	# cleanup persisted state
	dr.flags.clear()   # (persist off)
	GHJournal.reset()
	print("RESULT: %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	quit(fails)
