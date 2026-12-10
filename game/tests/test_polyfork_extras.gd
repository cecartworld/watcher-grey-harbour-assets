extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_polyfork_extras.gd
## Background Polyfork extras: 8 fringe walkers, shared path-follow, Times boxes. Stage and landscape stay put.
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
	var land := w.find_child("GH_COL_Land", true, false) as Node3D
	var plaza := w.find_child("GH_COL_Plaza", true, false) as Node3D
	var land_xf := land.global_transform if land else Transform3D()
	var plaza_xf := plaza.global_transform if plaza else Transform3D()
	var cols_before := w.find_children("GH_COL_*", "StaticBody3D", true, false).size()
	GHNpcHooks.attach(w)
	await physics_frame
	var extras := w.main.get_node_or_null("PolyforkExtras_v1") as GHPolyforkExtras
	var dressing := w.main.get_node_or_null("PolyforkDressing_v1") as GHPolyforkDressing
	ok(extras != null, "PolyforkExtras_v1 attached")
	ok(GHPolyforkExtras.attach(w) == extras, "attach is idempotent")
	ok(extras.walkers.size() == 8, "8 walkers (%d) skipped=%s" % [extras.walkers.size(), extras.skipped])
	ok(extras.newspaper_count >= 8, "newspaper machines instanced (%d)" % extras.newspaper_count)
	var papers := {}
	for p in extras.placed:
		if p.name == "newspaper":
			papers[p.tag] = p.pos
	for need in ["tavern_beach", "pier_main", "pier_middle", "pier_building", "market_day"]:
		ok(papers.has(need), "Times machine " + need)
	if papers.has("tavern_beach"):
		var tb: Vector3 = papers.tavern_beach
		var door := Vector2(-0.065, 34.1)
		var td := Vector2(tb.x, tb.z).distance_to(door)
		ok(td > 1.7 and td < 4.0 and tb.z < 33.2, "tavern box is beach-side of the door, not in it (%.2f, %.2f)" % [tb.x, tb.z])
	if papers.has("pier_main"):
		var pm: Vector3 = papers.pier_main
		ok(absf(pm.x) > 0.9 and pm.z > -3.5, "main pier box is the landward rail, not the walk line")
	if papers.has("pier_middle"):
		var md: Vector3 = papers.pier_middle
		ok(absf(md.x + 12.0) > 0.8 and md.z > -5.0, "middle pier box is the landward rail")
	if papers.has("pier_building"):
		var bd: Vector3 = papers.pier_building
		ok(Vector2(bd.x, bd.z).distance_to(Vector2(-35.0, -0.6)) < 5.0, "building pier box stays at the landward end")
	if papers.has("market_day"):
		var mk: Vector3 = papers.market_day
		ok(mk.x > 8.0 and (mk.z < 4.8 or mk.z > 7.6), "market box is off the aisle (%.2f, %.2f)" % [mk.x, mk.z])
	for p in extras.placed:
		if p.name != "newspaper":
			continue
		var pp: Vector3 = p.pos
		ok(not (absf(pp.x) < 0.75 and pp.z < 16.0 and pp.z > -46.0), "no Times box on the main pier walk line")
		ok(Vector2(pp.x, pp.z).distance_to(Vector2(-1.05, -8.6)) > 2.0, "mid-pier box moved off")
	ok(extras.find_children("*", "CollisionObject3D", true, false).is_empty(), "extras add no colliders")
	ok(extras.find_children("*", "GeometryInstance3D", true, false).all(func(g): return g.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF), "no shadows")
	ok(w.find_children("GH_COL_*", "StaticBody3D", true, false).size() == cols_before, "landscape colliders not added or removed")
	if land: ok(land.global_transform == land_xf, "GH_COL_Land transform unchanged")
	if plaza: ok(plaza.global_transform == plaza_xf, "GH_COL_Plaza transform unchanged")
	var spec: Array = GHPolyforkDressing.PIECES["band_stage"][1][0]
	ok(is_equal_approx(float(spec[0]), 44.8) and is_equal_approx(float(spec[1]), 31.7), "stage constant still 44.8, 31.7")
	var stage_hits: Array = dressing.placed.filter(func(x): return x.name == "band_stage")
	var stage_head := FileAccess.get_file_as_string("res://assets/props/polyfork/band-stage-bf9117.glb").substr(0, 16)
	if stage_hits.is_empty() and stage_head.begins_with("version http"):
		ok(true, "stage GLB is an LFS pointer in this checkout; constant unchanged, extras did not build a stage")
		ok(dressing.get_node_or_null("Polyfork_band_stage") == null or dressing.get_node("Polyfork_band_stage").get_child_count() == 0, "no stand-in stage was inserted")
	else:
		ok(stage_hits.size() == 1 and Vector2(stage_hits[0].pos.x, stage_hits[0].pos.z).distance_to(Vector2(44.8, 31.7)) < 0.05, "live stage placement unchanged")
		ok(dressing.find_children("BannerText_v4", "MeshInstance3D", true, false).size() == 1, "Eighth Channel banner still on the stage")
	ok(extras.find_children("BannerText_v4", "MeshInstance3D", true, false).is_empty(), "extras did not re-dress the stage")
	var ids := {}
	for walker in extras.walkers:
		ids[walker.name] = true
		walker.set_process(false)
		ok(walker.points.size() >= 2, walker.name + " has a path")
		ok(walker is GHPolyforkPathFollow, walker.name + " uses the shared path-follow")
		ok(walker.walk_tracks >= 10, "%s shared walk tracks %d" % [walker.name, walker.walk_tracks])
		for p in walker.points:
			ok(GHPolyforkExtras.STAGE_MIN.x > p.x or p.x > GHPolyforkExtras.STAGE_MAX.x or GHPolyforkExtras.STAGE_MIN.y > p.z or p.z > GHPolyforkExtras.STAGE_MAX.y, walker.name + " stays off the stage")
			ok(GHPropDressing.in_keep_out(p.x, p.z) == "", "%s point (%.1f, %.1f) clear of keep-outs" % [walker.name, p.x, p.z])
	for need in ["fisherman_waders", "hanga_roa", "lake_angler", "holidaymaker", "slot_tourist", "cove_trader", "townswoman", "saloon_keeper"]:
		ok(ids.has(need), "placed " + need)
	var slot := extras.get_node_or_null("slot_tourist")
	ok(slot != null and slot.has_meta("palette_remix") and extras.remixed, "slot-tourist palette remix")
	var blue := GHPolyforkExtras._murk(Color(0.031, 0.344, 0.688))
	ok(blue.b < 0.55 and blue.r > 0.15 and blue.b - blue.r < 0.35, "bright blue pulled toward murky blue-grey")
	var skin := GHPolyforkExtras._murk(Color(0.719, 0.344, 0.219))
	ok(skin.r > 0.55 and skin.r > skin.b, "skin stays warm")
	ok(GHPolyforkPathFollow.reversed_line("times") == "semit", "backwards murmur")
	var waders := extras.get_node("fisherman_waders") as GHPolyforkPathFollow
	var p0 := waders.global_position
	waders.advance(0.5)
	ok(waders.global_position.distance_to(p0) > 0.15, "walker moves along the loop")
	for walker in extras.walkers:
		walker.set_process(false)
	extras.scrub(12.0)
	var a := extras.get_node("fisherman_waders") as GHPolyforkPathFollow
	var b := extras.get_node("hanga_roa") as GHPolyforkPathFollow
	ok(a.did_chat and b.did_chat, "boardwalk pair stops to talk")
	ok(a.label.text == "" and not a.label.visible and b.label.text == "" and not b.label.visible, "pair chat shows no subtitle")
	var voice := a.get_node_or_null("MurmurVoice") as AudioStreamPlayer3D
	ok(voice != null and voice.stream != null, "pair chat plays the murmur")
	var paper_node := extras.get_node_or_null("Prop_newspaper")
	ok(paper_node != null and paper_node.get_child_count() >= 1, "newspaper MultiMesh holder")
	print("RESULT %s" % ("OK" if fails == 0 else "FAIL %d" % fails))
	quit(fails)
