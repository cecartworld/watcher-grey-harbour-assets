extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_band_tracks.gd
## Troupe band tracks (22 Oct 2026): every OGG loads (~2:00), every band map entry resolves, live zones have
## bounds, unused (TODO) zones have none, and the existing pier/market playlists are intact.

const B := "res://audio/music/band/"
const FILES := ["band-01-stagecoach-porch", "band-02-vane-radio", "band-03-selkie-cave", "band-04-hawthorne-bottles",
	"band-05-rummage-whale", "band-06-tonic-fog", "band-07-alley-woods", "band-08-frog-rain",
	"band-09-lantern-market", "band-10-salvoltar-ferry"]
const LIVE := ["vane_shack"]
const GATED := ["selkie_cave"]   # live, but driven by code (reveal-gated), so no box bounds
const UNUSED := ["band_stagecoach", "hawthorne_bottles", "rummage_whale", "lief_table",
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
	for z in LIVE + GATED + UNUSED:
		var refs: PackedStringArray = ha.zone_tracks.get(z, PackedStringArray())
		check(refs.size() > 0, "zone %s registered" % z)
		for t in refs:
			check(ha.resolve_track(t) != "", "%s -> %s resolves" % [z, t])
			used[t.get_file()] = true
	for z in LIVE:
		check(ha._bounds.has(z), "live zone %s has bounds" % z)
	for z in UNUSED + GATED:
		check(not ha._bounds.has(z), "zone %s has no box bounds" % z)
	await _selkie_gate(ha)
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


## Selkie cave (band 03): never before the reveal, plays near the mouth after it, stops when walking away.
func _selkie_gate(ha: Node) -> void:
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 20: await process_frame
	GHLiefStand.store_override = {}
	GHNpcHooks.attach(w)
	var f := w.main.get_node_or_null("CaveFoliage") as GHCaveFoliage
	check(f != null, "CaveFoliage present")
	if f == null: return
	var dummy := Node3D.new(); root.add_child(dummy)
	f.player = dummy
	var mouth := GHCaveFoliage.CAVE_POS + Vector3(0, 0, -2.0)
	check(not GHCaveFoliage.music_wanted(false, mouth), "pure gate: locked -> no selkie music at the mouth")
	check(GHCaveFoliage.music_wanted(true, mouth), "pure gate: unlocked -> selkie music at the mouth")
	check(not GHCaveFoliage.music_wanted(true, mouth + Vector3(20, 0, 0)), "pure gate: unlocked but far -> none")
	dummy.global_position = mouth
	for i in 3: await process_frame
	check(not GHCaveFoliage.unlocked() and not f.music_on and ha.current_zone != "selkie_cave", "pre-reveal at the mouth: selkie track not playing")
	f.set_lens_reveal(true)
	for i in 3: await process_frame
	check(not f.music_on and ha.current_zone != "selkie_cave", "telescope preview (not unlocked): still not playing")
	f.set_lens_reveal(false)
	GHCaveFoliage.telescope_saw()
	for i in 3: await process_frame
	check(f.music_on and ha.current_zone == "selkie_cave", "post-reveal at the mouth: selkie zone active (%s)" % ha.current_zone)
	var pl: Array = ha._playlist("selkie_cave")
	check(pl.size() == 1 and String(pl[0]).ends_with("band-03-selkie-cave.ogg"), "selkie playlist = band-03")
	dummy.global_position = mouth + Vector3(30, 0, 0)
	for i in 3: await process_frame
	check(not f.music_on and ha.current_zone != "selkie_cave", "walked away: selkie zone released")
	GHLiefStand.store_override = {}
	dummy.queue_free(); w.queue_free()
