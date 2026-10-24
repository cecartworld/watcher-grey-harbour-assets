extends SceneTree
## Headless: godot --path game -s res://tests/test_telescope_views.gd
## Telescope-stairs pass (CEC canon 17 Oct): moon (night), lighthouse gallery (day), PSY-CORP rig, Bureau sands,
## Sirena on the buoy (day, only when present), airship crew painted in the cabin. Each sets telescope_saw_<id> only.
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
	var l := w.main.get_node_or_null("Lens") as GHLens
	ok(l != null, "Lens present")
	GHLens.time_scale = 50.0
	for id in ["moon", "lighthouse_details", "sealab_rig", "bureau_shells", "sirena_buoy"]:
		ok(id in GHLens.TELESCOPE_VIEWS and GHLens.TELESCOPE_NAMES.has(id), "view offered in list: " + id)
		ok(not GHLens.TELESCOPE_TODO.has(id), "no longer a TODO stub: " + id)
	var v: Array = l.telescope_views()
	ok("selkie_cave" in v and "pages_stand" in v, "story views still offered (canon unchanged)")
	ok(("moon" in v) == l.is_night(), "moon only after dark")
	ok(("lighthouse_details" in v) != l.is_night(), "lighthouse gallery only by day")
	ok(not ("sirena_buoy" in v) or l._sirena_here(), "Sirena view only while she is on the buoy")
	for id in ["moon", "lighthouse_details", "sealab_rig", "bureau_shells"]:
		var r: Dictionary = await l.view_telescope(id)
		ok(String(r.get("line", "")) != "", "view returns a caption: " + id)
		ok(GHLiefStand.flag(GHLens.saw_flag(id)), "sets " + GHLens.saw_flag(id))
		ok(l.overlay == null and l.viewing == "", "lens overlay cleared after " + id)
	var rs: Dictionary = await l.view_telescope("sirena_buoy")
	ok(rs.line == (GHLens.SCOPE_SIRENA if l._sirena_here() else GHLens.SCOPE_EMPTY_BUOY), "buoy view matches Sirena presence")
	ok(not GHLiefStand.flag("lookout_unlocked_by_scope"), "no new progression gates")
	print("DONE fails=%d" % fails)
	quit(1 if fails > 0 else 0)
