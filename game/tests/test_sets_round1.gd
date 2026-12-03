extends SceneTree
## Headless: godot --headless --fixed-fps 60 --path game -s res://tests/test_sets_round1.gd
## Brautigan sets Round 1 (3 Dec 2026): A1-PL2 lunch table + Thomasina's walk, A1-PL6 Act 1 boundary,
## A1-PL5 Emporium door. (The pail move is in test_old_tobias_bench.gd.)
var fails := 0
var w: Node3D
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func _init() -> void: _run.call_deferred()

func walk(p: Vector3, limit := 30.0) -> Vector3:
	w.walk_to(p)
	var t := 0.0
	while w.target != Vector3.INF and t < limit:
		await physics_frame
		t += 1.0 / 60.0
	w.target = Vector3.INF
	return w.player.global_position

func near(a: Vector3, b: Vector3, d := 0.7) -> bool:
	return Vector2(a.x - b.x, a.z - b.z).length() < d

func _run() -> void:
	OS.set_environment("GH_SHIP_DEPART", "0")
	for env in ["GH_ACT1_BOUNDARY", "GH_BUREAU_LUNCH_TABLE", "GH_EMPORIUM_DOOR"]:
		OS.set_environment(env, "0")
	ok(not GHAct1Boundary.enabled() and not GHBureauLunchTable.enabled() and not GHEmporiumDoor.enabled(), "env toggles turn the three layers off")
	for env in ["GH_ACT1_BOUNDARY", "GH_BUREAU_LUNCH_TABLE", "GH_EMPORIUM_DOOR"]:
		OS.set_environment(env, "")
	var g := root.get_node_or_null("Globals")
	if g: g.act = 1
	GHHarbourPass.set_granted(false)
	w = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 40: await process_frame
	GHNpcHooks.attach(w)
	GHNpcHooks.attach(w)   # idempotent
	for i in 20: await process_frame
	var m: Node3D = w.main
	var b: Node3D = m.get("bureau")

	# ---------------------------------------------------------------- A1-PL2 lunch table + Thomasina
	var lt := b.get_node_or_null("LunchTable") as GHBureauLunchTable
	ok(lt != null and b.find_children("LunchTable", "", true, false).size() == 1, "one LunchTable layer on the Bureau")
	if lt:
		var meshes := b.find_children("BUREAU_*", "MeshInstance3D", true, false).size()
		ok(meshes == 14, "no new BUREAU_* room meshes (%d)" % meshes)
		var roof := b.find_child("BUREAU_Roof", true, false) as MeshInstance3D
		ok(roof != null and not roof.visible, "open roof unchanged (clerks seen from above)")
		ok(lt.crab != null and lt.crab.name == "BureauCrab_Thomasina", "Thomasina = a reused Pinchley crab rig")
		ok(lt.hook != null and lt.hook.collision_layer != 0 and lt.hook.get_meta("handler") == lt, "lunch-table hotspot on layer 2")
		var tw := lt.table_world()
		var spot := b.find_child("BUREAU_LunchSpot", true, false) as MeshInstance3D
		var sab: AABB = spot.global_transform * spot.get_aabb()
		ok(sab.grow(0.05).has_point(tw), "hotspot sits on BUREAU_LunchSpot (%s)" % tw)
		ok(lt.state == "inside" and lt.crab.position.z < 0.255, "she waits just inside the front door (local z %.3f)" % lt.crab.position.z)
		var route := GHBureauLunchTable.route_points()
		ok(route.size() == 9 and route[2].is_equal_approx(Vector3(0.0, 0.108, 0.24)), "door -> ramp keys reused from crab_lunch_route.json")
		ok(String(lt.interact("lunch_table", "look")[0]) == GHBureauLunchTable.LOOK_TABLE, "Eye: plain table line")
		ok(String(lt.interact("lunch_table", "use")[0]) == GHBureauLunchTable.USE_EMPTY, "Hand on an empty table: a line, no dead end")
		ok(String(lt.interact("receptionist", "look")[0]).begins_with("Thomasina Pâris"), "Eye on Thomasina names her")
		var placed := []
		lt.card_placed.connect(func(f): placed.append(f))
		var stamped := []
		lt.card_stamped.connect(func(f): stamped.append(f))
		var back := [0]
		lt.returned.connect(func(): back[0] += 1)
		# no lunch break while she runs
		b.set("_lunch_t", -1.0); b.set("lunch_in", 999.0)
		ok(lt.deliver("form8"), "deliver(form8) starts her walk")
		ok(not lt.deliver("form8"), "a second deliver while she is out is refused")
		var clips := {}
		var t := 0.0
		var max_lunch_hold := true
		while lt.state == "out" and t < 40.0:
			await process_frame
			t += 1.0 / 60.0
			if lt.anim: clips[lt.anim.current_animation] = true
		ok(lt.state == "at_table" and placed == ["form8"], "she reached the table and left the card (%.1f s)" % t)
		ok(lt.card_on_table() and String(lt.hook.look_text).contains("Form 8"), "Eye on the table now reads the Form 8 card")
		ok(not clips.keys().any(func(c): return String(c).ends_with("LunchBreak")), "Thomasina never plays a LunchBreak clip (%s)" % [clips.keys()])
		ok(clips.has(GHBureauLunchTable.CLIP_WALK), "walks with the Walk clip")
		var cw := lt.crab_world()
		ok(cw.distance_to(lt.table_world()) < 0.25, "standing at the table side (%.2f m)" % cw.distance_to(lt.table_world()))
		for seat in ["BureauCrab_Nipper", "BureauCrab_Pinchley"]:
			var r = JSON.parse_string(FileAccess.get_file_as_string(GHBureauLunchTable.ROUTE))
			var s: Array = r.lunch_spot.seats[seat].local
			var sp := Vector3(float(s[0]), float(s[2]), -float(s[1]))
			ok(lt.crab.position.distance_to(sp) > 0.12, "clear of %s's lunch seat (%.2f local)" % [seat, lt.crab.position.distance_to(sp)])
		var used := []
		lt.card_used.connect(func(f): used.append(f))
		lt.interact("lunch_table", "use")
		ok(used == ["form8"], "Hand on the card -> card_used (A1-TH15 close-up hook)")
		ok(lt.collect(), "collect() takes the card back")
		t = 0.0
		while back[0] == 0 and t < 40.0:
			await process_frame
			t += 1.0 / 60.0
		ok(stamped == ["form8"] and lt.stamped and lt.card.has_node("Stamp"), "card stamped at the table")
		ok(back[0] == 1 and lt.state == "inside" and lt.crab.position.is_equal_approx(GHBureauLunchTable.STATION), "she walked back in (%.1f s)" % t)
		lt.clear_card()
		ok(not lt.card_on_table(), "clear_card() for the item hand-off")
		# lunch pair still run their own loop; she waits for them
		b.call("start_lunch")
		ok(lt.deliver("form12") and lt.state == "inside" and lt.queued == "deliver", "during a lunch break she waits inside")
		b.set("_lunch_t", -1.0)
		for i in 3: await process_frame
		ok(lt.state == "out", "...and sets out once the lunch pair is done")
		t = 0.0
		while lt.state == "out" and t < 40.0:
			await process_frame; t += 1.0 / 60.0
		ok(float(b.get("lunch_in")) >= 7.9, "next lunch break held off while she is outside")
		lt.state = "at_table"; lt._t = GHBureauLunchTable.WAIT_S
		for i in 3: await process_frame
		ok(lt.state == "back" and lt.card_on_table(), "nobody signs: she goes back in after WAIT_S, card stays (no dead end)")

	# ---------------------------------------------------------------- A1-PL5 Emporium door
	var dr := m.find_child("EmporiumDoor", true, false) as GHEmporiumDoor
	ok(dr != null, "EmporiumDoor in the 1.8 m front gap")
	if dr:
		ok(dr.locked and not (dr.body.get_child(0) as CollisionShape3D).disabled, "locked before P1.06, leaf collider on")
		ok(dr.interact("emporium_door", "look") == [GHEmporiumDoor.LOOK_LOCKED], "plain Eye line")
		ok(dr.interact("emporium_door", "use") == [GHEmporiumDoor.USE_LOCKED], "Hand: Locked.")
		var glow := false
		for mi in dr.find_children("*", "MeshInstance3D", true, false):
			var mat := (mi as MeshInstance3D).material_override as StandardMaterial3D
			if mat and (mat.emission_enabled or mat.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED): glow = true
		ok(not glow and dr.find_children("*", "Light3D", true, false).is_empty() and dr.card.shaded, "no glow (no emission, unshaded or light)")
		var sp := w.get_world_3d().direct_space_state
		var o := GHGordoEmporium.local_to_world(Vector3(0, 1.0, -1.0))
		var i2 := GHGordoEmporium.local_to_world(Vector3(0, 1.0, 1.0))
		var h := sp.intersect_ray(PhysicsRayQueryParameters3D.create(o, i2, 1))
		ok(not h.is_empty() and h.collider == dr.body, "the doorway is shut to walking")
		GHHarbourPass.set_granted(true)
		for i in 45: await process_frame
		ok(not dr.locked and (dr.body.get_child(0) as CollisionShape3D).disabled, "pass granted: unlocked, collider off")
		ok(absf(dr.leaves[0].rotation_degrees.y + 100.0) < 0.1 and absf(dr.leaves[1].rotation_degrees.y - 100.0) < 0.1, "both leaves swing in")
		ok(dr.hook.look_only and dr.hook.walk_to.z > GHGordoEmporium.ORIGIN_WORLD.z, "left-click now walks in")
		await physics_frame
		h = sp.intersect_ray(PhysicsRayQueryParameters3D.create(o, i2, 1))
		ok(h.is_empty() or h.collider != dr.body, "doorway open to walking")
		GHHarbourPass.set_granted(false)
		for i in 45: await process_frame
		ok(dr.locked, "re-locks if the flag is cleared (tests / reload)")

	# ---------------------------------------------------------------- A1-PL6 Act 1 boundary
	var bd := m.get_node_or_null("Act1Boundary") as GHAct1Boundary
	ok(bd != null, "Act1Boundary attached")
	if bd:
		ok(bd.active(), "active in Act 1 without the pass")
		for p in [Vector3(30, 0, 28), Vector3(39.26, -0.36, 31.5), Vector3(34, -1, 21), Vector3(0, 0, -43.0), Vector3(0.6, 0, -38.8), Vector3(0, 0, 10), Vector3(13, -1.6, 7), Vector3(10.8, -1.2, 7.4)]:
			ok(GHAct1Boundary.allowed(p), "allowed: %s (%s)" % [p, GHAct1Boundary.area_of(p)])
		for p in [Vector3(0, 0, 30), Vector3(-12, 0, -10), Vector3(-35, 0, -5), Vector3(15.5, 0.8, -8), Vector3(5, 0.4, 6), Vector3(-10, 0, 0.5), Vector3(-47, 0, 25), Vector3(-10, 0, 44), Vector3(10, 0, 30)]:
			ok(not GHAct1Boundary.allowed(p), "shut: %s" % p)
		var doors_off := true
		for nm in GHAct1Boundary.DOORS:
			var d := m.get_node_or_null(nm)
			if d and bool(d.get("enabled")): doors_off = false
		ok(doors_off, "Tavern / Times / Arcade doors held shut")
		# the open route: beach -> quay -> Pier 3 end (no dead end)
		w.place_player(Vector3(30, 0.2, 28))
		for i in 20: await physics_frame
		var route := [Vector3(24, 0, 28), Vector3(21, 0, 28), Vector3(20.5, 0, 30.5), Vector3(19.5, 0, 32.5), Vector3(18, 0, 31), Vector3(18, 0, 22), Vector3(12, 0, 22), Vector3(6, 0, 22), Vector3(0, 0, 22), Vector3(0, 0, 17), Vector3(0, 0, 8), Vector3(0, 0, 1), Vector3(0, 0, -20), Vector3(-0.3, 0, -38.5)]
		var all_ok := true
		for p in route:
			var at := await walk(p)
			if not near(at, p): all_ok = false; print("  stuck at ", at, " going to ", p)
		ok(all_ok, "beach -> quay lane -> Pier 3 end walkable in Act 1")
		await walk(Vector3(-0.2, 0, -30))
		var b0 := bd.blocks
		var at1 := await walk(Vector3(-10, 0, -25.0), 8.0)
		ok(GHAct1Boundary.allowed(at1) and bd.blocks > b0, "west off Pier 3 (shack side) stays shut (stopped at %s)" % at1)
		for p in [Vector3(-0.2, 0, -28), Vector3(0, 0, -20), Vector3(0, 0, 1)]:
			await walk(p)
		ok(near(w.player.global_position, Vector3(0, 0, 1)), "...and walking back up the pier still works")
		b0 = bd.blocks
		var at2 := await walk(Vector3(-10, 0, 1.0), 8.0)
		ok(at2.x >= -1.46 and bd.blocks > b0, "boardwalk west of Pier 3 stays shut (x %.2f)" % at2.x)
		await walk(Vector3(0, 0, 6))
		b0 = bd.blocks
		var at3 := await walk(Vector3(6, 0, 6), 8.0)
		ok(at3.x <= 1.46 and bd.blocks > b0, "Market deck stays shut (x %.2f)" % at3.x)
		for p in [Vector3(0, 0, 6), Vector3(0, 0, 17), Vector3(0, 0, 22)]:
			await walk(p)
		b0 = bd.blocks
		var at4 := await walk(Vector3(0, 0, 30), 8.0)
		ok(at4.z <= 23.41 and bd.blocks > b0, "plaza / town stays shut (z %.2f)" % at4.z)
		GHHarbourPass.set_granted(true)
		await physics_frame
		var at5 := await walk(Vector3(0, 0, 26), 10.0)
		ok(near(at5, Vector3(0, 0, 26), 0.8), "with the pass the town opens (%s)" % at5)
		doors_off = false
		for nm in GHAct1Boundary.DOORS:
			var d := m.get_node_or_null(nm)
			if d and bool(d.get("enabled")): doors_off = true
		ok(doors_off, "interior doors restored")
		GHHarbourPass.set_granted(false)
		if g: g.act = 2
		await physics_frame
		ok(not bd.active(), "Act 2: boundary off")
		if g: g.act = 1
	print("RESULT: %s (%d)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(fails)
