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
	ok(lc.x < -90.0 and lc.z < -100.0, "lighthouse out on the NW spit (%.0f, %.0f)" % [lc.x, lc.z])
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
	ok(playable == 1, "only the Building pier of the new four is walkable")
	# stand on the building pier
	w.place_player(Vector3(-24, 0.6, -20))
	for i in 40: await physics_frame
	ok(w.player.global_position.y > -0.3, "player stands on the Building pier (y %.2f)" % w.player.global_position.y)
	ok(m.get_node_or_null("CliffCave") != null, "cave mouth + fog card")
	var rig = m.get_node("PsyCorpRig").get("_rig")
	ok(rig != null and (rig as Node3D).global_position.z < -400.0, "PSY-CORP out on the horizon")
	var bl := m.get_node("PsyCorpBeacon/AntennaLight") as MeshInstance3D
	var sg := m.get_node("PsyCorpBeacon/Sign") as MeshInstance3D
	ok((bl.material_override as StandardMaterial3D).disable_fog and (sg.material_override as StandardMaterial3D).disable_fog, "antenna light + sign ignore the fog")
	ok((m.get_node("View/Camera") as Camera3D).far >= 700.0, "camera reaches the horizon")
	var ship := m.get_node(L.SHIP_PATH) as Node3D
	ok(ship.get_meta("moored_at", "") == "BuildingPier", "pirate ship leaves from the Building pier")
	ok(m.get_node_or_null("LibraryPier") != null and m.get_node_or_null("SirenaBuoy") != null and m.get("whale") != null, "Library pier, buoy, whale kept")
	print("RESULT: %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	quit(fails)
