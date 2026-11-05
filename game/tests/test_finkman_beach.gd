extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_finkman_beach.gd
## Finkman Beach R1.01: rig_v8 instanced near beach booth; hook talkable; attach via GHNpcHooks.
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
	var d: float = fb.global_position.distance_to(booth)
	ok(d > 1.5 and d < 8.0, "near beach booth (%.2fm)" % d)
	ok(fb.global_position.y > -0.5 and fb.global_position.y < 2.5, "grounded on sand (y=%.2f)" % fb.global_position.y)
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
	print("fails=", fails)
	quit(fails)
