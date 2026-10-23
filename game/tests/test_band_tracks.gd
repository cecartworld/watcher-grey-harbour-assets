extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_band_tracks.gd
## Troupe band tracks (22 Oct 2026): every OGG loads (~2:00), every band map entry resolves, live zones have
## bounds, unused (TODO) zones have none, and the existing pier/market playlists are intact.

const B := "res://audio/music/band/"
const FILES := ["band-01-stagecoach-porch", "band-02-vane-radio", "band-03-selkie-cave", "band-04-hawthorne-bottles",
	"band-05-rummage-whale", "band-06-tonic-fog", "band-07-alley-woods", "band-08-frog-rain",
	"band-09-lantern-market", "band-10-salvoltar-ferry"]
const LIVE := ["vane_shack"]
const UNUSED := ["band_stagecoach", "selkie_cave", "hawthorne_bottles", "rummage_whale", "lief_table",
	"alley_woods", "frog_rain", "lantern_market", "salvoltar_ferry"]

var ok := true

func check(c: bool, msg: String) -> void:
	print(("PASS: " if c else "FAIL: ") + msg)
	ok = ok and c

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	for f in FILES:
		var s := load(B + f + ".ogg") as AudioStream
		check(s != null and absf(s.get_length() - 120.0) < 1.5, "%s loads (%.1fs)" % [f, s.get_length() if s else -1.0])
	await process_frame
	var ha := root.get_node_or_null("HarbourAudio")
	check(ha != null, "HarbourAudio autoload present")
	if ha == null:
		quit(1); return
	var used := {}
	for z in LIVE + UNUSED:
		var refs: PackedStringArray = ha.zone_tracks.get(z, PackedStringArray())
		check(refs.size() > 0, "zone %s registered" % z)
		for t in refs:
			check(ha.resolve_track(t) != "", "%s -> %s resolves" % [z, t])
			used[t.get_file()] = true
	for z in LIVE:
		check(ha._bounds.has(z), "live zone %s has bounds" % z)
	for z in UNUSED:
		check(not ha._bounds.has(z), "unused zone %s has no bounds (TODO)" % z)
	var mp: Dictionary = ha.time_zone_tracks.get("market_pier", {})
	check(B + "band-09-lantern-market.ogg" in mp.get("dark", PackedStringArray()), "lantern market live at market_pier.dark")
	check(B + "band-10-salvoltar-ferry.ogg" in mp.get("noon", PackedStringArray()), "ferry/Market Day live at market_pier.noon")
	check("grey-harbour-market-day.ogg" in mp.get("noon", PackedStringArray()), "existing market noon cue kept")
	for f in FILES:
		check(used.has(f + ".ogg"), "%s is mapped" % f)
	# Existing music still resolves everywhere.
	for z in ha.zone_tracks:
		for t in ha.zone_tracks[z]:
			if ha.resolve_track(t) == "":
				check(false, "existing %s -> %s resolves" % [z, t])
	for z in ha.time_zone_tracks:
		for p in ha.time_zone_tracks[z]:
			for t in ha.time_zone_tracks[z][p]:
				if ha.resolve_track(t) == "":
					check(false, "time %s.%s -> %s resolves" % [z, p, t])
	print("RESULT: " + ("PASS" if ok else "FAIL"))
	quit(0 if ok else 1)
