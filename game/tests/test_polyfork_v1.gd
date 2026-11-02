extends SceneTree
## Headless: godot --path game -s res://tests/test_polyfork_v1.gd
## CEC 2 Nov: Polyfork placeholders added non-destructively (new node only, no colliders, no shadows, cave gated).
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
	var before := w.find_children("*", "CollisionObject3D", true, false).size()
	GHNpcHooks.attach(w)
	await physics_frame
	var p := w.main.get_node_or_null("PolyforkDressing_v1") as GHPolyforkDressing
	ok(p != null, "PolyforkDressing_v1 attached")
	ok(GHPolyforkDressing.attach(w) == p, "attach is idempotent")
	ok(p.skipped.is_empty(), "nothing skipped %s" % [p.skipped])
	var names := {}
	for x in p.placed: names[x.name] = true
	ok(names.size() == GHPolyforkDressing.PIECES.size(), "every piece placed (%d)" % names.size())
	ok(p.find_children("*", "CollisionObject3D", true, false).is_empty(), "no colliders (walk paths untouched)")
	ok(p.find_children("*", "GeometryInstance3D", true, false).all(func(g): return g.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF), "no shadows")
	for x in p.placed:
		if x.area == "boardwalk": ok(absf(x.pos.x) > 1.5 and absf(x.pos.x + 12.0) > 1.5 and absf(x.pos.x + 35.0) > 2.5, "%s off the pier mouths" % x.name)
	ok(p.cave_holder != null and not p.cave_holder.visible, "cave facade hidden while the Selkie cave is gated")
	var cf = w.main.get_node("CaveFoliage"); cf.set_lens_reveal(true); p._sync_cave()
	ok(p.cave_holder.visible, "cave facade shows with the cave")
	print("RESULT %s" % ("OK" if fails == 0 else "FAIL %d" % fails))
	quit(fails)
