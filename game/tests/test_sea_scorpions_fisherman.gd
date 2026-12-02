extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_sea_scorpions_fisherman.gd
## Canoe replaces the barrel ship. Fisherman sits, 40 separate lobsters, keel under the water.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1

func _init() -> void: _run.call_deferred()

func _vert_count(root: Node) -> int:
	var n := 0
	var nodes: Array = []
	if root is MeshInstance3D and (root as MeshInstance3D).mesh: nodes.append(root)
	nodes.append_array(root.find_children("*", "MeshInstance3D", true, false))
	for mi in nodes:
		var mesh := (mi as MeshInstance3D).mesh
		if mesh == null: continue
		for s in mesh.get_surface_count():
			n += mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX].size()
	return n

func _run() -> void:
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 25: await process_frame
	GHNpcHooks.attach(w)
	for i in 6: await process_frame
	var man := w.main.get_node_or_null("SeaScorpionsFisherman") as GHSeaScorpionsFisherman
	ok(man != null, "SeaScorpionsFisherman attached")
	ok(GHSeaScorpionsFisherman.attach(w) == man, "attach is idempotent")
	if man == null:
		print("RESULT FAIL")
		quit(1)
		return
	var sc := man.global_transform.basis.get_scale()
	ok(absf(sc.x - 1.0) < 0.02 and absf(sc.y - 1.0) < 0.02 and absf(sc.z - 1.0) < 0.02, "scale stays 1 %s" % [sc])
	ok(absf(man.global_position.x + 21.39) < 0.02 and absf(man.global_position.z + 10.0) < 0.02, "canoe uses the small_ship anchor %s" % [man.global_position])
	ok(absf(man.rotation_degrees.y - 60.0) < 0.5, "yaw 60 deg (%.2f)" % man.rotation_degrees.y)
	ok(absf(man.keel.y - (man.water_y - GHSeaScorpionsFisherman.KEEL_DRAFT)) < 0.03,
		"keel 0.14 m under the water (keel %.3f water %.3f)" % [man.keel.y, man.water_y])
	var canoe := man.get_node_or_null("Canoe") as Node3D
	ok(canoe != null, "canoe node present")
	if canoe:
		var cs := canoe.global_transform.basis.get_scale()
		var parent_s := man.global_transform.basis.get_scale()
		ok(absf(cs.x / parent_s.x - 1.0) < 0.05, "canoe is not given the old ship scale")
		var lab := AABB()
		var got := false
		for mi in canoe.find_children("*", "MeshInstance3D", true, false):
			var a: AABB = (mi as MeshInstance3D).global_transform * (mi as MeshInstance3D).mesh.get_aabb()
			lab = a if not got else lab.merge(a)
			got = true
		var span := maxf(lab.size.x, lab.size.z)
		ok(span > 3.6 and span < 4.8, "canoe keeps its 4.2 m length (span %.2f)" % span)
		ok(lab.position.y < man.water_y - 0.08, "hull bites the water (bottom %.3f)" % lab.position.y)
		ok(lab.end.y > man.water_y + 0.25, "gunwale stays above the water (top %.3f)" % lab.end.y)
	ok(man.fisherman != null, "seated mesh present")
	if man.fisherman and man.fisherman.mesh:
		var ab: AABB = man.fisherman.mesh.get_aabb()
		ok(ab.size.y > 0.95 and ab.size.y < 1.55, "seated height, not the standing 1.80 m (%.2f)" % ab.size.y)
		ok(ab.position.y > 0.02 and ab.position.y < 0.2, "soles sit on the canoe floor (y %.3f)" % ab.position.y)
	var fwd := man.global_transform.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	var to := Vector3(GHSeaScorpionsFisherman.PIER_X - man.global_position.x, 0, -10.0 - man.global_position.z)
	to = to.normalized()
	ok(fwd.dot(to) > 0.75, "faces roughly toward MiddlePier (dot %.3f)" % fwd.dot(to))
	var swarm := man.get_node_or_null("SeaScorpions") as Node3D
	ok(swarm != null and swarm.get_child_count() == 40, "40 lobster nodes")
	var names_ok := true
	var shared: Mesh = null
	if swarm:
		for i in 40:
			var lob := swarm.get_node_or_null("SS_Lobster_%02d" % i) as Node3D
			if lob == null:
				names_ok = false
				continue
			var mi := lob as MeshInstance3D if lob is MeshInstance3D else lob.find_child("*", true, false) as MeshInstance3D
			if mi and mi.mesh:
				if shared == null: shared = mi.mesh
				elif shared != mi.mesh: shared = null
		ok(names_ok, "named SS_Lobster_00..39")
		ok(shared != null, "lobsters share one mesh")
		var boot := swarm.get_node_or_null("SS_Lobster_07") as Node3D
		ok(boot != null and String(boot.get_meta("source_name", "")) == "SS_Lobster_08", "boot lobster is JSON slot SS_Lobster_08")
	ok(man.clip_count == 0, "no lobster samples through the hull (%d)" % man.clip_count)
	ok(man.find_children("*", "Area3D", true, false).is_empty(), "no new hotspot")
	ok(not GHPropDressing.PROPS.has("small_ship"), "prop dressing does not spawn the barrel ship")
	ok(w.main.get_node_or_null("PropDressing/Prop_small_ship") == null, "no Prop_small_ship node")
	ok(FileAccess.file_exists("res://assets/props/dressing/q_small_ship_sailed.glb"), "barrel ship GLB kept")
	var wood := load("res://assets/characters/sea_scorpions_fisherman/canoe_wood_albedo.png") as Texture2D
	ok(wood != null and wood.get_width() <= 1024 and wood.get_height() <= 1024, "wood albedo is 1024 or smaller")
	var fverts := _vert_count(man.fisherman)
	ok(fverts > 8000 and fverts < 30000, "fisherman mesh stays the game decimation (%d)" % fverts)
	print("PLACE canoe=%s keel=%s water=%.3f yaw=%.1f feet=%s clips=%d" % [man.global_position, man.keel, man.water_y, man.yaw_deg, man.feet, man.clip_count])
	print("RESULT %s (%d fails)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(1 if fails else 0)
