extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_act1_spine.gd
## Round 1 Act 1 spine: tide clock (A1-TH1), area gate (A1-PL6), rest spots (S2 / P1.04),
## P1.04-P1.06 chain, Watcher hand-over and the lens ask (A1-PE5).
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1

func _init() -> void: _run.call_deferred()

func _run() -> void:
	_clock_and_gate()
	_rest_and_watcher()
	_chain()
	_off_switch()
	await _world_hooks()
	print("RESULT %s (%d fails)" % ["OK" if fails == 0 else "FAIL", fails])
	quit(fails)

func _clock_and_gate() -> void:
	GHTideClock.reset()
	ok(GHTideClock.current() == "T_DAY1_LOW" and GHTideClock.reached("T_DAY1_LOW"), "start is T_DAY1_LOW")
	ok(not GHTideClock.reached("T_DAY1_HIGH") and not GHTideClock.reached("T_DAY1_DUSK"), "high and dusk are later")
	ok(GHAreaGate.open("beach") and GHAreaGate.open("pier3_end") and GHAreaGate.open("bureau_lunch"), "Act 1 ground is open")
	ok(not GHAreaGate.open("library") and not GHAreaGate.open("market") and not GHAreaGate.open("pier1") and not GHAreaGate.open("pier5"), "library, town and outer piers stay shut")
	ok(GHAreaGate.boundary_blocks("market") and GHAreaGate.try_enter("library").ok == false, "Brautigan hook blocks a shut area")
	ok(GHAreaGate.emporium_locked(), "Emporium stays locked until the pass")
	var early := GHTideClock.fire("T_DAY1_DUSK")
	ok(early.ok and GHTideClock.reached("T_DAY1_HIGH") and GHTideClock.current() == "T_DAY1_DUSK", "dusk cannot skip high")
	GHTideClock.reset()
	var bench := GHRestSpot.use("beach_bench")
	ok(not GHTideClock.reached("T_DAY1_HIGH") and bench[0] == GHRestSpot.NOTHING, "bench before F_LENSES does not raise the tide")
	GHTideClock.set_flag("F_LENSES")
	ok(GHRestSpot.offered("beach_bench"), "Sit and wait is offered once the lenses are open")
	var sat := GHRestSpot.use("beach_bench")
	ok(GHTideClock.current() == "T_DAY1_HIGH" and GHTideClock.reached("W_BOTTLE_1") and sat[0] != GHRestSpot.NOTHING, "bench after F_LENSES fires T_DAY1_HIGH and W_BOTTLE_1")
	ok(GHAreaGate.open("library") and not GHAreaGate.open("plaza"), "high tide opens the library only")
	ok(GHRestSpot.use("beach_bench")[0] == GHRestSpot.NOTHING and GHTideClock.current() == "T_DAY1_HIGH", "sitting again changes nothing")
	ok(not GHTideClock.fire("A3_NIGHT").ok and not GHTideClock.reached("A3_NIGHT"), "A3_NIGHT is not this round")
	for pair in [["tavern_hearth", "P2.12"], ["pier3_end", "P2.20"], ["pier4_end", "P2.20"], ["lookout_bench", "P2.36"], ["lief_rail", "P2.77"], ["lighthouse_beach", "P3.08"], ["p3_15", "P3.15"]]:
		ok(GHRestSpot.puzzle_for(pair[0]) == pair[1] and not GHRestSpot.offered(pair[0]), "%s is a hook for %s, not offered yet" % [pair[0], pair[1]])
	ok(not GHAreaGate.cast_visible("Finkman") and not GHAreaGate.cast_visible("OldTobias"), "Finkman and Old Tobias are out of Act 1")
	GHTideClock.fire("T_DAY1_DUSK")
	ok(GHTideClock.current() == "T_DAY1_DUSK" and GHAreaGate.open("plaza") and GHAreaGate.open("market") and GHAreaGate.open("arcade") and GHAreaGate.open("tavern"), "dusk opens A2.0 town")
	ok(not GHAreaGate.open("pier1") and not GHAreaGate.open("pier2") and not GHAreaGate.open("pier4"), "outer piers wait for the first Act 2 day")
	var day := GHTideClock.fire("T_DAY")
	ok(day.ok and GHTideClock.day() == 2 and GHTideClock.reached("W_CRATE") and GHAreaGate.open("pier1"), "first Act 2 day sets W_CRATE and opens pier 1")
	ok(GHTideClock.reached("W_FINKMAN_2") and GHTideClock.reached("W_MARKET_DAY") and GHTideClock.reached("W_PAPER_2"), "day flags W_FINKMAN, market day, paper")
	ok(GHAreaGate.cast_visible("Finkman") and GHAreaGate.cast_visible("OldTobias"), "the two return once Act 2 is open")
	var night := GHTideClock.fire("T_NIGHT")
	ok(night.ok and GHTideClock.reached("T_NIGHT_1"), "T_NIGHT_1 after dusk")
	ok(GHTideClock.fire("T_DEEP_NIGHT").ok and GHTideClock.reached("T_DEEP_NIGHT_1"), "T_DEEP_NIGHT follows a night")
	ok(not GHTideClock.fire("T_DEEP_NIGHT").ok, "deep night does not repeat until another night")

