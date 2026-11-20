extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_sea_scorpions_fisherman.gd
## Sea Scorpions fisherman on the MiddlePier barrel ship. Visual only: feet on the deck,
## scale 1 (the hull's MultiMesh scale is not inherited), 40 separate lobster nodes.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1

func _init() -> void: _run.call_deferred()

func _mesh_aabb(root: Node3D) -> AABB:
	var ab := AABB()
	var first := true
	var nodes: Array = []
	if root is MeshInstance3D and (root as MeshInstance3D).mesh: nodes.append(root)
	nodes.append_array(root.find_children("*", "MeshInstance3D", true, false))
	for mi in nodes:
		var a: AABB = (mi as MeshInstance3D).global_transform * (mi as MeshInstance3D).mesh.get_aabb()
		ab = a if first else ab.merge(a)
		first = false
	return ab

func _vert_count(root: Node) -> int:
	var n := 0
	var nodes: Array = []
	if root is MeshInstance3D and (root as MeshInstance3D).mesh: nodes.append(root)
	nodes.append_array(root.find_children("*", "MeshInstance3D", true, false))
	for mi in nodes:
		var mesh := (mi as MeshInstance3D).mesh
		for s in mesh.get_surface_count():
			n += mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX].size()
	return n

func _run() -> void:
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 30: await process_frame
	GHNpcHooks.attach(w)
	for i in 8: await process_frame
	var man := w.main.get_node_or_null("SeaScorpionsFisherman") as GHSeaScorpionsFisherman
	ok(man != null, "SeaScorpionsFisherman attached by GHNpcHooks")
	ok(GHSeaScorpionsFisherman.attach(w) == man, "attach is idempotent")
	if man == null:
		print("RESULT FAIL (%d fails)" % fails)
		quit(1)
		return
	ok(man.get_parent() == w.main, "parented to the world, not the scaled ship MultiMesh")
	var sc := man.global_transform.basis.get_scale()
	ok(absf(sc.x - 1.0) < 0.02 and absf(sc.y - 1.0) < 0.02 and absf(sc.z - 1.0) < 0.02,
		"world scale stays 1 (got %s, hull scale %.2f)" % [sc, man.ship_scale])
	ok(man.ship_scale > 2.0 and man.ship_scale < 6.0, "hull scale is the dressing scale, not his (%.2f)" % man.ship_scale)
	ok(man.fisherman != null and man.get_node_or_null("Fisherman") != null, "fisherman mesh instanced")
	var fab := _mesh_aabb(man.fisherman)
	ok(fab.size.y > 1.65 and fab.size.y < 1.95, "fisherman is 1.80 m (aabb height %.2f)" % fab.size.y)
	ok(absf(fab.position.y - man.feet.y) < 0.04, "feet on the placed origin (sole y %.3f feet %.3f)" % [fab.position.y, man.feet.y])
	ok(man.feet.y > GHPropDressing.WATER + 0.4, "stands above the water (y %.2f)" % man.feet.y)
	ok(man.feet.x < -14.0 and man.feet.x > -28.0 and man.feet.z < -4.0 and man.feet.z > -18.0,
		"feet sit on the barrel ship, west of MiddlePier %s" % [man.feet])
	var fwd := man.global_transform.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	var pier := Vector3(GHSeaScorpionsFisherman.PIER_X, man.feet.y, clampf(man.feet.z, -26.0, -0.6))
	var to := pier - man.feet
	to.y = 0.0
	to = to.normalized()
	ok(fwd.dot(to) > 0.95, "front (+Z) faces MiddlePier (dot %.3f yaw %.1f)" % [fwd.dot(to), man.yaw_deg])
	var swarm := man.get_node_or_null("SeaScorpions") as Node3D
	ok(swarm != null and swarm.get_child_count() == 40, "SeaScorpions holds 40 lobster nodes (%s)" % [swarm.get_child_count() if swarm else 0])
	var shared: Mesh = null
	var names_ok := true
	if swarm:
		for i in 40:
			var lob := swarm.get_node_or_null("SS_Lobster_%02d" % i) as Node3D
			if lob == null:
				names_ok = false
				continue
			var mi := lob if lob is MeshInstance3D else lob.find_child("*", true, false)
			if mi is MeshInstance3D and (mi as MeshInstance3D).mesh:
				if shared == null: shared = (mi as MeshInstance3D).mesh
				elif shared != (mi as MeshInstance3D).mesh: shared = null
	ok(names_ok, "lobsters named SS_Lobster_00..39")
	ok(shared != null, "lobster nodes instance one shared mesh")
	var fverts := _vert_count(man.fisherman)
	var lverts := _vert_count(swarm.get_child(0)) if swarm and swarm.get_child_count() else 0
	ok(fverts > 8000 and fverts < 30000, "fisherman mesh stays the game decimation (%d verts)" % fverts)
	ok(lverts > 800 and lverts < 6000, "each lobster stays its own mesh (%d verts)" % lverts)
	ok(man.find_children("*", "Area3D", true, false).is_empty(), "no new hotspot or interaction area")
	ok(man.find_children("*", "CollisionObject3D", true, false).is_empty(), "no collider added")
	# Hat lobster (JSON slot 01, index 00) sits near y 1.76 in his local space, not scaled by the hull.
	var hat := swarm.get_node_or_null("SS_Lobster_00") as Node3D
	if hat:
		var local := man.global_transform.affine_inverse() * hat.global_position
		ok(absf(local.y - 1.7566) < 0.03 and local.length() < 2.2,
			"hat lobster uses glTF Y-up metres, not Blender Z-up and not hull scale %s" % [local])
	var src := FileAccess.get_file_as_string("res://game/npc/npc_hooks.gd")
	ok(src.contains("GHSeaScorpionsFisherman.attach"), "npc hooks call the dressing")
	ok(not FileAccess.get_file_as_string("res://game/layout/prop_dressing.gd").contains("SeaScorpion"), "prop_dressing untouched")
	ok(not FileAccess.get_file_as_string("res://game/layout/wildlife_dressing.gd").contains("SeaScorpion"), "wildlife_dressing untouched")
	print("PLACE feet=%s yaw=%.1f deck_local=%s hull_scale=%.3f forward=%s" % [man.feet, man.yaw_deg, man.deck_local, man.ship_scale, fwd])
	print("RESULT %s (%d fails)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(1 if fails else 0)
