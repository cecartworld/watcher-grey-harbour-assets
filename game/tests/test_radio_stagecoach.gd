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
	var new_props := ["radio_crate", "vane_radio", "vane_aerial", "troupe_stagecoach", "troupe_porch", "troupe_awning",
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
	var radio = p.placed.filter(func(x): return x.name == "vane_radio")
	ok(radio.size() == 1 and Vector2(radio[0].pos.x, radio[0].pos.z).distance_to(Vector2(shed.get_center().x, shed.get_center().z)) < 4.0, "radio sits at Vane's red stilt shack")
	ok(radio.size() == 1 and not shed.has_point(radio[0].pos + Vector3(0, 0.2, 0)), "radio outside the shack (interior waits for an approved draft)")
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
	ok(cr.contains("vane_radio") and cr.contains("troupe_stagecoach") and cr.contains("rooftop-antenna-mast"), "CREDITS lists radio, coach, Polyfork parts")
	print("RESULT %s (%d fails)" % ["OK" if fails == 0 else "FAIL", fails])
	quit(fails)
