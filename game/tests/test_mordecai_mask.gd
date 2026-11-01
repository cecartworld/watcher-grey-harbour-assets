extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_mordecai_mask.gd
## P2.274 (CEC approved 2026-11-01): give I.prize_mask (P2.240) to Mordecai Crowley -> J.rummage_ship early (P2.52).
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func _init() -> void: _run.call_deferred()
func _run() -> void:
	GHJournal.store_override = {"entries": [], "hints": {}}
	var cfg := ConfigFile.new(); cfg.load("res://game/popochiu_data.cfg")
	ok(cfg.has_section_key("inventory_items", "PrizeMask"), "PrizeMask registered as an inventory item")
	var res: Resource = load(String(cfg.get_value("inventory_items", "PrizeMask", "")))
	ok(res != null and load(String(res.get("scene"))) is PackedScene, "PrizeMask item scene loads")
	ok(not GHJournal.def("rummage_ship").is_empty(), "journal entry rummage_ship exists")
	var r := GHMordecaiMask.respond(false)
	ok(not r.gives and r.line == GHMordecaiMask.WANT, "no mask: Mordecai says he wants it, nothing given")
	ok(not GHJournal.has_entry("rummage_ship"), "no ship mooring without the mask")
	r = GHMordecaiMask.respond(true)
	ok(r.gives and r.line == GHMordecaiMask.THANKS, "with the mask: he takes it")
	ok(await GHMordecaiMask.give(null, false), "give grants the favour once")
	ok(GHJournal.has_entry("rummage_ship"), "J.rummage_ship inked early")
	ok(not await GHMordecaiMask.give(null, false), "second give does nothing")
	ok(GHMordecaiMask.respond(true).line == GHMordecaiMask.AFTER and not GHMordecaiMask.respond(true).gives, "after: square, no second trade")
	var room_src := FileAccess.get_file_as_string("res://game/rooms/arcade/room_arcade.gd")
	ok(room_src.contains("Mordecai_Crowley") and room_src.contains("GHMordecaiMask.give(I)"), "Arcade room wires Mordecai's Talk/Give")
	print("RESULT: %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	quit(fails)
