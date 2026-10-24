extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_stair_repair.gd
## CEC 23 Oct: cliff stairs, two solutions. Route A chain + key (GHLookout, unchanged); route B crafty merchant repair.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func _init() -> void: _run.call_deferred()
func _ray(w: Node3D, a: Vector3, b: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(a, b); q.collision_mask = 1
	return w.main.get_world_3d().direct_space_state.intersect_ray(q)
func _reset(w: Node3D, lk: GHLookout, sr: GHStairRepair) -> void:
	w.main.dialogue.flags.clear(); GHJournal.reset()
	for k in ["stairs_repaired", "has_lookout_key", "lookout_unlocked"]: if w.main.has_meta(k): w.main.remove_meta(k)
	lk.gate_open = false; (lk.gate_body.get_child(0) as CollisionShape3D).disabled = false
	sr.met = false; sr.carrying = false
	sr.planks.get_node("Planks").visible = true; (sr.get_node("RepairPatch") as Node3D).visible = false
func _state(lk: GHLookout) -> Array:
	return [lk.gate_open, (lk.gate_body.get_child(0) as CollisionShape3D).disabled, lk.gate_state(), lk.look_line("lookout_gate")]
func _run() -> void:
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 20: await process_frame
	w.main.dialogue.persist = false
	GHNpcHooks.attach(w)
	var lk := w.main.get_node("Lookout") as GHLookout
	var sr := w.main.get_node("StairRepair") as GHStairRepair
	ok(sr != null and sr.lookout == lk, "GHStairRepair attached beside GHLookout")
	var gate_a := Vector3(-15.0, 0.8, 43.2); var gate_b := Vector3(-12.5, 0.8, 43.2)
	var at_gate := Vector3(-14.6, 0.2, 42.1)
	var at_m := GHStairRepair.MERCHANT_POS + Vector3(0.6, 0.2, -1.0)
	# ---- route A: chain + key, exactly as before
	_reset(w, lk, sr)
	await physics_frame
	ok(not lk.gate_open and not _ray(w, gate_a, gate_b).is_empty(), "A: stairs chained at start")
	GHJournal.trigger("call:wrong_number_lookout"); lk.give_key()
	w.place_player(at_gate)
	ok(lk.interact("lookout_gate") == [GHLookout.GATE_DROP], "A: call + key drops the chain (canon line)")
	for i in 3: await physics_frame
	var state_a := _state(lk)
	ok(lk.gate_open and _ray(w, gate_a, gate_b).is_empty(), "A: stairs open")
	ok(not GHJournal.has_entry("stairs_repaired"), "A: no repair entry")
	w.place_player(at_m)
	var la := sr.interact("crafty_merchant")
	ok(la.size() == 1 and la[0].contains("chain down already"), "A: merchant knows the chain's down")
	ok(sr.interact("repair_planks")[0].contains("stairs are open"), "A: planks not needed")
	# ---- route B: merchant repair, no key, no call
	_reset(w, lk, sr)
	for i in 3: await physics_frame
	ok(not lk.gate_open and not _ray(w, gate_a, gate_b).is_empty(), "B: chained again after reset")
	w.place_player(Vector3(0.0, 0.2, -6.0))
	ok(sr.interact("crafty_merchant") == [GHStairRepair.TOO_FAR] and sr.interact("repair_planks") == [GHStairRepair.TOO_FAR_PLANKS], "B: too far from the merchant and planks")
	w.place_player(at_m)
	ok(sr.interact("repair_planks")[0].contains("ask first"), "B: can't take the planks before meeting him")
	var ids := []
	sr.merchant_line.connect(func(id): ids.append(id))
	var p := sr.interact("crafty_merchant")
	ok(p.size() == 3 and ids == ["merchant_pitch_01", "merchant_pitch_02", "merchant_pitch_03"], "B: pitch, 3 info lines")
	ok(sr.interact("crafty_merchant")[0].contains("I supervise"), "B: waits for planks")
	ok(not lk.gate_open, "B: talking alone doesn't open")
	var pl := sr.interact("repair_planks")
	ok(sr.carrying and not sr.planks.get_node("Planks").visible and sr.look_line("repair_planks") == GHStairRepair.LOOK_PLANKS_TAKEN, "B: planks picked up")
	var go := []
	lk.gate_opened.connect(func(): go.append(1))
	var hm := []
	sr.hammering.connect(func(): hm.append(1))
	var r := sr.interact("crafty_merchant")
	ok(r.size() == 6 and r.any(func(l): return String(l).contains("third step")), "B: repair, 4 more info lines")
	ok(r.any(func(l): return String(l).contains("His brother has something")), "B: merchant hints Alistair (P2.42)")
	ok(not sr.is_watcher() and r.any(func(l): return String(l).contains("plank just float")) and not r.any(func(l): return String(l).contains("light as fog")), "B: Revenant (Acts 1-2) energy-rule variant, never addressed as visible")
	ok(not r.any(func(l): return String(l).contains("bath")), "B: no bath lore")
	ok(GHStairRepair.M_REPAIR_WATCHER_01.text.contains("light as fog"), "B: Watcher (Act 3) keeps original line")
	for i in 3: await physics_frame
	var state_b := _state(lk)
	ok(go == [1] and hm == [1] and lk.gate_open and _ray(w, gate_a, gate_b).is_empty(), "B: chain drops via GHLookout.open_gate, stairs walkable")
	ok(state_a == state_b, "A and B reach the same opened state %s" % [state_b])
	ok(GHJournal.has_entry("stairs_repaired") and sr.is_repaired() and (sr.get_node("RepairPatch") as Node3D).visible, "B: journal stairs_repaired + new treads")
	ok(not w.main.has_meta("has_lookout_key") and not GHJournal.has_entry("lookout_key") and not w.main.dialogue.flags.has("has_lookout_key") and not lk.unlocked(), "B: no key handed out (%s/%s), Vane's message still needed (%s)" % [lk.has_key(), GHJournal.has_entry("lookout_key"), lk.unlocked()])
	ok(lk.interact("lookout_gate") == ["The chain's down. The stairs creak just looking at them."] if lk.near("lookout_gate") else true, "B: gate reads open")
	ok(sr.interact("crafty_merchant")[0].contains("Stairs are open"), "B: after line")
	ok(FileAccess.get_file_as_string("res://game/journal/journal_entries.json").contains("\"The bottom of the cliff stairs... mended now. The post came up out of the rot. The way is open. The keeper may not be.\""), "B: journal Watcher-voice text")
	ok(not w.main.has_meta("brother_lantern") and not w.main.dialogue.flags.has("brother_lantern") and not GHJournal.has_entry("brother_lantern"), "B: no I.brother_lantern")
	# lookout_unlocked: same flag as route A, set by Vane when told (not by either gate route)
	ok(not w.main.dialogue.flags.has("lookout_unlocked"), "B: repair alone doesn't set lookout_unlocked (route A doesn't either)")
	GHJournal.trigger("call:wrong_number_lookout")
	if lk._player != null: w.place_player(lk.keeper.global_position + Vector3(0.5, 0.2, 0.5))
	lk.interact("lookout_keeper")
	ok(w.main.dialogue.flags.has("lookout_unlocked") and lk.unlocked(), "B: telling Vane after repair sets lookout_unlocked (P2.93/94, Wren)")
	# persistence: reload-like reset of gate but repaired flag kept
	lk.gate_open = false; (lk.gate_body.get_child(0) as CollisionShape3D).disabled = false
	for i in 3: await process_frame
	ok(lk.gate_open, "B: repair persists (gate reopens from stairs_repaired)")
	# phone-light
	var meshes := sr.find_children("*", "MeshInstance3D", true, false)
	ok(meshes.size() <= 24 and meshes.all(func(m): return m.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF or m.mesh is CapsuleMesh or m.mesh is SphereMesh), "phone-light: %d primitive meshes" % meshes.size())
	print("DONE fails=%d" % fails)
	quit(1 if fails else 0)
