extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_bureau_office.gd
## Bureau of Sand miniature office ambience: positional loop within ~4 m, night louder than day,
## ducks with set_indoors like other outdoor ambience.

func _init() -> void:
	_run.call_deferred()

func _wait(sec: float) -> void:
	await create_timer(sec).timeout

func _run() -> void:
	var ok := true
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 16:
		await process_frame
	var ha := root.get_node_or_null("HarbourAudio")
	var bureau: Node3D = w.main.get_node_or_null("BureauOfSand") as Node3D
	if ha == null or bureau == null or not ha.has_method("make_bureau_office"):
		print("FAIL: HarbourAudio.make_bureau_office or BureauOfSand missing")
		quit(1)
		return
	ok = ok and ha.ambience_enabled
	for path in ha.BUREAU_OFFICE_SHOTS + [ha.BUREAU_OFFICE_LOOP]:
		var exists := ResourceLoader.exists(path) or FileAccess.file_exists(path)
		print("asset %s exists=%s" % [path.get_file(), exists])
		ok = ok and exists
	var loop: AudioStreamPlayer3D = bureau.get_node_or_null("BureauOfficeLoop") as AudioStreamPlayer3D
	var shot: AudioStreamPlayer3D = bureau.get_node_or_null("BureauOfficeShot") as AudioStreamPlayer3D
	print("players: loop=%s shot=%s max_dist=%.1f unit=%.1f" % [
		loop != null and loop.playing, shot != null, loop.max_distance if loop else -1.0,
		loop.unit_size if loop else -1.0])
	ok = ok and loop != null and loop.playing and shot != null
	ok = ok and loop.max_distance <= 4.5 and loop.unit_size <= 2.0
	# day faint, night louder
	ha.set_time_of_day("noon")
	await _wait(0.05)
	var day_db := loop.volume_db
	ha.set_time_of_day("dark")
	await _wait(0.05)
	var night_db := loop.volume_db
	print("volume noon=%.1f dB dark=%.1f dB (want night > day)" % [day_db, night_db])
	ok = ok and night_db > day_db + 5.0
	# interior duck
	ha.set_indoors(true, 0.05)
	await _wait(0.15)
	var in_db := loop.volume_db
	print("indoors volume=%.1f dB (want ~ night + -30)" % in_db)
	ok = ok and in_db <= night_db - 25.0
	ha.set_indoors(false, 0.05)
	await _wait(0.15)
	ok = ok and loop.volume_db > in_db + 20.0
	# one-shots registered
	ok = ok and ha._bureaus.size() >= 1
	print("bureau ambience entries: %d" % ha._bureaus.size())
	print("RESULT: %s" % ("PASS" if ok else "FAIL"))
	quit(0 if ok else 1)
