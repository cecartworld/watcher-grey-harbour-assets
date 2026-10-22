extends SceneTree
## Headless: godot --path game -s res://tests/test_coin_telescope.gd
## CEC 22 Oct: Vane's coin telescope: gated on the lookout, first look free, then 1 Groten a look, polite refusal at 0.
const LS := preload("res://game/library/library_state.gd")
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 20: await process_frame
	GHLiefStand.store_override = {}
	LS.store_override = {}
	GHNpcHooks.attach(w)
	var sc := w.main.get_node_or_null("CoinTelescope") as GHCoinTelescope
	ok(sc != null, "CoinTelescope attached by GHNpcHooks")
	ok(sc.plate != null and sc.plate.text == "Property of The Bureau of Sand", "plate reads exactly 'Property of The Bureau of Sand'")
	ok(sc.plate.is_visible_in_tree(), "plate visible")
	var lk = w.main.get_node("Lookout")
	lk.gate_open = false
	if w.main.has_meta("lookout_unlocked"): w.main.remove_meta("lookout_unlocked")
	await process_frame
	ok(not sc.reachable() and not sc.clickable(), "lookout closed: telescope not clickable")
	ok(not sc.pay().ok and not GHCoinTelescope.first_used(), "lookout closed: no look, free look not spent")
	lk.gate_open = true
	await process_frame
	ok(sc.reachable() and sc.clickable(), "lookout reachable: telescope clickable")
	ok(sc.hotspot.get_meta("npc_kind") == "coin_telescope", "hotspot routed as coin_telescope")
	ok(sc.hotspot.collision_layer == 1 << (w.HOTSPOT_LAYER - 1), "hotspot on the click layer")
	GHLens.time_scale = 50.0
	LS.S().groten = 0
	var r: Dictionary = await sc.use("selkie_cave")
	ok(r.lines.size() == 2 and r.lines[0] == GHCoinTelescope.FREE_LINE, "first look is free even with 0 Groten")
	ok(LS.groten() == 0 and GHCoinTelescope.first_used(), "free look spent, nothing charged")
	ok(GHLiefStand.flag("telescope_saw_selkie_cave") and GHLiefStand.flag("selkie_cave_path"), "free first look reaches the cave (REQ + UNLOCK)")
	var r0: Dictionary = await sc.use("selkie_cave")
	ok(r0.lines == [GHCoinTelescope.REFUSE_LINE] and r0.view.is_empty(), "0 Groten: polite refusal, no view")
	ok(LS.groten() == 0, "refusal charges nothing (no negative Groten)")
	ok(String(GHCoinTelescope.REFUSE_LINE).find("kindly") >= 0, "refusal is polite")
	LS.S().groten = 3
	var r1: Dictionary = await sc.use("selkie_cave")
	ok(r1.lines[0] == GHCoinTelescope.PAID_LINE and not r1.view.is_empty(), "paid look opens the view")
	ok(LS.groten() == 2, "each look costs 1 Groten (3 -> 2)")
	await sc.use("selkie_cave")
	ok(LS.groten() == 1, "second paid look: 2 -> 1")
	LS.shelve()
	ok(LS.groten() >= 1, "shelving still pays (Groten source)")
	GHLens.time_scale = 1.0
	LS.store_override = null
	print("RESULT: %s (%d fails)" % ["OK" if fails == 0 else "FAILED", fails])
	quit(fails)
