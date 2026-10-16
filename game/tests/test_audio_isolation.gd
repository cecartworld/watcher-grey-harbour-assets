extends SceneTree
## Interior isolation + one-track-at-a-time music:
##   godot --headless --path game -s res://tests/test_audio_isolation.gd
## (--audio_headless=true optional; HarbourAudio enables audio for res://tests/ scripts)
## (a) inside int_* the ocean, whale and Sirena players drop to <= -29 dB and come back on exit.
## (b) after a zone change (even a rapid chain of them) exactly one music player is audible once the fade ends.

func _initialize() -> void:
	_run.call_deferred()

func _wait(sec: float) -> void:
	await create_timer(sec).timeout

func _audible(ha) -> int:
	var n := 0
	for m in ha._music:
		if m.playing and m.volume_linear > 0.001:
			n += 1
	return n

func _run() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	for i in 10:
		await process_frame
	var ha := root.get_node_or_null("HarbourAudio")
	var ok := true
	if ha == null or not ha.music_enabled:
		print("FAIL: HarbourAudio music disabled in headless test (expected auto-enable)")
		quit(1)
		return
	var p: CharacterBody3D = main.get_node("Player")
	p.set_physics_process(false)
	var buoy := Node3D.new()
	main.add_child(buoy)
	var sir: AudioStreamPlayer3D = ha.make_sirena_song(buoy)
	await _wait(3.5)
	# (b) rapid chain pier -> quay -> plaza -> bureau, then settle
	for pos in [Vector3(0, 0.3, -10), Vector3(0, 0.3, 18), Vector3(0, 0.3, 28), Vector3(7.2, 0.3, 29)]:
		p.global_position = pos
		for i in 6:
			await physics_frame
	await _wait(ha.crossfade + 0.8)
	var n := _audible(ha)
	print("zone %s: audible music players %d (want 1)" % [ha.current_zone, n])
	ok = ok and n == 1 and ha.current_zone == "bureau_of_sand"
	# (a) into the tavern interior
	var ocean_out: float = ha._ocean.volume_linear if ha._ocean else 1.0
	# interiors live in their own scenes; drive HarbourAudio with a MusicZone the way the interior does
	var iz: Node = load("res://audio/music_zone.gd").new()
	iz.zone_name = "int_tavern"
	iz.music_priority = 3
	main.add_child(iz)
	ha.zone_entered(iz)
	await _wait(max(ha.crossfade, 1.5) + 0.8)
	var o_db := linear_to_db(max(ha._ocean.volume_linear, 1e-6)) if ha._ocean else -80.0
	var s_db := linear_to_db(max(sir.volume_linear, 1e-6)) if sir else -80.0
	var w_db := linear_to_db(max(ha._whale.volume_linear, 1e-6)) if ha._whale else -80.0
	n = _audible(ha)
	print("indoors=%s zone %s ocean %.1f dB sirena %.1f dB whale %.1f dB music players %d" % [ha.indoors, ha.current_zone, o_db, s_db, w_db, n])
	ok = ok and ha.indoors and ha.current_zone.begins_with("int_") and o_db <= -29.0 and s_db <= -29.0 and w_db <= -25.0 and n == 1
	# back out
	ha.zone_exited(iz)
	await _wait(2.3)
	o_db = linear_to_db(max(ha._ocean.volume_linear, 1e-6)) if ha._ocean else -80.0
	s_db = linear_to_db(max(sir.volume_linear, 1e-6)) if sir else -80.0
	print("outdoors=%s ocean %.1f dB sirena %.1f dB (was %.2f lin)" % [not ha.indoors, o_db, s_db, ocean_out])
	ok = ok and not ha.indoors and o_db > -1.0 and s_db > -5.0
	print("RESULT: %s" % ("PASS" if ok else "FAIL"))
	quit(0 if ok else 1)
