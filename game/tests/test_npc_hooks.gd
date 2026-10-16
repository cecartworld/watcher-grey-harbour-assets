extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_npc_hooks.gd
## Talk/look hooks: 8 townsfolk + 5 Bureau-Crabs talkable riders; patrons/clowns talkable=false; canon (Acts 1-2 =
## overheard chatter, never addressed; Act 3 = they address the Watcher).
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 10: await process_frame
	var hooks := GHNpcHooks.attach(w)
	var tf := hooks.filter(func(h): return h.get_meta("npc_kind") == "townsfolk")
	var cr := hooks.filter(func(h): return h.get_meta("npc_kind") == "crab")
	ok(tf.size() == 8, "8 townsfolk hooks (%d)" % tf.size())
	ok(cr.size() == 5, "5 Bureau-Crab hooks (%d)" % cr.size())
	ok(hooks.all(func(h): return h.get_meta("talkable") and String(h.look_text).length() > 10), "all talkable, with look text")
	var body = w.main.get_node("Townsfolk").npcs["FishermanOilskin"]
	ok(body.get_node_or_null("Hook_FishermanOilskin") != null, "hook rides on the townsperson")
	ok(String(tf[0].look_text).find(String(GHNpcHooks.entry(tf[0].get_meta("npc_id")).display)) >= 0, "look text describes them")
	for id in ["FishermanOilskin", "GirlPinafore", "BureauCrab_Nipper"]:
		var r := GHNpcHooks.respond(id, "", false)
		ok(r.talkable and r.text != "" and not r.to_player and r.player_text != "", "%s: Acts 1-2 overheard, not addressed" % id)
		var low := String(r.text).to_lower()
		ok(not (low.contains("revenant") or low.contains("ghost")), "%s: never sees the Revenant" % id)
		var r3 := GHNpcHooks.respond(id, "", true)
		ok(r3.to_player and r3.text != "", "%s: Act 3 addresses the Watcher" % id)
	for k in [["Hook", "patron"], ["Brisket", "clown"]]:
		var r := GHNpcHooks.respond(k[0], k[1], false)
		ok(not r.talkable and r.text == "" and GHNpcHooks.entry(k[0], k[1]).has("overheard"), "%s: same hook, talkable=false" % k[0])
	var ro := GHNpcHooks.respond("OctopusLibrarian", "librarian", false)
	ok(ro.talkable and ro.text == GHNpcHooks.LIBRARIAN_LINE and ro.speaker == "Octopus Librarian", "Octopus Librarian talks with her placeholder line")
	print("RESULT: %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	quit(fails)
