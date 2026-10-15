extends SceneTree
## In-game check of the Watcher's preset dialogue in the real scenes/main.tscn (DialogueUI, DayNight, WatcherVoice):
##  1. first meeting: E-open -> w_intro_001 with 3 buttons -> Who are you? -> Continue -> Am I one of your ghosts?
##     -> Continue -> w_intro_009 (sets met_watcher) -> I will walk the town -> w_intro_012 -> Step back closes the box.
##     Each line fires Main.reply_ready(text) once with the node's text; WatcherVoice gets its voice_enabled back.
##  2. a return visit after dark greets with a dark greeting and the 7-button menu; menu 2 -> PSY-CORP -> Farewell.
##  3. walking up to the Grey Harbour Arcade (quay) sets met_salvoltar (Salvoltar is only in the Arcade, CEC 2 Oct 2026),
##     and the next greeting is w_greet_arcade; then the Market pier in front of the witches' charm booth sets
##     visited_market + visited_charms, and the next greeting is w_greet_charms.
##  4. a line with a voice file plays it (and ducks the music) without asking the TTS server.
##  5. Cornelius' recordings (CEC 7 Oct 2026): each line plays its own <id>.ogg from the Watcher's head on the Voice
##     bus, the text types out over the clip, advance completes the text then skips the audio then takes Continue,
##     a choice cuts the line, w_market_010 plays at the normal level (re-mastered, no trim), barks are voiced but wait for quiet, a missing file
##     falls back to text only and is logged once.
##  6. (demo review, 7 Oct) the text follows the clip's own clock phrase by phrase (in a pause it shows exactly the
##     phrases said so far), a cut line fades on its own player and is silent within 0.15 s while the next line
##     plays, the hub never says the same line twice running, and the duck goes through HarbourAudio's public API.
##  7. (8 Oct) exactly one "Voice" bus (HarbourAudio's: low cut + limiter, nothing doubled), and a voiced line ducks
##     once, through duck_for_dialogue only (the runner no longer raises WatcherVoice.speaking_changed as well).
##  8. (8 Oct, demo review) the box text stays inside the dark panel: at 1280x720 and the phone / tablet layouts
##     (canvas_items + expand: 1560x720 landscape phone, 1280x2773 portrait phone, 1280x960 tablet) the longest line
##     with the longest question, typed out step by step, fits its fixed text area (nothing scrolls, no half-cut
##     line), the text area sits inside the panel and the panel on screen, also with 7 choice rows; every Watcher
##     line fits a page; an over-long reply (LLM debug) pages cleanly at phrase ends, each page fitting.
## Uses its own flags (nothing is saved to user://).
##   godot --headless --path . -s res://tests/test_dialogue_ingame.gd

var ok := true
var replies: Array[String] = []
var main: Node
var r: Node
var ui: Node
var voiced := {}                     # line id -> the id playing when its line_shown fired
var _bus_count_at_start := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(label: String, cond: bool, detail := "") -> void:
	print("%-64s %s%s" % [label, "ok" if cond else "FAIL", "" if cond or detail == "" else "  (" + detail + ")"])
	ok = ok and cond


func _frames(n: int) -> void:
	for i in n:
		await process_frame


## Wait for the current line's buttons, up to `sec` seconds. `tap`: complete the text at once the way a player's
## tap does (the voice keeps playing until the next press cuts it), else let it type out with the clip.
func _await_buttons(sec := 15.0, tap := true) -> bool:
	await process_frame
	if tap and ui.is_typing():
		ui.advance()
	var t0 := Time.get_ticks_msec()
	while not r.awaiting_choice() and Time.get_ticks_msec() - t0 < sec * 1000.0:
		await process_frame
	await process_frame
	return r.awaiting_choice()


func _uniq(a: Array) -> int:
	var d := {}
	for x in a:
		d[x] = true
	return d.size()


func _touch(down: bool) -> InputEventScreenTouch:
	var e := InputEventScreenTouch.new()
	e.pressed = down
	e.position = Vector2(640, 600)
	return e


func _mouse(down: bool) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	e.position = Vector2(640, 600)
	return e


func _press(i: int) -> void:
	# press the real button, the way a mouse / touch / gamepad would
	var b: Button = ui.choice_box.get_child(i)
	b.pressed.emit()
	await _frames(2)


