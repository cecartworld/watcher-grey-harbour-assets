extends SceneTree
## The game clock (scripts/day_night.gd): starts at twilight, the debug cycle goes morning -> noon -> twilight ->
## dark, each change reaches HarbourAudio.set_time_of_day, and the sky / sun / fog actually change.
##   godot --headless --path . -s res://tests/test_day_night.gd

var ok := true


func _initialize() -> void:
	_run.call_deferred()


func _check(label: String, cond: bool) -> void:
	print("%-48s %s" % [label, "ok" if cond else "FAIL"])
	ok = ok and cond


func _run() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	var dn: Node = main.get_node("DayNight")
	var ha: Node = root.get_node_or_null("HarbourAudio")
	var env: Environment = main.get_node("WorldEnvironment").environment
	var sun: DirectionalLight3D = main.get_node("Moon")
	_check("default period is twilight", dn.period == "twilight")
	_check("HarbourAudio told twilight", ha != null and ha.get_time_of_day() == "twilight")
	var seen := {}
	for i in 4:
		var ev := InputEventKey.new()
		ev.keycode = KEY_F6
		ev.pressed = true
		root.push_input(ev)
		for k in 3: await process_frame
		dn.blend_seconds = 0.01
		for k in 5: await process_frame
		var per: String = dn.period
		print("  period %-9s bg %s sun %.2f fog_mul %.2f audio %s" % [per, env.background_color, sun.light_energy, dn.fog_mul, ha.get_time_of_day()])
		seen[per] = [env.background_color, sun.light_energy]
		_check("F6 -> %s reaches HarbourAudio" % per, ha.get_time_of_day() == per)
	_check("cycle from twilight: dark, morning, noon, twilight", seen.keys() == ["dark", "morning", "noon", "twilight"])
	_check("noon is brighter than dark", seen.has("noon") and seen.has("dark") and seen["noon"][0].v > seen["dark"][0].v + 0.3 and seen["noon"][1] > seen["dark"][1])
	print("RESULT: %s" % ("PASS" if ok else "FAIL"))
	quit(0 if ok else 1)
