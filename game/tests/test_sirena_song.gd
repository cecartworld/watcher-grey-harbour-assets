extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_sirena_song.gd -- --audio_headless=true
## The buoy's sing() goes through HarbourAudio.make_sirena_song(buoy) and leaves a playing looped player on it.
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 10: await process_frame
	var ha := root.get_node_or_null("HarbourAudio")
	var buoy: Node = root.find_child("SirenaBuoy", true, false)
	var ok := ha != null and ha.has_method("make_sirena_song") and buoy != null
	if ok:
		buoy.call("sing")
		for i in 5: await process_frame
		var ps := buoy.find_children("*", "AudioStreamPlayer3D", true, false).filter(
			func(p): return p.playing and p.stream and p.stream.resource_path.ends_with("sirena_song.ogg"))
		print("sirena players playing on buoy: %d" % ps.size())
		ok = ps.size() == 1
	print("RESULT: %s" % ("PASS" if ok else "FAIL"))
	quit(0 if ok else 1)