func _run() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await _frames(3)
	r = main.get_node("DialogueRunner")
	ui = main.get_node("DialogueUI")
	_bus_count_at_start = AudioServer.bus_count
	r.persist = false
	r.flags = {}
	r.barks_enabled = false
	var wv := root.get_node_or_null("WatcherVoice")
	var wv_was: bool = wv.voice_enabled if wv else false
	main.reply_ready.connect(func(t): replies.append(t))
	r.line_shown.connect(func(id, _t): voiced[id] = r.speaking_id())
	_check("preset mode by default ([dialogue] llm_debug=false)", r.preset_mode() and not r.llm_debug)
	_check("watcher.json loaded in game (%d nodes)" % r.nodes.size(), r.nodes.size() > 100)
	main.day_night.set_period("twilight", true)

	# ---- 1. first meeting
	main._open_dialogue()
	await _frames(2)
	_check("dialogue box open, text field hidden", ui.is_open and ui.panel.visible and not ui.input.visible)
	_check("first line is w_intro_001", r.current_id == "w_intro_001")
	var watcher: Node3D = main.get_node("Watcher")
	var v3: AudioStreamPlayer3D = r._voice3d
	_check("w_intro_001 plays w_intro_001.ogg from the Watcher's head on the Voice bus",
		r.speaking_id() == "w_intro_001" and v3.get_parent() == watcher and v3.bus == "Voice"
		and AudioServer.get_bus_index("Voice") >= 0 and v3.stream.resource_path.ends_with("/w_intro_001.ogg"),
		"%s %s %s" % [r.speaking_id(), v3.bus, v3.stream.resource_path if v3.stream else "-"])
	_check("  positional: at the head, close and gentle (max_db 0, unit_size %.0f)" % v3.unit_size,
		v3.global_position.distance_to(watcher.get_head_position()) < 0.05 and v3.max_db <= 0.0 and v3.unit_size >= 4.0)
	var clip: float = v3.stream.get_length()
	var txt: String = r.last_text
	_check("  text follows the clip's speech spans (%d phrases / %d spans)" % [ui._ends.size(), ui._spans.size()],
		ui._spans.size() == 5 and ui._ends.size() == 5 and ui.voice_clock.is_valid())
	var t_line := Time.get_ticks_msec()
	# in the pause after "Another revenant," the box shows exactly that phrase (AUDIT 2 re-pace, 8 Oct: the pause
	# now runs 1.48-1.91 s; was 1.27-1.67 s)
	var tw0 := Time.get_ticks_msec()
	while r.voice_position() < 1.62 and Time.get_ticks_msec() - tw0 < 4000:
		await process_frame
	await process_frame
	var pos: float = r.voice_position()
	_check("  in the first pause (clip at %.2f s) the box shows just 'Another revenant,'" % pos,
		pos > 1.5 and pos < 1.9 and ui.log_label.text.ends_with("[i]Another revenant,[/i]"), ui.log_label.text.right(60))
	while r.voice_position() < 2.30 and Time.get_ticks_msec() - tw0 < 6000:
		await process_frame
	await process_frame
	var shown: String = ui.log_label.text
	_check("  mid-phrase at %.2f s: partway into 'come up out of the fog.'" % r.voice_position(),
		shown.contains("Another revenant, come") and not shown.contains("fog."), shown.right(60))
	_check("  still typing and speaking (no buttons yet)", ui.is_typing() and r.is_speaking() and not r.awaiting_choice())
	_check("3 choice buttons once the text has typed out", await _await_buttons(clip + 5.0, false) and ui.choice_count() == 3, str(r.offered_texts()))
	var el := (Time.get_ticks_msec() - t_line) / 1000.0
	_check("  buttons came with the end of the speech (%.1f s of a %.1f s clip)" % [el, clip], el >= clip - 0.8 and el <= clip + 0.6)
	await _press(0)                       # Who are you?
	_check("  -> w_intro_002, its own clip playing (one line at a time)", r.current_id == "w_intro_002" and r.speaking_id() == "w_intro_002", r.speaking_id())
	# advance: 1st completes the text, 2nd skips the audio, 3rd takes Continue
	await _frames(3)
	ui.advance()
	await _frames(2)
	_check("advance 1: text complete, voice still playing", not ui.is_typing() and r.is_speaking())
	ui.advance()
	await _frames(2)
	_check("advance 2: audio skipped, same line", not r.is_speaking() and r.current_id == "w_intro_002")
	_check("  buttons up: Continue", await _await_buttons() and r.offered_texts() == ["Continue."], str(r.offered_texts()))
	ui.advance()
	await _frames(2)
	_check("advance 3: Continue -> w_intro_003, voiced", r.current_id == "w_intro_003" and r.speaking_id() == "w_intro_003", r.current_id)
	# a choice cuts the line that is still playing
	_check("  buttons up (text tapped through, voice still on)", await _await_buttons() and r.speaking_id() == "w_intro_003")
	var cut_player: AudioStreamPlayer3D = r._voice3d
	await _press(0)                       # Am I one of your ghosts?
	_check("a choice cuts w_intro_003: only w_intro_004 plays", r.current_id == "w_intro_004" and r.speaking_id() == "w_intro_004", r.speaking_id())
	_check("  the cut line fades on its own player (not chopped), the new one on the other",
		r._voice3d != cut_player and cut_player.playing and cut_player.volume_db < r.voice_volume_db and r._voice3d.playing, "%.1f dB" % cut_player.volume_db)
	await create_timer(0.15).timeout
	_check("  ...and is silent within 0.15 s; w_intro_004 plays on", not cut_player.playing and not r.fading() and r.speaking_id() == "w_intro_004")
	var path := [[0, "w_intro_009"], [1, "w_intro_012"]]
	_check("  buttons up: %s" % str(r.offered_texts()), await _await_buttons())
	for step in path:
		await _press(step[0])
		_check("  -> %s" % step[1], r.current_id == step[1], r.current_id)
		_check("  buttons up: %s" % str(r.offered_texts()), await _await_buttons())
	_check("met_watcher set by w_intro_009", r.flags.get("met_watcher", false))
	await _press(0)                       # Step back.
	_check("Step back closes the box and ends the chain", not ui.is_open and not r.active)
	var want: Array[String] = []
	for id in r.history:
		want.append(str(r.nodes[id]["text"]))
	_check("reply_ready fired once per line with the node text (%d)" % replies.size(), replies == want)
	_check("chain: %s" % ",".join(r.history), r.history == ["w_intro_001", "w_intro_002", "w_intro_003", "w_intro_004", "w_intro_009", "w_intro_012"])
	_check("WatcherVoice.voice_enabled restored (%s)" % wv_was, wv == null or wv.voice_enabled == wv_was)
	var unvoiced := []
	for id in r.history:
		if voiced.get(id, "") != id:
			unvoiced.append(id)
	_check("every line in the chain played its own clip", unvoiced.is_empty(), ",".join(unvoiced))
	_check("box closed: nothing playing, no TTS request", not r.is_speaking() and (wv == null or not wv._waiting))

	# ---- 2. return visit after dark
	replies.clear()
	main.day_night.set_period("dark", true)
	main._open_dialogue()
	await _frames(2)
	_check("dark greeting on return (%s)" % r.current_id, r.current_id.begins_with("w_greet_dark_"))
	_check("menu 1: 7 buttons", await _await_buttons() and ui.choice_count() == 7, str(r.offered_texts()))
	await _press(5)                       # I have other questions.
	_check("menu 2: 6 buttons", await _await_buttons() and ui.choice_count() == 6, str(r.offered_texts()))
	await _press(3)                       # PSY-CORP.
	_check("PSY-CORP opener w_psy_001", r.current_id == "w_psy_001")
	await _await_buttons()
	await _press(0)                       # What happened to your eyes?
	_check("  -> w_psy_007", r.current_id == "w_psy_007")
	await _await_buttons()
	var texts: Array = r.offered_texts()
	await _press(texts.find("Farewell."))
	_check("farewell after dark is dark-eligible (%s)" % r.current_id, r.current_id in ["w_bye_001", "w_bye_002", "w_bye_003", "w_bye_006"])
	await _await_buttons()
	await _press(0)
	_check("closed after farewell", not ui.is_open)
	_check("player choices logged in the box", ui._log_bbcode.contains("What happened to your eyes?"))

	# ---- 3. visit flags from walking about
	var player: Node3D = main.get_node("Player")
	var home := player.global_position
	player.global_position = Vector3(-13.9, 0.2, 24.0)  # quay, in front of the Grey Harbour Arcade (ex-TAVERN sign)
	await create_timer(1.2).timeout
	_check("met_salvoltar set at the Arcade (not the Market)", r.flags.get("met_salvoltar", false) and not r.flags.get("visited_market", false) and not r.flags.get("visited_tavern", false), str(r.flags.keys()))
	player.global_position = home
	main.day_night.set_period("noon", true)
	main._open_dialogue()
	await _frames(2)
	_check("next greeting is w_greet_arcade", r.current_id == "w_greet_arcade", r.current_id)
	await _await_buttons()
	ui.close()
	await _frames(2)
	_check("greeted_salvoltar set (no repeat next time)", r.flags.get("greeted_salvoltar", false))
	main._open_dialogue()
	await _frames(2)
	_check("then a plain noon greeting (%s)" % r.current_id, r.current_id.begins_with("w_greet_noon_"))
	ui.close()
	await _frames(2)
	player.global_position = Vector3(7.6, 0.2, 7.0)    # Market pier aisle, in front of PIER WITCHES' CHARMS
	await create_timer(1.2).timeout
	_check("visited_market + visited_charms set on the Market pier", r.flags.get("visited_market", false) and r.flags.get("visited_charms", false), str(r.flags.keys()))
	player.global_position = home
	main._open_dialogue()
	await _frames(2)
	_check("next greeting is w_greet_charms", r.current_id == "w_greet_charms", r.current_id)
	await _await_buttons()
	ui.close()
	await _frames(2)
	_check("greeted_charms + greeted_market set", r.flags.get("greeted_charms", false) and r.flags.get("greeted_market", false))
	_check("no 'The Watcher:' prefix in the box body (header names him)", not ui._log_bbcode.contains("The Watcher:"))

	# ---- 4. a voice file plays (borrow an imported ogg) and ducks the music, without a TTS request
	var ha: Node = root.get_node_or_null("HarbourAudio")
	main._open_dialogue()
	await _frames(2)
	await _await_buttons()
	await _press(0)                       # Who are you? (any line), then back to the hub prompt
	r.stop_voice()
	r._show("w_hub_001")
	await _frames(2)
	_check("voice file plays from the Watcher's head", r.speaking_id() == "w_hub_001" and r._voice3d.get_parent() == main.get_node("Watcher"))
	_check("no TTS request for a voiced line", wv == null or not wv._waiting)
	_check("music + ambience ducked through HarbourAudio.duck_for_dialogue", ha == null or not ha.has_method("duck_for_dialogue") or ha.ducked)
	# ---- 7. one Voice bus, effects not doubled; one duck path
	var nvoice := 0
	for b in AudioServer.bus_count:
		if AudioServer.get_bus_name(b) == "Voice":
			nvoice += 1
	var vb := AudioServer.get_bus_index("Voice")
	var fx := []
	for e in AudioServer.get_bus_effect_count(vb):
		fx.append(AudioServer.get_bus_effect(vb, e).get_class())
	_check("exactly one 'Voice' bus, with one low cut + one limiter (%s)" % ",".join(fx), nvoice == 1
		and fx.size() == 2 and fx.count("AudioEffectHighPassFilter") == 1 and fx.count("AudioEffectHardLimiter") == 1)
	_check("  the runner's ensure_voice_bus() hands back the same bus and adds nothing", r.ensure_voice_bus() == vb
		and AudioServer.get_bus_effect_count(vb) == 2 and AudioServer.bus_count == _bus_count_at_start)
	var raised := [0]
	var cb := func(_on): raised[0] += 1
	if wv and wv.has_signal("speaking_changed"):
		wv.speaking_changed.connect(cb)
	r.stop_voice()
	await _frames(2)
	r._show("w_hub_003")
	await _frames(2)
	r.stop_voice()
	await _frames(2)
	if wv and wv.has_signal("speaking_changed"):
		wv.speaking_changed.disconnect(cb)
	_check("a voiced line ducks through duck_for_dialogue only (WatcherVoice.speaking_changed raised %d times)" % raised[0],
		raised[0] == 0)
	ui.close()
	await _frames(2)
	_check("closing stops the voice and releases the duck", not r.is_speaking() and (ha == null or not ha.ducked))

	# ---- 6. the hub never repeats itself twice running (the demo said "What else, little ghost?" twice in a row)
	var hub_seq: Array = []
	for i in 40:
		hub_seq.append(r.resolve("w_hub"))
	var rep := 0
	for i in range(1, hub_seq.size()):
		if hub_seq[i] == hub_seq[i - 1]:
			rep += 1
	_check("hub line never repeats back to back (40 picks, %d kinds)" % _uniq(hub_seq), rep == 0 and _uniq(hub_seq) >= 4, str(hub_seq))

	# ---- 5. trims, missing files, barks
	main._open_dialogue()
	await _frames(2)
	r._show("w_market_010")
	await _frames(2)
	_check("w_market_010 plays at the normal level (re-mastered to -1.78 dBTP, no in-game trim)", r.speaking_id() == "w_market_010"
		and is_equal_approx(r._voice3d.volume_db, r.voice_volume_db), "%.2f dB" % r._voice3d.volume_db)
	r._show("w_hub_001")
	await _frames(2)
	_check("  the next line is back at the normal level", is_equal_approx(r._voice3d.volume_db, r.voice_volume_db))
	r.nodes["w_hub_002"]["voice"] = "res://audio/voice/watcher/does_not_exist.ogg"
	r._show("w_hub_002")
	await _frames(2)
	_check("missing file: text only, nothing playing, default typing speed", r.current_id == "w_hub_002" and not r.is_speaking() and is_equal_approx(ui._type_cps, 38.0))
	r._show("w_hub_002")
	await _frames(2)
	_check("  logged once", r._missing_logged.size() == 1 and r._missing_logged.has("w_hub_002"))
	r.nodes["w_hub_002"]["voice"] = "res://audio/voice/watcher/w_hub_002.ogg"
	_check("no bark during a conversation", r.bark("idle") == "")
	ui.close()
	await _frames(2)
	r._voice_end_ms = -1000000
	r._last_bark_ms = -1000000
	var bid: String = r.bark("approach")
	await _frames(2)
	_check("a bark plays its own clip from the head (%s)" % bid, bid != "" and r.speaking_id() == bid and r._voice3d.bus == "Voice"
		and ui.bark_label.visible and ui._bark_t > r._voice3d.stream.get_length())
	_check("  no bark over a bark", r.bark("idle") == "")
	r.stop_voice()
	_check("  nor straight after one (gap %.0f s, interval %.0f s)" % [r.bark_gap_sec, r.bark_min_interval_sec], r.bark("idle") == "")
	r._voice_end_ms = -1000000
	_check("  nor within the bark interval", r.bark("idle") == "")
	r._last_bark_ms = -1000000
	var bid2: String = r.bark("idle")
	await _frames(2)
	_check("  quiet long enough: the next bark plays (%s)" % bid2, bid2 != "" and r.speaking_id() == bid2)
	main._open_dialogue()
	await _frames(2)
	_check("opening the box cuts the bark; the greeting plays", r.speaking_id() == r.current_id and r.current_id != bid2, "%s / %s" % [r.speaking_id(), r.current_id])
	# touch: tap the text twice (each tap as a touch plus its emulated mouse press), then the prompt opens the box
	await _frames(3)
	for ev in [_touch(true), _mouse(true)]:
		ui._on_panel_input(ev)
	await _frames(2)
	_check("touch tap 1 (touch + emulated mouse = one step): text complete, voice on", not ui.is_typing() and r.is_speaking())
	await create_timer(0.2).timeout
	ui._on_panel_input(_touch(true))
	await _frames(2)
	_check("touch tap 2: audio skipped", not r.is_speaking())
	ui.close()
	await _frames(2)
	main.near_watcher = true
	ui.show_prompt(true)
	ui._on_prompt_input(_touch(true))
	ui._on_prompt_input(_touch(false))
	await _frames(3)
	_check("tapping the prompt opens the box (touch speak)", ui.is_open and r.active)
	ui.close_button.pressed.emit()
	await _frames(2)
	_check("the Step back button closes it mid-line", not ui.is_open and not r.active and not r.is_speaking())
	await _layout_checks()
	print("RESULT: %s" % ("PASS" if ok else "FAIL"))
	quit(0 if ok else 1)


