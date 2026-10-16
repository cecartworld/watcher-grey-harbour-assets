extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_pier_library_music.gd
## (--audio_headless=true is optional; HarbourAudio enables audio for res://tests/ scripts)
## Pier Library music zone (int_pier_library): reveal-gated ~6 m sphere under the Market pier.
## Indoors rules: outdoor ambience ducked, previous zone fully faded, one audible track.
## Near the Octopus desk, int_pier_library_octopus takes over with the-octopus-librarian.ogg.

func _init() -> void:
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
	var ok := true
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 12:
		await process_frame
	var ha := root.get_node_or_null("HarbourAudio")
	var lib: GHPierLibrary = w.main.get_node_or_null("PierLibrary") as GHPierLibrary
	if ha == null or lib == null:
		print("FAIL: HarbourAudio or PierLibrary missing")
		quit(1)
		return
	if w.player:
		w.player.set_physics_process(false)
	var mz: Area3D = lib.get_node_or_null("MusicZone_int_pier_library") as Area3D
	var oz: Area3D = lib.get_node_or_null("MusicZone_int_pier_library_octopus") as Area3D
	print("zones present: library=%s octopus=%s music=%s" % [mz != null, oz != null, ha.music_enabled])
	ok = ok and mz != null and oz != null and ha.music_enabled and ha.ambience_enabled
	ok = ok and str(mz.get("zone_name")) == "int_pier_library" and int(mz.get("music_priority")) == 3
	ok = ok and str(oz.get("zone_name")) == "int_pier_library_octopus" and int(oz.get("music_priority")) == 4
	var tracks: PackedStringArray = ha.zone_tracks.get("int_pier_library", PackedStringArray())
	var oct_tracks: PackedStringArray = ha.zone_tracks.get("int_pier_library_octopus", PackedStringArray())
	print("playlist library=%s octopus=%s" % [tracks, oct_tracks])
	ok = ok and "the-pier-library.ogg" in tracks and "the-octopus-librarian.ogg" in tracks
	ok = ok and "the-octopus-librarian.ogg" in oct_tracks
	var lp := lib.global_position
	# Far away: no library music, outdoors
	w.place_player(Vector3(0.0, 0.6, 24.0))
	for i in 8:
		await process_frame
	await _wait(0.3)
	print("far: zone=%s reveal=%.2f indoors=%s" % [ha.current_zone, lib.reveal, ha.indoors])
	ok = ok and not ha.current_zone.begins_with("int_pier_library") and lib.reveal < 0.05 and not ha.indoors
	# Inside ~2.5 m on the landward/south side, clear of the Octopus desk bubble
	w.place_player(Vector3(lp.x - 1.5, maxf(lp.y, 0.0) + 0.6, lp.z + 2.5))
	for i in 10:
		await process_frame
	lib._sync_music_zones()
	await _wait(max(ha.crossfade, 1.5) + 0.6)
	var o_db := linear_to_db(max(ha._ocean.volume_linear, 1e-6)) if ha._ocean else -80.0
	var n := _audible(ha)
	print("near: zone=%s reveal=%.2f indoors=%s ocean=%.1f dB music_players=%d track=%s" % [
		ha.current_zone, lib.reveal, ha.indoors, o_db, n, ha.current_track.get_file()])
	ok = ok and lib.reveal >= 0.25 and ha.indoors and ha.current_zone == "int_pier_library"
	ok = ok and o_db <= -29.0 and n == 1
	ok = ok and ha.current_track.ends_with("the-pier-library.ogg")
	# At the Octopus desk: octopus zone wins
	var desk: Node3D = lib.find_child("OctopusLibrarian", true, false) as Node3D
	if desk:
		var dp := desk.global_position
		w.place_player(Vector3(dp.x, dp.y + 0.4, dp.z + 0.3))
		for i in 10:
			await process_frame
		lib._sync_music_zones()
		await _wait(ha.crossfade + 0.5)
		n = _audible(ha)
		print("octopus: zone=%s track=%s players=%d" % [ha.current_zone, ha.current_track.get_file(), n])
		ok = ok and ha.current_zone == "int_pier_library_octopus" and ha.current_track.ends_with("the-octopus-librarian.ogg") and n == 1
	# Leave to plaza: outdoor again, previous library music gone
	w.place_player(Vector3(0.0, 0.6, 24.0))
	for i in 12:
		await process_frame
	lib._sync_music_zones()
	await _wait(max(ha.crossfade, 1.5) + 0.6)
	o_db = linear_to_db(max(ha._ocean.volume_linear, 1e-6)) if ha._ocean else -80.0
	n = _audible(ha)
	print("left: zone=%s indoors=%s ocean=%.1f dB players=%d" % [ha.current_zone, ha.indoors, o_db, n])
	ok = ok and not ha.indoors and not ha.current_zone.begins_with("int_pier_library") and o_db > -1.0 and n == 1
	print("RESULT: %s" % ("PASS" if ok else "FAIL"))
	quit(0 if ok else 1)
