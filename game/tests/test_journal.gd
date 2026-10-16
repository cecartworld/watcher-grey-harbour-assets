extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_journal.gd
## Clue -> journal entry -> gated lock (PSY-CORP crate, P2.16), Sirena ballads, overheard slang.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func _init() -> void: _run.call_deferred()
func _run() -> void:
	GHJournal.store_override = {"entries": [], "hints": {}}
	ok(GHJournal.defs().size() >= 9, "entries loaded (%d)" % GHJournal.defs().size())
	ok(GHJournal.defs().all(func(d): return d.id != "" and d.trigger != "" and d.text != ""), "every entry has id/trigger/text")
	var lock := GHCrateLock.new()
	var r := lock.try_code("7318")
	ok(not r.ok, "crate refuses the right code before the journal entry")
	ok(GHJournal.trigger("lens:blimp_window", false) == ["crate_code"], "blimp lens view inks crate_code")
	ok(GHJournal.has_entry("crate_code"), "has_entry")
	ok(not GHJournal.add_entry("crate_code", false), "no duplicate entry")
	ok(not lock.try_code("1234").ok, "wrong code still refused")
	r = lock.try_code("7-3-1-8")
	ok(r.ok and r.gives.size() == 3, "crate opens with journal code -> 3 neon jars")
	for i in [1, 2, 3]:
		ok(GHJournal.trigger("sirena:%d" % i, false).size() == 1, "Sirena ballad %d inks its lyric clue" % i)
	ok(GHJournal.trigger("overheard:BureauCrab_Nipper", false) == ["slang_hard_up"], "overheard crab -> slang_hard_up")
	GHNpcHooks.respond("OctopusLibrarian", "librarian", false)
	ok(GHJournal.has_entry("slang_scuttlebutt"), "NPC hook respond() writes the overheard entry")
	ok(GHJournal.trigger("sirena:1", false).is_empty(), "repeat event adds nothing")
	var cl := GHJournal.write_in(GHJournal.def("crate_code"))
	ok(cl != null and cl.get_child(0).text.contains("airship"), "write-in feedback toast")
	GHJournal.journal_add("P1.07", 2); GHJournal.journal_add("P1.07", 1)
	ok(GHJournal._store().hints["P1.07"] == 2, "journal_add keeps highest hint level")
	print("RESULT: %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	quit(fails)
