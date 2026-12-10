extends SceneTree
## Headless / xvfb:
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --path game -s res://tests/test_ambient_act1.gd
## Act 1 ambient life: the same 8 townsfolk and 8 Polyfork walkers, every Act 1 route point on the
## Beach / Pier 3 (quay lane included; it is the built walk between them), chatter is gibberish.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1

func _init() -> void: _run.call_deferred()

func _english() -> Dictionary:
	var raw := FileAccess.get_file_as_string("res://assets/townsfolk_v6/personalities.json")
	var d = JSON.parse_string(raw)
	var set := {}
	for c in d.get("characters", []):
		for k in c.get("dialogue", {}):
			for line in c.dialogue[k]:
				set[String(line)] = true
	return set

func _routes() -> Dictionary:
	var d = JSON.parse_string(FileAccess.get_file_as_string("res://assets/townsfolk_v6/routes_v6.json"))
	var by := {}
	for r in d.routes:
		by[String(r.npc)] = r
	return by

func _catalog_xz() -> Array:
	var out := []
	var d = JSON.parse_string(FileAccess.get_file_as_string("res://assets/townsfolk_v6/routes_v6.json"))
	for r in d.routes:
		for p in r.points:
			out.append(Vector2(float(p[0]), float(p[2])))
	for spec in GHPolyforkExtras.WALKERS:
		for xz in spec.xz:
			out.append(Vector2(float(xz[0]), float(xz[1])))
	return out

func _xz_known(p: Vector3, cat: Array) -> bool:
	for c in cat:
		if absf(p.x - c.x) < 0.02 and absf(p.z - c.y) < 0.02:
			return true
	return false

func _all_inside(pts: PackedVector3Array) -> bool:
	for p in pts:
		if not GHAmbientLife.contains(p):
			return false
	return true

func _pure() -> void:
	ok(FileAccess.get_file_as_string("res://assets/townsfolk_v6/personalities.json").contains("Evenin'"), "English personality file kept")
	var eng := _english()
	var routes := _routes()
	for id in ["FishermanOilskin", "FishermanKnit", "SailorStriped", "DockWorker", "GentlemanTopHat", "WomanBonnet", "GirlPinafore", "BoyCap"]:
		for salt in [0, 1, 2]:
			var line := GHAmbientLife.line(id, salt)
			ok(GHAmbientLife.is_gibberish(line) and not eng.has(line) and not line.contains("_") and line.contains(" "), "%s chatter is gibberish (%s)" % [id, line])
		var r1 := GHNpcHooks.respond(id, "", false, 0)
		var r3 := GHNpcHooks.respond(id, "", true, 1)
		ok(GHAmbientLife.is_gibberish(r1.text) and not r1.to_player, "%s player talk Act 1-2 is overheard gibberish" % id)
		ok(GHAmbientLife.is_gibberish(r3.text) and r3.to_player, "%s player talk Act 3 still addresses, in gibberish" % id)
		var route: Dictionary = routes[id]
		var x0 := float(route.points[0][0])
		GHAmbientLife.act_override = 1
		var adj: Dictionary = GHAmbientLife.route_for_act(id, route, {})
		var inside := true
		for p in adj.route.points:
			if not GHAmbientLife.contains(Vector3(float(p[0]), float(p[1]), float(p[2]))):
				inside = false
		ok(inside and adj.route.points.size() >= 2, "%s Act 1 route stays on Beach/Pier 3 (%d pts)" % [id, adj.route.points.size()])
		ok(is_equal_approx(float(routes[id].points[0][0]), x0), "%s file route not mutated" % id)
	GHAmbientLife.act_override = 2
	var sailor: Dictionary = GHAmbientLife.route_for_act("SailorStriped", routes["SailorStriped"], {})
	ok(not GHAmbientLife.contains(Vector3(float(sailor.route.points[0][0]), float(sailor.route.points[0][1]), float(sailor.route.points[0][2]))), "Act 2 keeps Sailor's original route")
	GHAmbientLife.act_override = 3
	var dock: Dictionary = GHAmbientLife.route_for_act("DockWorker", routes["DockWorker"], {})
	ok(is_equal_approx(float(dock.route.points[0][0]), float(routes["DockWorker"].points[0][0])), "Act 3 keeps Dock's original route")
	GHAmbientLife.act_override = -1
	var crab: Dictionary = GHNpcHooks.respond("BureauCrab_Nipper", "", false, 0)
	ok(not GHAmbientLife.is_gibberish(crab.text), "Bureau crabs keep their own lines")
	ok(GHNpcHooks.respond("OctopusLibrarian", "librarian", false).text == GHNpcHooks.LIBRARIAN_LINE, "librarian line untouched")
	ok(GHAmbientLife.clip_bytes() > 0 and GHAmbientLife.clip_bytes() < 400000, "murmur audio %d bytes" % GHAmbientLife.clip_bytes())
	ok(GHAmbientLife.clips().size() == 4, "four murmur clips")

