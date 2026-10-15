extends SceneTree
## Media, not a test (tests/ is not exported): the harbour tour's three walk-ins (scripts/main.gd _tour_walk_in) for
## docs/v6/harbour_tour_walkins.mp4. Walk up the plaza into the Tavern (twilight: the seven regulars at their tables),
## a few steps in, back out; the quay Times at noon (press run, press hall camera); the Arcade (up the aisle,
## Salvoltar tells a fortune). The door fades are the game's own (interior_door.gd FADE 0.35 s each way).
## `--mobile`: the touch wording phones get (the door hint is "Tap the door" everywhere already). Record portrait:
##   xvfb-run -s "-screen 0 720x1280x24" godot --path . --rendering-driver opengl3 --resolution 720x1280 --fixed-fps 30 \
##     --write-movie OUT.avi -s res://tests/media_tour_walkins.gd -- --mobile --dialogue_persist=0 --flyer=0 --whale_in=9999

const FPS := 30.0
var main: Node
var f0 := 0


func _initialize() -> void:
	_run.call_deferred()


func _log(s: String) -> void:
	print("[walkins %6.2fs f%04d] %s" % [(Engine.get_process_frames() - f0) / FPS, Engine.get_process_frames(), s])


func _run() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var mobile := OS.get_cmdline_user_args().has("--mobile")
	var ui: Node = main.get_node("DialogueUI")
	if mobile:
		ui.touch = true
		ui.prompt_label.text = "Tap to speak with the Watcher"
	main.bureau.lunch_in = 9999.0
	main.day_night.set_period("twilight", true)
	await main._wait(0.8)
	f0 = Engine.get_process_frames()
	print("[walkins] t0 at frame %d (mobile %s, door fade %.2f s)" % [f0, mobile, main.interior_door.FADE])
	_log("Tavern: walk in from the plaza")
	await main._tour_walk_in(main.interior_door, Vector3(-0.065, 0.05, 30.4), "", "", "", Callable())
	_log("Tavern: back on the plaza")
	await main._wait(0.8)
	main.day_night.set_period("noon", true)
	_log("Times: walk in from the quay")
	await main._tour_walk_in(main.times_door, Vector3(15.18, 0.05, 22.4), "", "", "", func(it: Node3D) -> void:
		it.pull_press()
		# Cam_Hall sits against the press (a grey close-up in both aspects); show the front-page board instead,
		# the same framing as media_interiors4's times_headline still (fits portrait).
		var P: Vector3 = it.global_position
		main.player.visible = false
		for dd in main.interior_doors:
			dd.hint_enabled = false
		await main._cam_shot("", P + Vector3(15.75, 1.78, 28.17), P + Vector3(17.3, 1.88, 28.17), 2.4)
		main.player.visible = true
		for dd in main.interior_doors:
			dd.hint_enabled = true)
	_log("Times: back on the quay")
	await main._wait(0.8)
	_log("Arcade: walk in from the quay")
	await main._tour_walk_in(main.arcade_door, Vector3(-15.215, 0.05, 22.4), "", "", "", func(it: Node3D) -> void:
		var tt := 0.0
		var p: CharacterBody3D = main.player
		while (p.global_position - it.global_position).z < 32.7 and tt < 6.0:   # up the aisle to Salvoltar
			p.autopilot_input = Vector2(0, -1)
			await physics_frame
			tt += 1.0 / FPS
		p.autopilot_input = Vector2.ZERO
		await main._wait(1.2)
		it.interact()
		_log("Salvoltar: fortune")
		await main._wait(5.6)
		await main._tour_room_cam(it, "Cam_Salvoltar", "", 3.0))
	_log("Arcade: back on the quay")
	main._restore_view()
	await main._wait(1.0)
	_log("end")
	quit()