func _inside(inner: Rect2, outer: Rect2) -> bool:
	return inner.position.x >= outer.position.x - 0.5 and inner.position.y >= outer.position.y - 0.5 \
		and inner.end.x <= outer.end.x + 0.5 and inner.end.y <= outer.end.y + 0.5


## 8. the text never leaves the box
func _layout_checks() -> void:
	r.stop_voice()
	var longest := ""
	var longest_q := ""
	var all_lines := []
	for id in r.nodes:
		var nd: Dictionary = r.nodes[id]
		if str(nd.get("speaker", "")) == "watcher" and nd.has("text"):
			all_lines.append(str(nd["text"]))
			if str(nd["text"]).length() > longest.length():
				longest = str(nd["text"])
		for c in nd.get("choices", []):
			if str(c.get("text", "")).length() > longest_q.length():
				longest_q = str(c["text"])
	var uroot: Control = ui.get_child(0)
	for vs in [Vector2(1280, 720), Vector2(1560, 720), Vector2(1280, 2773), Vector2(1280, 960)]:
		uroot.set_anchors_preset(Control.PRESET_TOP_LEFT)
		uroot.position = Vector2.ZERO
		uroot.size = vs
		ui.open("", true)
		await _frames(3)
		ui.add_player_line(longest_q)
		ui._voiced = false
		ui._start_typing(longest)
		var bad := []
		var pages := {}
		for n in range(0, longest.length() + 1, 3):
			ui._page_shown = n
			ui._render_page()
			var m: Array = ui.page_metrics()
			pages[ui._page_starts.size()] = true
			if float(m[1]) > (m[0] as Rect2).size.y + 0.5 or not _inside(m[0], m[2]):
				bad.append("%d: content %.0f px in a %.0f px area, area %s, panel %s" % [n, m[1], (m[0] as Rect2).size.y, m[0], m[2]])
		ui._flush_typing()
		await _frames(1)
		var m2: Array = ui.page_metrics()
		_check("%dx%d: the longest line (%d chars) + its question type out inside the panel (%d page(s), no scrolling)" % [
			vs.x, vs.y, longest.length(), ui._page_starts.size()], bad.is_empty() and not ui.log_label.scroll_active
			and float(m2[1]) <= (m2[0] as Rect2).size.y + 0.5 and _inside(m2[0], m2[2]), str(bad.slice(0, 3)))
		ui.show_choices(["Who are you?", "What am I?", "Tell me about the fog.", "What is out there in the water?",
			"Tell me about the town and its people.", "I have other questions.", "Farewell."])
		await _frames(3)
		var m3: Array = ui.page_metrics()
		_check("  with 7 choices the text area keeps its height, inside the panel, the panel on screen (top %.0f)" % (m3[2] as Rect2).position.y,
			is_equal_approx((m3[0] as Rect2).size.y, (m2[0] as Rect2).size.y) and _inside(m3[0], m3[2])
			and _inside(m3[2], Rect2(Vector2.ZERO, vs)) and float(m3[1]) <= (m3[0] as Rect2).size.y + 0.5)
		ui.close()
	# every Watcher line on one page at 1280x720 (with the longest question above it, or on its own)
	uroot.size = Vector2(1280, 720)
	ui.open("", true)
	await _frames(3)
	var multi := []
	var overflow := []
	for t in all_lines:
		ui.add_player_line(longest_q)
		ui._start_typing(t)
		ui._flush_typing()
		var m4: Array = ui.page_metrics()
		if ui._page_starts.size() > 1:
			multi.append(t.left(30))
		if float(m4[1]) > (m4[0] as Rect2).size.y + 0.5:
			overflow.append(t.left(30))
	_check("1280x720: all %d Watcher lines fit the box on one page (%d need paging, %d overflow)" % [all_lines.size(), multi.size(), overflow.size()],
		multi.is_empty() and overflow.is_empty(), str(multi + overflow))
	# an over-long reply (the LLM debug mode has no length limit) pages at phrase ends, every page fitting
	var long := ""
	for i in 12:
		long += "The tide keeps its own ledger, little ghost, and every line of it is written in salt and fog. "
	long = long.strip_edges()
	ui.add_player_line("Tell me everything.")
	ui._voiced = false
	ui._start_typing(long)
	var starts: Array = ui._page_starts.duplicate()
	var pbad := []
	var covered := ""
	for k in starts.size():
		var a := int(starts[k])
		var b := int(starts[k + 1]) if k + 1 < starts.size() else long.length()
		ui._page_shown = b
		ui._render_page()
		var m5: Array = ui.page_metrics()
		if float(m5[1]) > (m5[0] as Rect2).size.y + 0.5 or not _inside(m5[0], m5[2]):
			pbad.append(k)
		if k > 0 and not (long[a - 1] in ",.;:?!" or long[a - 1] == " "):
			pbad.append("cut %d" % a)
		covered += long.substr(a, b - a)
	ui._flush_typing()
	_check("an over-long reply (%d chars) pages cleanly: %d pages, each fits, breaks at phrase ends, nothing lost" % [long.length(), starts.size()],
		starts.size() > 1 and pbad.is_empty() and covered == long, str(pbad))
	ui.close()
	uroot.set_anchors_preset(Control.PRESET_FULL_RECT)
	uroot.offset_left = 0
	uroot.offset_top = 0
	uroot.offset_right = 0
	uroot.offset_bottom = 0
