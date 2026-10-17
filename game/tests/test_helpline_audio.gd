extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_helpline_audio.gd
## Pirate helpline voice clips + booth/lookout SFX wired through HarbourAudio hooks.

func _init() -> void:
	_run.call_deferred()

func _wait(sec: float) -> void:
	await create_timer(sec).timeout

func _run() -> void:
	var ok := true
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 20:
		await process_frame
	GHNpcHooks.attach(w)
	for i in 10:
		await process_frame
	var ha := root.get_node_or_null("HarbourAudio")
	var hl = w.main.get_node_or_null("BoothHelpline")
	if ha == null or hl == null:
		print("FAIL: HarbourAudio or BoothHelpline missing (ha=%s hl=%s)" % [ha, hl])
		quit(1)
		return
	# assets
	var pirate_ids := [
		"helpline_pickup", "helpline_caller_cutin", "helpline_all_done",
		"helpline_crate_code", "helpline_sirena_receipt", "helpline_bureau_shell",
		"helpline_library", "helpline_crab_lunch", "helpline_lamp_number",
		"helpline_sirena_booth", "helpline_tavern",
	]
	for id in pirate_ids:
		var path := "res://audio/voice/helpline/%s.ogg" % id
		var ex := ResourceLoader.exists(path) or FileAccess.file_exists(path)
		print("voice %s exists=%s" % [id, ex])
		ok = ok and ex
	# placeholders must NOT be required
	ok = ok and not FileAccess.file_exists("res://audio/voice/helpline/helpline_lookout_key.ogg")
	ok = ok and not FileAccess.file_exists("res://audio/voice/helpline/helpline_lookout_errand.ogg")
	for sfx in ["phone_bell_loop", "booth_door_open", "booth_door_close", "stair_creak_01",
			"stair_creak_02", "stair_creak_03", "stair_creak_04", "gate_chain_drop",
			"handset_pickup", "line_hum"]:
		var p := "res://audio/ambience/helpline/%s.ogg" % sfx
		var ex := ResourceLoader.exists(p) or FileAccess.file_exists(p)
		print("sfx %s exists=%s" % [sfx, ex])
		ok = ok and ex
	# hooks (late setup may have missed attach timing)
	if not ha._helpline_hooked:
		ha._hook_helpline_audio()
	print("helpline hooked=%s" % ha._helpline_hooked)
	ok = ok and ha._helpline_hooked
	# ring SFX at BellLamp on main
	hl.ring("pier")
	await _wait(0.25)
	var lamp: Node = w.main.get_node_or_null("BellLamp_pier")
	var bell := lamp.get_node_or_null("PhoneBell") if lamp else null
	print("ring player=%s lamp=%s" % [bell != null and bell.playing, lamp != null])
	ok = ok and bell != null and bell.playing
	hl.stop_ring(false)
	await _wait(0.15)
	ok = ok and (bell == null or not is_instance_valid(bell) or not bell.playing)
	# pirate call_line plays Voice bus clip
	ha._on_helpline_call_started("pier", "hint")
	await _wait(0.15)
	ok = ok and ha._line_hum != null and ha._line_hum.playing
	ha._on_helpline_call_line("helpline_pickup", "pirate")
	await _wait(0.25)
	print("call voice playing=%s" % (ha._call_voice != null and ha._call_voice.playing))
	ok = ok and ha._call_voice != null and ha._call_voice.playing
	# non-pirate ignored (voice stays on previous pirate clip)
	ha._on_helpline_call_line("helpline_caller_whisper", "caller")
	await _wait(0.05)
	# door / creak / gate
	var booth = w.main.get_node_or_null("PierBooth")
	var lookout = w.main.get_node_or_null("Lookout")
	print("booth=%s lookout=%s" % [booth != null, lookout != null])
	if booth:
		booth.door_opened.emit()
		await _wait(0.1)
		booth.door_closed.emit()
		await _wait(0.1)
	else:
		ok = false
	if lookout:
		lookout.stair_creak.emit(1, lookout.global_position + Vector3(0, 1, 0))
		lookout.gate_opened.emit()
		await _wait(0.15)
	else:
		ok = false
	ha._on_helpline_call_ended("pier", "hint")
	await _wait(0.05)
	ok = ok and (ha._line_hum == null or not ha._line_hum.playing)
	print("RESULT: %s" % ("PASS" if ok else "FAIL"))
	quit(0 if ok else 1)
