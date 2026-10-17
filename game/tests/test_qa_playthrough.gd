extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_qa_playthrough.gd -- --audio_headless=true
## QA 17 Oct: scripted playthrough of the Oct 16 key chain through the real verb routing (GHNpcHooks.handle +
## demo_room.default_command, i.e. a left-click with the verb bar hidden):
## crab lunch -> shell note -> helpline -> Plume's call -> Alistair's key -> chain -> stairs -> Vane -> lookout_unlocked,
## plus the crate lock.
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
	var t := 0
	while not st.done and t < 1800:
		await process_frame; t += 1
	return st.done and st.handled

func _hook(name: String) -> Node:
	return w.main.find_child(name, true, false)

func _run() -> void:
	w = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 20: await process_frame
	w.main.dialogue.persist = false; w.main.dialogue.flags.clear()
	GHJournal.reset()
	GHNpcHooks.soft_chance = 0.0          # deterministic chatter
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
		Vector3(-13.3, 8, 45.8), Vector3(-7.4, 12, 45.8), Vector3(-8.0, 12.2, 48.0), Vector3(-8.0, 13, 51.6), GHLookout.KEEPER_POS + Vector3(0, 0, 1.6)]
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
	if top.y <= 11.5: w.place_player(GHLookout.KEEPER_POS + Vector3(0, 0.2, 1.6))
	# 9. Vane
	ok(await click(lk.get_node("Hook_lookout_keeper")) and w.main.dialogue.flags.has("lookout_unlocked") and GHJournal.has_entry("lookout_open"), "tell Vane -> lookout_unlocked + lookout_open")
	# 10. crate lock (P2.16): needs crate_code from the blimp lens (P1.07)
	var lock := GHCrateLock.new()
	ok(not lock.try_code("7318").ok, "crate lock refuses without the journal code")
	GHJournal.trigger("lens:blimp_window", false)
	ok(not lock.try_code("1234").ok and lock.try_code("7-3-1-8").ok and lock.opened, "crate lock opens with the journal code")
	var lock_hooks: Array = w.main.find_children("*", "Area3D", true, false).filter(func(x): return String(x.name).to_lower().contains("crate"))
	print("INFO crate hotspots in the world: %d; lens:blimp_window triggers outside tests: none found" % lock_hooks.size())
	# hint table state after the chain
	print("INFO next pirate hint now: %s" % h.hint().id)
	w.main.dialogue.flags.clear()
	GHJournal.reset()
	print("RESULT: %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	quit(fails)
