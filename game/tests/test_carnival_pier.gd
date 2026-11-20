extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_carnival_pier.gd
## CEC 23 Oct: Act 3 carnival pier (Ferris wheel + ticket booth, 2 game stalls, 2 tents, locked slots) on the Middle pier.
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
	var areas_before := w.find_children("*", "Area3D", true, false).size()
	GHNpcHooks.attach(w)
	await physics_frame
	var c := w.main.get_node_or_null("CarnivalPier") as GHCarnivalPier
	ok(c != null, "CarnivalPier attached by GHNpcHooks")
	ok(GHCarnivalPier.attach(w) == c, "attach is idempotent")
	var src := FileAccess.get_file_as_string("res://game/npc/npc_hooks.gd")
	var i_wd := src.find("GHWorldDetail.attach"); var i_cp := src.find("GHCarnivalPier.attach"); var i_am := src.find("GHAlleyMood.attach")
	ok(i_wd < i_cp and i_cp < i_am, "hooked after GHWorldDetail, before Arthur's lines")
	ok(w.main.get_node_or_null("MiddlePier") != null, "Middle pier exists (GHLayoutV4)")
	# ---- pre-Act 3: hidden, no collision
	ok(c.act_now() < 3, "story starts before Act 3 (act %d)" % c.act_now())
	ok(not c.visible and not c.active, "hidden before Act 3")
	ok(c.body.collision_layer == 0, "no collision before Act 3")
	var a0 := c.angle
	for i in 10: await process_frame
	ok(c.angle == a0, "wheel does not turn while hidden")
	# ---- footprint checks against the walk: deck walk line, routes, hotspots
	var segs := GHWorldDetail.route_segments()
	var hp := []
	for hs in w.main.find_children("*", "Area3D", true, false):
		if not c.is_ancestor_of(hs): hp.append((hs as Node3D).global_position)
	var bad := []
	for f in c.footprints:
		var ab: AABB = f
		if ab.position.x < GHCarnivalPier.PIER_X + GHCarnivalPier.RAIL and ab.end.x > GHCarnivalPier.PIER_X - GHCarnivalPier.RAIL and ab.end.z > GHCarnivalPier.PIER_Z.y:
			bad.append("on deck %s" % ab)
		for s in segs:
			for corner in [Vector2(ab.position.x, ab.position.z), Vector2(ab.end.x, ab.end.z), Vector2(ab.get_center().x, ab.get_center().z)]:
				if GHWorldDetail.seg_dist(corner, s[0], s[1]) < 0.6: bad.append("route %s" % ab)
		for h in hp:
			if ab.grow(0.8).has_point(Vector3(h.x, ab.get_center().y, h.z)): bad.append("hotspot %s" % h)
	ok(bad.is_empty(), "solids off the deck, NPC routes and hotspots " + str(bad.slice(0, 4)))
	# solids don't intersect any existing world collider
	var sp := w.get_world_3d().direct_space_state
	var hits := []
	for f in c.footprints:
		var q := PhysicsShapeQueryParameters3D.new(); var bx := BoxShape3D.new(); bx.size = (f as AABB).size * 0.95
		q.shape = bx; q.transform = Transform3D(Basis(), (f as AABB).get_center())
		for h in sp.intersect_shape(q, 4):
			if h.collider != c.body: hits.append(String(h.collider.name))
	ok(hits.is_empty(), "no overlap with existing colliders " + str(hits))
	# walk the deck centre line: nothing of ours within the walk
	var walk_bad := 0
	for m in c.find_children("*", "MeshInstance3D", true, false):
		var ab: AABB = (m as MeshInstance3D).global_transform * (m as MeshInstance3D).get_aabb()
		if ab.end.y > 0.05 and ab.position.y < 2.2 and ab.end.z > GHCarnivalPier.PIER_Z.y and ab.position.z < GHCarnivalPier.PIER_Z.x \
				and ab.position.x < GHCarnivalPier.PIER_X + 0.9 and ab.end.x > GHCarnivalPier.PIER_X - 0.9: walk_bad += 1
	ok(walk_bad == 0, "deck walk (|dx| < 0.9) clear of carnival meshes (%d)" % walk_bad)
	# slots
	ok(c.slots.size() == 5, "5 carnival slots")
	for i in c.slots.size():
		var s: Dictionary = c.slots[i]
		ok(s.id == "carnival_slot_%d" % (i + 1) and bool(s.marker.get_meta("locked")), "%s locked placeholder (%s)" % [s.id, s.kind])
		ok(absf(s.marker.position.x - GHCarnivalPier.PIER_X) < GHCarnivalPier.RAIL, "%s entry marker on the deck" % s.id)
	var kinds: Array = c.slots.map(func(s): return s.kind)
	ok(kinds.has("ticket_booth") and kinds.count("game_stall") == 2 and kinds.count("tent") == 2, "booth + 2 stalls + 2 tents")
	ok(c.find_children("*", "Area3D", true, false).is_empty(), "no stall or ride areas on the MiddlePier wheel")
	ok(not FileAccess.get_file_as_string("res://game/layout/carnival_pier.gd").contains("say("), "no dialogue in the layer")
	ok(FileAccess.file_exists("res://../../watcher-grey-harbour/reference/CARNIVAL_SLOTS.md") or FileAccess.file_exists("/workspace/watcher-grey-harbour/reference/CARNIVAL_SLOTS.md"), "CARNIVAL_SLOTS.md note exists")
	# cap + phone-light
	ok(c.meshes <= GHCarnivalPier.MESH_CAP, "mesh cap (%d <= %d)" % [c.meshes, GHCarnivalPier.MESH_CAP])
	var shadows := 0
	for g in c.find_children("*", "GeometryInstance3D", true, false):
		if g.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF: shadows += 1
	ok(shadows == 0, "no shadows")
	ok(c.find_children("*", "OmniLight3D", true, false).size() == 1, "one light")
	ok(c.gondolas.size() == GHCarnivalPier.GONDOLAS, "%d gondolas" % c.gondolas.size())
	# ---- Act 3
	w.apply_act(3)
	for i in 30: await process_frame
	ok(c.act_now() == 3 and not c.visible and not c.active, "MiddlePier wheel stays hidden in Act 3")
	ok(c.body.collision_layer == 0, "MiddlePier collision stays off")
	ok(c.angle == a0, "MiddlePier wheel does not turn while switched off")
	OS.set_environment("GH_MIDDLE_FERRIS", "1")
	c._refresh(true)
	ok(c.visible and c.active and c.body.collision_layer == 1, "GH_MIDDLE_FERRIS=1 shows the MiddlePier wheel")
	ok(GHCarnivalPier.ROT_SPEED <= 0.1, "gentle rotation")
	var up_ok := true
	for g in c.gondolas:
		if (g as Node3D).global_basis.y.dot(Vector3.UP) < 0.99: up_ok = false
	ok(up_ok, "gondolas stay upright")
	var low := INF
	for g in c.gondolas: low = minf(low, (g as Node3D).global_position.y - 1.25)
	ok(low > 0.1, "gondolas clear the platform (%.2f)" % low)
	c.set_period("dark")
	ok(c.light.visible and c.bulb_mat.emission_energy_multiplier > 2.0, "bulbs glow warm at night")
	c.set_period("noon")
	ok(not c.light.visible, "light off by day")
	OS.set_environment("GH_MIDDLE_FERRIS", "")
	c._refresh(true)
	ok(not c.visible and not c.active, "clearing the flag hides the MiddlePier wheel again")
	print("meshes ", c.meshes, " solids ", c.footprints.size())
	print("RESULT %s (%d fails)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(1 if fails else 0)
