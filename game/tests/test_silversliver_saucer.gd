extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_silversliver_saucer.gd
## Art-only SilverSliver sky billboard. Hidden until show_in_sky(); no colliders, areas, or hotspots.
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
	var s := w.main.get_node_or_null("SilverSliverSaucer") as GHSilverSliverSaucer
	ok(s != null, "SilverSliverSaucer attached beside the Lookout")
	ok(s != null and not s.visible, "hidden by default")
	ok(s != null and s.find_children("*", "CollisionObject3D", true, false).is_empty(), "no CollisionObject3D descendants")
	ok(s != null and s.find_children("*", "Area3D", true, false).is_empty(), "no Area3D / hotspot")
	if s:
		s.show_in_sky()
		ok(s.visible, "show_in_sky reveals it")
		s.hide_from_sky()
		ok(not s.visible, "hide_from_sky hides it again")
		ok(GHSilverSliverSaucer.attach(w) == s, "attach is idempotent")
	print("RESULT: %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	quit(fails)
