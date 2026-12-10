extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_qa_playthrough.gd -- --audio_headless=true
## QA 17 Oct: scripted playthrough of the Oct 16 key chain through the real verb routing (GHNpcHooks.handle +
## demo_room.default_command, i.e. a left-click with the verb bar hidden):
## crab lunch -> shell note -> helpline -> Plume's call -> Alistair's key -> chain -> stairs -> Vane -> lookout_unlocked,
## plus (17 Oct) the Watcher's binoculars: airship window -> crate_code -> the PSY-CORP crate; lighthouse at night ->
## lamp_number.
const V := NineVerbCommands.Commands
var fails := 0
var w: Node3D
var room: Node
var said := []
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func _init() -> void: _run.call_deferred()

## Left-click a hotspot the way demo_room does with the verb bar hidden; waits (bounded) for the coroutine.
func click(hs: Node, cmd := -1) -> bool:
	var c: int = cmd if cmd >= 0 else load("res://rooms/demo/demo_room.gd").default_command(hs)
	var st := {"done": false, "handled": false}
	var f := func():
		st.handled = await GHNpcHooks.handle(room, hs, c)
		st.done = true
	f.call()
	var t0 := Time.get_ticks_msec()
	while not st.done and Time.get_ticks_msec() - t0 < 40000:
		await process_frame
	return st.done and st.handled

## Click the binoculars and pick a view in the lens menu (presses its button like the player would).
func lens_view(lens: GHLens, view_name: String) -> bool:
	var st := {"done": false}
	var f := func():
		await click(lens.hook)
		st.done = true
	f.call()
	var t0 := Time.get_ticks_msec()
	var pressed := false
	while not st.done and Time.get_ticks_msec() - t0 < 40000:
		await process_frame
		if not pressed and lens.overlay and is_instance_valid(lens.overlay):
			for b in lens.overlay.find_children("*", "Button", true, false):
				if (b as Button).text == view_name: (b as Button).pressed.emit(); pressed = true
	return st.done and pressed

func _hook(name: String) -> Node:
	return w.main.find_child(name, true, false)

