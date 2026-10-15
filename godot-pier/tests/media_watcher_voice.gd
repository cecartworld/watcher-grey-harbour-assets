extends SceneTree
## Media, not a test (tests/ is not exported): about a minute of the revenant meeting the Watcher with his recorded
## voice, for docs/v6/watcher-voice-demo.mp4. Every line plays to the end: the script only clicks once the line's
## clip has finished and its buttons are up (no timers, no skips), so text, voice and choices stay in step.
##   xvfb-run godot --path . --rendering-driver opengl3 --resolution 1280x720 --fixed-fps 30 \
##     --write-movie /tmp/demo.avi -s res://tests/media_watcher_voice.gd -- --dialogue_persist=0 --shot=PATH.png
## Scene 1, first meeting: walk up, w_intro_001, step back. Scene 2, a return visit: the twilight greeting, fog
## (w_fog_001, then "Why is it so cold?"), "Ask something else." (a hub line), PSY-CORP (w_psy_001), step back,
## then an idle bark. Prints a timeline ([media] lines, game seconds from t0 and movie frames).

const FPS := 30.0
var main: Node
var r: Node
var ui: Node
var f0 := 0
var shot_path := ""
var shot_taken := false
var pins := {}                                  # --pin=branch:line,... (pin a random branch for this take only)


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shot="):
			shot_path = a.trim_prefix("--shot=")
		elif a.begins_with("--pin="):
			for kv in a.trim_prefix("--pin=").split(","):
				var p := kv.split(":")
				if p.size() == 2:
					pins[p[0]] = p[1]
	_run.call_deferred()


func _now() -> float:
	return (Engine.get_process_frames() - f0) / FPS


func _log(s: String) -> void:
	print("[media %6.2fs f%04d] %s" % [_now(), Engine.get_process_frames(), s])


func _wait(sec: float) -> void:
	await create_timer(sec).timeout


## Wait until the current line has finished playing and its buttons are up.
func _line_done(max_sec := 30.0) -> void:
	var t := _now()
	while (r.is_speaking() or not r.awaiting_choice()) and _now() - t < max_sec:
		await process_frame
	_log("line %s done (clip finished, buttons up)" % r.current_id)


func _click(text: String) -> void:
	var texts: Array = r.offered_texts()
	var i := texts.find(text)
	if i < 0:
		_log("choice '%s' not offered (%s)" % [text, str(texts)])
		i = 0
	_log("click '%s'" % texts[i])
	(ui.choice_box.get_child(i) as Button).pressed.emit()
	await process_frame


func _run() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	r = main.get_node("DialogueRunner")
	ui = main.get_node("DialogueUI")
	r.persist = false
	r.flags = {}
	r.barks_enabled = false
	for b in pins:                              # in-memory only: the branch offers just the pinned line this take
		var n: Dictionary = r.nodes.get(b, {})
		var keep: Array = n.get("branches", []).filter(func(e): return str(e.get("next", "")) == pins[b])
		if keep.is_empty():
			print("[media] pin %s:%s not found" % [b, pins[b]])
		else:
			n["branches"] = keep
			print("[media] pinned %s -> %s" % [b, pins[b]])
	r.line_shown.connect(func(id, _t): _log("line %s starts (voice %s, %.2f s)" % [id, r.speaking_id(),
		r._voice3d.stream.get_length() if r.speaking_id() != "" else 0.0]))
	main.day_night.set_period("twilight", true)
	var player: Node3D = main.get_node("Player")
	var watcher: Node3D = main.get_node("Watcher")
	await _wait(0.5)                            # main places the player at its spawn first
	var wp := watcher.global_position
	player.global_position = Vector3(wp.x + 0.35, 0.05, wp.z + 5.6)
	player.reset_physics_interpolation()
	await _wait(0.6)
	f0 = Engine.get_process_frames()
	print("[media] t0 at frame %d" % f0)
	_log("scene 1: first meeting - walk up")
	await main._walk_until_z(wp.z + 2.0)        # stops at the talk zone (near_watcher)
	await _wait(0.4)
	_log("speak (E)")
	main._open_dialogue()
	await _line_done()                          # w_intro_001
	await _wait(0.6)
	_log("Step back")
	ui.close_button.pressed.emit()
	await _wait(0.9)
	r.set_flag("met_watcher")                   # scene 2: a later, return visit
	_log("scene 2: a return visit - speak (E)")
	main._open_dialogue()                       # twilight greeting, then the topic menu
	await _line_done()
	await _wait(0.5)
	await _click("Tell me about the fog.")
	await _line_done()
	await _wait(0.5)
	await _click("Why is it so cold?")
	await _line_done()
	await _wait(0.5)
	await _click("Ask something else.")
	await _line_done()
	await _wait(0.5)
	await _click("I have other questions.")
	await _wait(0.6)
	await _click("PSY-CORP.")
	while shot_path != "" and r.voice_position() < 7.5 and r.is_speaking():
		await process_frame
	if shot_path != "":
		root.get_viewport().get_texture().get_image().save_png(shot_path)
		_log("screenshot %s" % shot_path)
	await _line_done()
	await _wait(0.7)
	_log("Step back")
	ui.close_button.pressed.emit()
	await _wait(1.6)
	r.bark_gap_sec = 1.0                        # the demo is short: let the bark come ~2 s after the box closes
	r._last_bark_ms = -1000000                  # (the gate counts real ms; the movie writer runs off the clock)
	r._voice_end_ms = -1000000
	r.barks_enabled = true
	var b: String = r.bark("idle")
	_log("bark %s" % b)
	await process_frame
	while r.is_speaking():
		await process_frame
	_log("bark done")
	await _wait(1.0)
	_log("end")
	quit(0)
