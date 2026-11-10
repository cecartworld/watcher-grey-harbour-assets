extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_great_gordo.gd
## Sweet emporium is a new layer. Landscape, stage, ship, and people stay put.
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
	var g := w.main.get_node_or_null("GreatGordo_v1") as GHGreatGordo
	ok(g != null, "GreatGordo_v1 attached")
	ok(GHGreatGordo.attach(w) == g, "attach is idempotent")
	ok(g.skipped.is_empty(), "nothing skipped " + str(g.skipped))
	ok(g.placed.size() == 1, "shell placed")
	ok(g.shell != null, "shell node")
	var p: Vector3 = g.placed[0].pos
	ok(p.x == GHGreatGordo.PLACE_XZ.x and p.z == GHGreatGordo.PLACE_XZ.y, "sits at the boardwalk-row spot")
	ok(p.y > -0.35 and p.y < 1.6, "on dry ground (y %.2f)" % p.y)
	for c in g._corners(p.x, p.z):
		ok(not (c.x > GHGreatGordo.STAGE_MIN.x and c.x < GHGreatGordo.STAGE_MAX.x and c.y > GHGreatGordo.STAGE_MIN.y and c.y < GHGreatGordo.STAGE_MAX.y), "footprint off the stage")
		ok(GHPropDressing.in_keep_out(c.x, c.y) == "", "corner clear of keep-outs")
		ok(not (c.y < 16.0 and c.y > -46.0 and absf(c.x) < GHPropDressing.PIER_WALK), "off the main pier walk")
		ok(absf(c.x + 12.0) > 1.6 or c.y > 4.5, "off the middle pier mouth")
		ok(absf(c.x + 35.0) > 2.6 or c.y > 4.5, "off the building pier mouth")
	# Front faces the sea and stays off the boardwalk deck (deck is z ~ -0.6..2.2).
	ok(p.z - GHGreatGordo.HALF.y > 8.0, "facade is on the town side of the basin (front z %.2f)" % (p.z - GHGreatGordo.HALF.y))
	ok(p.x + GHGreatGordo.HALF.x < -24.0, "east edge stays west of the quay walker pair")
	var dl := g.shell.find_child("door-l", true, false) as Node3D
	var dr := g.shell.find_child("door-r", true, false) as Node3D
	ok(dl != null and absf(dl.rotation.y) > 0.4, "left door open")
	ok(dr != null and absf(dr.rotation.y) > 0.4, "right door open")
	ok(g.jar_count >= 20, "jars kitbashed in (%d)" % g.jar_count)
	ok(g.shell.find_children("Counter_*", "Node3D", true, false).size() == 2, "two counters")
	ok(g.shell.find_children("Shelf_*", "Node3D", true, false).size() == 2, "two shelves")
	ok(g.sign_text.contains("SWEET EMPORIUM") and g.sign_text.contains("1889"), "fascia reads the shop and the year")
	ok(g.find_children("*", "Skeleton3D", true, false).is_empty(), "no people, no skeletons")
	ok(g.find_children("*", "CollisionObject3D", true, false).is_empty(), "layer adds no colliders")
	var stage_xf := _stage_xf(w)
	var ship := _ship_pos(w)
	GHGreatGordo.attach(w)
	ok(_stage_xf(w) == stage_xf, "second attach leaves the Eighth Channel stage")
	ok(_ship_pos(w).distance_to(ship) < 0.01, "second attach leaves q_small_ship")
	ok(absf(ship.x + 22.7) < 0.05 and absf(ship.z + 10.0) < 0.05, "small ship still at x -22.7 z -10 (got %s)" % ship)
	var dressing := w.main.get_node("PolyforkDressing_v1") as GHPolyforkDressing
	var stage_hits: Array = dressing.placed.filter(func(x): return x.name == "band_stage")
	ok(stage_hits.size() == 1, "band stage still placed once")
	print("GORDO_FAILS %d" % fails)
	quit(1 if fails else 0)

func _stage_xf(w: Node3D) -> String:
	var d: Node = w.main.get_node_or_null("PolyforkDressing_v1")
	if d == null:
		return "missing"
	var n: Node = d.get_node_or_null("Polyfork_band_stage")
	if n == null:
		return "none"
	var kids: Array = n.get_children()
	if kids.is_empty() or not (kids[0] is Node3D):
		return "empty"
	return str((kids[0] as Node3D).global_transform)

func _ship_pos(w: Node3D) -> Vector3:
	var pd: Node = w.main.get_node_or_null("PropDressing")
	if pd == null:
		return Vector3.INF
	for p in pd.placed:
		if p.name == "small_ship":
			return p.pos
	return Vector3.INF