func _world(act: int) -> void:
	var g := root.get_node_or_null("Globals")
	if g: g.act = act
	GHAmbientLife.act_override = -1
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 8: await process_frame
	var land := w.find_child("GH_COL_Land", true, false) as Node3D
	var land_xf := land.global_transform if land else Transform3D()
	GHNpcHooks.attach(w)
	await physics_frame
	if land: ok(land.global_transform == land_xf, "Act %d landscape transform unchanged" % act)
	var folk = w.main.get_node("Townsfolk")
	var ids := {}
	for id in folk.npcs:
		ids[String(id)] = true
	ok(folk.npcs.size() == 8, "Act %d still 8 townsfolk (%d)" % [act, folk.npcs.size()])
	for need in ["FishermanOilskin", "FishermanKnit", "SailorStriped", "DockWorker", "GentlemanTopHat", "WomanBonnet", "GirlPinafore", "BoyCap"]:
		ok(ids.has(need), "Act %d townsfolk %s" % [act, need])
	var extras := w.main.get_node("PolyforkExtras_v1") as GHPolyforkExtras
	ok(extras.walkers.size() == 8, "Act %d still 8 walkers (%d) skipped=%s" % [act, extras.walkers.size(), extras.skipped])
	var cat := _catalog_xz()
	var reroute_tf := []
	var routes := _routes()
	for id in folk.npcs:
		var n = folk.npcs[id]
		var file_out := false
		for p in routes[id].points:
			if not GHAmbientLife.contains(Vector3(float(p[0]), float(p[1]), float(p[2]))):
				file_out = true
		if act == 1:
			ok(_all_inside(n.points), "%s Act 1 points on Beach/Pier 3" % id)
			for p in n.points:
				ok(_xz_known(p, cat), "%s point (%.2f, %.2f) reuses a waypoint" % [id, p.x, p.z])
			if file_out:
				reroute_tf.append(String(id))
		else:
			var orig: Array = routes[id].points
			ok(n.points.size() == orig.size(), "%s Act %d keeps %d route points" % [id, act, orig.size()])
			if n.points.size() == orig.size():
				ok(n.points[0].distance_to(Vector3(float(orig[0][0]), float(orig[0][1]), float(orig[0][2]))) < 0.05, "%s Act %d starts on the original route" % [id, act])
		var spoken: String = folk._line(String(id), "talk")
		folk._say(n, spoken)
		var lb: Label3D = folk._subs[id]
		ok(lb.text == "" and not lb.visible, "%s pair chat shows no subtitle" % id)
		var voice := n.get_node_or_null("MurmurVoice") as AudioStreamPlayer3D
		ok(voice != null and voice.stream != null, "%s pair chat plays the murmur" % id)
	var reroute_wk := []
	for spec in GHPolyforkExtras.WALKERS:
		var walker := extras.get_node(String(spec.id)) as GHPolyforkPathFollow
		ok(walker != null, "walker " + String(spec.id))
		if walker == null: continue
		var file_out := false
		for xz in spec.xz:
			if not GHAmbientLife.contains(Vector3(float(xz[0]), 0.0, float(xz[1]))):
				file_out = true
		if act == 1:
			ok(_all_inside(walker.points), "%s Act 1 points on Beach/Pier 3" % spec.id)
			for p in walker.points:
				ok(_xz_known(p, cat), "%s (%.2f, %.2f) reuses a waypoint" % [spec.id, p.x, p.z])
			walker._start_chat()
			ok(walker.label.text == "" and not walker.label.visible, "%s shows no subtitle" % spec.id)
			var wvoice := walker.get_node_or_null("MurmurVoice") as AudioStreamPlayer3D
			ok(wvoice != null and wvoice.stream != null, "%s murmur plays" % spec.id)
			if file_out:
				reroute_wk.append(String(spec.id))
		else:
			ok(is_equal_approx(walker.points[0].x, float(spec.xz[0][0])) and is_equal_approx(walker.points[0].z, float(spec.xz[0][1])), "%s Act %d keeps its route" % [spec.id, act])
	if act == 1:
		print("REROUTED townsfolk ", reroute_tf)
		print("REROUTED walkers ", reroute_wk)
		ok(is_equal_approx(float(GHPolyforkExtras.WALKERS[0].xz[0][0]), -30.0), "walker table not rewritten")
		ok(reroute_tf.has("SailorStriped") and reroute_tf.has("DockWorker") and reroute_tf.has("GentlemanTopHat"), "the three townsfolk who left the beach are rerouted")
		ok(not reroute_tf.has("FishermanOilskin") and not reroute_tf.has("GirlPinafore"), "beach townsfolk keep their routes")
	w.queue_free()
	for i in 3: await process_frame

func _run() -> void:
	_pure()
	await _world(2)
	await _world(1)
	print("RESULT %s" % ("OK" if fails == 0 else "FAIL %d" % fails))
	quit(fails)
