extends SceneTree
## Headless: godot --path game -s res://tests/test_thicket_ivy.gd
## CEC 22 Oct: dense wood between the cliff wall, the spires and the stilt house + ivy high up the cliff face.
## Murky palette, MultiMesh / no colliders, clear of stairs / paths / hotspots, Selkie-cave gating intact.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func _murky(c: Color) -> bool: return c.s < 0.32 and c.v < 0.27
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 20: await process_frame
	GHLiefStand.store_override = {}
	GHNpcHooks.attach(w)
	await physics_frame
	var t := w.main.get_node_or_null("ThicketIvy") as GHThicketIvy
	ok(t != null, "ThicketIvy attached by GHNpcHooks")
	var c := t.counts()
	print("counts ", c, " total ", t.instance_count(), " build ", t.build_ms, " ms")
	var trees := t.thicket.filter(func(s): return s.kind == "tree").size()
	ok(trees >= 40 and t.thicket.size() >= 120, "dense wood: %d trees, %d spots" % [trees, t.thicket.size()])
	ok(t.thicket.all(func(s): return GHThicketIvy.AREA.grow(0.5).has_point(Vector2(s.pos.x, s.pos.z))), "wood stays in the marked back area (+ 0.4 m jitter)")
	ok(t.ivy.size() >= 600, "ivy: %d leaves" % t.ivy.size())
	var top := 0.0
	for l in t.ivy: top = maxf(top, l.pos.y)
	ok(top >= 9.0, "ivy climbs high up the face (top %.1f m)" % top)
	ok(t.find_children("*", "MeshInstance3D", true, false).is_empty() and t.find_children("*", "MultiMeshInstance3D", true, false).size() == 5, "phone-light: 5 MultiMeshes, no loose meshes")
	ok(t.find_children("*", "CollisionObject3D", true, false).is_empty(), "no colliders (walkable, no new geometry)")
	for mm in t.find_children("*", "MultiMeshInstance3D", true, false):
		ok((mm as GeometryInstance3D).cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "%s casts no shadow" % mm.name)
	var bad := []
	for arr in [GHThicketIvy.COLS, GHThicketIvy.IVY_COLS, GHThicketIvy.CROWN_COLS, GHCliffFoliage.COLS, GHCaveFoliage.COLS]:
		for col in arr: if not _murky(col): bad.append(col.to_html(false))
	ok(bad.is_empty(), "murky desaturated greens only, existing bushes retoned (pale: %s)" % [bad])
	# clearances, re-checked from scratch against the live physics world
	var hp: Array = t._hotspot_points()
	var blocked := []
	for s in t.thicket:
		if not t.ground_ok(s.pos, 0.45, hp): blocked.append(s.pos)
	ok(blocked.is_empty(), "every wood spot on open ground, clear of props/stairs/hotspots/yard (%d bad)" % blocked.size())
	ok(t.thicket.all(func(s): return s.pos.distance_to(GHThicketIvy.YARD) >= GHThicketIvy.YARD_CLEAR), "stilt-house yard + ladder kept open")
	var sp := w.get_world_3d().direct_space_state
	var hidden := 0
	for l in t.ivy:
		var h := sp.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(l.anchor.x, l.anchor.y, 20), l.anchor + Vector3(0, 0, 0.3)))
		if h.is_empty() or not GHThicketIvy.is_wall(h.collider): hidden += 1
	ok(hidden == 0, "ivy only on open face, never behind stairs/buildings/spires (%d off)" % hidden)
	# Selkie cave: nothing near the mouth, gating unchanged
	ok(not t.thicket.any(func(s): return GHThicketIvy.near_cave(s.pos)) and not t.ivy.any(func(l): return GHThicketIvy.near_cave(l.pos) and l.pos.y < 5.0), "nothing new at the Selkie cave mouth")
	var cf = w.main.get_node("CaveFoliage")
	ok(not cf.clickable(), "cave still hidden before telescope_saw_selkie_cave")
	GHCaveFoliage.telescope_saw()
	for i in 5: await process_frame
	ok(cf.clickable(), "cave opens after telescope_saw_selkie_cave")
	print("RESULT: ", "OK (0 fails)" if fails == 0 else "FAILED (%d fails)" % fails)
	quit(1 if fails else 0)
