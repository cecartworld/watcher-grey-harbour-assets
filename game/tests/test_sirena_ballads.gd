extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_sirena_ballads.gd -- --audio_headless=true
## Checks the three clue ballads: files present, play_sirena_ballad(1..3) plays positionally,
## mutes the 30 s loop, ducks Music via duck_for_dialogue, and song 3 is Moonbath (night).

func _init() -> void:
	_run.call_deferred()

func _wait(sec: float) -> void:
	await create_timer(sec).timeout

func _run() -> void:
	var ok := true
	var ha := root.get_node_or_null("HarbourAudio")
	if ha == null or not ha.has_method("play_sirena_ballad"):
		print("FAIL: HarbourAudio.play_sirena_ballad missing")
		quit(1)
		return
	# files + titles
	var paths: Array = ha.SIRENA_BALLADS
	var titles: Array = ha.SIRENA_BALLAD_TITLES
	print("ballads: %d" % paths.size())
	ok = ok and paths.size() == 3 and titles.size() == 3
	ok = ok and String(titles[2]).findn("Moonbath") >= 0
	for i in paths.size():
		var p: String = paths[i]
		var exists := ResourceLoader.exists(p) or FileAccess.file_exists(p)
		print("  %d %s exists=%s title=%s" % [i + 1, p.get_file(), exists, titles[i]])
		ok = ok and exists
	# buoy + loop, then ballad 1
	var buoy := Node3D.new()
	buoy.name = "SirenaBuoyTest"
	root.add_child(buoy)
	var loop: AudioStreamPlayer3D = ha.make_sirena_song(buoy)
	# headless disables ambience by default; force the loop to a playing state for the mute check
	if loop:
		if not loop.playing:
			loop.play()
		loop.stream_paused = false
	await _wait(0.15)
	var loop_was_playing := loop != null and loop.playing and not loop.stream_paused
	print("loop playing before ballad: %s" % loop_was_playing)
	var b1: AudioStreamPlayer3D = ha.play_sirena_ballad(1, buoy)
	await _wait(0.2)
	ok = ok and b1 != null and is_instance_valid(b1) and b1.playing
	ok = ok and b1.get_parent() == buoy
	var stream_path := ""
	if b1 and b1.stream:
		stream_path = b1.stream.resource_path
		if stream_path == "":
			stream_path = ha.SIRENA_BALLADS[0]
	ok = ok and stream_path.ends_with("01-receipt-of-the-tide.ogg")
	print("ballad1 playing=%s parent=%s path=%s" % [
		b1 != null and b1.playing, b1.get_parent().name if b1 else "?", stream_path.get_file()])
	# loop muted
	var loop_paused := loop != null and loop.stream_paused
	print("loop paused during ballad: %s (want true if it was playing)" % loop_paused)
	if loop_was_playing:
		ok = ok and loop_paused
	# music ducked (Music bus offset)
	print("ducked=%s music_duck_offset=%.1f (want < 0)" % [ha.ducked, ha._music_duck_offset])
	ok = ok and ha.ducked and ha._music_duck_offset < -0.1
	# song 3 is moonbath / night
	var b3: AudioStreamPlayer3D = ha.play_sirena_ballad(3, buoy)
	await _wait(0.2)
	ok = ok and b3 != null and b3.playing and ha.get_sirena_ballad_index() == 3
	var p3 := ""
	if b3 and b3.stream:
		p3 = b3.stream.resource_path
	if p3 == "":
		p3 = ha.SIRENA_BALLADS[2]
	ok = ok and p3.ends_with("03-moonbath-for-two.ogg")
	print("ballad3 index=%d path=%s" % [ha.get_sirena_ballad_index(), p3.get_file()])
	# stop restores
	ha.stop_sirena_ballad()
	await _wait(0.15)
	ok = ok and ha.get_sirena_ballad_index() == 0
	if loop_was_playing:
		ok = ok and loop != null and not loop.stream_paused
	print("after stop: index=%d loop_paused=%s ducked=%s" % [
		ha.get_sirena_ballad_index(),
		loop.stream_paused if loop else "n/a",
		ha.ducked])
	# bad index
	ok = ok and ha.play_sirena_ballad(0, buoy) == null
	ok = ok and ha.play_sirena_ballad(4, buoy) == null
	print("RESULT: %s" % ("PASS" if ok else "FAIL"))
	quit(0 if ok else 1)
