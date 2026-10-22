extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_pier_night_cutscene.gd
## Pier-night cutscene: loads Theora, plays once, Esc/click skips, frees itself, returns control.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var host := Node.new(); root.add_child(host)
	ok(load(GHPierNightCutscene.VIDEO) is VideoStreamTheora, "video is a Theora stream")
	var c := GHPierNightCutscene.play(host)
	for i in 10: await process_frame
	ok(c.is_inside_tree() and c.player.is_playing(), "plays on top")
	var res := []
	c.finished.connect(func(s): res.append(s))
	var ev := InputEventAction.new(); ev.action = "ui_cancel"; ev.pressed = true
	Input.parse_input_event(ev)
	for i in 5: await process_frame
	ok(res == [true], "Esc skips")
	ok(not is_instance_valid(c), "overlay freed, control returned")
	var c2 := GHPierNightCutscene.play(host)
	var r2 := []; c2.finished.connect(func(s): r2.append(s))
	for i in 3: await process_frame
	ok(r2 == [false] and not is_instance_valid(c2), "plays once per session")
	var c3 := GHPierNightCutscene.play(host, true)
	for i in 3: await process_frame
	var r3 := []; c3.finished.connect(func(s): r3.append(s))
	var mb := InputEventMouseButton.new(); mb.button_index = MOUSE_BUTTON_LEFT; mb.pressed = true
	Input.parse_input_event(mb)
	for i in 5: await process_frame
	ok(r3 == [true], "click skips (forced replay)")
	print("RESULT: %d fail(s)" % fails)
	quit(1 if fails else 0)
