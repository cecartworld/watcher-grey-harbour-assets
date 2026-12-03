extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_act_balance_low.gd
## CEC 19 Nov LOW act-balance: P3.02 captions + Act 3 crate, Bureau-Crab tax, Ferris look-ride,
## stall hotspots, Act 2 covered-wheel telescope tease. New canon lines stay PROPOSED.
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
	GHJournal.store_override = {"entries": [], "hints": {}}
	var g := root.get_node_or_null("Globals")
	if g: g.act = 1
	GHNpcHooks.attach(w)
	var tax_node: Node = w.main.get_node_or_null("BureauTax")
	if tax_node: tax_node.set_process(false)
	var hooks_src := FileAccess.get_file_as_string("res://game/npc/npc_hooks.gd")
	for layer in ["GHBoothHelpline.attach", "GHLookout.attach", "GHLookoutForest.attach", "GHStairRepair.attach", "GHHaltDepot.attach", "GHCaveFoliage.attach", "GHLens.attach", "GHCoinTelescope.attach", "GHCrate.attach", "GHLiefStand.attach", "GHLibraryLoop.attach", "GHOldManCover.attach", "GHCliffFoliage.attach", "GHThicketIvy.attach", "GHCliffWindows.attach", "GHPropDressing.attach", "GHPolyforkDressing.attach", "GHPolyforkExtras.attach", "GHWildlifeDressing.attach", "GHPierShells.attach", "GHGordoEmporium.attach", "GHPeninsulaExtension.attach", "GHTroupeCamp.attach", "GHFinkmanBeach.attach", "GHOldTobiasBench.attach", "GHIngridPlaza.attach", "GHWorldDetail.attach", "GHCarnivalPlay.attach", "GHAlleyMood.attach", "GHBillboardRadio.attach", "GHBenchCorner.attach"]:
		ok(hooks_src.contains(layer), "npc_hooks still attaches " + layer)
	ok(not hooks_src.contains("GHCarnivalPier"), "npc_hooks no longer mentions GHCarnivalPier")
	ok(hooks_src.find("GHWorldDetail.attach") < hooks_src.find("GHCarnivalPlay.attach") and hooks_src.find("GHCarnivalPlay.attach") < hooks_src.find("GHAlleyMood.attach"), "CarnivalPlay still sits between WorldDetail and AlleyMood")
	ok(GHHaltDepot.LOOKS["halt_board"].contains("Later"), "Halt board still chalks Later")
	ok(not FileAccess.get_file_as_string("res://game/layout/halt_depot.gd").contains("RETURN WHEN READY"), "Halt source left alone")
	# ---- photos + crate (hidden until Act 3)
	var tide := w.main.get_node_or_null("Act3Tideline") as GHAct3Tideline
	ok(tide != null, "Act3Tideline attached")
	tide.set_process(false)
	ok(not tide.visible, "tideline hidden before Act 3")
	ok(not tide.open_crate().ok, "crate does not open before Act 3")
	ok(not GHJournal.has_entry("crate_later_slate"), "opening early inks nothing")
	w.apply_act(3)
	tide.sync_act()
	for i in 8: await process_frame
	ok(tide.visible, "tideline shows in Act 3")
	for pair in [["photo_a", GHAct3Tideline.CAPTION_A, "messenger_photo_a"], ["photo_b", GHAct3Tideline.CAPTION_B, "messenger_photo_b"], ["photo_c", GHAct3Tideline.CAPTION_C, "messenger_photo_c"]]:
		var lines: Array = tide.interact(pair[0], "look")
		ok(lines.any(func(l): return String(l).contains(pair[1])), "%s look carries the caption" % pair[0])
		ok(GHJournal.has_entry(pair[2]) and String(GHJournal.def(pair[2]).status).contains("PROPOSED"), "%s journal PROPOSED" % pair[2])
		ok(String(GHJournal.def(pair[2]).text).contains(pair[1]), "%s journal keeps the caption" % pair[2])
	var opened: Dictionary = tide.open_crate()
	ok(opened.ok and tide.opened, "crate opens in Act 3")
	var joined := " ".join(opened.lines)
	for word in ["LATER", "ticket", "strip", "petal"]:
		ok(joined.to_lower().contains(word.to_lower()) if word != "LATER" else joined.contains("LATER"), "open names %s" % word)
	ok((tide.get_node("Crate/Stencil") as Label3D).text == "RETURN WHEN READY", "crate stencilled RETURN WHEN READY")
	for pair2 in [["slate", "crate_later_slate", "LATER"], ["ticket", "crate_undated_ticket", "Unpunched"], ["strip", "crate_blank_strip", "blank"], ["petal", "crate_rose_petal", "petal"]]:
		var look: Array = tide.interact(pair2[0], "look")
		ok(look.any(func(l): return String(l).to_lower().contains(String(pair2[2]).to_lower())), "%s look" % pair2[0])
		ok(GHJournal.has_entry(pair2[1]) and String(GHJournal.def(pair2[1]).status).contains("PROPOSED"), "%s PROPOSED" % pair2[1])
	ok(not GHJournal.has_entry("sentence_finished"), "crate does not gate P3.15")
	# ---- Bureau-Crab tax (pure step; Revenant never pays; Act 1 warns only)
	var bureau := w.main.get("bureau") as Node3D
	var centre: Vector3 = bureau.global_position
	var bench: Vector3 = GHLayoutV3.BENCH
	LS.S().groten = 4
	var st := GHBureauTax.fresh_state()
	var warn := GHBureauTax.evaluate(st, centre, centre, GHBureauTax.WARN_S, 1, true)
	ok(warn.kind == "warn" and warn.took == 0 and LS.groten() == 4, "Act 1 linger warns and takes nothing")
	ok(String(warn.line).contains("Loitering tax, if you please."), "Act 1 uses the crab's warning")
	var still := GHBureauTax.evaluate(st, centre, centre, GHBureauTax.CHARGE_S + 30.0, 1, true)
	ok(still.took == 0 and LS.groten() == 4 and still.kind != "charge", "Act 1 never charges")
	st = GHBureauTax.fresh_state()
	var immune := GHBureauTax.evaluate(st, centre, centre, GHBureauTax.WARN_S, 2, true)
	ok(immune.kind == "immune" and immune.took == 0 and LS.groten() == 4, "Act 2 Revenant is not charged")
	st = GHBureauTax.fresh_state()
	var rev3 := GHBureauTax.evaluate(st, centre, centre, GHBureauTax.WARN_S + GHBureauTax.CHARGE_S, 3, true)
	ok(rev3.took == 0 and LS.groten() == 4 and rev3.kind != "charge", "Revenant is never taxed, even in Act 3")
	st = GHBureauTax.fresh_state()
	var away := GHBureauTax.evaluate(st, centre + Vector3(0, 0, 12), centre, 30.0, 3, false)
	ok(away.kind == "clear" and LS.groten() == 4, "walking off the apron does nothing")
	var sat := GHBureauTax.evaluate(st, bench, centre, 30.0, 3, false)
	ok(sat.kind == "seated" and sat.took == 0 and LS.groten() == 4, "the far bench is not the apron")
	st = GHBureauTax.fresh_state()
	var w1 := GHBureauTax.evaluate(st, centre, centre, GHBureauTax.WARN_S, 3, false)
	ok(w1.kind == "warn" and w1.took == 0 and LS.groten() == 4, "Act 3 first linger is the free warning")
	ok(String(w1.line).contains("you'd best move or pay"), "Act 3 warning names the tax")
	var left := GHBureauTax.evaluate(st, centre + Vector3(0, 0, 12), centre, 1.0, 3, false)
	ok(left.kind == "clear" and LS.groten() == 4, "leaving after the warning is not a charge")
	var back := GHBureauTax.evaluate(st, centre, centre, GHBureauTax.CHARGE_S, 3, false)
	ok(back.kind == "charge" and back.took == 1 and LS.groten() == 3, "lingering again costs 1 Groten")
	LS.S().groten = 0
	st = GHBureauTax.fresh_state()
	LS.flags()["loiter_warn_day"] = LS.day()
	var broke := GHBureauTax.evaluate(st, centre, centre, GHBureauTax.CHARGE_S, 3, false)
	ok(broke.kind == "broke" and broke.took == 0 and LS.groten() == 0, "no Groten: nothing taken, no debt")
	LS.S().groten = 2
	var bought := GHBureauTax.buy_permit()
	ok(bought.ok and bought.paid == 1 and LS.groten() == 1 and GHBureauTax.has_permit(), "day permit costs 1 Groten")
	st = GHBureauTax.fresh_state()
	var held := GHBureauTax.evaluate(st, centre, centre, 40.0, 3, false)
	ok(held.kind == "permit" and held.took == 0 and LS.groten() == 1, "a day permit avoids the tax")
	LS.advance_day()
	ok(not GHBureauTax.has_permit(), "the permit is only for the day")
	var tax := w.main.get_node_or_null("BureauTax") as GHBureauTax
	ok(tax != null, "BureauTax attached on the apron")
	tax.set_process(false)
	tax.reset_stay()
	w.place_player(centre)
	var live := tax.step(GHBureauTax.WARN_S)
	ok(live.kind == "warn" and live.took == 0, "live apron step warns the Watcher once")
	# ---- Pier 4 is the only wheel; MiddlePier CarnivalPier is gone (CEC 2 Dec 2026, 7:54 AM PT)
	ok(w.main.get_node_or_null("CarnivalPier") == null, "no CarnivalPier / MiddlePier wheel node after layout + GHNpcHooks.attach")
	var play := w.main.get_node_or_null("CarnivalPlay") as GHCarnivalPlay
	var ferris := w.main.find_child("Pier4Ferris", true, false) as Node3D
	var top := ferris.get_node_or_null("Pier4_FerrisTop_Camera") as Marker3D if ferris else null
	var wheels: Array = w.main.find_children("Pier4Ferris", "Node3D", true, false)
	var named_wheels: Array = w.main.find_children("FerrisWheel", "Node3D", true, false)
	ok(wheels.size() == 1 and named_wheels.size() == 1, "exactly one Ferris wheel exists (Pier4Ferris=%d FerrisWheel=%d)" % [wheels.size(), named_wheels.size()])
	ok(play != null and ferris != null and top != null, "Pier 4 wheel and top camera are present")
	ok(GHPier4Ferris.HUB.is_equal_approx(Vector3(15.5, 11.0, -10.03)), "hub is the T-head centre (15.5, 11, -10.03)")
	ok(is_equal_approx(GHPier4Ferris.RADIUS, 9.0), "radius is 9")
	# The builder parents the wheel at the hub; accept either the node origin or a child at the hub.
	var hub_ok := ferris.global_position.distance_to(GHPier4Ferris.HUB) < 0.25
	if not hub_ok and named_wheels.size() == 1:
		hub_ok = (named_wheels[0] as Node3D).global_position.distance_to(GHPier4Ferris.HUB) < 0.25
	ok(hub_ok, "the one wheel sits on the Pier 4 T-head hub")
	ok(top.global_position.distance_to(GHPier4Ferris.HUB + Vector3(0, GHPier4Ferris.RADIUS, 0)) < 0.05, "view is Pier4_FerrisTop_Camera")
	play.set_process(false)
	GHLens.time_scale = 50.0
	LS.S().groten = 0
	var free_ride: Dictionary = await play.ride()
	ok(free_ride.ok and free_ride.free and free_ride.took == 0 and LS.groten() == 0, "first Ferris look is free")
	ok(free_ride.lines.has(GHCarnivalPlay.WHEELMAN), "wheelman line kept")
	ok((free_ride.eye as Vector3).distance_to(top.global_position) < 0.05, "the look is taken from the top camera")
	var spot := w.main.find_child("SaucerSpot", true, false) as Node3D
	ok(spot != null and spot.global_position.distance_to(Vector3(-176.0, 1.55, -210.4)) < 0.05, "SaucerSpot is at (-176, 1.55, -210.4)")
	var aim: Vector3 = free_ride.target
	ok(aim.is_equal_approx(play.look_target()), "the ride uses look_target()")
	ok(is_equal_approx(aim.x, spot.global_position.x) and is_equal_approx(aim.z, spot.global_position.z), "aim keeps the SaucerSpot xz")
	ok(aim.y > 3.0 and aim.y < 5.0 and is_equal_approx(aim.y, spot.global_position.y + GHCarnivalPlay.DOME_CROWN_DY), "dome crown y is SaucerSpot plus DOME_CROWN_DY (%.2f)" % aim.y)
	var dir: Vector3 = (aim - top.global_position).normalized()
	var live_eye: Vector3 = top.global_position + dir * 3.0
	var expect_eye := Vector3(13.43, 19.83, -12.20)
	ok(live_eye.distance_to(expect_eye) < 0.05, "live look eye is ~ (13.43, 19.83, -12.20) (got %.2f, %.2f, %.2f)" % [live_eye.x, live_eye.y, live_eye.z])
	var mid_body: Vector3 = Vector3(spot.global_position.x, spot.global_position.y + 0.38 * GHPeninsulaExtension.SAUCER_H, spot.global_position.z)
	var crown: Vector3 = aim
	var space: PhysicsDirectSpaceState3D = w.main.get_world_3d().direct_space_state
	var mid_hit: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(live_eye, mid_body, 1))
	var crown_hit: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(live_eye, crown, 1))
	var mid_clear: bool = mid_hit.is_empty() or live_eye.distance_to(mid_hit.position) > live_eye.distance_to(mid_body) - 0.6
	var crown_clear: bool = crown_hit.is_empty() or live_eye.distance_to(crown_hit.position) > live_eye.distance_to(crown) - 0.6
	ok(mid_clear, "centre mid-body ray from live eye is clear (hit=%s)" % [mid_hit.get("position", "none")])
	ok(crown_clear, "centre crown ray from live eye is clear (hit=%s)" % [crown_hit.get("position", "none")])
	print("LIVE_EYE ", live_eye, " AIM ", crown, " MID_BODY ", mid_body, " mid_hit=", mid_hit, " crown_hit=", crown_hit)
	var ride_text := " ".join(free_ride.lines).to_lower()
	ok(not ride_text.contains("saucer") and not ride_text.contains("disc"), "no saucer is built into the ride")
	ok(GHJournal.has_entry("ferris_saucer_spot") and GHJournal.has_entry("ferris_unseen_seat"), "top of the wheel inks the hollow and the unseen seat")
	ok(String(GHJournal.def("ferris_saucer_spot").status).contains("PROPOSED") and String(GHJournal.def("ferris_unseen_seat").status).contains("PROPOSED"), "Pier 4 lines PROPOSED")
	var pay_ride: Dictionary = await play.ride()
	ok(not pay_ride.ok and pay_ride.took == 0 and LS.groten() == 0, "second ride refuses at 0 Groten")
	LS.S().groten = 2
	var paid: Dictionary = await play.ride()
	ok(paid.ok and paid.took == 1 and LS.groten() == 1, "later ride costs 1 Groten for the pair")
	# ---- covered wheel is an Act 2 telescope view, not a ride
	var lens := w.main.get_node("Lens") as GHLens
	ok(not lens.telescope_views().has(GHCoinTelescope.COVERED_WHEEL_ID), "covered wheel is not an Act 3 view")
	w.act3 = false
	if g: g.act = 1
	ok(not lens.telescope_views().has(GHCoinTelescope.COVERED_WHEEL_ID), "covered wheel is not an Act 1 view")
	if g: g.act = 2
	ok(lens.telescope_views().has(GHCoinTelescope.COVERED_WHEEL_ID), "Act 2 offers the covered wheel")
	ok(GHLens.TELESCOPE_NAMES[GHCoinTelescope.COVERED_WHEEL_ID] == GHCoinTelescope.COVERED_WHEEL_NAME, "view name lives with the telescope")
	var lk = w.main.get_node("Lookout")
	lk.gate_open = true
	GHLens.time_scale = 50.0
	LS.S().groten = 3
	var scope := w.main.get_node("CoinTelescope") as GHCoinTelescope
	var seen: Dictionary = await scope.use(GHCoinTelescope.COVERED_WHEEL_ID)
	ok(seen.lines.has(GHCoinTelescope.COVERED_WHEEL_LINE) and LS.groten() == 2, "Act 2 tease costs a Groten and does not ride")
	ok(GHCoinTelescope.covered_wheel_at().is_equal_approx(GHPier4Ferris.HUB), "the tease aims at the Pier 4 hub")
	ok(String(GHCoinTelescope.COVERED_WHEEL_LINE).contains("Pier 4"), "the tease names Pier 4")
	ok(ferris.visible, "the Pier 4 wheel is restored after the tease")
	ok(GHLiefStand.flag(GHLens.saw_flag(GHCoinTelescope.COVERED_WHEEL_ID)), "tease sets telescope_saw_covered_wheel only")
	ok(w.main.get_node_or_null("CoveredWheelCanvas") == null, "canvas tease is not left in the world")
	ok(not String(GHCoinTelescope.COVERED_WHEEL_LINE).to_lower().contains("hemingway"), "no Hemingway")
	GHLens.time_scale = 1.0
	print("RESULT %s (%d fails)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(1 if fails else 0)
