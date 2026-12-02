extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_pier_dressing.gd
## Pier dressing: layer attaches, every placed holder sits under a real anchor,
## clutter has no colliders, the Pier 4 wheel and its ride stay clear, wildlife hash matches.
const WILDLIFE_SHA := "577349a457f79fbcb7c6d6fc144c19988f798ea77abe094825dcf71ba737d2bd"

var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c:
		fails += 1

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	OS.set_environment("GH_SHIP_DEPART", "0")
	OS.set_environment("GH_PIER_DRESSING", "0")
	var dummy := Node3D.new()
	root.add_child(dummy)
	ok(not GHPierDressing.enabled(), "GH_PIER_DRESSING=0 disables the layer")
	ok(GHPierDressing.apply(dummy) == null, "apply is a no-op when disabled")
	dummy.free()
	OS.set_environment("GH_PIER_DRESSING", "")

	var wildlife := FileAccess.get_file_as_bytes("res://game/layout/wildlife_dressing.gd")
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(wildlife)
	ok(ctx.finish().hex_encode() == WILDLIFE_SHA, "wildlife_dressing.gd unchanged")

	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 8:
		await process_frame
	var layer := w.main.get_node_or_null("PierDressing") as GHPierDressing
	ok(layer != null, "PierDressing attached from the shell layer")
	if layer == null:
		print("RESULT: FAIL (%d)" % fails)
		quit(fails)
		return
	ok(GHPierDressing.apply(w.main) == layer, "apply is idempotent")
	var shells := w.main.get_node_or_null("PierShells") as GHPierShells
	ok(shells != null, "PierShells still present")

	var pier3 := shells.get_node_or_null("Pier3_Anchors")
	ok(pier3 != null, "Pier 3 anchors still exist")
	ok(pier3.find_children("*", "MeshInstance3D", true, false).is_empty(), "Pier 3 anchors have no dressing meshes")
	ok(pier3.find_children("*", "MultiMeshInstance3D", true, false).is_empty(), "Pier 3 anchors have no multimesh")
	ok(pier3.find_children("Dress", "Node3D", true, false).is_empty(), "Pier 3 has no Dress holders")

	for grp_name in ["Pier1_Anchors", "Pier2_Anchors", "Pier4_Anchors", "Pier5_Anchors"]:
		var group: Node = shells.get_node(grp_name)
		var pier := int(grp_name.substr(4, 1))
		ok(group.find_children("*", "CollisionObject3D", true, false).is_empty(), "%s has no CollisionObject3D" % grp_name)
		ok(group.find_children("*", "Area3D", true, false).is_empty(), "%s has no hotspots" % grp_name)
		for child in group.get_children():
			if not (child is Marker3D):
				continue
			var key := "%d:%s" % [pier, child.name]
			var dress := child.get_node_or_null("Dress")
			if layer.ride_keep.has(String(child.name)):
				ok(dress == null, "%s is not a dressing parent" % key)
			elif layer.empty.has(key):
				ok(dress == null, "%s left empty (%s)" % [key, layer.empty[key]])
			else:
				ok(dress != null and dress.get_parent() == child, "%s is dressed under its anchor" % key)
				if dress:
					ok(bool(dress.get_meta("pier_dressing")), "%s holder is tagged pier_dressing" % key)
					ok(dress.find_children("*", "CollisionObject3D", true, false).is_empty(), "%s clutter has no collider" % key)

	for holder in layer.holders:
		var parent := holder.get_parent()
		ok(parent is Marker3D, "holder parent is a Marker3D (%s)" % parent)
		if parent is Marker3D:
			var grp := parent.get_parent()
			ok(grp != null and String(grp.name).ends_with("_Anchors") and String(grp.name) != "Pier3_Anchors", "holder is under a dressed pier group")
			ok(String(holder.get_meta("anchor")) == String(parent.name), "holder names its anchor")

	ok(layer.skipped.is_empty(), "no missing meshes or undecided anchors " + str(layer.skipped))
	ok(layer.intrusions.is_empty(), "walk paths, launch lane and the Pier 4 ride stay clear " + str(layer.intrusions))
	var wheel := w.main.find_child("Pier4Ferris", true, false) as Node3D
	ok(wheel != null and wheel.get_node_or_null("FerrisWheel") != null, "Pier 4 wheel is the live ride")
	var on_wheel := false
	if wheel:
		for n in wheel.find_children("*", "", true, false):
			if n.has_meta("pier_dressing"):
				on_wheel = true
	ok(not on_wheel, "dressing is not parented onto the Pier 4 wheel")
	for holder2 in layer.holders:
		ok(String(holder2.get_parent().name) != "FerrisSlot", "nothing is parented under FerrisSlot")
		ok(String(holder2.get_parent().name) != "TicketBooth", "nothing is parented under TicketBooth")
		var walker := holder2.get_node_or_null("Walker") as Node3D
		if walker:
			ok(not GHPierDressing.in_pier4_ride(walker.global_position), "walker stays off the Pier 4 ride")
		for bob in holder2.find_children("Bob", "Node3D", true, false):
			ok(not GHPierDressing.in_pier4_ride((bob as Node3D).global_position), "boat stays off the Pier 4 ride")
	var batches := layer.get_node_or_null("Batches")
	if batches:
		for mmi in batches.find_children("*", "MultiMeshInstance3D", true, false):
			var mm := (mmi as MultiMeshInstance3D).multimesh
			if mm == null:
				continue
			for ii in mm.instance_count:
				var at: Vector3 = (mmi as Node3D).global_transform * mm.get_instance_transform(ii).origin
				ok(not GHPierDressing.in_pier4_ride(at), "batched prop stays off the Pier 4 ride (%s)" % at)
	ok("q_small_ship.glb" not in layer.used_files and "q_small_ship_sailed.glb" not in layer.used_files, "did not instance q_small_ship")
	ok("k_mast-ropes.glb" not in layer.used_files, "rowboats have no mast cross")
	var lamps := shells.find_children("OilLight_*", "OmniLight3D", true, false)
	ok(lamps.size() == 8, "eight oil-lamp pools (%d)" % lamps.size())
	for lamp in lamps:
		var light := lamp as OmniLight3D
		ok(not light.shadow_enabled and light.omni_range < 6.0, "oil light is short and shadowless")
		var owned := false
		var n: Node = light
		while n:
			if n.has_meta("pier_dressing"):
				owned = true
				break
			n = n.get_parent()
		ok(owned, "oil light hangs on a dressing anchor")
	ok(layer.draw_calls > 0 and layer.draw_calls < 190, "draw calls stay modest (%d)" % layer.draw_calls)
	var mm := layer.find_children("*", "MultiMeshInstance3D", true, false).size()
	var walkers: Array = []
	var boats: Array = []
	for holder in layer.holders:
		mm += holder.find_children("*", "MultiMeshInstance3D", true, false).size()
		var walker := holder.get_node_or_null("Walker")
		if walker:
			walkers.append(walker)
		for bob in holder.find_children("Bob", "Node3D", true, false):
			boats.append(bob)
	ok(mm >= 4, "repeats use MultiMesh (%d)" % mm)

	# Walkers and boats are parented under the anchors, not under the layer node.
	ok(walkers.size() == 8, "eight dockworkers (%d)" % walkers.size())
	var seen := {}
	for walker in walkers:
		var follow := walker as GHPolyforkPathFollow
		ok(follow.murmur == "", "%s has no talk line" % follow.get_parent().get_meta("anchor"))
		ok(follow.points.size() == 2, "short loop")
		ok(follow.walk_tracks >= 10, "shared walk clip (%d tracks)" % follow.walk_tracks)
		seen[String(follow.get_parent().get_meta("walker_id"))] = true
		ok(follow.find_children("*", "CollisionObject3D", true, false).is_empty(), "walker has no collider")
	for id in ["fisherman_waders", "cove_trader", "hanga_roa", "lake_angler"]:
		ok(seen.has(id), "reused walker id %s" % id)

	ok(boats.size() >= 5, "docked boats bob (%d)" % boats.size())
	for bob in boats:
		ok(bob.has_meta("bob"), "bob node is marked")
		ok(bob.find_children("*", "CollisionObject3D", true, false).is_empty(), "boat has no collider")

	# Existing hulls are tagged once the prop layer exists. Do not add a second small ship.
	GHNpcHooks.attach(w)
	for i in 5:
		await process_frame
	layer._tag_existing(w.main)
	var ship: Node = w.main.get_node_or_null("PropDressing/Prop_small_ship")
	ok(ship != null and String(ship.get_meta("pier_boat_slot", "")) == "Pier2_BoatSlot_A", "existing sailed hull tagged as Pier 2 slot A")
	ok(shells.get_node("Pier2_Anchors/Pier2_BoatSlot_A").get_child_count() == 0, "Pier 2 slot A has no second hull")
	var row: Node = w.main.find_child("PF_Rowboat_Boathouse", true, false)
	if row:
		ok(String(row.get_meta("pier_boat_slot", "")) == "Pier5_BoatSlot_A", "baked boathouse rowboat tagged as Pier 5 slot A")
	else:
		ok(not layer.tagged.has("Pier5_BoatSlot_A"), "no baked rowboat node to tag (slot left empty of a new hull)")

	print("DRESSING empty ", layer.empty)
	print("DRESSING files ", layer.used_files)
	print("DRESSING draws ", layer.draw_calls)
	print("RESULT: %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	quit(fails)
