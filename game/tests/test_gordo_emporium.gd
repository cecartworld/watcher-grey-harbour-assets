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

	var gordo: Marker3D = origin.get_node_or_null("Gordo_Anchors/GordoSpot") as Marker3D
	ok(gordo != null, "GordoSpot is required and present")
	if gordo:
		var want: Vector3 = GHGordoEmporium.local_to_world(GHGordoEmporium.GORDO_SPOT)
		ok(gordo.position.distance_to(GHGordoEmporium.GORDO_SPOT) < 0.01, "GordoSpot local (%.2f, %.2f, %.2f)" % [gordo.position.x, gordo.position.y, gordo.position.z])
		ok(gordo.global_position.distance_to(Vector3(-46.70, 0.0, 29.65)) < 0.05, "GordoSpot world (%.2f, %.2f, %.2f)" % [gordo.global_position.x, gordo.global_position.y, gordo.global_position.z])
		ok(gordo.global_position.distance_to(want) < 0.05, "GordoSpot matches local_to_world")
		ok(gordo.position.z < GHGordoEmporium.COUNTER_FRONT_Z, "GordoSpot is in front of the counter (z %.2f < %.2f)" % [gordo.position.z, GHGordoEmporium.COUNTER_FRONT_Z])
		ok(_faces_south(gordo), "GordoSpot faces south / the shop entrance")

	var flab: Marker3D = origin.get_node_or_null("Gordo_Anchors/FlabberghastSpot") as Marker3D
	ok(flab != null, "FlabberghastSpot is present")
	if flab:
		var fwant: Vector3 = GHGordoEmporium.local_to_world(GHGordoEmporium.FLABBERGHAST_SPOT)
		ok(flab.position.distance_to(GHGordoEmporium.FLABBERGHAST_SPOT) < 0.01, "FlabberghastSpot local (%.2f, %.2f, %.2f)" % [flab.position.x, flab.position.y, flab.position.z])
		ok(flab.global_position.distance_to(Vector3(-47.40, 0.0, 30.90)) < 0.05, "FlabberghastSpot world (%.2f, %.2f, %.2f)" % [flab.global_position.x, flab.global_position.y, flab.global_position.z])
		ok(flab.global_position.distance_to(fwant) < 0.05, "FlabberghastSpot matches local_to_world")
		ok(flab.position.z > GHGordoEmporium.COUNTER_BACK_Z, "FlabberghastSpot is behind the counter (z %.2f > %.2f)" % [flab.position.z, GHGordoEmporium.COUNTER_BACK_Z])
		ok(_faces_south(flab), "FlabberghastSpot faces south / the shop entrance")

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
		# Bell pose is unchanged (CEC t380u only moved the character spots).
		ok(bell.position.distance_to(Vector3(0.85, 0.95, 3.42)) < 0.01, "CounterBell still at (0.85, 0.95, 3.42)")
		var bell_gordo: float = Vector2(bell.position.x, bell.position.z).distance_to(Vector2(GHGordoEmporium.GORDO_SPOT.x, GHGordoEmporium.GORDO_SPOT.z))
		ok(bell_gordo >= 0.70, "CounterBell has free room from GordoSpot (%.2f m)" % bell_gordo)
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

	# Lane clearance (CEC t380u): player walk lane east of Gordo, local x 0.75..1.48.
	# Character keep-out uses a ~0.4 m radius; the live player capsule is ~0.28 m.
	var char_r: float = GHGordoEmporium.CHAR_RADIUS
	var need: float = char_r * 2.0
	var gxz: Vector2 = Vector2(GHGordoEmporium.GORDO_SPOT.x, GHGordoEmporium.GORDO_SPOT.z)
	var fxz: Vector2 = Vector2(GHGordoEmporium.FLABBERGHAST_SPOT.x, GHGordoEmporium.FLABBERGHAST_SPOT.z)
	# Closest point of the published lane (x 0.75..1.48, z 0.6..3.35) to Gordo.
	var lane_near: Vector2 = Vector2(clampf(gxz.x, GHGordoEmporium.LANE_X0, GHGordoEmporium.LANE_X1), clampf(gxz.y, 0.6, GHGordoEmporium.COUNTER_FRONT_Z))
	var lane_gordo: float = gxz.distance_to(lane_near)
	print("LANE_GORDO_MIN %.2f m (need %.2f m at x %.2f, z %.2f)" % [lane_gordo, need, lane_near.x, lane_near.y])
	# Usable strip inside the lane whose centre stays >= 0.8 m from Gordo.
	var clear_x0: float = gxz.x + need
	ok(clear_x0 < GHGordoEmporium.LANE_X1 - 0.05, "a keep-out-clear strip exists in the lane east of Gordo (from x %.2f to %.2f)" % [clear_x0, GHGordoEmporium.LANE_X1])
	print("LANE_WEST_EDGE %.2f m from Gordo at x %.2f; usable player-centre x starts at %.2f (published lane %.2f..%.2f)" % [
		lane_gordo, lane_near.x, clear_x0, GHGordoEmporium.LANE_X0, GHGordoEmporium.LANE_X1])

	# Path: entrance -> along the clear strip -> counter/CounterBell -> east aisle -> lab door.
	# Stays in or at the lip of the published lane, then through the lab opening.
	var path: Array = [
		["lane inside the front door", Vector3(1.20, 0.6, 1.00)],
		["lane east of Gordo", Vector3(1.20, 0.6, 2.85)],
		["counter / CounterBell approach", Vector3(1.12, 0.6, 3.20)],
		["east aisle past the counter", Vector3(1.30, 0.6, 3.90)],
		["LabDoor opening", Vector3(1.50, 0.6, 4.90)],
	]
	for p in path:
		var loc: Vector3 = p[1]
		var in_lane: bool = loc.x >= GHGordoEmporium.LANE_X0 - 0.05 and loc.x <= GHGordoEmporium.LANE_X1 + 0.05
		if loc.z <= GHGordoEmporium.COUNTER_FRONT_Z + 0.05:
			ok(in_lane, "%s is in the walk lane (x %.2f)" % [p[0], loc.x])
		var d_g: float = Vector2(loc.x, loc.z).distance_to(gxz)
		var d_f: float = Vector2(loc.x, loc.z).distance_to(fxz)
		ok(d_g >= need - 0.01, "%s is %.2f m from GordoSpot (>= %.2f)" % [p[0], d_g, need])
		ok(d_f >= need - 0.01, "%s is %.2f m from FlabberghastSpot (>= %.2f)" % [p[0], d_f, need])
		# Reach the bell: the approach point must be close enough to ring it.
		if String(p[0]).begins_with("counter"):
			var bell_xz: Vector2 = Vector2(0.85, 3.42)
			var to_bell: float = Vector2(loc.x, loc.z).distance_to(bell_xz)
			ok(to_bell <= 0.50, "counter approach can reach CounterBell (%.2f m)" % to_bell)

	# Flabberghast stays behind the counter and off the lab-door path (opening x 1.10..2.04 at z 4.90).
	var door_near: Vector2 = Vector2(clampf(fxz.x, GHGordoEmporium.LAB_DOOR_X0, GHGordoEmporium.LAB_OPEN_X1), 4.90)
	var flab_door: float = fxz.distance_to(door_near)
	ok(flab_door >= need, "FlabberghastSpot is %.2f m from the lab door opening (>= %.2f)" % [flab_door, need])
	var aisle_near: Vector2 = Vector2(clampf(fxz.x, GHGordoEmporium.LANE_X0, GHGordoEmporium.LANE_X1), clampf(fxz.y, GHGordoEmporium.COUNTER_BACK_Z, 5.20))
	var flab_aisle: float = fxz.distance_to(aisle_near)
	ok(flab_aisle >= need, "FlabberghastSpot is %.2f m from the east aisle / door path (>= %.2f)" % [flab_aisle, need])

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

	# Walk the lane path (physics). Markers have no collision; this checks walls / counter only.
	for p in path:
		var loc2: Vector3 = p[1]
		var world_p: Vector3 = GHGordoEmporium.local_to_world(Vector3(loc2.x, loc2.y, loc2.z))
		w.place_player(world_p)
		for i in 30: await physics_frame
		var got2: Vector3 = w.player.global_position
		var drift2: float = Vector2(got2.x, got2.z).distance_to(Vector2(world_p.x, world_p.z))
		ok(got2.y > -0.3 and got2.y < 2.0, "walks %s (y %.2f)" % [p[0], got2.y])
		ok(drift2 < 1.5, "walk drift at %s is %.2f m" % [p[0], drift2])

	ok(w.main.get_node_or_null("CarnivalPier") == null, "CarnivalPier is not spawned in the default demo")
	print("RESULT: %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	quit(fails)

func _faces_south(m: Marker3D) -> bool:
	# Godot forward is -Z; yaw 0 looks toward the shop entrance / south.
	var look: Vector3 = -m.global_transform.basis.z
	return Vector2(look.x, look.z).distance_to(Vector2(0.0, -1.0)) < 0.05
