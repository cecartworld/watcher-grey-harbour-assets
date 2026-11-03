extends SceneTree
## Headless: godot --path game -s res://tests/test_radio_stagecoach.gd
## CEC 22 Oct: Vane's radio (+ roof aerial) at the red stilt shack and the Tin-Pan Troupe stagecoach home (porch, pier, boat)
## placed as static dressing only: MultiMesh, no shadows, phone-light, no interior, no interaction, no story flags.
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
	GHNpcHooks.attach(w)
	await physics_frame
	var p := w.main.get_node_or_null("PropDressing") as GHPropDressing
	ok(p != null, "PropDressing attached")
	var shed := GHCliffWindows.body_aabb(w.find_children("GH_COL_CoalShed", "StaticBody3D", true, false)[0])
	var new_props := ["radio_crate", "vane_aerial", "troupe_stagecoach", "troupe_porch", "troupe_awning",
		"troupe_rocker", "troupe_lantern", "troupe_starfish", "troupe_pier", "troupe_boat"]
	for n in new_props:
		var h := p.get_node_or_null("Prop_" + n) as Node3D
		ok(h != null and h.visible, n + " placed and visible (skipped=%s)" % [p.skipped.filter(func(s): return s.name == n)])
		if h == null: continue
		var tris := 0
		for m in h.find_children("*", "MultiMeshInstance3D", true, false):
			ok(m.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, n + " no shadow")
			var mesh: Mesh = m.multimesh.mesh
			for s in mesh.get_surface_count():
				var idx = mesh.surface_get_arrays(s)[Mesh.ARRAY_INDEX]
				tris += (idx.size() if idx else mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX].size()) / 3
			for s in mesh.get_surface_count():
				var mat := mesh.surface_get_material(s) as BaseMaterial3D
				if mat and mat.albedo_texture: ok(mat.albedo_texture.get_width() <= 512, n + " texture <= 512 px")
		ok(tris <= 1800, "%s phone-light (%d tris)" % [n, tris])
	ok(p.get_node_or_null("Prop_vane_radio") == null and p.placed.filter(func(x): return x.name == "vane_radio").is_empty(), "no duplicate vane_radio mesh (Arthur's Aetherphone is the one radio)")
	var radio = p.placed.filter(func(x): return x.name == "radio_crate")
	ok(radio.size() == 1 and Vector2(radio[0].pos.x, radio[0].pos.z).distance_to(Vector2(17.4, 36.0)) < 0.1, "radio crate kept at (17.4, 36.0) for the Aetherphone")
	ok(radio.size() == 1 and Vector2(radio[0].pos.x, radio[0].pos.z).distance_to(Vector2(shed.get_center().x, shed.get_center().z)) < 4.0, "crate sits at Vane's red stilt shack")
	ok(radio.size() == 1 and not shed.has_point(radio[0].pos + Vector3(0, 0.2, 0)), "crate outside the shack (interior waits for an approved draft)")
	ok(w.main.get_node_or_null("CoalShed_Interior") == null, "no shack interior built")
	var coach = p.placed.filter(func(x): return x.name == "troupe_stagecoach")
	ok(coach.size() == 1 and coach[0].pos.x > 47.0, "stagecoach at the far end of the beach, past the Bureau")
	var pier = p.placed.filter(func(x): return x.name == "troupe_pier")
	var boat = p.placed.filter(func(x): return x.name == "troupe_boat")
	ok(pier.size() == 5 and boat.size() == 1 and pier.map(func(x): return x.pos.z).min() - boat[0].pos.z < 2.5, "small pier runs out to the boat")
	ok(p.get_node_or_null("PropCol_troupe_stagecoach") != null, "stagecoach blocks walking through it")
	for n in new_props:
		var h := p.get_node_or_null("Prop_" + n)
		if h: ok(h.find_children("*", "Area3D", true, false).is_empty() and h.get_script() == null, n + " static: no hotspot/area/script")
	var cr := FileAccess.get_file_as_string("res://assets/props/dressing/CREDITS.md")
	ok(not cr.contains("vane_radio.glb") and cr.contains("troupe_stagecoach") and cr.contains("rooftop-antenna-mast"), "CREDITS lists coach (no own radio), Polyfork parts")
	# CEC 22 Oct follow-up: forest behind the coach, fire pit, band stage (GHTroupeCamp)
	var c := w.main.get_node_or_null("TroupeCamp") as GHTroupeCamp
	ok(c != null, "TroupeCamp attached")
	if c:
		var behind := c.trees.filter(func(t): return t.z > 25.0 and absf(t.x - 51.0) < 12.0)
		ok(behind.size() >= 15, "forest behind (landward of) the coach (%d trees)" % behind.size())
		ok(c.trees.filter(func(t): return t.x > 49.0 and t.y < 3.0).size() + c.bushes.filter(func(b): return b.x > 49.0 and b.y < 3.0).size() >= 4, "wall-foot thicket carries on past x 49")
		for m in c.find_children("*", "MultiMeshInstance3D", true, false):
			ok(m.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, String(m.name) + " no shadow")
		ok(c.instance_count() < 1500, "camp phone-light (%d instances)" % c.instance_count())
		ok(c.fire_pos.distance_to(Vector3(51, c.fire_pos.y, 25)) < 7.0 and c.fire_pos.y > -1.3, "fire pit on dry sand near the coach")
		ok(c.light != null and not c.light.shadow_enabled and c.light.omni_range <= 8.0, "fire light soft, no shadow")
		var e0 := c.light.light_energy
		for i in 5: await process_frame
		ok(not is_equal_approx(e0, c.light.light_energy), "fire light flickers")
		ok(c.seats.size() == 2, "two log seats; 200 deg seat hidden per CEC t196u (%d)" % c.seats.size())
		ok(c.stage_pos.distance_to(c.fire_pos) < 6.0 and c.stage_pos.y > -1.0, "band stage near the fire on dry sand")
		ok(c.colliders == (3 if GHTroupeCamp.OLD_STAGE_ENABLED else 2) and c.has_node("ScreenCol"), "colliders only on fire ring + (old stage, off since CEC t288u) + solid troupe screen")
		ok(c.find_children("*", "Area3D", true, false).is_empty() and c.find_children("*", "CharacterBody3D", true, false).is_empty(), "camp static: no hotspot / NPC")
		for pp in pier + boat:
			ok(Vector2(pp.pos.x, pp.pos.z).distance_to(Vector2(c.stage_pos.x, c.stage_pos.z)) > 3.0 and Vector2(pp.pos.x, pp.pos.z).distance_to(Vector2(c.fire_pos.x, c.fire_pos.z)) > 2.0, "pier/boat left clear")
		for t in c.trees + c.bushes:
			if Vector2(t.x, t.z).distance_to(Vector2(51, 25)) < 2.0: ok(false, "foliage inside the coach at %s" % t)
	cr = FileAccess.get_file_as_string("res://assets/props/dressing/CREDITS.md")
	ok(cr.contains("troupe_camp"), "CREDITS lists the camp")
	print("RESULT %s (%d fails)" % ["OK" if fails == 0 else "FAIL", fails])
	quit(fails)
