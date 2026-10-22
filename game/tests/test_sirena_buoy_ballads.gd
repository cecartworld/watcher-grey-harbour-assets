extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_sirena_buoy_ballads.gd -- --audio_headless=true
## Buoy wiring of Cornelius's clue ballads (4cab2d6): approach within 15 m sings 1 then 2 (no repeat), walking away
## stops, talk/look hook, flags set; song 3 only at night by the pier-end lamp, Pale Child, one-time.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func _init() -> void: _run.call_deferred()
func _frames(n: int) -> void:
	for i in n: await process_frame   # _ballads runs in _process; physics ticks can all land inside one slow idle frame
func _run() -> void:
	OS.set_environment("GH_SIRENA", "1")
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	await _frames(10)
	var m: Node3D = w.main
	var b: Node3D = m.get_meta("layout_buoy")
	var pl: CharacterBody3D = m.get_node("Player")
	b.session_played.clear()
	# The test teleports the player over open water. With physics on, a slow frame lets the capsule drop below
	# y -3 and main.gd's fall guard snaps it back to the last safe floor spot (the 0,0,24 reset). Hold it in place.
	pl.set_physics_process(false); pl.velocity = Vector3.ZERO
	# Isolated state: other tests (and other agents' runs on this shared box) write user://watcher_dialogue_state.json,
	# and any story flag choose_ballad() reads (booth_rang, sirena_next_ballad_*) changes which ballad comes next.
	# So: no persistence for this run, and start from an empty in-memory flag set.
	m.dialogue.persist = false
	m.dialogue.flags.clear()
	m.day_night.set("period", "noon")
	var ha := root.find_child("HarbourAudio", true, false)
	ok(ha != null and ha.has_method("play_sirena_ballad"), "HarbourAudio ballads available")
	ok(b.is_present(), "Sirena present (forced)")
	var far := b.global_position + Vector3(0, 0, 40)
	pl.global_position = far; await _frames(3)
	ok(b.ballad == 0, "no ballad from far away")
	pl.global_position = b.global_position + Vector3(0, 0.5, 10); await _frames(3)
	ok(b.ballad == 1, "approach within 15 m: ballad 1 (%d)" % b.ballad)
	ok(b.has_flag("sirena_ballad_1_heard") and b.has_flag("journal_sirena_song_1"), "song 1 heard + journal flags")
	ok(ha == null or ha.get_sirena_ballad_index() == 1, "HarbourAudio playing 1")
	pl.global_position = far; await _frames(3)
	ok(b.ballad == 0, "walking away stops it")
	pl.global_position = b.global_position + Vector3(0, 0.5, 10); await _frames(3)
	ok(b.ballad == 2, "next approach: ballad 2, no repeat (%d)" % b.ballad)
	pl.global_position = far; await _frames(3)
	pl.global_position = b.global_position + Vector3(0, 0.5, 10); await _frames(3)
	ok(b.ballad == 0, "both sung this session: no repeat")
	b.session_played.clear()
	ok(b.on_talk_or_look() and b.ballad == 1, "talk/look hook sings")
	b.stop_ballad()
	# Look/Talk hotspot on Sirena (GHNpcHooks.sirena_hook): rides on her, pickable only while present
	var hooks := GHNpcHooks.attach(w)
	var sh = hooks.filter(func(h): return h.get_meta("npc_kind") == "siren")
	ok(sh.size() == 1 and sh[0].get_parent() == b.sirena and String(sh[0].look_text).contains("Sirena"), "Sirena hotspot rides on her, look text describes her")
	ok(sh.size() == 1 and sh[0].collision_layer != 0, "hotspot pickable while she is present")
	b.set_present(false)
	ok(sh.size() == 1 and sh[0].collision_layer == 0, "hotspot off while she is away")
	b.set_present(true); b.stop_ballad(); b.session_played.clear()
	ok(sh.size() == 1 and sh[0].collision_layer != 0 and b.on_talk_or_look() and b.ballad == 1, "back: hotspot on, talk/look sings")
	b.stop_ballad()
	# song 3: not by day
	var mp: Vector3 = b.moon_spot.get_meta("pos")
	pl.global_position = mp + Vector3(0, 0.5, 1); await _frames(3)
	ok(b.ballad == 0 and not b.pale_child.visible, "no Moonbath by day")
	m.day_night.set("period", "dark"); await _frames(3)
	ok(b.ballad == 3 and b.pale_child.visible, "night under the last lantern: ballad 3 + Pale Child")
	ok(b.has_flag("journal_sirena_song_3"), "song 3 journal flag")
	pl.global_position = mp + Vector3(0, 0.5, 30); await _frames(3)
	ok(b.ballad == 0 and b.moonbath_ready() == false, "walk away stops; Moonbath is one-time")
	pl.global_position = mp + Vector3(0, 0.5, 1); await _frames(3)
	ok(b.ballad != 3, "Moonbath does not repeat")
	m.dialogue.flags.clear()                        # (persist is off, so the saved flags were never touched)
	b.start_ballad(1); w.queue_free(); await _frames(2)
	ok(ha == null or ha.get_sirena_ballad_index() == 0, "scene change stops the ballad")
	print("RESULT: %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	quit(fails)
