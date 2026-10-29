extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_flow_music.gd
## Flow tracks (CEC 29 Oct 2026): both OGGs load (~2:00) and lead the Lookout and Alley playlists, every period.

const ZONES := {"cliff_lookout": "flow_lookout.ogg", "net_alley": "flow_alley.ogg", "stair_alley": "flow_alley.ogg"}
var fails := 0

func check(c: bool, msg: String) -> void:
	print(("PASS: " if c else "FAIL: ") + msg)
	if not c: fails += 1

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	for f in ["flow_lookout", "flow_alley"]:
		var s := load("res://audio/music/" + f + ".ogg") as AudioStream
		check(s != null and absf(s.get_length() - 117.5) < 3.0, "%s loads (%.1fs)" % [f, s.get_length() if s else -1.0])
	await process_frame
	var ha := root.get_node_or_null("HarbourAudio")
	check(ha != null, "HarbourAudio autoload present")
	if ha:
		for z in ZONES:
			var refs: PackedStringArray = ha.zone_tracks.get(z, PackedStringArray())
			check(refs.size() > 0 and refs[0] == ZONES[z], "%s leads with %s" % [z, ZONES[z]])
			check(ha.resolve_track(ZONES[z]) != "", "%s resolves" % ZONES[z])
	print("DONE fails=%d" % fails)
	quit(1 if fails else 0)
