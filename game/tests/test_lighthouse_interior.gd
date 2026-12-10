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
	ok(layer.get_node_or_null("LighthouseDoorFrame") != null, "timber door casing on the tower")
	if cut == null or cut.mesh == null:
		_finish()
		return
	var cut_arr: Array = cut.mesh.surface_get_arrays(0)
	var cut_v: PackedVector3Array = cut_arr[Mesh.ARRAY_VERTEX]
	var cut_c: PackedColorArray = cut_arr[Mesh.ARRAY_COLOR]
	var cut_t: PackedFloat32Array = cut_arr[Mesh.ARRAY_TANGENT]
	ok(cut_c.size() == cut_v.size() and cut_c.size() > 0, "cut keeps the stone vertex colours")
	ok(cut_t.size() == cut_v.size() * 4, "cut keeps tangents")
	if cut_c.size() > 0:
		ok(absf(cut_c[0].r - 0.349) < 0.02 and absf(cut_c[0].g - 0.349) < 0.02 and absf(cut_c[0].b - 0.341) < 0.02, "cut stone colour matches GH_LHTower (%.3f, %.3f, %.3f)" % [cut_c[0].r, cut_c[0].g, cut_c[0].b])
	var stone := cut.get_active_material(0) as StandardMaterial3D
	ok(stone != null and stone.vertex_color_use_as_albedo and stone.albedo_texture == null, "cut uses the vertex-colour stone material")
	var opening: Vector2 = layer.get_meta("door_opening_m", Vector2.ZERO)
	ok(opening.x > 0.7 and opening.x < 1.15 and opening.y > 1.85 and opening.y < 2.25, "opening is a person-sized door (%.2f x %.2f)" % [opening.x, opening.y])
	ok(layer.find_child("LighthouseDoorLeaf", true, false) != null, "timber door leaf")
	ok(layer.find_child("LighthouseDoorMouth", true, false) == null, "no black void panel")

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
	var desk_ab := _furn_aabb(room, "desk")
	var chair_mi := room.find_child("LH_Int_chairDesk", true, false) as MeshInstance3D
	ok(chair_mi != null, "desk chair mesh is present")
	if chair_mi != null and desk_ab.size.length() > 0.1:
		var back_dir := _chair_back(chair_mi)
		ok(back_dir.dot(Vector3(0, 0, 1)) > 0.8, "chair back faces the +Z door (%.2f, %.2f, %.2f)" % [back_dir.x, back_dir.y, back_dir.z])
		var chair_ab := _node_aabb(chair_mi.get_parent() if chair_mi.get_parent() != room else chair_mi)
		var to_desk := desk_ab.get_center() - chair_ab.get_center()
		to_desk.y = 0.0
		var seat := -back_dir
		ok(to_desk.length() > 0.05 and seat.dot(to_desk.normalized()) > 0.5, "chair seat faces the desk")
		ok(chair_ab.get_center().z > desk_ab.get_center().z, "chair stands on the door side of the desk")
	var log_mi := room.find_child("LH_Int_Logbook", true, false) as MeshInstance3D
	ok(log_mi != null, "logbook mesh is present")
	if log_mi != null and desk_ab.size.length() > 0.1:
		var log_ab: AABB = log_mi.global_transform * log_mi.get_aabb()
		var desk_top := desk_ab.position.y + desk_ab.size.y
		ok(log_ab.position.y > 0.60 and log_ab.position.y <= desk_top + 0.03, "logbook sits on the desk top (bottom %.3f, desk %.3f)" % [log_ab.position.y, desk_top])
		ok(log_ab.get_center().x > desk_ab.position.x + 0.05 and log_ab.get_center().x < desk_ab.position.x + desk_ab.size.x - 0.05, "logbook is on the desktop, not beside it (x)")
		ok(log_ab.get_center().z > desk_ab.position.z + 0.05 and log_ab.get_center().z < desk_ab.position.z + desk_ab.size.z - 0.05, "logbook is on the desktop, not beside it (z)")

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

func _furn_aabb(room: Node, key: String) -> AABB:
	var u := AABB()
	var any := false
	for n in room.find_children("*", "MeshInstance3D", true, false):
		var low := String(n.name).to_lower()
		if not low.contains(key) or low.contains("chair"):
			continue
		var mi := n as MeshInstance3D
		var ab: AABB = mi.global_transform * mi.get_aabb()
		if not any:
			u = ab
			any = true
		else:
			u = u.merge(ab)
	return u

func _node_aabb(n: Node) -> AABB:
	var u := AABB()
	var any := false
	var nodes: Array = [n]
	if n is Node:
		nodes.append_array(n.find_children("*", "MeshInstance3D", true, false))
	for c in nodes:
		if not (c is MeshInstance3D):
			continue
		var mi := c as MeshInstance3D
		var ab: AABB = mi.global_transform * mi.get_aabb()
		if not any:
			u = ab
			any = true
		else:
			u = u.merge(ab)
	return u

func _chair_back(mi: MeshInstance3D) -> Vector3:
	var xf := mi.global_transform
	var verts: PackedVector3Array = mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var ymin := INF
	var ymax := -INF
	for v in verts:
		var p: Vector3 = xf * v
		ymin = minf(ymin, p.y)
		ymax = maxf(ymax, p.y)
	var mid := (ymin + ymax) * 0.5
	var seat := Vector3.ZERO
	var back := Vector3.ZERO
	var ns := 0
	var nb := 0
	for v in verts:
		var p: Vector3 = xf * v
		if p.y >= mid:
			back += p
			nb += 1
		else:
			seat += p
			ns += 1
	if ns == 0 or nb == 0:
		return Vector3.ZERO
	var d := back / float(nb) - seat / float(ns)
	d.y = 0.0
	return d.normalized() if d.length() > 0.001 else Vector3.ZERO

func _finish() -> void:
	print("RESULT: %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	quit(fails)
