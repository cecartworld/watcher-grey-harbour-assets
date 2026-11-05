extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_finkman_beach.gd
## Finkman Beach R1.01: clear sand near booth; GHNpcPlacement feet-on-land, no tree/prop intersection.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 50: await process_frame
	GHNpcHooks.attach(w)
	for i in 10: await process_frame
	var fb = w.main.get_node_or_null("FinkmanBeach")
	ok(fb != null, "FinkmanBeach attached by GHNpcHooks")
	if fb == null:
		print("fails=", fails); quit(fails); return
	ok(fb.body != null, "rig body instanced")
	ok(fb.get_node_or_null("Finkman") != null, "child named Finkman")
	ok(fb.hook != null and bool(fb.hook.get_meta("talkable")), "talkable hotspot")
	ok(String(fb.hook.get_meta("npc_id")) == "Finkman", "npc_id Finkman")
	ok(String(fb.hook.get_meta("npc_kind")) == "showman", "npc_kind showman")
	var booth: Vector3 = GHBoothHelpline.BEACH_BOOTH
	var d: float = Vector2(fb.global_position.x - booth.x, fb.global_position.z - booth.z).length()
	ok(d > 4.0 and d < 12.0, "tourist pitch near booth, outside keep-outs (xz=%.2fm)" % d)
	ok(not fb.placed.is_empty(), "GHNpcPlacement returned a spot")
	ok(String(fb.placed.get("floor", "")) == "GH_COL_Land", "floor is GH_COL_Land (got %s)" % fb.placed.get("floor", ""))
	ok(fb.global_position.y < 0.5, "feet on sand y=%.2f (not up on a prop)" % fb.global_position.y)
	var old := Vector3(37.4, 0.65, 23.6)
	ok(fb.global_position.distance_to(old) > 1.0, "moved off old net-rack perch (dist=%.2f)" % fb.global_position.distance_to(old))
	ok(GHNpcPlacement.is_clear(w, fb.global_position, 1.2), "standing cylinder clear of trees/props")
	var blockers: Array = GHNpcPlacement.blockers(w, fb.global_position, 1.2)
	ok(blockers.is_empty(), "no blockers at feet " + str(blockers))
	var bad: Dictionary = GHNpcPlacement.place_on_ground(w, Vector3(37.4, 0.0, 23.6), {"prefer_y_max": 1.0})
	ok(not bad.is_empty() and String(bad.floor) == "GH_COL_Land", "helper recovers from net-rack hint")
	ok(bad.position.distance_to(Vector3(37.4, 0.65, 23.6)) > 0.5, "recovered spot is not the rack top")
	var look: Array = fb.interact("showman", "look")
	ok(look.size() == 1 and String(look[0]).contains("Marvelous Finkman"), "look line")
	var talk: Array = fb.interact("showman", "talk")
	ok(talk.size() >= 1 and String(talk[0]).contains("Finkman"), "talk overheard")
	w.set("act3", true)
	var talk3: Array = fb.interact("showman", "talk")
	ok(talk3.size() == 1 and String(talk3[0]).begins_with("The Marvelous Finkman:"), "act3 address")
	var e: Dictionary = GHNpcHooks.entry("Finkman")
	ok(String(e.get("display", "")) == "The Marvelous Finkman" and e.get("kind") == "showman", "npc_lines entry")
	var acc := false
	for n in fb.body.find_children("*", "", true, false):
		if "accordion" in String(n.name).to_lower(): acc = true
	ok(not acc, "no accordion node on rig (CEC removed)")
	print("PLACE ", fb.global_position, " floor=", fb.placed.get("floor"), " nudged=", fb.placed.get("nudged"))
	print("fails=", fails)
	quit(fails)
