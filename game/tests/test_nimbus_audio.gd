extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_nimbus_audio.gd
## Mr. Nimbus audio on the Thought Cloud: take-A voice + 3 SFX load and are assigned, loops loop and stop on hide,
## voice volume_db 0 on the Voice bus, whoosh + "I am" on eye push-in, x3 on first thought.

var fails := 0

func check(c: bool, msg: String) -> void:
	print(("PASS: " if c else "FAIL: ") + msg)
	if not c: fails += 1

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var cloud := GHThoughtCloud.new(); cloud.manual_step = true
	root.add_child(cloud)
	var a := GHThoughtCloudAudio.new(); cloud.add_child(a)
	var eye := GHThoughtEyePushIn.new(); root.add_child(eye); a.hook_eye(eye)
	await process_frame
	check(a.voice_i_am != null and a.voice_i_am.resource_path.ends_with("nimbus_i_am_A.ogg"), "I am (A) loads")
	check(a.voice_i_am_x3 != null and a.voice_i_am_x3.resource_path.ends_with("nimbus_i_am_x3_A.ogg"), "I am x3 (A) loads")
	check(a.boil.stream != null and a.boil.stream.get("loop") == true, "boil loop assigned + looping")
	check(a.riffle.stream != null and a.riffle.stream.get("loop") == true, "riffle loop assigned + looping")
	check(a.whoosh.stream != null and a.whoosh.stream.resource_path.ends_with("nimbus_eye_pushin_whoosh.ogg"), "whoosh assigned")
	check(a.voice.volume_db == 0.0 and a.voice.bus == "Voice", "voice volume_db 0 on Voice bus")
	check(a.boil.playing and a.riffle.playing, "loops play while cloud on screen")
	cloud.show_thought(&"placeholder_walk"); cloud.advance(2.0)
	check(a.voice.stream == a.voice_i_am_x3 and a.voice.playing, "x3 plays on first thought")
	eye.started.emit()
	check(a.voice.stream == a.voice_i_am and a.whoosh.playing, "whoosh + I am on eye push-in")
	cloud.hide()
	check(not a.boil.playing and not a.riffle.playing, "loops stop when cloud hidden")
	print("DONE fails=%d" % fails)
	quit(1 if fails else 0)
