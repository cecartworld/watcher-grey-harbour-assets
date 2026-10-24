extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_bench_corner.gd
## CEC 23 Oct rough bench corner (GHBenchCorner): placement clear of the booth/screen/Bureau, events timed, no quotes.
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
	var c := w.main.get_node_or_null("BenchCorner") as GHBenchCorner
	ok(c != null, "BenchCorner attached via npc_hooks")
	if c == null: quit(1); return
	c.set_process(false)
	var bp := c.bench.global_position
	ok(Vector2(bp.x, bp.z).distance_to(Vector2(GHLayoutV3.BENCH.x, GHLayoutV3.BENCH.z)) < 0.01, "anchored on the existing GH_PF_BeachBench")
	ok(c.find_children("*Bench*", "MeshInstance3D", true, false).is_empty() and c.find_children("*Watcher*", "MeshInstance3D", true, false).is_empty(), "no second bench / Watcher built")
	ok(c.cover != null and c.reading(), "reuses GHOldManCover's reading Watcher (reading now)")
	ok(Vector2(bp.x, bp.z).distance_to(Vector2(39.5, 25.5)) < 7.0, "beach booth is by the bench (%.1f m)" % Vector2(bp.x, bp.z).distance_to(Vector2(39.5, 25.5)))
	var bz := Vector2(c.bureau_pos.x, c.bureau_pos.z)
	for g in c.guests:
		var gp: Vector3 = g.global_position
		ok(Vector2(gp.x, gp.z).distance_to(bz) > 1.5, "%s clear of the Bureau" % g.name)
		ok(absf(gp.y - c.ground(gp).y) < 0.05, "%s on the sand" % g.name)
	var pd := w.main.get_node_or_null("PropDressing") as GHPropDressing
	if pd:
		var near: Array = pd.placed.filter(func(x): return c.guests.any(func(g): return Vector2(x.pos.x, x.pos.z).distance_to(Vector2(g.global_position.x, g.global_position.z)) < 0.6))
		ok(near.is_empty(), "post guests clear of dressing props %s" % str(near.map(func(x): return x.name)))
	ok(c.branches_mm.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF and c.branches_mm.multimesh.instance_count >= 10, "booth branches MultiMesh, no shadow")
	var shadows: Array = c.find_children("*", "MeshInstance3D", true, false).filter(func(m): return m.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	ok(shadows.is_empty(), "no shadow casters in the corner")
	ok(c.find_children("*", "CollisionShape3D", true, false).is_empty(), "no colliders")
	ok(c.instance_count() < 400, "phone-light (%d parts)" % c.instance_count())
	ok(c.gulls.size() == 3 and c.gulls[0][1].y >= c.roof_y - 0.01, "3 gulls on the booth roof")
	ok(c.gulls.all(func(g): return absf((g[0] as Node3D).scale.x - GHBenchCorner.GULL_SCALE) < 0.01), "roof gulls scaled up 1.43x")
	ok(c.booth_red_verts > 500 and c.booth_chunks.size() > 0 and c.booth_chunks.all(func(b): return b[0].mesh != b[1]), "beach booth repainted murky red (%d verts)" % c.booth_red_verts)
	var txt := ""
	for l in c.find_children("*", "Label3D", true, false): txt += (l as Label3D).text + "\n"
	ok(not txt.contains("Old Man") and txt.contains("RETURN DUE"), "only the late-fine slip has text (book is GHOldManCover's)")
	ok(not c.crab.visible and not c.stork.visible and c.active == "", "idle: no event at start")
	c.crab_wait = 999.0; c.stork_wait = 999.0
	for i in 100: c.step(0.1)
	ok(c.active == "", "events are not constant (10 s idle)")
	c.crab_wait = 0.01; c.step(0.1)
	ok(c.active == "crab" and c.crab.visible, "random timer starts the crab")
	ok(c.crab_wait >= GHBenchCorner.CRAB_GAP.x, "next crab rescheduled %.0f s" % c.crab_wait)
	ok(not c.start_event("stork"), "no overlapping events")
	for i in 70: c.step(0.1)
	ok(c.slip.visible and c.crab.global_position.distance_to(c.ground(c.hand_pos())) < 0.3, "crab hands over the late-fine slip")
	for i in 80: c.step(0.1)
	ok(c.active == "" and not c.crab.visible, "crab scuttled back to the Bureau")
	ok(c.start_event("stork"), "stork event")
	for i in 110: c.step(0.1)
	ok(c.letter.visible and c.guest_letters.all(func(l): return l.visible), "stork posts letters to gull, pigeon, turtle; Watcher opens one")
	ok(not c.cover.book.visible, "book set down while he reads the letter")
	for i in 80: c.step(0.1)
	ok(c.active == "" and not c.stork.visible and c.cover.book.visible, "stork flew off, back to the book")
	# ---- CEC 24 Oct (t248u): after CS.18 he walks back to the bench and reads (GHBenchReturn)
	var r := c.ret
	ok(r != null and r.state == GHBenchReturn.S.WAIT and not r.seated(), "bench return waits for CS.18")
	r.set_process(false)
	w.place_player(bp + Vector3(-6.0, 0.3, -4.0))
	for i in 10: await physics_frame
	GHOldManCover.set_flag(GHOldManCover.ID)
	for i in 3: await process_frame          # GHOldManCover hides its reader + restores the post
	ok(not c.cover.reading(), "CS.18 done: GHOldManCover's bench reader is gone")
	r.step(0.1)
	ok(r.state == GHBenchReturn.S.WALK_OUT and r.walker.visible and not w.main.get_node("Watcher").visible, "he gets up and strolls off with the book (post hidden)")
	# stand the player in his path: he must sidestep
	var mid: Vector3 = r.walker.global_position.lerp(Vector3(GHBenchReturn.STROLL_TO.x, r.walker.global_position.y, GHBenchReturn.STROLL_TO.y), 0.5)
	w.place_player(mid + Vector3(0, 0.3, 0))
	for i in 10: await physics_frame
	var pl: Node3D = w.get("player")
	var min_d := INF; var looked := false; var secs := 0.0
	while secs < 60.0 and r.state != GHBenchReturn.S.READ:
		r.step(0.1); secs += 0.1
		if r.walker.visible: min_d = minf(min_d, Vector2(r.walker.global_position.x - pl.global_position.x, r.walker.global_position.z - pl.global_position.z).length())
		if r.state == GHBenchReturn.S.LOOK: looked = true
	ok(looked, "he stops to look at the gulls on the booth")
	ok(min_d > 0.45, "steers round the player in his way (closest %.2f m)" % min_d)
	ok(r.state == GHBenchReturn.S.READ and r.seated() and c.reading(), "walked back and sits reading (%.0f s)" % secs)
	ok(r.model_path == GHBenchReturn.TRIPO_LOD1 and r.reader.get_node("Model").find_child("WatcherTripo_LOD1", true, false) != null and r.walker.get_node("Model").find_child("WatcherTripo_LOD1", true, false) != null, "CEC t249u: bench reader + walker are the Tripo Watcher (single-mesh coat, no trouser poke-through)")
	ok(r.reader.get_node("Model").find_child("WatcherTripo_LOD1", true, false).get_surface_override_material(0).resource_name.begins_with("v2_"), "CEC t249u: bench reader styled by GHWatcherLook (same as the pier Watcher)")
	ok(r.reader.get_node("Model").find_child("WatcherTripo_LOD1", true, false).get_surface_override_material(0).render_priority > 0 and r.walker.get_node("Model").find_child("WatcherTripo_LOD1", true, false).get_surface_override_material(0).get_shader_parameter("hatch") == 0.0, "CEC t255u: bench Watcher gets Arthur's solid over-ink look (drawn after ink, no hatch)")
	ok(r.reader.global_position.distance_to(GHOldManCover.BENCH_SEAT) < 0.05 and not r.walker.visible, "seated on GH_PF_BeachBench")
	ok(not w.main.get_node("Watcher").visible, "pier post hidden while he reads")
	var rtxt := ""
	for l in r.find_children("*", "Label3D", true, false) + r.reader.find_children("*", "Label3D", true, false): rtxt += (l as Label3D).text + "\n"
	ok(rtxt.contains("THE OLD MAN") and rtxt.contains("HEMINGWAY") and rtxt.split("\n", false).size() <= 4, "book shows the cover: title + author only")
	ok(r.book.get_node_or_null("Open/Board_R/FrontCover") != null, "front cover faces out from his hands")
	for i in 400: r.step(0.1)
	ok(r.turns >= 1, "occasional page turn (%d in 40 s)" % r.turns)
	ok(c.active_reader() == r.reader and c.reader_pos().distance_to(r.reader.global_position) < 0.01, "events target the returned reader")
	c.active = ""; c.crab_wait = 0.01; c.step(0.1)
	ok(c.active == "crab", "crab late-fine starts with him seated")
	for i in 70: c.step(0.1)
	ok(c.slip.visible and c.crab.global_position.distance_to(c.ground(c.hand_pos())) < 0.3, "crab hands him the late-fine slip")
	for i in 80: c.step(0.1)
	ok(c.active == "" and c.start_event("stork"), "stork event with him seated")
	for i in 110: c.step(0.1)
	ok(c.letter.visible and not r.book.visible, "he sets the book down for the stork's letter")
	for i in 80: c.step(0.1)
	ok(c.active == "" and r.book.visible, "back to the book")
	w.set("act3", true); r.step(0.1)
	ok(r.state == GHBenchReturn.S.AT_POST and not r.reader.visible and w.main.get_node("Watcher").visible, "Act 3: back at his post")
	w.set("act3", false)
	var swapped: Array = c.booth_chunks.duplicate()
	GHBenchCorner.remove(w)
	ok(swapped.all(func(b): return b[0].mesh == b[1]), "remove() restores the grey booth chunk")
	ok(w.main.get_node_or_null("BenchCorner") == null and w.main.get_node_or_null("BenchReturn") == null and w.main.get_node_or_null("ReadingWatcher_BenchReturn") == null, "remove() clean")
	print("bench_corner: %d fail(s)" % fails)
	quit(1 if fails else 0)
