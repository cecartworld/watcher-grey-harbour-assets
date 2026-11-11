extends SceneTree
## Headless: godot --path game -s res://tests/test_prop_dressing.gd
## CEC 22 Oct: all 39 shortlist props dressed non-destructively (MultiMesh, no shadows, keep-out zones, typewriters hidden).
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
	var before := w.find_children("GH_COL_*", "StaticBody3D", true, false).size()
	GHNpcHooks.attach(w)
	await physics_frame
	var p := w.main.get_node_or_null("PropDressing") as GHPropDressing
	ok(p != null, "PropDressing attached by GHNpcHooks")
	ok(GHPropDressing.attach(w) == p, "attach is idempotent")
	var names := {}
	for x in p.placed: names[x.name] = true
	ok(names.size() == GHPropDressing.PROPS.size(), "every prop entry placed (%d/%d) skipped=%s" % [names.size(), GHPropDressing.PROPS.size(), p.skipped])
	for a in ["pier", "market", "tavern", "beach", "shack", "cliff", "lighthouse", "troupe"]:
		ok(p.placed.any(func(x): return x.area == a and not x.hidden), "visible props in " + a)
	ok(w.find_children("GH_COL_*", "StaticBody3D", true, false).size() == before, "world colliders untouched")
	var shadows := 0
	for m in p.find_children("*", "MultiMeshInstance3D", true, false):
		if m.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF: shadows += 1
	ok(shadows == 0, "no prop casts shadows (%d MultiMeshes)" % p.mm_count)
	ok(p.find_children("*", "MeshInstance3D", true, false).is_empty(), "props are MultiMesh only")
	ok(p.colliders <= 7, "colliders only on walk-height props (%d)" % p.colliders)
	for x in p.placed:
		if GHPropDressing.PROPS[x.name][4].get("free", false): continue
		ok(GHPropDressing.in_keep_out(x.pos.x, x.pos.z) == "", "%s clear of stairs/cave/doors/stand/pier walk" % x.name)
	for t in ["typewriter_clean", "typewriter_washed", "typewriter_alt_naam", "typewriter_alt_siefring"]:
		var h := p.get_node_or_null("Prop_" + t) as Node3D
		ok(h != null and not h.visible, t + " present but hidden")
	# readable props stay ink-free under Arthur's crosshatch (gh_no_hatch on holder + every MultiMeshInstance3D)
	for t in ["projecting_sign", "sandwich_board", "signpost"]:
		ok(t in GHPropDressing.READABLE_PROPS, t + " listed readable")
	for t in GHPropDressing.READABLE_PROPS:
		var h := p.get_node_or_null("Prop_" + t) as Node3D
		var mmis := h.find_children("*", "MultiMeshInstance3D", true, false) if h else []
		ok(h != null and h.is_in_group(GHCrosshatch.NO_HATCH_GROUP) and not mmis.is_empty() \
			and mmis.all(func(m): return m.is_in_group(GHCrosshatch.NO_HATCH_GROUP) and m.material_overlay == null),
			"%s in %s (%d MMIs, no overlay)" % [t, GHCrosshatch.NO_HATCH_GROUP, mmis.size()])
	var stray := p.get_tree().get_nodes_in_group(GHCrosshatch.NO_HATCH_GROUP).filter(func(n): return p.is_ancestor_of(n) \
		and not String(n.name if n.get_parent() == p else n.get_parent().name).trim_prefix("Prop_") in GHPropDressing.READABLE_PROPS)
	ok(stray.is_empty(), "only readable props carry gh_no_hatch")
	var tc: Vector3 = p.placed.filter(func(x): return x.name == "typewriter_clean")[0].pos
	ok(tc.distance_to(Vector3(16.9, 0, 38.2)) < 4.0, "clean typewriter by Vane's stilt house")
	var tw: Vector3 = p.placed.filter(func(x): return x.name == "typewriter_washed")[0].pos
	ok(tw.y < -1.0 and tw.z < 18.0, "washed typewriter at the beach tide line")
	ok(p.find_children("*", "Area3D", true, false).is_empty(), "no interaction areas (story v26 not approved)")
	var flag_hits := FileAccess.get_file_as_string("res://game/layout/prop_dressing.gd").count("GHLiefStand.")
	ok(flag_hits == 0, "no story flags touched")
	ok(w.main.get_node_or_null("CoalShed_Interior") == null, "no shack interior built")
	# cave gating sightline: nothing of ours between the coin telescope and the cave mouth
	var sp := w.get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(Vector3(-9.0, 14.3, 48.75), Vector3(-11.0, 0.6, 47.25))
	var hit := sp.intersect_ray(q)
	ok(not hit or not String(hit.collider.name).begins_with("PropCol_"), "telescope -> cave sightline clear of prop colliders")
	# CEC t232u: anchor pulled east of the old (-22.7, -10) mooring. The rail gap is checked in
	# test_small_ship.gd (headless MultiMesh buffers do not round-trip instance transforms).
	var ship_at: Array = GHPropDressing.PROPS["small_ship"][1][0]
	ok(GHPropDressing.PROPS["small_ship"][0] == "q_small_ship_sailed.glb", "small ship uses the sailed hull")
	ok(ship_at[0] > -22.5 and ship_at[0] < -20.5 and ship_at[1] == -10.0, "small ship anchor pulled toward MiddlePier %s" % [ship_at])
	print("props ", p.placed.size(), " MM ", p.mm_count, " colliders ", p.colliders)
	print("RESULT %s (%d fails)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(1 if fails else 0)
