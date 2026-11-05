extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_vane_lookout.gd
## Vane @ Cliff Lookout R2.10: arthur-rig swap; GHNpcPlacement feet on Land; no tree/prop intersection.
## Shack R2.10a OUT OF SCOPE. Alistair stays placeholder.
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
	var lk := w.main.get_node_or_null("Lookout") as GHLookout
	ok(lk != null, "GHLookout attached")
	if lk == null:
		print("fails=", fails); quit(fails); return
	ok(lk.keeper != null, "keeper node present")
	ok(lk.keeper.name == "VaneBrackett", "keeper named VaneBrackett")
	ok(lk.keeper.get_node_or_null("Vane") != null, "vane_rig_v1 instanced as child Vane")
	# No leftover capsule/hat/scope primitives under keeper
	var prim_names := []
	for n in lk.keeper.get_children():
		if n is MeshInstance3D: prim_names.append(n.name)
		for c in n.get_children():
			if c is MeshInstance3D: prim_names.append(c.name)
	ok(prim_names.is_empty(), "no primitive MeshInstance under keeper (got %s)" % str(prim_names))
	ok(not lk.placed.is_empty(), "GHNpcPlacement returned a spot")
	ok(String(lk.placed.get("floor", "")) == "GH_COL_Land", "floor is GH_COL_Land (got %s)" % lk.placed.get("floor", ""))
	ok(lk.keeper.global_position.y > 12.0 and lk.keeper.global_position.y < 13.5,
		"feet on cliff Lookout deck y=%.2f" % lk.keeper.global_position.y)
	var d_hint: float = Vector2(
		lk.keeper.global_position.x - GHLookout.KEEPER_POS.x,
		lk.keeper.global_position.z - GHLookout.KEEPER_POS.z).length()
	ok(d_hint < 3.0, "near KEEPER_POS hint (xz=%.2fm)" % d_hint)
	# Clear of coin telescope / signpost keep-outs
	var telescope := Vector3(-9.0, 0, 48.75)
	var signpost := Vector3(-3.9, 0, 52.7)
	var d_tel: float = Vector2(lk.keeper.global_position.x - telescope.x, lk.keeper.global_position.z - telescope.z).length()
	var d_sign: float = Vector2(lk.keeper.global_position.x - signpost.x, lk.keeper.global_position.z - signpost.z).length()
	ok(d_tel >= 2.0, "outside coin-telescope keep-out (%.2fm)" % d_tel)
	ok(d_sign >= 1.8, "outside signpost keep-out (%.2fm)" % d_sign)
	ok(GHNpcPlacement.is_clear(w, lk.keeper.global_position, 0.7), "standing cylinder clear of trees/props")
	var blockers: Array = GHNpcPlacement.blockers(w, lk.keeper.global_position, 0.7)
	ok(blockers.is_empty(), "no blockers at feet " + str(blockers))
	# Hotspot follows placed feet
	var hs := lk.get_node_or_null("Hook_lookout_keeper")
	ok(hs != null and bool(hs.get_meta("talkable")), "talkable lookout_keeper hotspot")
	ok(hs.global_position.distance_to(lk.keeper.global_position + Vector3(0, 0.95, 0)) < 0.05, "hotspot over keeper")
	# Dialogue / errand still works (player near)
	w.place_player(lk.keeper.global_position + Vector3(0, 0.2, 1.6))
	for i in 5: await process_frame
	ok(lk.near("lookout_keeper"), "player near Vane")
	var closed: Array = lk.interact("lookout_keeper")
	ok(closed.size() >= 1 and String(closed[0]).contains("Go away"), "closed line without message")
	# Alistair still placeholder (capsule)
	ok(lk.alistair != null, "Alistair placeholder still present (out of scope)")
	ok(lk.alistair.find_children("*", "MeshInstance3D", true, false).size() >= 1, "Alistair still primitive meshes")
	# No shack spawn this pass
	ok(w.main.get_node_or_null("VaneShack") == null and w.main.get_node_or_null("LookoutShack") == null,
		"no R2.10a shack spawned")
	print("PLACE ", lk.keeper.global_position, " floor=", lk.placed.get("floor"), " nudged=", lk.placed.get("nudged"))
	print("fails=", fails)
	quit(fails)