func _rest_and_watcher() -> void:
	GHTideClock.reset()
	GHJournal.reset()
	var take := GHAct1Chain.take_journal()
	ok(not take.ok and take.lines[0] == GHAct1Chain.CANT_LIFT, "the Revenant cannot lift the soggy journal")
	ok(GHAct1Chain.hover_journal() == "Tell the Watcher", "journal hover tells him")
	GHAct1Chain.spot_journal()
	var early := GHAct1Chain.talk_watcher()
	ok(early.ok and GHTideClock.has_item("I.journal") and early.lines[-1] == GHAct1Chain.KEEP_IT, "walk-over, wring-out, hand-over")
	ok("wring" in early.lines[0].to_lower() or "wrings" in " ".join(early.lines).to_lower(), "he wrings it out")
	ok(GHAct1Chain.talk_watcher().lines[0] == GHAct1Chain.KEEP_IT, "giving it back repeats the keep-it line")
	ok(not GHAct1Chain.lenses_ready() and GHAct1Chain.binoculars_blocked() == GHAct1Chain.BINOC_GAG, "binoculars stay his until the ask")
	ok(GHAct1Chain.hover_watcher() == "May I see what you see?", "the ask is the hover")
	var ask := GHAct1Chain.talk_watcher()
	ok(ask.ok and GHAct1Chain.lenses_ready() and GHTideClock.reached("F_LENSES"), "May I see what you see? sets F_LENSES")
	ok(GHAct1Chain.binoculars_blocked() == "", "after the ask the lenses rise")

