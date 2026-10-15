extends Node
## Voice test harness (added by WatcherVoice when the game runs with `-- --voice_demo`).
## Starts the visitor a few steps from the Watcher, walks into the talk zone, opens the dialogue,
## asks two questions and waits for each spoken reply to finish (unlike main.gd's --autopilot,
## which only waits for the text). Prints "[voice_demo]" lines with latencies, then quits.
## Options: --q1=... --q2=... --start_z=-36 --stay

var _args := {}


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		_args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	_run.call_deferred()


func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout


func _run() -> void:
	while get_tree().current_scene == null:
		await get_tree().process_frame
	var main := get_tree().current_scene
	var voice := get_node("/root/WatcherVoice")
	var player: Node3D = main.get_node("Player")
	var ui: Node = main.get_node("DialogueUI")
	await _wait(0.5)
	player.global_position = Vector3(0, 0.05, float(_args.get("start_z", "-35.5")))
	await _wait(2.5)
	print("[voice_demo] walking to the Watcher")
	player.movement_speed = 2.6
	player.autopilot_input = Vector2(0, -1)
	var t0 := Time.get_ticks_msec()
	while not main.near_watcher and Time.get_ticks_msec() - t0 < 30000:
		await get_tree().physics_frame
	player.autopilot_input = Vector2.ZERO
	await _wait(1.5)
	main._open_dialogue()
	await _wait(4.0)
	for q in [_args.get("q1", "Who are you waiting for out here?"), _args.get("q2", "What does the crate mean, return when ready?")]:
		ui.input.text = q
		await _wait(0.8)
		var asked := Time.get_ticks_msec()
		ui._on_submit(q)
		var res: Array = await voice.line_finished
		print("[voice_demo] reply voiced=%s total_ms=%d tts_first_audio_ms=%d text=%s" % [res[1], Time.get_ticks_msec() - asked, voice.last_latency_ms, res[0]])
		await _wait(2.5)
	await _wait(1.5)
	ui.close()
	await _wait(2.0)
	print("[voice_demo] done")
	if not _args.has("stay"):
		get_tree().quit()
