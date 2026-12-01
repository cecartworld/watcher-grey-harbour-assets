extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_lighthouse_interior.gd
## CEC t361u: the lighthouse is bigger on the inside. The exterior tower stays put; a door on its
## +Z face (the interior model's door gap faces Godot +Z) uses the shop interior_door pocket.
## The spiral stair is a look hotspot. Known concept gaps stay in the GLB.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c:
		fails += 1

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	const LH_PATH := "res://game/layout/lighthouse_interior.gd"
	ok(ResourceLoader.exists(LH_PATH), "lighthouse interior script loads")
	if not ResourceLoader.exists(LH_PATH):
		_finish()
		return
	var LH = load(LH_PATH)
	OS.set_environment("GH_LIGHTHOUSE_INTERIOR", "0")
	var dummy := Node3D.new()
	root.add_child(dummy)
	ok(not LH.enabled(), "GH_LIGHTHOUSE_INTERIOR=0 disables the layer")
	ok(LH.apply(dummy) == null, "apply is a no-op when disabled")
	dummy.free()
	OS.set_environment("GH_LIGHTHOUSE_INTERIOR", "")
	ok(LH.enabled(), "layer is on when the toggle is unset")

	var hooks_src := FileAccess.get_file_as_string("res://game/npc/npc_hooks.gd")
	for layer in ["GHBoothHelpline.attach", "GHLookout.attach", "GHLookoutForest.attach", "GHStairRepair.attach", "GHHaltDepot.attach", "GHCaveFoliage.attach", "GHLens.attach", "GHCoinTelescope.attach", "GHCrate.attach", "GHLiefStand.attach", "GHLibraryLoop.attach", "GHOldManCover.attach", "GHCliffFoliage.attach", "GHThicketIvy.attach", "GHCliffWindows.attach", "GHPropDressing.attach", "GHPolyforkDressing.attach", "GHPolyforkExtras.attach", "GHWildlifeDressing.attach", "GHPierShells.attach", "GHGordoEmporium.attach", "GHPeninsulaExtension.attach", "GHLighthouseInterior.attach", "GHTroupeCamp.attach", "GHFinkmanBeach.attach", "GHOldTobiasBench.attach", "GHIngridPlaza.attach", "GHWorldDetail.attach", "GHCarnivalPier.attach", "GHAlleyMood.attach", "GHBillboardRadio.attach", "GHBenchCorner.attach"]:
		ok(hooks_src.contains(layer), "npc_hooks still attaches " + layer)
	ok(hooks_src.find("GHWorldDetail.attach") < hooks_src.find("GHCarnivalPier.attach") and hooks_src.find("GHCarnivalPier.attach") < hooks_src.find("GHAlleyMood.attach"), "carnival hook order unchanged")
	ok(is_equal_approx(GHCarnivalPlay.DOME_CROWN_DY, 2.45), "Ferris dome-crown offset unchanged")

	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 15:
		await process_frame
	var lh := w.main.get_node_or_null("Harbour/GH_LHTower") as MeshInstance3D
	ok(lh != null and lh.mesh != null, "GH_LHTower mesh is still in the harbour")
	if lh == null:
		_finish()
		return
	var lc: Vector3 = (lh.global_transform * lh.get_aabb()).get_center()
	ok(Vector2(lc.x, lc.z).distance_to(Vector2(-150.0, -170.0)) < 8.0, "lighthouse still at LH4 (%.1f, %.1f)" % [lc.x, lc.z])
	ok(lh.get_parent() != null and not lh.is_queued_for_deletion(), "tower node was not removed")
	var kept_mesh: Mesh = lh.mesh
	var kept_surfaces := kept_mesh.get_surface_count()

	var layer := w.main.get_node_or_null("LighthouseInterior") as Node3D
	ok(layer != null, "LighthouseInterior layer is on main")
	ok(LH.attach(w) == layer, "attach is idempotent")
	ok(w.main.get_node_or_null("LighthouseInterior") == layer, "no second LighthouseInterior node")
	ok(lh.mesh == kept_mesh and lh.mesh.get_surface_count() == kept_surfaces, "tower mesh resource was not replaced")
	ok(not lh.visible, "original tower mesh is hidden, not deleted")
	var cut := layer.get_node_or_null("LighthouseDoorCut") as MeshInstance3D
	ok(cut != null and cut.visible and cut.mesh != null and cut.mesh != kept_mesh, "door opening is a separate mesh")
	ok(int(layer.get_meta("door_tris_removed", 0)) > 0, "door opening cuts the tower skin (%d tris)" % int(layer.get_meta("door_tris_removed", 0)))
	ok(layer.get_node_or_null("LighthouseDoorFrame") != null, "door frame added on the tower")

	var spot := w.main.find_child("SaucerSpot", true, false) as Node3D
	ok(spot != null and spot.global_position.distance_to(Vector3(-176.0, 1.55, -210.4)) < 0.05, "SaucerSpot stayed at (-176, 1.55, -210.4)")

	var door: Node3D = w.main.get_node_or_null("InteriorDoorLighthouse")
	ok(door != null and door.is_in_group("interior_sys"), "shop-style interior door on main")
	if door == null:
		_finish()
		return
	var face: Vector3 = door.get("DOOR")
	var approach: Vector3 = door.get("approach")
	ok(approach.dot(Vector3(0, 0, 1)) > 0.9, "outside door approaches from +Z, matching the interior door gap")
	ok(face.z > lc.z, "door is on the +Z side of the tower (face z %.1f, centre %.1f)" % [face.z, lc.z])
	ok(Vector2(face.x - lc.x, face.z - lc.z).length() < 8.0, "door sits on the tower, not out on the spit")
	ok(String(door.get("SCENE")) == "res://scenes/int_lighthouse.tscn", "door opens the lighthouse interior scene")
	ok(String(door.get("prefix")) == "INT_LIGHTHOUSE", "interior prefix INT_LIGHTHOUSE")
	ok((door.get("POCKET") as Vector3).distance_to(Vector3(900, 0, 0)) < 0.1, "interior parked at its own pocket")

	# The player can stand at the outside door, on the mound, and the trigger reaches them.
	var stand: Vector3 = door.get("exterior_spawn")
	w.place_player(stand + Vector3(0, 0.4, 0))
	for i in 40:
		await physics_frame
	var stood: Vector3 = w.player.global_position
	ok(stood.y > 1.0 and stood.y < 12.0, "stands at the outside door (y %.2f)" % stood.y)
	ok(Vector2(stood.x, stood.z).distance_to(Vector2(stand.x, stand.z)) < 1.6, "stand stays at the door (drift %.2f)" % Vector2(stood.x, stood.z).distance_to(Vector2(stand.x, stand.z)))

	door.enter()
	var entered := false
	for i in 240:
		await process_frame
		if door.inside and not door.busy:
			entered = true
			break
	ok(entered, "enter() opens the keeper interior")
	if not entered:
		_finish()
		return
	var inside_at: Vector3 = w.player.global_position
	ok(inside_at.distance_to(door.get("POCKET")) < 12.0, "player is in the pocket, not still on the spit (%.1f, %.1f, %.1f)" % [inside_at.x, inside_at.y, inside_at.z])
	ok(w.main.get("indoors_lock") == true, "town locked while inside, shop-style")
	var room: Node3D = door.get("interior")
	ok(room != null and room.get_node_or_null("Room") != null, "existing interior GLB is instanced as Room")
	ok(room.find_child("Hatch", true, false) == null, "no lamp-room hatch was invented")
	var stair := room.find_child("StairLook", true, false) as GHHotspot
	ok(stair != null and stair.look_text.length() > 8, "spiral stair is a look hotspot")
	ok(room.find_child("StairWalk", true, false) == null, "stair is not a new walk system")

	# Ground floor: the demo walks by target, the same path a click uses. -Z is into the room.
	var y0: float = (w.player as Node3D).global_position.y
	w.walk_to((w.player as Node3D).global_position + Vector3(0, 0, -1.6))
	for i in 100:
		await physics_frame
	var walked: Vector3 = w.player.global_position
	ok(walked.y > y0 - 0.4 and walked.y < 1.2, "stays on the ground floor while walking (y %.2f)" % walked.y)
	ok(walked.z < inside_at.z - 0.4, "walks into the keeper's room (dz %.2f)" % (inside_at.z - walked.z))

	# Leave back through the same door, after the shop cooldown.
	for i in 90:
		await process_frame
	door.leave()
	var left := false
	for i in 240:
		await process_frame
		if not door.inside and not door.busy:
			left = true
			break
	ok(left, "leave() returns from the interior")
	if left:
		for i in 30:
			await physics_frame
		var back: Vector3 = w.player.global_position
		ok(Vector2(back.x, back.z).distance_to(Vector2(stand.x, stand.z)) < 2.0, "exit stands at the same outside door (%.1f, %.1f)" % [back.x, back.z])
		ok(back.y > 1.0 and back.y < 12.0, "exit stands on the mound (y %.2f)" % back.y)
		ok(w.main.get("indoors_lock") == false, "town unlocked after exit")
	_finish()

func _finish() -> void:
	print("RESULT: %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	quit(fails)
