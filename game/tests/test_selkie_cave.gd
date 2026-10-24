extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_selkie_cave.gd
## CEC 22 Oct: foliage + cave under the cliff stairs, gated by Vane's telescope "selkie_cave" view; telescope blimp.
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
	var f := w.main.get_node_or_null("CaveFoliage") as GHCaveFoliage
	ok(f != null, "CaveFoliage attached by GHNpcHooks")
	ok(f.bushes.get_child_count() >= 20, "bush row has %d nodes" % f.bushes.get_child_count())
	var near := 0
	for b in f.bushes.get_children():
		var p: Vector3 = (b as Node3D).global_position
		if p.x > -14.5 and p.x < -6.0: near += 1
		if p.z < 46.0 and p.x > GHCaveFoliage.STAIR_X.x and p.x < GHCaveFoliage.STAIR_X.y: ok(false, "bush on the stair foot at %s" % p)
	ok(near >= 4, "bushes under the stairs (spots B/C): %d" % near)
	ok(f.find_children("*", "CollisionObject3D", true, false).size() == 1, "foliage adds no colliders (only the gated hotspot)")
	# gating: before
	ok(not GHCaveFoliage.unlocked(), "selkie_cave_path locked at start")
	ok(not f.mouth.visible and not f.path.visible and f.plug.visible, "before: only bushes (no mouth, no path)")
	ok(not f.clickable(), "before: gap not clickable")
	# telescope views
	var lens := w.main.get_node("Lens") as GHLens
	GHLens.time_scale = 50.0
	ok("selkie_cave" in GHLens.TELESCOPE_VIEWS and "moon" in GHLens.TELESCOPE_VIEWS and "sealab_rig" in GHLens.TELESCOPE_VIEWS and GHLens.TELESCOPE_TODO.has("warehouse_roof"), "telescope views (moon/rig now live) + remaining TODO stubs")
	GHLens.time_scale = 1.0
	lens.view_telescope("selkie_cave")
	for i in 3: await process_frame
	ok(f.mouth.visible and f.path.visible and not f.plug.visible, "telescope view shows mouth + path")
	ok(not f.clickable(), "during the telescope view the ground gap is still not clickable")
	while lens.viewing != "": await process_frame
	GHLens.time_scale = 50.0
	ok(GHLiefStand.flag("telescope_saw_selkie_cave") and GHLiefStand.flag("selkie_cave_path"), "telescope view sets REQ + UNLOCK")
	# telescope can see the cave hollow (no collider between)
	var q := PhysicsRayQueryParameters3D.create(GHLens.TELESCOPE_EYE, GHCaveFoliage.CAVE_POS + Vector3(0, 0.3, -0.7)); q.collision_mask = 1
	var h := w.get_world_3d().direct_space_state.intersect_ray(q)
	ok(h.is_empty(), "telescope sightline to the cave is clear")
	for i in 3: await process_frame
	ok(f.mouth.visible and f.path.visible and not f.plug.visible, "after: path and mouth appear")
	ok(f.clickable(), "after: gap clickable")
	# blimp through the telescope: only while crossing
	lens.blimp_phase = GHLens.BLIMP_CROSS + 10.0
	ok(not ("blimp" in lens.telescope_views()), "airship not offered when it isn't crossing")
	var r2: Dictionary = await lens.view_telescope("blimp")
	ok(r2.line == GHLens.SCOPE_SKY, "telescope on empty sky")
	lens.blimp_phase = 30.0
	ok("blimp" in lens.telescope_views(), "airship offered while crossing")
	GHLens.require_journal = false
	var r3: Dictionary = await lens.view_telescope("blimp")
	ok(String(r3.line).find(GHLens.code_of("crate_code")) >= 0, "telescope sees into the gondola (crew + code)")
	print("RESULT: %s (%d fails)" % ["OK" if fails == 0 else "FAILED", fails])
	quit(fails)