func _run() -> void:
	w = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 20: await process_frame
	w.main.dialogue.persist = false; w.main.dialogue.flags.clear()
	GHJournal.reset()
	GHNpcHooks.soft_chance = 0.0          # deterministic chatter
	GHCrate.force_present = true          # canon: washes up in Act 2; the demo world starts in Act 1
	GHLens.time_scale = 6.0
	var made := GHNpcHooks.attach(w)
	var rs := GDScript.new(); rs.source_code = "extends Node\nvar world\n"; rs.reload()
	room = Node.new(); room.set_script(rs); room.set("world", w); root.add_child(room)
	var cpl = root.get_node("C").get("player") if root.has_node("C") else null
	print("popochiu player: %s" % cpl)
	# Harness: no Popochiu room is loaded here, so Character.say() would crash in the GUI (no canvas, no sprite);
	# park the Popochiu player while clicking (handle() then skips the speech, everything else runs as in-game).
	if cpl: root.get_node("C").set("player", null)
	var h := w.main.get_node("BoothHelpline") as GHBoothHelpline
	h.cooldown = 99999.0
	var lk := w.main.get_node("Lookout") as GHLookout
	# 1. crab lunch: overhear a Bureau-Crab -> slang_hard_up
	var crab = made.filter(func(x): return String(x.get_meta("npc_kind")) == "crab")
	ok(crab.size() >= 1, "Bureau-Crab hooks (%d)" % crab.size())
	if crab.size() > 0:
		ok(await click(crab[0]) and GHJournal.has_entry("slang_hard_up"), "talk to a crab -> journal slang_hard_up")
	# 2. shell note
	var sn: Array = w.main.find_children("*", "Area3D", true, false).filter(func(x): return x.has_meta("npc_kind") and x.get_meta("npc_kind") == "shell_note")
	ok(sn.size() == 1, "shell-note hotspot")
	if sn.size() == 1:
		ok(await click(sn[0]) and GHJournal.has_entry("bureau_shell_note"), "left-click the neat shell -> bureau_shell_note")
	# 3. helpline: pier booth rings, left-click answers (walk-in, door shuts, call, out)
	var booth: GHHotspot = h.booths.pier.hook
	w.place_player(h.booth.front_point() + Vector3(1.0, 0.2, 0.5))
	var lines := []
	h.call_line.connect(func(id, sp): lines.append(id))
	var doors := []
	h.booth.door_opened.connect(func(): doors.append("open")); h.booth.door_closed.connect(func(): doors.append("close"))
	h.ring("pier")
	ok(await click(booth) and lines.size() >= 2 and lines[0] == "helpline_pickup", "answer the pier booth: pirate call %s" % [lines])
	ok(doors == ["open", "close", "open", "close"], "walk-in: door open, close, call, open, close (%s)" % [doors])
	ok(h.flag("booth_rang"), "booth_rang set")
	# 4. Plume's wrong number (next pier call)
	lines.clear()
	h.ring("pier")
	ok(await click(booth) and lines.has("salesman_01") and GHJournal.has_entry("wrong_number_lookout"), "Plume's call -> wrong_number_lookout (%d lines)" % lines.size())
	# 5. chain without key: padlocked
	var gate := lk.get_node("Hook_lookout_gate")
	w.place_player(Vector3(-14.6, 0.2, 42.1)); await physics_frame
	await click(gate)
	ok(not lk.gate_open and lk.gate_state() == "call", "chain stays padlocked with only the call")
	# 6. Alistair -> key
	var al := lk.get_node("Hook_lantern_merchant")
	w.place_player(lk.alistair.global_position + Vector3(0, 0.2, 1.4)); await physics_frame
	ok(await click(al) and lk.has_key(), "talk to Alistair at the lantern stall -> lookout key")
	if cpl:   # inventory needs the Popochiu player: hand the key over again with it present
		root.get_node("C").set("player", cpl)
		lk.give_key(); await process_frame
		ok(root.get_node("I").is_item_in_inventory("LookoutKey"), "LookoutKey lands in the Popochiu inventory")
		root.get_node("C").set("player", null)
	# 7. chain
	w.place_player(Vector3(-14.6, 0.2, 42.1)); await physics_frame
	ok(await click(gate) and lk.gate_open, "left-click the chain with call + key -> it drops")
	# 8. climb the switchback (autopilot walk, waypoints up the three flights)
	var pts := [Vector3(-13.9, 0, 43.2), Vector3(-7.4, 4, 43.2), Vector3(-7.2, 4, 44.5), Vector3(-13.3, 8, 44.5),
		Vector3(-13.3, 8, 45.8), Vector3(-7.4, 12, 45.8), Vector3(-8.0, 12.2, 48.0), Vector3(-8.0, 13, 51.6), lk.keeper.global_position + Vector3(0, 0, 1.6)]
	var creaks := [0]
	lk.stair_creak.connect(func(n, p): creaks[0] += 1)
	for p in pts:
		w.walk_to(p)
		var t := 0
		while w.target != Vector3.INF and t < 600:
			await physics_frame; t += 1
		w.target = Vector3.INF
	var top: Vector3 = w.player.global_position
	print("after climb: player at %s, %d creaks" % [top, creaks[0]])
	ok(top.y > 11.5, "the player can walk up the cliff stairs (y %.1f)" % top.y)
	ok(creaks[0] > 10, "stairs creak on the way (%d)" % creaks[0])
	if top.y <= 11.5: w.place_player(lk.keeper.global_position + Vector3(0, 0.2, 1.6))
	# 9. Vane
	ok(await click(lk.get_node("Hook_lookout_keeper")) and w.main.dialogue.flags.has("lookout_unlocked") and GHJournal.has_entry("lookout_open"), "tell Vane -> lookout_unlocked + lookout_open")
	# 10. the PSY-CORP crate before the code: refuses
	var crate := w.main.get_node("PsyCorpCrate") as GHCrate
	var chs := crate.get_node("Hook_PsyCorpCrate")
	ok(load("res://rooms/demo/demo_room.gd").default_command(chs) == V.USE and chs.collision_layer == 2, "crate: left-click = Use")
	w.place_player(crate.global_position + Vector3(0, 0.3, 1.2)); await physics_frame
	await click(chs)
	ok(not crate.lock.opened and crate.look_line() == GHCrate.LOOK_CLOSED, "crate stays locked without crate_code")
	# 11. the Watcher's binoculars
	var lens := w.main.get_node("Lens") as GHLens
	ok(lens.hook != null and load("res://rooms/demo/demo_room.gd").default_command(lens.hook) == V.USE, "binoculars hotspot on the Watcher, left-click = Use")
	w.place_player(lens.watcher.global_position + Vector3(0, 0.3, 1.6)); await physics_frame
	if cpl:   # journal gate (P1.02 is Item-gated on the Watcher's Journal)
		root.get_node("C").set("player", cpl)
		ok(lens.refuse() == GHLens.NO_JOURNAL, "no journal: he keeps the view to himself")
		var inv = root.get_node("I")
		inv.add_item(inv.get_item_instance("Journal")); await process_frame
		ok(lens.refuse() == "", "with the journal he raises them")
		root.get_node("C").set("player", null)
	# P1.02: the lenses rise only after "May I see what you see?" (F_LENSES). The journal still only gets him to consider it.
	GHTideClock.set_flag("F_LENSES")
	var raised := []
	lens.lens_raised.connect(func(v): raised.append(v))
	lens.blimp_phase = GHLens.BLIMP_CROSS + 20.0     # airship not in the sky
	ok(await lens_view(lens, "The airship") and not GHJournal.has_entry("crate_code"), "airship away: 'Gone. It'll drift back' and no code")
	lens.blimp_phase = 40.0
	var dg := []
	lens.blimp_digit.connect(func(i, d): dg.append(d))
	ok(await lens_view(lens, "The airship") and GHJournal.has_entry("crate_code") and "".join(dg) == GHLens.code_of("crate_code").replace("-", ""), "airship passing: the gull writes %s -> journal crate_code" % "".join(dg))
	w.main.day_night.set("period", "noon")
	ok(await lens_view(lens, "The lighthouse") and not GHJournal.has_entry("lamp_number"), "lighthouse by day: asleep, no number")
	w.main.day_night.set("period", "dark")
	var blinks := [0]
	lens.lamp_blink.connect(func(on): if on: blinks[0] += 1)
	ok(await lens_view(lens, "The lighthouse") and GHJournal.has_entry("lamp_number"), "lighthouse at night: one full count -> journal lamp_number")
	var want := 0
	for ch in GHLens.code_of("lamp_number"): want += int(ch)
	ok(blinks[0] >= want, "the lamp blinked the count (%d blinks for %s)" % [blinks[0], GHLens.code_of("lamp_number")])
	ok(raised == ["blimp", "blimp", "lighthouse", "lighthouse"], "lens_raised per view %s" % [raised])
	w.place_player(Vector3(30, 0.3, 28)); await physics_frame
	ok(lens.refuse() == GHLens.TOO_FAR, "away from the Watcher: no lenses")
	# 12. crate with the code
	w.place_player(crate.global_position + Vector3(0, 0.3, 1.2)); await physics_frame
	ok(await click(chs) and crate.lock.opened and crate.jars.visible and w.main.dialogue.flags.has("psycorp_crate_open"), "crate: the journal code opens it, jars inside")
	ok(crate.look_line() == GHCrate.LOOK_OPEN, "open crate looks open")
	if cpl:
		root.get_node("C").set("player", cpl)
		crate._give_jars(3)
		for i in 5: await process_frame
		ok(root.get_node("I").get_item_quantity("NeonJar") >= 3, "I.neon_jar x3 in the inventory")
		root.get_node("C").set("player", null)
	var lock := GHCrateLock.new()   # pure lock still refuses a wrong code
	ok(not lock.try_code("0000").ok, "lock refuses a wrong code")
	# hint table state after the chain
	print("INFO next pirate hint now: %s" % h.hint().id)
	if cpl: root.get_node("C").set("player", cpl)
	w.main.dialogue.flags.clear()
	GHJournal.reset()
	print("RESULT: %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	quit(fails)
