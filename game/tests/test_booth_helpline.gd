extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_booth_helpline.gd
## CEC 16 Oct: ringing booths + hint line (GHBoothHelpline).
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 20: await process_frame
	w.main.dialogue.persist = false; w.main.dialogue.flags.clear()   # isolated flag state (shared user:// file)
	GHNpcHooks.attach(w)
	var h := w.main.get_node_or_null("BoothHelpline") as GHBoothHelpline
	ok(h != null and h.booths.has("pier") and h.booths.has("beach"), "helpline on both booths")
	ok(h.booths.pier.pos.distance_to(h.booths.beach.pos) > 40.0, "two different booths")
	var log := []
	h.ring_started.connect(func(id): log.append("start:" + id))
	h.ring_stopped.connect(func(id, a): log.append("stop:%s:%s" % [id, a]))
	GHJournal.reset()
	# timeout: unanswered stops after ~20 s
	h.ring("pier")
	ok(h.ringing == "pier" and log == ["start:pier"], "ring_started(booth_id) emitted")
	for i in 30: await process_frame
	var lamp := h.booths.pier.lamp as OmniLight3D
	var moved := false
	for i in 40:
		await process_frame
		if lamp.light_energy > 1.0: moved = true
	ok(moved, "bell lamp flashes while ringing")
	h.ring_t = GHBoothHelpline.RING_S + 0.1
	await process_frame
	ok(h.ringing == "" and log.has("stop:pier:false"), "ignored ring stops after %d s" % GHBoothHelpline.RING_S)
	ok(h.cooldown >= GHBoothHelpline.COOLDOWN.x, "cooldown of a few minutes (%.0f s)" % h.cooldown)
	# answer -> first unsolved hint
	h.ring("pier")
	var r := h.answer("pier")
	ok(r.answered and r.ids[-1] == "helpline_crate_code" and r.ids[0] == "helpline_pickup", "answer: pirate pickup, then the crate-code hint first")
	ok(h.flag("booth_rang"), "booth_rang flag set (Sirena ballad 2 listens)")
	ok(log.has("stop:pier:true"), "ring_stopped(booth_id, answered=true)")
	# progress keys the hint
	GHJournal.add_entry("crate_code", false); GHJournal.add_entry("sirena_receipt", false)
	ok(h.hint().id == "helpline_bureau_shell", "hint follows progress (shells next)")
	ok(GHBoothHelpline.hint_for_progress(func(_id): return true).id == "helpline_all_done", "all solved -> no messages")
	var ids := {}
	for row in GHBoothHelpline.hints(): ids[row.id] = String(row.text)
	ok(ids.size() >= 8 and GHBoothHelpline.lines().status.begins_with("approved") and not String(GHBoothHelpline.lines()._doc).contains("All lines PLACEHOLDER"), "%d unique hint ids in helpline_lines.json, pirate lines approved" % ids.size())
	ok(not ids.values().any(func(t): return t == ""), "every hint has text")
	# night beach booth = Midnight Caller first
	h.forced_period = "dark"
	h.ring("beach")
	var rb := h.answer("beach")
	ok(rb.answered and rb.ids[0] == "helpline_caller_whisper" and rb.ids[1] == "helpline_caller_cutin", "night beach booth opens on the Midnight Caller's whisper")
	# beach wire cut -> only pier rings
	w.main.set_meta("beach_line_cut", true)
	ok(h.available_booths() == ["pier"], "after the beach wire is cut only Pier 1 rings")
	# never indoors
	var ha := root.find_child("HarbourAudio", true, false)
	if ha:
		ha.set("indoors", true)
		h.cooldown = 0.0
		await process_frame
		ok(h.ringing == "", "never rings indoors")
		ha.set("indoors", false)
	# hotspot routing
	var hs: GHHotspot = h.booths.pier.hook
	ok(hs.get_meta("npc_kind") == "phone_booth" and not hs.look_only and hs.collision_layer == 2, "booth is a Use target")
	ok(load("res://rooms/demo/demo_room.gd").default_command(hs) == NineVerbCommands.Commands.USE, "left-click answers")
	# don't leave booth_rang in the persisted dialogue state (user://watcher_dialogue_state.json): other tests read it
	var dr = w.main.get("dialogue")
	if dr and dr.has_method("set_flag"): dr.set_flag("booth_rang", false)
	print("RESULT: %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	quit(fails)
