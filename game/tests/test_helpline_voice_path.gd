extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_helpline_voice_path.gd -- --audio_headless=true
## QA 17 Oct: every pirate line the helpline can speak goes call_line -> HarbourAudio -> a Voice-bus player with the
## right clip (voice B, b83f427), loaded without errors, at its full length.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 20: await process_frame
	w.main.dialogue.persist = false; w.main.dialogue.flags.clear()
	GHJournal.reset()
	GHNpcHooks.attach(w)
	for i in 10: await process_frame
	var ha := root.get_node("HarbourAudio")
	var h := w.main.get_node("BoothHelpline") as GHBoothHelpline
	if not ha._helpline_hooked: ha._hook_helpline_audio()
	ok(h.call_line.get_connections().size() > 0, "call_line is connected to HarbourAudio")
	# every pirate id the data can produce
	var ids := ["helpline_pickup", "helpline_caller_cutin", "helpline_all_done"]
	for row in GHBoothHelpline.hints():
		if not row.has("status"): ids.append(String(row.id))   # PLACEHOLDER rows (lookout key / errand) aren't voiced yet
	ok(ids.size() == 11, "11 voiced pirate ids in helpline_lines.json (%d)" % ids.size())
	for id in ids:
		var path := "res://audio/voice/helpline/%s.ogg" % id
		h.call_line.emit(id, "pirate")
		await process_frame
		var p: AudioStreamPlayer = ha._call_voice
		var st: AudioStream = p.stream if p else null
		var good := st != null and st.resource_path == path and p.playing and p.bus == "Voice" and st.get_length() > 3.0
		ok(good, "%s plays on %s (%.2f s)" % [id, p.bus if p else "-", st.get_length() if st else 0.0])
		p.stop()
	# the real answer flow emits ids that all resolve
	h.ring("pier")
	var r := h.answer("pier")
	var missing := []
	for id in r.ids:
		if not ResourceLoader.exists("res://audio/voice/helpline/%s.ogg" % id): missing.append(id)
	ok(r.answered and missing.is_empty(), "a live answer's ids all have clips %s" % [r.ids])
	# the call waits for the clip before the next line / hang-up (no cut-off voice)
	var rs := GDScript.new(); rs.source_code = "extends Node\nvar world\n"; rs.reload()
	var room := Node.new(); room.set_script(rs); room.set("world", w); root.add_child(room)
	var C_ := root.get_node_or_null("C"); var cpl = C_.get("player") if C_ else null
	if C_: C_.set("player", null)      # no Popochiu room in this harness: skip speech bubbles
	w.main.dialogue.set_flag("lookout_unlocked")   # no Plume story call: a plain pirate hint call
	GHJournal.reset()
	h.ring("pier")
	var ended := [-1.0]
	var t0 := Time.get_ticks_msec()
	h.call_ended.connect(func(_b, _c): ended[0] = (Time.get_ticks_msec() - t0) / 1000.0)
	var done := [false]
	var f := func():
		await GHNpcHooks.handle(room, h.booths.pier.hook, NineVerbCommands.Commands.USE)
		done[0] = true
	f.call()
	while not done[0] and Time.get_ticks_msec() - t0 < 45000:
		await process_frame
	ok(ended[0] >= 7.78 + 11.38, "hang-up only after both voiced lines finish (pickup 7.8 s + crate code 11.4 s; hung up at %.1f s)" % ended[0])
	if C_: C_.set("player", cpl)
	w.main.dialogue.flags.clear()
	print("RESULT: %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	quit(fails)