func _chain() -> void:
	GHTideClock.reset()
	GHJournal.reset()
	GHAct1Chain.receptionist_play = Callable()
	var no := GHAct1Chain.offer_jelly()
	ok(not no.ok and no.lines[0] == GHAct1Chain.NO_NUMBER, "crabs won't talk without the lens view and a Jelly Joy")
	GHTideClock.set_flag("F_LENSES")
	GHAct1Chain.note_lunch_seen()
	ok(not GHAct1Chain.offer_jelly().ok, "the lunch view still needs the candy")
	GHAct1Chain.set_holding_jelly(true)
	var yes := GHAct1Chain.offer_jelly()
	ok(yes.ok and GHTideClock.current() == "T_DAY1_HIGH" and GHJournal.has_entry("slang_hard_up"), "P1.04: candy + lunch view, hard up, high tide")
	ok(GHAct1Chain.holding_jelly(), "the last Jelly Joy is kept until the sky event can restock")
	GHTideClock.reset()
	var shut: Dictionary = GHAct1Chain.forgive_salvoltar()
	ok(not shut.ok, "the library card waits for high tide")
	GHTideClock.fire("T_DAY1_HIGH")
	var paid := GHAct1Chain.forgive_salvoltar()
	ok(paid.ok and GHTideClock.has_item("I.tide_table") and GHTideClock.has_item("I.groten_bookmark") and GHJournal.has_entry("slang_scuttlebutt"), "P1.05 gives the tide table, the bookmark, scuttlebutt")
	var need: Variant = GHAct1Chain.give_item("TideTable", "lunch_table")
	ok(need != null and not GHTideClock.reached("T_DAY1_DUSK") and need.lines[0] == GHAct1Chain.ASK_JOURNAL, "Form 8 asks for the journal")
	GHTideClock.set_flag("I.journal")
	var held := [false]
	GHAct1Chain.receptionist_play = func(_form): held[0] = true
	var wait: Dictionary = GHAct1Chain.give_item("Journal", "lunch_table")
	ok(wait.waiting and held[0] and not GHTideClock.has_item("I.harbour_pass"), "Thomasina's builder owns the door-to-table beat")
	var card := GHAct1Chain.card_delivered()
	ok(card.ok and card.card.sign == "X" and card.card.text.contains("FORM 8"), "the notecard stub is left on the table")
	var signed := GHAct1Chain.sign_form()
	ok(signed.ok and GHTideClock.has_item("I.harbour_pass") and GHTideClock.current() == "T_DAY1_DUSK" and not GHAreaGate.emporium_locked(), "signing stamps the pass, dusk, Act 2, Emporium unlock")
	ok(signed.lines[0].contains("Pending"), "the stamp line keeps the pending gag")
	GHAct1Chain.receptionist_play = Callable()

func _off_switch() -> void:
	GHTideClock.reset()
	OS.set_environment("GH_ACT1_SPINE", "0")
	ok(GHAreaGate.open("pier5") and GHAreaGate.cast_visible("Finkman") and not GHRestSpot.offered("beach_bench") and not GHAreaGate.emporium_locked(), "GH_ACT1_SPINE=0 leaves the old flow alone")
	OS.set_environment("GH_ACT1_SPINE", "")

func _world_hooks() -> void:
	GHTideClock.reset()
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 8: await process_frame
	w.add_hotspots([["Old wooden bench", Vector3(36.5, 0.5, 30.6), Vector3(2, 1.2, 1), "An old wooden bench.", "", true, true]])
	GHNpcHooks.attach(w)
	for i in 5: await process_frame
	var bench: Node = w.main.get_node_or_null("Old_wooden_bench")
	ok(bench != null and String(bench.get_meta("rest_spot", "")) == "beach_bench", "the beach bench is the P1.04 rest spot")
	GHTideClock.set_flag("F_LENSES")
	var fb = w.main.get_node_or_null("FinkmanBeach")
	var ot = w.main.get_node_or_null("OldTobiasBench")
	ok(fb != null and not fb.visible and ot != null and not ot.visible, "Finkman and Old Tobias are not standing in Act 1")
	ok(fb.interact("showman", "look").size() >= 1, "their lines still answer when called")
	root.get_node("Globals").set("act", 2)
	for i in 3: await process_frame
	ok(fb.visible and ot.visible, "Act 2 shows them again")
	root.get_node("Globals").set("act", 1)
	var lunch: Node = w.main.get_node_or_null("Hook_LunchTable")
	var drawer: Node = w.main.get_node_or_null("Hook_CardDrawer")
	ok(lunch != null and drawer != null, "lunch table and card-drawer hooks are placed, no new room mesh")
	if w.main.get_node_or_null("Lens"):
		var lens = w.main.get_node("Lens")
		ok("bureau_lunch" in lens.offer_ids(), "the lunch-table lens view is on offer after the ask path is enabled")
	var room = load("res://rooms/demo/demo_room.gd")
	ok(room.default_command(bench) == room.V.USE, "left-click the bench sits and waits")
	ok(room.hover_for(bench) == "Sit and wait", "hover reads Sit and wait")
