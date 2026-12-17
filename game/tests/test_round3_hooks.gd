extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_round3_hooks.gd
## Round 3 is flags and hooks. No meshes. Off with GH_ROUND3_HOOKS=0.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1

func _init() -> void: _run.call_deferred()

func _read(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	return "" if f == null else f.get_as_text()

func _run() -> void:
	OS.set_environment("GH_FREE_BUILD_END", "0")
	GHTideClock.reset()
	OS.set_environment("GH_ROUND3_HOOKS", "")
	# Surfers. Neutral ids. One help a night. They bolt, and the pan stays.
	ok(GHRound3Hooks.SURFERS == ["surfer_1", "surfer_2", "surfer_3", "surfer_4"], "surfer ids stay neutral")
	ok(not GHRound3Hooks.lend_pan().ok and not GHTideClock.has_item("I.frying_pan"), "no pan before they are met")
	ok(GHRound3Hooks.meet_surfers().ok and GHTideClock.reached("met_surfers") and GHTideClock.reached("surfers_see_revenant"), "met, and they see the Revenant")
	GHTideClock.set_flag("I.meat_nuggets")
	var swam: Dictionary = GHRound3Hooks.wanderer_nears()
	ok(swam.ok and GHTideClock.reached("surfers_swimming") and not GHRound3Hooks.lend_pan().ok and not GHRound3Hooks.cook_nuggets().ok, "a wanderer sends them into the water; the tin stays")
	ok(GHTideClock.has_item("I.meat_nuggets"), "swimming does not spend the nuggets")
	ok(GHRound3Hooks.wanderer_leaves().ok and not GHTideClock.reached("surfers_swimming"), "they can come back")
	ok(GHRound3Hooks.lend_pan().ok and GHTideClock.has_item("I.frying_pan"), "they lend the pan")
	ok(GHRound3Hooks.cook_nuggets().ok and GHTideClock.has_item("I.cooked_nuggets") and GHTideClock.has_item("I.meat_nuggets"), "cooked nuggets, and the tin remains")
	ok(not GHRound3Hooks.feed_walrus().ok or GHTideClock.reached("walrus_fed"), "the walrus wants the cooked box")
	ok(GHRound3Hooks.feed_walrus().ok and GHTideClock.has_item("I.cooked_nuggets") and GHTideClock.has_item("I.walrus_whistle"), "he eats, the box can still be shared")
	ok(not GHRound3Hooks.surfers_help().ok, "they don't owe a help before the leftovers")
	ok(GHRound3Hooks.share_leftovers().ok and GHRound3Hooks.surfers_help().ok, "one help, after the share")
	ok(not GHRound3Hooks.surfers_help().ok, "the second help waits for another night")
	GHTideClock.fire("T_DAY1_DUSK")
	GHTideClock.fire("T_NIGHT")
	ok(GHRound3Hooks.surfers_help().ok, "the next night restores the help")
	ok(GHRound3Hooks.return_pan().ok and not GHTideClock.has_item("I.frying_pan"), "the pan goes back")
	# Band. Placeholder id. A new tune each day. Bones needs the sight.
	ok(GHRound3Hooks.band_id() == "band_placeholder" and not GHRound3Hooks.band_id().contains(" "), "the band id is a placeholder, not a name")
	ok(GHRound3Hooks.see_coach().ok and GHTideClock.reached("coach_seen"), "the coach is a flag")
	var t1 := String(GHRound3Hooks.hear_tune().tune)
	ok(not GHRound3Hooks.talk_bones().ok and not GHRound3Hooks.hold_p309().ok and not GHTideClock.reached("F_SPIRIT_SIGHT"), "Bones and the hold wait on the sight")
	ok(GHAct2Chain.hear_widower().ok and not GHTideClock.reached("F_SPIRIT_SIGHT"), "a core step runs with no spirit sight")
	ok(not GHRound3Hooks.vortex_found("pier2").ok and not GHTideClock.reached("F_SPIRIT_SIGHT"), "there is no vortex under Pier 2")
	var first: Dictionary = GHRound3Hooks.vortex_found("juniper_hollow")
	ok(first.ok and first.first and GHTideClock.reached("vortex_1_found") and GHTideClock.reached("F_SPIRIT_SIGHT"), "the first vortex grants spirit sight")
	var second: Dictionary = GHRound3Hooks.vortex_found("weeping_cleft")
	var third: Dictionary = GHRound3Hooks.vortex_found("keepers_ledge")
	ok(second.ok and not second.first and third.ok and not third.first and GHTideClock.reached("vortex_2_found") and GHTideClock.reached("vortex_3_found"), "the other two count, and the sight is granted once")
	ok(GHRound3Hooks.talk_bones().ok and GHRound3Hooks.hold_p309().enricher and GHTideClock.reached("p309_held"), "Bones and the P3.09 hold are enrichers")
	GHTideClock.fire("T_DAY")
	var t2 := String(GHRound3Hooks.hear_tune().tune)
	ok(t1 != t2 and t1.begins_with("tune_") and t2.begins_with("tune_"), "each day has its own tune")
	ok(GHRound3Hooks.reveal_soundtrack().ok and GHTideClock.reached("troupe_soundtrack_reveal"), "the soundtrack reveal is a flag")
	# Crows, anywhere they are seen, including the Lookout. Seed is not used up.
	ok(not GHRound3Hooks.feed_crow("lookout").ok, "no seed yet")
	ok(GHRound3Hooks.grant_birdseed().ok and GHRound3Hooks.feed_crow("lookout").ok, "the Lookout crow takes seed")
	var feeds := int(GHTideClock.S().get("crow_feeds", 0))
	var kin := int(GHTideClock.S().get("corvid_kin", 0))
	ok(GHRound3Hooks.feed_crow("pier").ok and int(GHTideClock.S().crow_feeds) == feeds + 1 and int(GHTideClock.S().corvid_kin) == kin, "another crow the same day does not raise kin")
	ok(GHTideClock.has_item("I.birdseed"), "the seed sack stays")
	GHTideClock.fire("T_DAY")
	ok(GHRound3Hooks.feed_crow("lookout").ok and int(GHTideClock.S().corvid_kin) == kin + 1, "the next day lifts corvid kin")
	ok(GHRound3Hooks.density_at("lookout") == int(GHTideClock.S().corvid_kin), "spawn density follows the rapport")
	GHTideClock.S()["corvid_kin"] = 5
	GHTideClock.S()["kin_day"] = -1
	GHRound3Hooks.feed_crow("market")
	ok(int(GHTideClock.S().corvid_kin) == 5, "kin stops at five")
	# Humanfish at the Pier 3 bench pail. Geometry is not this round.
	ok(GHRound3Hooks.humanfish_pail() == "pier3_bench_pail", "P2.140 is the Pier 3 bench pail")
	ok(not GHRound3Hooks.feed_humanfish().ok, "they wait for a prepared plate")
	ok(GHRound3Hooks.prepare_feeding().ok and GHRound3Hooks.feed_humanfish().step == 1, "first feeding")
	ok(GHRound3Hooks.prepare_feeding().ok and GHRound3Hooks.feed_humanfish().step == 2, "the plate can be prepared again")
	ok(GHTideClock.reached("p2_140_at_pier3_pail"), "the feeding is marked at that pail")
	# Voices only.
	var door: Dictionary = GHRound3Hooks.kitchen_voice()
	ok(door.ok and door.body == false and door.id == "andria", "Andria is a voice behind the kitchen door")
	var moon: Dictionary = GHRound3Hooks.voice_only("moon")
	var woods: Dictionary = GHRound3Hooks.voice_only("woods")
	ok(moon.body == false and woods.body == false and moon.id == "moon" and woods.id == "woods", "the moon and the woods are voices, with nobody standing there")
	# The surname. Archivist Marlowe is not in these files. Felix is not renamed.
	var named := [
		"res://assets/townsfolk_v5/personalities.json",
		"res://assets/townsfolk_v5/routes_v5.json",
		"res://assets/townsfolk_v6/personalities.json",
		"res://assets/townsfolk_v6/routes_v6.json",
		"res://dialogue/lines.json",
		"res://dialogue/watcher.json",
	]
	for path in named:
		var text := _read(path)
		ok(text.contains("Ishmael Klimson") and not text.contains("Ishmael Marlow"), path)
	ok(not _read("res://dialogue/lines.json").contains("Chauncy"), "the Felix rename is not this round")
	# Off switch. Counts stay put.
	var before := int(GHTideClock.S().crow_feeds)
	OS.set_environment("GH_ROUND3_HOOKS", "0")
	var off: Dictionary = GHRound3Hooks.feed_crow("lookout")
	ok(off.disabled and int(GHTideClock.S().crow_feeds) == before and not GHRound3Hooks.meet_surfers().ok and GHRound3Hooks.kitchen_voice().disabled and GHRound3Hooks.vortex_found("juniper_hollow").disabled, "GH_ROUND3_HOOKS=0 does nothing")
	OS.set_environment("GH_ROUND3_HOOKS", "")
	print("RESULT %s (%d fails)" % ["OK" if fails == 0 else "FAIL", fails])
	quit(fails)
