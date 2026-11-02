extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_layout_v4.gd
## CEC 16 Oct (t124u) five-pier map (GHLayoutV4).
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 10: await process_frame
	var m: Node3D = w.main
	var L := GHLayoutV4
	ok(m.has_meta("layout_v4"), "layout v4 applied")
	var lh := m.get_node("Harbour/GH_LHTower") as MeshInstance3D
	var lc: Vector3 = (lh.global_transform * lh.get_aabb()).get_center()
	ok(lc.x < -140.0 and lc.z < -160.0, "lighthouse out on the NW spit (%.0f, %.0f)" % [lc.x, lc.z])
	var cols := m.get_node("LighthouseColliders") as Node3D
	var tower: Vector3 = cols.global_transform * (cols.get_child(0) as Node3D).position
	ok(Vector2(tower.x, tower.z).distance_to(Vector2(lc.x, lc.z)) < 4.0, "lighthouse collider follows the tower")
	var pen := m.get_node("NorthPeninsula") as Node3D
	ok(pen.get_child_count() > 40, "peninsula bushes + boulders kept (%d)" % pen.get_child_count())
	ok((pen.position + GHLayoutV3.LH_OLD).distance_to(L.LH4) < 0.5, "peninsula under the moved lighthouse")
	ok(m.get_node_or_null("Spit") != null, "spit joins the shore")
	var n := 0
	for nm in ["BuildingPier", "MiddlePier", "CavePier", "FarSidePier"]:
		if m.get_node_or_null(nm) != null: n += 1
	ok(n == 4, "4 new pier nodes")
	var total := 1 + n   # + main/market pier (map's five); Library pier is extra
	ok(total == 5, "five map piers")
	var playable := 0
	for nm in ["BuildingPier", "MiddlePier", "CavePier", "FarSidePier"]:
		if m.get_node(nm).get_meta("playable"): playable += 1
	ok(playable == 2, "Building + Middle piers walkable, Cave + Far-side visible only")
	var ship := m.get_node(L.SHIP_PATH) as Node3D
	var sc := L._ship_centre(ship)
	ok(Vector2(sc.x, sc.z).distance_to(Vector2(lc.x, lc.z)) > 120.0, "lighthouse well away from the ship (%.0f m)" % Vector2(sc.x, sc.z).distance_to(Vector2(lc.x, lc.z)))
	ok(sc.z < -40.0, "ship pushed farther out (z %.0f)" % sc.z)
	ok(m.get_node_or_null("Boardwalk") != null and m.get_node("Boardwalk").get_meta("playable"), "boardwalk built + walkable")
	# walk the boardwalk: the main pier's rails are cut at the crossing
	for tp in [Vector3(-30, 0.6, 0.8), Vector3(-12, 0.6, -20), Vector3(0, 0.6, 0.8), Vector3(8, 0.6, 0.8), Vector3(-47.5, 0.6, -28)]:
		w.place_player(tp)
		for i in 30: await physics_frame
		ok(w.player.global_position.y > -0.3, "stands on deck at %s (y %.2f)" % [tp, w.player.global_position.y])
	var hs: Array = load("res://rooms/beach/beach_room.gd").HOTSPOTS
	var names := {}
	for d in hs: names[d[0]] = d
	ok(names.has("Building pier") and names["Building pier"][6], "Building pier hotspot")
	ok(names.has("Lighthouse") and (names["Lighthouse"][1] as Vector3).distance_to(lc) < 12.0, "lighthouse hotspot follows the tower")
	ok(not names.has("Library pier"), "Library pier folded")
	var lib := m.get_node("PierLibrary") as Node3D
	ok(lib.global_position.x > 1.4 and lib.global_position.x < 13.7 and lib.global_position.z > 2.7 and lib.global_position.z < 9.3, "Pier Library under the Market branch")
	# Pier Library reveal (CEC 16 Oct): hidden from 15 m, revealing within ~6-8 m, full + Look hotspot when close
	var pv := lib as GHPierLibrary
	var lp := lib.global_position
	for d in [[15.0, 0.0, 0.0, false], [6.5, 0.2, 0.8, false], [2.0, 1.0, 1.0, true]]:
		w.place_player(Vector3(lp.x, 0.6, lp.z + 2.0 + 0.0) if d[0] < 3.0 else Vector3(lp.x, 0.6, lp.z - d[0]))
		for i in 6: await process_frame
		var dist := pv.distance_to_player()
		ok(pv.reveal >= d[1] - 0.01 and pv.reveal <= d[2] + 0.01, "library reveal %.2f at %.1f m" % [pv.reveal, dist])
		ok((pv.hotspot.collision_layer != 0) == d[3], "library Look hotspot %s at %.1f m" % ["on" if d[3] else "off", dist])
	ok(lib.find_child("OctopusLibrarian", true, false) != null, "Octopus Librarian at the desk")
	var b: Node3D = m.bureau
	ok(not (b.get("_castle") as Node3D).find_child("BUREAU_Roof", true, false).visible, "Bureau roof open")
	b.set_peek(true)
	ok((b.get("_castle") as Node3D).find_child("BUREAU_FrontWall", true, false).visible, "Bureau walls never fade")
	ok(b.get_node_or_null("Archway") != null and (b.get_node("Archway") as Node3D).scale.x >= 2.0, "Bureau archway, scaled up")
	var ls := b.get_node_or_null("OutToLunchSign") as Node3D
	ok(ls != null and ls.is_visible_in_tree(), "Out To Lunch sign on the lunch table (no standalone board)")
	if ls:
		var lab := ls.get_node("Text") as Label3D
		ok(lab.text.replace("\n", " ").to_lower() == "out to lunch" and lab.outline_size >= 8 and lab.modulate.get_luminance() > 0.8 and ((ls.get_node("Face") as MeshInstance3D).material_override as StandardMaterial3D).albedo_color.get_luminance() < 0.15, "sign reads Out To Lunch, bone on dark outline")
		var lhs := ls.get_node_or_null("Hook_OutToLunchSign") as GHHotspot
		ok(lhs != null and lhs.look_text.contains("Out To Lunch") and lhs.collision_layer == 2, "sign is a Look target named Out To Lunch")
		var spot := (b.get("_castle") as Node3D).find_child("BUREAU_LunchSpot", true, false) as MeshInstance3D
		var lsc := spot.global_transform * spot.get_aabb().get_center()
		var sz := (ls.get_node("Face") as MeshInstance3D).mesh.get_aabb().size
		ok(spot.get_aabb().grow(0.01).has_point(b.LUNCH_CARD_CENTRE) and sz.x <= 0.125 and sz.y <= 0.06 and b.LUNCH_CARD_SCALE >= 1.25 and b.LUNCH_CARD_SCALE <= 1.4 and is_equal_approx(ls.scale.x, b.LUNCH_CARD_SCALE), "card on the GLB's table spot, scaled 1.25-1.4x (CEC 1 Nov)")
		ok(ls.rotation_degrees.x < -5.0, "card tilted back to read from above")
		ok(b.get_node_or_null("OutToLunchSign/Hook_OutToLunchSign") != null and b.find_children("OutToLunchSign*", "", false, false).size() == 1, "one sign only")
	var wn := m.get_node_or_null("Watcher") as Node3D
	if wn:
		var fwd := wn.global_transform.basis.z * Vector3(1, 0, 1)
		var to := (L.LH4 - wn.global_position) * Vector3(1, 0, 1)
		ok(fwd.normalized().dot(to.normalized()) > 0.98, "Watcher faces the lighthouse")
	var BR = load("res://rooms/beach/beach_room.gd")
	ok((BR.LIGHTHOUSE_POS as Vector3).distance_to(lc) < 12.0, "beach room LIGHTHOUSE_POS follows the tower")
	# stand on the building pier
	w.place_player(Vector3(-42.5, 0.6, -16.8))
	for i in 40: await physics_frame
	ok(w.player.global_position.y > -0.3, "player stands on the Building pier (y %.2f)" % w.player.global_position.y)
	ok(m.get_node_or_null("CliffCave") != null, "cave mouth + fog card")
	var rig = m.get_node("PsyCorpRig").get("_rig")
	ok(rig != null and (rig as Node3D).global_position.z < -400.0, "PSY-CORP out on the horizon")
	var bl := m.get_node("PsyCorpBeacon/AntennaLight") as MeshInstance3D
	var sg := m.get_node("PsyCorpBeacon/Sign") as MeshInstance3D
	ok((bl.material_override as StandardMaterial3D).disable_fog and (sg.material_override as StandardMaterial3D).disable_fog, "antenna light + sign ignore the fog")
	ok((m.get_node("View/Camera") as Camera3D).far >= 700.0, "camera reaches the horizon")
	ok(ship.get_meta("moored_at", "") == "BuildingPier", "pirate ship leaves from the Building pier")
	ok( m.get_node_or_null("SirenaBuoy") != null and m.get("whale") != null, "buoy, whale kept")
	print("RESULT: %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	quit(fails)
