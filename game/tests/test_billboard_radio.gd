extends SceneTree
## Headless: godot --path game -s res://tests/test_billboard_radio.gd
## CEC 22 Oct: MEAT Clown billboard + Vane's Aetherphone. Art only: no colliders/hotspots, readable parts gh_no_hatch,
## on the built ground, off Quay Street and the stilt-house yard.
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
	for i in 3: await physics_frame
	var p := w.main.get_node_or_null("BillboardRadio") as GHBillboardRadio
	ok(p != null, "BillboardRadio attached by GHNpcHooks")
	ok(p.find_children("*", "CollisionObject3D", true, false).is_empty(), "no colliders / hotspots (art only)")
	for n in ["MeatClownBillboard/BillboardFace", "Aetherphone/MakerPlate", "Aetherphone/FrequencyDial", "Aetherphone/BandSwitch"]:
		var g := p.get_node_or_null(n)
		ok(g != null and g.is_in_group("gh_no_hatch"), "%s readable (gh_no_hatch)" % n)
	for t in ["billboard_meat_clown.png", "plate_aetherphone.png", "dial_frequency.png", "band_switch.png", "wood_weathered.png"]:
		ok(ResourceLoader.exists(GHBillboardRadio.DIR + t), "texture %s" % t)
	ok(absf(p.billboard.global_position.y) < 0.5 and absf(p.radio.global_position.y) < 0.5, "both stand on the built ground")
	var bp: Vector3 = p.billboard.global_position
	ok(bp.x < -45.0, "billboard at the west edge of town, clear of Quay Street (x %.1f)" % bp.x)
	ok(p.radio.global_position.distance_to(GHThicketIvy.YARD) >= GHThicketIvy.YARD_CLEAR, "radio clear of the stilt-house yard/ladder")
	ok(p.get_node("Aetherphone").find_children("Valve*", "", false, false).size() >= 3 and p.has_node("Aetherphone/AerialMast") and p.has_node("Aetherphone/BandLever"), "valves, aerial, A/B lever present")
	GHBillboardRadio.remove(w)
	ok(not w.main.has_node("BillboardRadio"), "removable")
	print("RESULT ", "ok" if fails == 0 else "%d failed" % fails)
	quit(fails)
