extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_gordo_emporium.gd
## Great Gordo's Sweet Emporium shell + back-room lab in west yard C1.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1

func _init() -> void: _run.call_deferred()

func _run() -> void:
	OS.set_environment("GH_SHIP_DEPART", "0")
	OS.set_environment("GH_GORDO_EMPORIUM", "0")
	var dummy := Node3D.new()
	root.add_child(dummy)
	ok(not GHGordoEmporium.enabled(), "GH_GORDO_EMPORIUM=0 disables the layer")
	ok(GHGordoEmporium.apply(dummy) == null, "apply is a no-op when disabled")
	dummy.free()
	OS.set_environment("GH_GORDO_EMPORIUM", "")
	ok(GHGordoEmporium.enabled(), "layer is on when the toggle is unset")

	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 20: await process_frame
	ok(w.main.has_meta("gordo_emporium") and w.main.get_meta("gordo_emporium") == true, "layout_v3 applied GHGordoEmporium")
	var layer := w.main.get_node_or_null("GordoEmporium") as GHGordoEmporium
	ok(layer != null, "GordoEmporium node is on main")
	if layer == null:
		print("RESULT: FAIL (%d)" % fails); quit(fails); return
	ok(GHGordoEmporium.attach(w) == layer, "attach is idempotent")
	ok(w.main.get_node_or_null("GordoEmporium") == layer, "no second GordoEmporium node")

	var origin := layer.get_node_or_null("Emporium_RoomOrigin") as Node3D
	ok(origin != null, "Emporium_RoomOrigin exists")
	ok(origin.global_position.distance_to(GHGordoEmporium.ORIGIN_WORLD) < 0.01, "origin world (%.2f, %.2f, %.2f)" % [origin.global_position.x, origin.global_position.y, origin.global_position.z])
	ok(is_equal_approx(origin.rotation_degrees.y, GHGordoEmporium.YAW_DEG), "single yaw on RoomOrigin is %.1f deg" % origin.rotation_degrees.y)
	ok(is_zero_approx(GHGordoEmporium.YAW_DEG), "yaw 0: local +Z is world +Z (into the shop / north)")

	var gordo := origin.get_node_or_null("Gordo_Anchors/GordoSpot") as Marker3D
	ok(gordo != null, "GordoSpot is required and present")
	if gordo:
		var want := GHGordoEmporium.local_to_world(Vector3(0, 0, 3.85))
		ok(gordo.position.distance_to(Vector3(0, 0, 3.85)) < 0.01, "GordoSpot local (0, 0, 3.85)")
		ok(gordo.global_position.distance_to(want) < 0.05, "GordoSpot world (%.2f, %.2f, %.2f)" % [gordo.global_position.x, gordo.global_position.y, gordo.global_position.z])

	var shop_names := ["GordoSpot", "FlabberghastSpot", "Counter", "JarCabinet", "LabDoor", "BackWallDoor", "Cart", "Chalkboard", "SideCounter", "HangingLantern", "Posters", "CounterBell", "GordoSlate"]
	for nm in shop_names:
		var node := origin.get_node_or_null("Gordo_Anchors/%s" % nm)
		ok(node is Marker3D, "shop anchor %s" % nm)
		if node:
			ok(origin.is_ancestor_of(node), "%s is under Emporium_RoomOrigin" % nm)
			ok(node.get_script() == null, "%s has no script" % nm)
	var lab_names := ["CopperCauldrons", "MarbleTable", "TaffyPuller", "BrickWalls", "FlabberghastLab", "HangingLantern", "Posters"]
	for nm in lab_names:
		ok(origin.get_node_or_null("Lab_Anchors/%s" % nm) is Marker3D, "lab anchor %s" % nm)

	var back := origin.get_node_or_null("Gordo_Anchors/BackWallDoor") as Marker3D
	ok(back != null and bool(back.get_meta("locked")) == true, "BackWallDoor is a locked marker")
	ok(back.get_script() == null, "BackWallDoor has no script")
	ok(back.get_child_count() == 0, "BackWallDoor has no child areas or hooks")
	ok(not layer.has_method("unlock") and not layer.has_method("open_door") and not layer.has_method("unlock_back_wall"), "layer has no BackWallDoor unlock code")

	var bell := origin.get_node_or_null("Gordo_Anchors/CounterBell") as Marker3D
	var slate := origin.get_node_or_null("Gordo_Anchors/GordoSlate") as Marker3D
	ok(bell != null, "CounterBell marker is present")
	ok(slate != null, "GordoSlate marker is present")
	if bell:
		ok(is_equal_approx(bell.position.y, 0.95), "CounterBell sits on the counter top (y %.2f)" % bell.position.y)
		ok(bell.position.x > -1.60 and bell.position.x < 1.40 and bell.position.z > 3.35 and bell.position.z < 3.80, "CounterBell is on the counter footprint (%.2f, %.2f)" % [bell.position.x, bell.position.z])
		var register := Vector3(-1.32, 0.95, 3.57)  # Arthur's cash register, not a marker
		var bell_reg := Vector2(bell.position.x, bell.position.z).distance_to(Vector2(register.x, register.z))
		ok(bell_reg >= 0.70, "CounterBell is clear of the register (%.2f m)" % bell_reg)
		# Gordo's counter reach: Arthur keeps x -0.5..0.4 clear for his hands on the top
		ok(bell.position.x < -0.50 - 0.20 or bell.position.x > 0.40 + 0.20, "CounterBell is outside Gordo's counter reach (x -0.5..0.4)")
		var gordo_reach := Vector2(0.0, 3.80)
		var bell_gordo := Vector2(bell.position.x, bell.position.z).distance_to(gordo_reach)
		ok(bell_gordo >= 0.70, "CounterBell has free room from Gordo's reach (%.2f m)" % bell_gordo)
		ok(bell.get_child_count() == 0, "CounterBell has no child areas or hooks")
	if slate:
		ok(slate.position.y >= 1.45 and slate.position.y <= 1.70, "GordoSlate is at about eye height (y %.2f)" % slate.position.y)
		var near_wall: bool = abs(slate.position.z - 4.90) <= 0.15 or abs(slate.position.x) >= 1.95
		ok(near_wall, "GordoSlate is on a wall")
		var to_counter := Vector2(slate.position.x, slate.position.z).distance_to(Vector2(-0.1, 3.575))
		ok(to_counter <= 2.20, "GordoSlate is near the counter (%.2f m)" % to_counter)
		ok(slate.get_child_count() == 0, "GordoSlate has no child areas or hooks")
	# Inspira's lab-door puzzle also names Cookie's key, the kettle and the scale — no markers for those.
	ok(origin.find_child("CookieKey", true, false) == null and origin.find_child("CookiesKey", true, false) == null, "no Cookie key marker")
	ok(origin.find_child("Kettle", true, false) == null, "no kettle marker")
	ok(origin.find_child("Scale", true, false) == null, "no scale marker")

	var fp := GHGordoEmporium.footprint_aabb()
	ok(fp.position.x >= GHGordoEmporium.C1_X.x - 0.01 and fp.position.x + fp.size.x <= GHGordoEmporium.C1_X.y + 0.01, "footprint x inside C1 (%.2f..%.2f)" % [fp.position.x, fp.position.x + fp.size.x])
	ok(fp.position.z >= GHGordoEmporium.C1_Z.x - 0.01 and fp.position.z + fp.size.z <= GHGordoEmporium.C1_Z.y + 0.01, "footprint z inside C1 (%.2f..%.2f)" % [fp.position.z, fp.position.z + fp.size.z])

	# TideLineBottle + walk path stay clear of the yard / shell.
	ok(not GHGordoEmporium.xz_in_aabb(GHGordoEmporium.TIDE_LINE_BOTTLE, fp, GHGordoEmporium.TIDE_CLEAR_M), "TideLineBottle (%.2f, %.2f) is clear of the emporium (pad %.0f m)" % [GHGordoEmporium.TIDE_LINE_BOTTLE.x, GHGordoEmporium.TIDE_LINE_BOTTLE.z, GHGordoEmporium.TIDE_CLEAR_M])
	var blocked := 0
	for p in GHGordoEmporium.tide_line_bottle_path():
		if GHGordoEmporium.xz_in_aabb(p, fp, 1.0):
			blocked += 1
			print("FAIL tide-path point inside footprint: (%.2f, %.2f)" % [p.x, p.z])
	ok(blocked == 0, "TideLineBottle walk path stays clear of the emporium")

	# Off the Eighth Channel stage keep-out (x 39-51, z 26.5-37).
	ok(fp.position.x + fp.size.x < 39.0 or fp.position.x > 51.0 or fp.position.z + fp.size.z < 26.5, "footprint off the Eighth Channel stage")

	# Stand / walk: stoop, shop floor, around the counter, through LabDoor, into the lab.
	var stands := [
		["stoop", Vector3(-47.0, 0.6, 26.40)],
		["shop floor inside the front door", Vector3(-47.0, 0.6, 27.80)],
		["east aisle by the counter", Vector3(-45.30, 0.6, 30.40)],
		["LabDoor opening", Vector3(-45.35, 0.6, 31.70)],
		["lab floor", Vector3(-47.0, 0.6, 33.70)],
	]
	for s in stands:
		w.place_player(s[1])
		for i in 30: await physics_frame
		var got: Vector3 = w.player.global_position
		var drift := Vector2(got.x, got.z).distance_to(Vector2(s[1].x, s[1].z))
		ok(got.y > -0.3 and got.y < 2.0, "stands at %s (y %.2f)" % [s[0], got.y])
		ok(drift < 1.5, "stand drift at %s is %.2f m" % [s[0], drift])

	ok(w.main.get_node_or_null("CarnivalPier") == null, "CarnivalPier is not spawned in the default demo")
	print("RESULT: %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	quit(fails)
