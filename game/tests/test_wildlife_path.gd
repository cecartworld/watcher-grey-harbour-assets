extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_wildlife_path.gd
## Slim wildlife ping-pong. No partner chat, no backwards speech, no walk clip.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1

func _init() -> void: _run.call_deferred()

func _run() -> void:
	var walker := GHWildlifePathFollow.new()
	root.add_child(walker)
	var bob := Node3D.new()
	bob.name = "Bob"
	walker.add_child(bob)
	walker.bob = bob
	var pts := PackedVector3Array([Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(1, 0.2, 1)])
	walker.set_process(false)
	walker.setup(pts, "scuttle", 1.0, 0.04)
	ok(walker.home.is_equal_approx(Vector3.ZERO), "home is the first point")
	ok(walker.global_position.is_equal_approx(Vector3.ZERO), "starts on the placement")
	ok(walker.find_children("*", "Label3D", true, false).is_empty(), "no speech label")
	ok(walker.get("partner_name") == null and walker.get("murmur") == null, "no partner chat")
	var p0 := walker.global_position
	walker.advance(0.25)
	ok(walker.global_position.distance_to(p0) > 0.15, "scuttle moves along the polyline")
	ok(walker.global_position.x > 0.15 and walker.global_position.x < 1.05, "first step stays on the first leg")
	ok(absf(bob.rotation.z) > 0.001 or bob.position.y > 0.0, "scuttle bobs")
	var far := 0.0
	var back := false
	var stray := 0
	for _i in 240:
		walker.advance(1.0 / 30.0)
		far = maxf(far, walker.global_position.distance_to(Vector3.ZERO))
		if walker.global_position.distance_to(Vector3.ZERO) < 0.12 and far > 0.9:
			back = true
		if not _inside(walker.global_position, pts, 0.08):
			stray += 1
	ok(stray == 0, "live point stays on the ping-pong (%d stray)" % stray)
	ok(far > 0.9, "reaches the far end of the polyline")
	ok(back, "ping-pongs back toward the start")
	var hopper := GHWildlifePathFollow.new()
	root.add_child(hopper)
	var hb := Node3D.new()
	hopper.add_child(hb)
	hopper.bob = hb
	hopper.set_process(false)
	hopper.setup(PackedVector3Array([Vector3(0, 1, 0), Vector3(1, 1, 0)]), "hop", 1.0, 0.2)
	hopper.advance(0.5)
	ok(hb.position.y > 0.15, "hop lifts off the path at mid-leg (%.3f)" % hb.position.y)
	var drifter := GHWildlifePathFollow.new()
	root.add_child(drifter)
	var db := Node3D.new()
	drifter.add_child(db)
	drifter.bob = db
	drifter.set_process(false)
	drifter.setup(PackedVector3Array([Vector3(0, -1.85, 0), Vector3(0.4, -1.85, 0.2)]), "drift", 0.2, 0.18)
	drifter.advance(0.6)
	ok(absf(db.position.y) > 0.01 and is_equal_approx(drifter.global_position.y, -1.85), "drift bobs without leaving the water height")
	ok(GHWildlifeDressing.xz_why("crow", GHLookout.NEAR_SCOPE.x, GHLookout.NEAR_SCOPE.z) != "", "crow loop rejects Vane at the scope")
	ok(GHWildlifeDressing.xz_why("crow", GHLookout.KEEPER_POS.x, GHLookout.KEEPER_POS.z) != "", "crow loop rejects the Vane apron")
	ok(GHWildlifeDressing.xz_why("reef_crab", 3.0, 6.0) != "", "paths reject Pages' table")
	ok(GHWildlifeDressing.xz_why("moon_jellyfish", GHOldTobiasBench.BENCH_HINT.x, GHOldTobiasBench.BENCH_HINT.z) != "", "paths reject Old Tobias")
	var arcade: Vector3 = GHIngridPlaza.WAYPOINTS[0]
	ok(GHWildlifeDressing.xz_why("shore_crab", arcade.x, arcade.z) != "", "paths reject Ingrid's plaza stop")
	ok(GHWildlifeDressing.xz_why("moon_jellyfish", 9.0, -22.0) != "", "jellyfish reject an ocean buoy")
	ok(GHWildlifeDressing.xz_why("pigeon", 40.5, 30.0) != "", "pigeon loop rejects the stage")
	ok(GHWildlifeDressing.xz_why("pigeon", 36.8, 29.6) == "", "pigeon home is still in the bench nook")
	ok(GHWildlifeDressing.xz_why("octopus", GHLayoutV4.LIBRARY.x, GHLayoutV4.LIBRARY.z) != "", "octopus loop rejects the librarian")
	for ban in ["gull", "stork", "whale", "lobster", "dragon", "horse"]:
		ok(not GHWildlifeDressing.MOTION.has(ban), "no path for " + ban)
	for still in GHWildlifeDressing.STILL:
		ok(not GHWildlifeDressing.MOTION.has(still), still + " stays sessile")
	print("RESULT %s" % ("OK" if fails == 0 else "FAIL %d" % fails))
	quit(fails)

func _inside(p: Vector3, pts: PackedVector3Array, slop: float) -> bool:
	var best := 1000.0
	for i in pts.size() - 1:
		best = minf(best, _seg(Vector2(p.x, p.z), Vector2(pts[i].x, pts[i].z), Vector2(pts[i + 1].x, pts[i + 1].z)))
	return best <= slop

func _seg(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var den := ab.length_squared()
	if den < 0.0001:
		return p.distance_to(a)
	var t := clampf((p - a).dot(ab) / den, 0.0, 1.0)
	return p.distance_to(a + ab * t)
