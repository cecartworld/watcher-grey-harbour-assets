extends SceneTree
## Headless: godot --path game -s res://tests/test_polyfork_v2.gd
## CEC 2 Nov t288u: Polyfork band stage swapped in for the old troupe-camp plank stage by the stagecoach.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func _init() -> void: _run.call_deferred()
## distance from a point to the stage deck rectangle (centre s, rot deg, half-size hx/hz)
func _rect_d(q: Vector2, s: Vector2, rot: float, hx: float, hz: float) -> float:
	var l := (q - s).rotated(deg_to_rad(rot))   # world -> local (Y rot is clockwise in xz)
	var d := Vector2(maxf(absf(l.x) - hx, 0.0), maxf(absf(l.y) - hz, 0.0))
	return d.length()
func _run() -> void:
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 20: await process_frame
	GHLiefStand.store_override = {}
	GHNpcHooks.attach(w)
	await physics_frame
	var p := w.main.get_node("PolyforkDressing_v1") as GHPolyforkDressing
	var c := w.main.get_node("TroupeCamp") as GHTroupeCamp
	var pd := w.main.get_node("PropDressing") as GHPropDressing
	var st = p.placed.filter(func(x): return x.name == "band_stage")
	ok(st.size() == 1, "Polyfork band stage placed once")
	var e: Array = GHPolyforkDressing.PIECES["band_stage"][1][0]
	ok(absf(wrapf(e[2] - GHTroupeCamp.STAGE_ROT - 180.0, -180.0, 180.0)) < 30.0, "faces the fire, flipped vs the old stage per CEC t290u (%s deg)" % e[2])
	var s2 := Vector2(e[0], e[1])
	ok(s2.distance_to(GHTroupeCamp.STAGE) < 2.0, "stands on the old stage spot (%.2f m off)" % s2.distance_to(GHTroupeCamp.STAGE))
	ok(not GHTroupeCamp.OLD_STAGE_ENABLED and not c.has_node("StageCol") and not c.has_node("StagePlanksMM"), "old plank stage off (flag), no StageCol")
	ok(FileAccess.file_exists("res://game/layout/troupe_camp.gd"), "old stage code kept")
	ok(st.size() == 1 and st[0].pos.y > -1.0, "on dry sand (y %.2f)" % (st[0].pos.y if st.size() else NAN))
	var ks: float = float(GHPolyforkDressing.PIECES["band_stage"][2]) / 4.0   # v3 scales the 4.0 m stage
	var hx := 5.93 * ks / 2.0; var hz := 2.96 * ks / 2.0
	var fire := Vector2(c.fire_pos.x, c.fire_pos.z)
	ok(_rect_d(fire, s2, e[2], hx, hz) > 1.6, "fire pit clear (%.2f m)" % _rect_d(fire, s2, e[2], hx, hz))
	for se in c.seats: ok(_rect_d(Vector2(se.x, se.z), s2, e[2], hx, hz) > 0.4, "log seat clear %s" % se)
	ok(_rect_d(Vector2(51, 25), s2, e[2], hx, hz) > 3.0, "stagecoach clear (%.2f m)" % _rect_d(Vector2(51, 25), s2, e[2], hx, hz))
	for k in GHTroupeCamp.KEEP: ok(_rect_d(k[0], s2, e[2], hx, hz) > k[1], "camp keep-out %s clear" % k[0])
	for x in pd.placed.filter(func(x): return x.name in ["troupe_pier", "troupe_boat", "troupe_stagecoach"]):
		ok(_rect_d(Vector2(x.pos.x, x.pos.z), s2, e[2], hx, hz) > 1.5, "%s path clear" % x.name)
	var coach = pd.placed.filter(func(x): return x.name == "troupe_stagecoach")
	ok(coach.size() == 1 and Vector2(coach[0].pos.x, coach[0].pos.z).distance_to(Vector2(51, 25)) < 0.01, "stagecoach untouched at (51, 25)")
	ok(p.find_children("*", "CollisionObject3D", true, false).is_empty(), "Polyfork adds no colliders")
	print("RESULT %s" % ("OK" if fails == 0 else "FAIL %d" % fails))
	quit(fails)
